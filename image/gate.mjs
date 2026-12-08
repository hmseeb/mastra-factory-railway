// Runs before Factory (CMD: node /app/gate.mjs && exec node index.mjs). With a sign-in
// allowlist it exits 0 and Factory starts unchanged. Without one it serves a locked setup
// page instead of crash-looping: Factory itself still refuses to boot without the list
// (workos-access.ts), but a crash loop marks the deploy failed and hides the fix in logs.
import { createServer } from 'node:http';

const emails = (process.env.FACTORY_ALLOWED_EMAILS ?? '').split(',').map(e => e.trim()).filter(Boolean);
if (emails.length) process.exit(0);

const page = `<!doctype html><meta charset="utf-8"><title>Mastra Factory: setup needed</title>
<body style="font:16px/1.5 system-ui,sans-serif;max-width:40rem;margin:4rem auto;padding:0 1rem">
<h1>One variable left</h1>
<p>Factory is locked: <code>FACTORY_ALLOWED_EMAILS</code> is empty, so nobody would be allowed to sign in.</p>
<p>In Railway, open the <b>factory</b> service, then <b>Variables</b>. Set <code>FACTORY_ALLOWED_EMAILS</code>
to the emails that may sign in, comma-separated (for example <code>you@company.com</code>), then deploy the change.</p>
</body>`;

createServer((req, res) => {
  if (req.url === '/health') {
    res.writeHead(200, { 'content-type': 'application/json' }).end('{"success":true,"setup":"FACTORY_ALLOWED_EMAILS"}');
  } else {
    res.writeHead(503, { 'content-type': 'text/html; charset=utf-8', 'retry-after': '300' }).end(page);
  }
}).listen(Number(process.env.PORT) || 4111, '::', () => {
  console.error('FACTORY_ALLOWED_EMAILS is empty: serving the setup page; Factory is not started.');
});
