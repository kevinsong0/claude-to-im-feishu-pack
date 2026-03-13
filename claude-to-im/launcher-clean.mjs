// Pre-load script to clear proxy env vars before any other imports
// This must be run BEFORE the main daemon imports to ensure proxy is cleared

// Clear proxy env vars to fix Feishu WebSocket connection issues
delete process.env.HTTP_PROXY;
delete process.env.HTTPS_PROXY;
delete process.env.http_proxy;
delete process.env.https_proxy;
process.env.NO_PROXY = 'localhost,127.0.0.1,open.feishu.cn,open.larksuite.com,msg-frontier.feishu.cn';

// Also set axios-specific flag
process.env.axios_proxy_off = 'true';

console.log('[preload] Proxy env vars cleared');

// Now import and run the daemon
import('./dist/daemon.mjs').catch(err => {
  console.error('[preload] Failed to start daemon:', err);
  process.exit(1);
});
