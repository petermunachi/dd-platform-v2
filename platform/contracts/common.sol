// SPDX-License-Identifier: UNLICENSED

pragma solidity 0.8.12;

error UnsupportedLegacyVf();

uint256 constant UNSPECIFIED_ZERO = 0;


/**
  * @notice VF timeline does not satisfy relation tOpen < tClose <= tResolve
  */
error InvalidTimeline();
