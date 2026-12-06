const port = Number(process.env.PORT || 3000);
const name = process.env.SERVICE_NAME || 'Nellyx Service';

const page = `<!doctype html>
<html lang="es"><head><meta charset="utf-8"><title>${name}</title>
<style>
body{margin:0;min-height:100vh;display:grid;place-content:center;background:#0f0e0d;color:#D8D2C3;font:16px/1.6 ui-sans-serif,system-ui,sans-serif;text-align:center}
h1{margin:0 0 .5rem;font-size:2rem} strong{color:#d14124} code{font-family:ui-monospace,monospace}
</style></head>
<body><h1>${name}</h1>
<p>Bun <strong>${Bun.version}</strong> · puerto <strong>${port}</strong></p>
<p>Demo de <code>tests/demos/bun</code>. <a href="/health" style="color:#d14124">/health</a></p>
</body></html>`;

Bun.serve({
  port,
  hostname: '0.0.0.0',
  fetch(req) {
    const { pathname } = new URL(req.url);

    if (pathname === '/health' || pathname === '/healthz') {
      return Response.json({
        status: 'ok',
        runtime: 'bun',
        version: Bun.version,
        service: name,
        port,
      });
    }

    return new Response(page, { headers: { 'Content-Type': 'text/html; charset=utf-8' } });
  },
});

console.log(`demo bun escuchando en :${port}`);
