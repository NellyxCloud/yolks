using System.Net;
using System.Text;

var port = Environment.GetEnvironmentVariable("PORT") ?? "8080";
var name = Environment.GetEnvironmentVariable("SERVICE_NAME") ?? "Nellyx Service";
var runtime = Environment.Version.ToString();

var page = $@"<!doctype html>
<html lang=""es""><head><meta charset=""utf-8""><title>{name}</title>
<style>
body{{margin:0;min-height:100vh;display:grid;place-content:center;background:#0f0e0d;color:#D8D2C3;font:16px/1.6 ui-sans-serif,system-ui,sans-serif;text-align:center}}
h1{{margin:0 0 .5rem;font-size:2rem}} strong{{color:#d14124}} code{{font-family:ui-monospace,monospace}}
</style></head>
<body><h1>{name}</h1>
<p>.NET <strong>{runtime}</strong> · puerto <strong>{port}</strong></p>
<p>Demo de <code>tests/demos/dotnet</code>. <a href=""/health"" style=""color:#d14124"">/health</a></p>
</body></html>";

var listener = new HttpListener();
listener.Prefixes.Add($"http://0.0.0.0:{port}/");
listener.Start();
Console.WriteLine($"demo dotnet escuchando en :{port}");

while (true)
{
    var context = await listener.GetContextAsync();
    var path = context.Request.Url?.AbsolutePath ?? "/";
    var isHealth = path is "/health" or "/healthz";

    var body = isHealth
        ? $"{{\"status\":\"ok\",\"runtime\":\"dotnet\",\"version\":\"{runtime}\",\"service\":\"{name}\",\"port\":{port}}}"
        : page;

    var bytes = Encoding.UTF8.GetBytes(body);
    context.Response.ContentType = isHealth ? "application/json" : "text/html; charset=utf-8";
    context.Response.ContentLength64 = bytes.Length;
    await context.Response.OutputStream.WriteAsync(bytes);
    context.Response.Close();
}
