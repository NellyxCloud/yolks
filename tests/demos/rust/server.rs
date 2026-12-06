use std::env;
use std::io::{BufRead, BufReader, Write};
use std::net::{TcpListener, TcpStream};

fn respond(stream: &mut TcpStream, path: &str, name: &str, port: &str) {
    let health = format!(
        "{{\"status\":\"ok\",\"runtime\":\"rust\",\"service\":\"{name}\",\"port\":{port}}}"
    );

    let page = format!(
        "<!doctype html><html lang=\"es\"><head><meta charset=\"utf-8\"><title>{name}</title>\
<style>body{{margin:0;min-height:100vh;display:grid;place-content:center;background:#0f0e0d;\
color:#D8D2C3;font:16px/1.6 ui-sans-serif,system-ui,sans-serif;text-align:center}}\
h1{{margin:0 0 .5rem;font-size:2rem}} strong{{color:#d14124}}\
code{{font-family:ui-monospace,monospace}}</style></head>\
<body><h1>{name}</h1><p>Rust <strong>stable</strong> · puerto <strong>{port}</strong></p>\
<p>Demo de <code>tests/demos/rust</code>. <a href=\"/health\" style=\"color:#d14124\">/health</a></p>\
</body></html>"
    );

    let (content_type, body) = if path == "/health" || path == "/healthz" {
        ("application/json", health)
    } else {
        ("text/html; charset=utf-8", page)
    };

    let response = format!(
        "HTTP/1.1 200 OK\r\nContent-Type: {content_type}\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
        body.len()
    );

    let _ = stream.write_all(response.as_bytes());
}

fn main() -> std::io::Result<()> {
    let port = env::var("PORT").unwrap_or_else(|_| "8080".into());
    let name = env::var("SERVICE_NAME").unwrap_or_else(|_| "Nellyx Service".into());
    let listener = TcpListener::bind(format!("0.0.0.0:{port}"))?;

    println!("demo rust escuchando en :{port}");

    for stream in listener.incoming() {
        let mut stream = stream?;
        let mut request = String::new();

        {
            let mut reader = BufReader::new(&stream);
            let _ = reader.read_line(&mut request);
        }

        let path = request.split_whitespace().nth(1).unwrap_or("/");
        respond(&mut stream, path, &name, &port);
    }

    Ok(())
}
