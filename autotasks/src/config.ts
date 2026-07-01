export const DD_ENV = process.env.DD_ENV;

if (!(DD_ENV === 'dev' || DD_ENV === 'beta' || DD_ENV === 'live')) {
  throw new Error(`Unexpected DD_ENV "${DD_ENV}"; must be "dev" or "beta" or "live"`);
}

const SLACK_WEBHOOK_ENDPOINT = process.env.SLACK_WEBHOOK_ENDPOINT;
const DISCORD_MAINTAINER_API_KEY = process.env.DISCORD_MAINTAINER_API_KEY;

if (!SLACK_WEBHOOK_ENDPOINT) {
  throw new Error('SLACK_WEBHOOK_ENDPOINT environment variable is required');
}

if (!DISCORD_MAINTAINER_API_KEY) {
  throw new Error('DISCORD_MAINTAINER_API_KEY environment variable is required');
}

const configs = {
  dev: {
    GRAPHQL_ENDPOINT: 'https://api.thegraph.com/subgraphs/name/doubledicedev/doubledice-mumbai',
    APP_ORIGIN: 'https://dd-mumbai-dev.netlify.app',
    BLOCK_EXPLORER_HOST: 'https://mumbai.polygonscan.com',
    DOUBLEDICE_CONTRACT_ADDRESS: '0xCE3CD58c9600B942a66B04e55CC81e27395b4555',
    LOG_NO_ACTION: false,
  },
  beta: {
    GRAPHQL_ENDPOINT: 'https://api.thegraph.com/subgraphs/name/doubledicedev/doubledice-mumbai2',
    APP_ORIGIN: 'https://beta.doubledice.com',
    BLOCK_EXPLORER_HOST: 'https://mumbai.polygonscan.com',
    DOUBLEDICE_CONTRACT_ADDRESS: '0x5848A6Df71aE96e9C7544fC07815Ab5B13530c6b',
    LOG_NO_ACTION: false,
  },
  live: {
    GRAPHQL_ENDPOINT: 'https://api.thegraph.com/subgraphs/name/ddvfs-com/ddvfs-polygon',
    APP_ORIGIN: 'https://ddvfs.com',
    BLOCK_EXPLORER_HOST: 'https://polygonscan.com',
    DOUBLEDICE_CONTRACT_ADDRESS: '0x29370D56050FaA11f971B9b7Dc498c99Fd57fEc7',
    LOG_NO_ACTION: false,
  },
};

const {
  GRAPHQL_ENDPOINT,
  APP_ORIGIN,
  BLOCK_EXPLORER_HOST,
  DOUBLEDICE_CONTRACT_ADDRESS,
  LOG_NO_ACTION,
} = configs[DD_ENV];

export {
  GRAPHQL_ENDPOINT,
  APP_ORIGIN,
  SLACK_WEBHOOK_ENDPOINT,
  BLOCK_EXPLORER_HOST,
  DOUBLEDICE_CONTRACT_ADDRESS,
  LOG_NO_ACTION,
  DISCORD_MAINTAINER_API_KEY,
};
