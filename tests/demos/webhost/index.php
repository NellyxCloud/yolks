<?php
$name = getenv('SERVICE_NAME') ?: 'Nellyx Service';
$port = getenv('SERVER_PORT') ?: '80';
$uri = $_SERVER['REQUEST_URI'] ?? '/';

if ($uri === '/health' || $uri === '/healthz') {
    header('Content-Type: application/json');
    echo json_encode([
        'status' => 'ok',
        'runtime' => 'webhost',
        'version' => PHP_VERSION,
        'service' => $name,
        'port' => (int) $port,
    ]);
    exit;
}

$extensions = implode(' · ', array_slice(get_loaded_extensions(), 0, 8));
?>
<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title><?= htmlspecialchars($name) ?></title>
<style>
    * { margin: 0; padding: 0; box-sizing: border-box }
    body {
        min-height: 100vh; display: grid; place-content: center; gap: 1rem;
        background: #0f0e0d; color: #D8D2C3; text-align: center; padding: 2rem;
        font: 16px/1.6 ui-sans-serif, system-ui, -apple-system, sans-serif;
    }
    h1 { font-size: 2rem; letter-spacing: -.02em }
    .tag { color: #d14124; font: 600 .8rem/1 ui-monospace, monospace; letter-spacing: .12em; text-transform: uppercase }
    .card { border: 1px solid #2a2522; background: #151212; padding: 1.5rem 2rem; max-width: 34rem }
    .card p + p { margin-top: .5rem }
    code { font-family: ui-monospace, monospace; color: #D8D2C3 }
    strong { color: #d14124 }
    a { color: #d14124; text-decoration: none }
    a:hover { text-decoration: underline }
    .muted { color: #8f8a7e; font-size: .85rem }
</style>
</head>
<body>
    <span class="tag">Nellyx · WebHost</span>
    <h1><?= htmlspecialchars($name) ?></h1>
    <div class="card">
        <p>PHP <strong><?= PHP_VERSION ?></strong> sobre nginx + php-fpm.</p>
        <p class="muted"><?= htmlspecialchars($extensions) ?></p>
        <p class="muted">Puerto <?= (int) $port ?> · docroot <code><?= htmlspecialchars($_SERVER['DOCUMENT_ROOT'] ?? '') ?></code></p>
        <p class="muted">Demo de <code>tests/demos/webhost</code>. <a href="/health">/health</a></p>
    </div>
</body>
</html>
