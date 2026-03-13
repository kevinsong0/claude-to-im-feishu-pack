#!/usr/bin/env node
// Wrapper to start daemon without proxy

// Clear proxy env vars before loading SDK
delete process.env.HTTP_PROXY;
delete process.env.HTTPS_PROXY;
delete process.env.http_proxy;
delete process.env.https_proxy;

// Set NO_PROXY just in case
process.env.NO_PROXY = 'localhost,127.0.0.1,open.feishu.cn,open.larksuite.com,msg-frontier.feishu.cn';
process.env.no_proxy = process.env.NO_PROXY;

console.log('[launcher] Proxy env vars cleared, starting daemon...');

// Import and run the daemon
import('./daemon.mjs').catch(err => {
  console.error('[launcher] Failed to start daemon:', err);
  process.exit(1);
});
