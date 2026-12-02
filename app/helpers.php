<?php
// ORANGE//PRINT — Helper Functions
require_once __DIR__ . '/../config/config.php';

// HTML escape
function e(mixed $value): string
{
    return htmlspecialchars((string) $value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

// Redirect
function redirect(string $path): void
{
    header('Location: ' . $path);
    exit;
}

// Start session safely (call once)
function start_session(): void
{
    if (session_status() === PHP_SESSION_ACTIVE) {
        return;
    }
    $isHttps = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off');
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'secure'   => $isHttps,
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();
    if (empty($_SESSION['initiated'])) {
        session_regenerate_id(true);
        $_SESSION['initiated'] = true;
    }
}

// CSRF token
function csrf_token(): string
{
    start_session();
    if (empty($_SESSION['csrf_token'])) {
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf_token'];
}

function csrf_field(): string
{
    return '<input type="hidden" name="csrf_token" value="' . e(csrf_token()) . '">';
}

function csrf_check(): void
{
    start_session();
    $sent = $_POST['csrf_token'] ?? '';
    if (!is_string($sent) || empty($_SESSION['csrf_token']) || !hash_equals($_SESSION['csrf_token'], $sent)) {
        http_response_code(419);
        die('Invalid CSRF token. Reload the page.');
    }
}

// Flash message
function flash(string $key, ?string $msg = null)
{
    start_session();
    if ($msg === null) {
        $out = $_SESSION['flash'][$key] ?? null;
        unset($_SESSION['flash'][$key]);
        return $out;
    }
    $_SESSION['flash'][$key] = $msg;
}

// JSON response
function json_out(array $data, int $code = 200): void
{
    http_response_code($code);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

// Simple rate limiter using session (per-browser)
function rate_limit(string $key, int $maxHits, int $windowSeconds): bool
{
    start_session();
    $now = time();
    $bucket = $_SESSION['rl'][$key] ?? ['count' => 0, 'reset' => $now + $windowSeconds];
    if ($now > $bucket['reset']) {
        $bucket = ['count' => 0, 'reset' => $now + $windowSeconds];
    }
    $bucket['count']++;
    $_SESSION['rl'][$key] = $bucket;
    return $bucket['count'] <= $maxHits;
}

// Get Setting
function get_setting(string $key, $default = null) {
    static $cache = [];
    if (isset($cache[$key])) return $cache[$key];
    
    try {
        $stmt = db()->prepare("SELECT setting_value FROM system_settings WHERE setting_key = ?");
        $stmt->execute([$key]);
        $row = $stmt->fetch();
        $cache[$key] = $row ? $row['setting_value'] : $default;
        return $cache[$key];
    } catch (Throwable $e) {
        return $default;
    }
}