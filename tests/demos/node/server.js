const http = require('http');

const port = Number(process.env.PORT || 3000);
const name = process.env.SERVICE_NAME || 'Nellyx Service';

const page = `<!doctype html>
<html lang="es"><head><meta charset="utf-8"><title>${name}</title>
<style>
body{margin:0;min-height:100vh;display:grid;place-content:center;background:#0f0e0d;color:#D8D2C3;font:16px/1.6 ui-sans-serif,system-ui,sans-serif;text-align:center}
h1{margin:0 0 .5rem;font-size:2rem} strong{color:#d14124} code{font-family:ui-monospace,monospace}
</style></head>
<body><h1>${name}</h1>
<p>Node <strong>${process.version}</strong> · puerto <strong>${port}</strong></p>
<p>Demo de <code>tests/demos/node</code>. <a href="/health" style="color:#d14124">/health</a></p>
</body></html>`;

http
  .createServer((req, res) => {
    if (req.url === '/health' || req.url === '/healthz') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      res.end(
        JSON.stringify({
          status: 'ok',
          runtime: 'node',
          version: process.version,
          service: name,
          port,
        })
      );
      return;
    }

    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end(page);
  })
  .listen(port, '0.0.0.0', () => console.log(`demo node escuchando en :${port}`));
