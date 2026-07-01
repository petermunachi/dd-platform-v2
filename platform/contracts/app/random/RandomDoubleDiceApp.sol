// SPDX-License-Identifier: UNLICENSED

pragma solidity 0.8.12;

import "@chainlink/contracts/src/v0.8/interfaces/VRFCoordinatorV2Interface.sol";
import "@chainlink/contracts/src/v0.8/VRFConsumerBaseV2.sol";
import "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC20/IERC20Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/utils/math/SafeCastUpgradeable.sol";

import "../../common.sol";
import "../../DoubleDiceProtocol.sol";
import "../../library/FixedPointTypes.sol";

struct ChainlinkConfig {
    address vrfCoordinator;
    bytes32 keyHash;
    uint64 subId;
    uint16 minRequestConfirmations;
    uint32 callbackGasLimit;
}

contract RandomDoubleDiceApp is
    Initializable,
    AccessControlUpgradeable,
    VRFConsumerBaseV2,
    IDoubleDiceApplication
{
    using FixedPointTypes for UFixed256x18;
    using SafeCastUpgradeable for uint256;

    DoubleDiceProtocol immutable public PROTOCOL;

    VRFCoordinatorV2Interface immutable private _CHAINLINK_VRF_COORDINATOR;
    bytes32 immutable private _CHAINLINK_KEY_HASH;
    uint64 immutable private _CHAINLINK_SUBSCRIPTION_ID;
    uint16 immutable private _CHAINLINK_MIN_REQUEST_CONFIRMATIONS;
    uint32 immutable private _CHAINLINK_CALLBACK_GAS_LIMIT;

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor(DoubleDiceProtocol protocol, ChainlinkConfig memory chainlinkConfig)
        VRFConsumerBaseV2(chainlinkConfig.vrfCoordinator)
        initializer
    {
        PROTOCOL = protocol;
        _CHAINLINK_VRF_COORDINATOR = VRFCoordinatorV2Interface(chainlinkConfig.vrfCoordinator);
        _CHAINLINK_KEY_HASH = chainlinkConfig.keyHash;
        _CHAINLINK_SUBSCRIPTION_ID = chainlinkConfig.subId;
        _CHAINLINK_MIN_REQUEST_CONFIRMATIONS = chainlinkConfig.minRequestConfirmations;
        _CHAINLINK_CALLBACK_GAS_LIMIT = chainlinkConfig.callbackGasLimit;
    }

    // solhint-disable-next-line no-empty-blocks
    function initialize() external initializer {
    }

    mapping(uint256 => uint256) public vfIdsByRequestId;

    event VirtualFloorCreation(
        uint256 indexed vfId
    );

    function createVirtualFloor(uint256 vfId, uint32 tResolve, IERC20Upgradeable paymentToken) external {
        VirtualFloorCreationParams memory params = VirtualFloorCreationParams({
            vfId: vfId,
            betaOpen_e18: UFIXED256X18_ONE, // ToDo: Drop (app-specific)
            totalFeeRate_e18: FixedPointTypes.toUFixed256x18(5).div0(100), // 5%
            tOpen: block.timestamp.toUint32(), // ToDo: Drop
            tClose: tResolve,
            tResolve: tResolve,
            nOutcomes: 6,
            paymentToken: paymentToken,
            bonusAmount: 0,
            optionalMinCommitmentAmount: UNSPECIFIED_ZERO, // ToDo: Drop (app-specific)
            optionalMaxCommitmentAmount: UNSPECIFIED_ZERO, // ToDo: Drop (app-specific)
            metadata: EncodedVirtualFloorMetadata({ version: bytes32(uint256(2)), data: hex"" }), // ToDo: Drop (app-specific)
            creator: _msgSender()
        });
        PROTOCOL.createVirtualFloor(params);
        emit VirtualFloorCreation({
            vfId: params.vfId
        });
    }

    function commitToVirtualFloor(uint256 vfId, uint8 outcomeIndex, uint256 amount) external {
        PROTOCOL.commitToVirtualFloor(vfId, _msgSender(), outcomeIndex, amount, UNSPECIFIED_ZERO);
    }

    function resolve(uint256 vfId) external {
        VirtualFloorState state = PROTOCOL.getVirtualFloorState(vfId);
        if (!(state == VirtualFloorState.Active_Closed_ResolvableNow)) revert WrongVirtualFloorState(state); // redundant
        uint256 requestId = _CHAINLINK_VRF_COORDINATOR.requestRandomWords({
            keyHash: _CHAINLINK_KEY_HASH,
            subId: _CHAINLINK_SUBSCRIPTION_ID,
            minimumRequestConfirmations: _CHAINLINK_MIN_REQUEST_CONFIRMATIONS,
            callbackGasLimit: _CHAINLINK_CALLBACK_GAS_LIMIT,
            numWords: 1
        });
        assert(requestId != 0);
        assert(vfIdsByRequestId[requestId] == 0);
        vfIdsByRequestId[requestId] = vfId;
    }

    function fulfillRandomWords(uint256 requestId, uint256[] memory randomWords) internal override {
        require(randomWords.length == 1, "!");
        uint256 vfId = vfIdsByRequestId[requestId];
        require(vfId != 0, "!");
        uint256 winningOutcomeIndex = randomWords[0] % 6;
        address creator = PROTOCOL.getVirtualFloorCreator(vfId);
        PROTOCOL.resolve({
            vfId: vfId,
            winningOutcomeIndexFlags: 1 << winningOutcomeIndex,
            creatorFeeBeneficiary: creator
        });
    }

    // solhint-disable-next-line no-empty-blocks
    function onVirtualFloorConclusion(uint256 vfId) external {
    }

    function betaOf(uint256 /*vfId*/, uint8 /*outcomeIndex*/, uint256 /*timestamp*/) external pure returns (UFixed32x6) {
        return UFIXED32X6_ONE;
    }

}
