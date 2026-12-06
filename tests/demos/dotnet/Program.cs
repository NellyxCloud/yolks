using System.Net;
using System.Net.Sockets;
using System.Text;

var port = int.Parse(Environment.GetEnvironmentVariable("PORT") ?? "8080");
var name = Environment.GetEnvironmentVariable("SERVICE_NAME") ?? "Nellyx Service";
var runtime = Environment.Version.ToString();

var health = "{\"status\":\"ok\",\"runtime\":\"dotnet\",\"version\":\"" + runtime
    + "\",\"service\":\"" + name + "\",\"port\":" + port + "}";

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

var listener = new TcpListener(IPAddress.Any, port);
listener.Start();
Console.WriteLine($"demo dotnet escuchando en :{port}");

while (true)
{
    using var client = await listener.AcceptTcpClientAsync();
    using var stream = client.GetStream();
    using var reader = new StreamReader(stream, Encoding.ASCII, false, 1024, leaveOpen: true);

    var requestLine = await reader.ReadLineAsync() ?? string.Empty;
    var path = requestLine.Split(' ').ElementAtOrDefault(1) ?? "/";
    var isHealth = path is "/health" or "/healthz";

    var body = Encoding.UTF8.GetBytes(isHealth ? health : page);
    var contentType = isHealth ? "application/json" : "text/html; charset=utf-8";
    var head = $"HTTP/1.1 200 OK\r\nContent-Type: {contentType}\r\nContent-Length: {body.Length}\r\nConnection: close\r\n\r\n";

    await stream.WriteAsync(Encoding.ASCII.GetBytes(head));
    await stream.WriteAsync(body);
}
