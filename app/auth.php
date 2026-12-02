<?php
// ORANGE//PRINT — Admin Authentication
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/helpers.php';

function admin_current(): ?array
{
    start_session();
    return $_SESSION['admin'] ?? null;
}

function admin_require_login(): void
{
    if (!admin_current()) {
        flash('error', 'Please log in to continue.');
        redirect('/orange_photocopy/admin/login.php');
    }
}

function admin_login(string $username, string $password): bool
{
    $username = trim($username);
    if ($username === '' || $password === '') {
        return false;
    }

    $stmt = db()->prepare('SELECT id, username, password_hash, role, enabled FROM admin_users WHERE username = ? LIMIT 1');
    $stmt->execute([$username]);
    $user = $stmt->fetch();

    if (!$user || (int)$user['enabled'] !== 1) {
        return false;
    }
    if (!password_verify($password, $user['password_hash'])) {
        return false;
    }

    // Rehash if default algo changed
    if (password_needs_rehash($user['password_hash'], PASSWORD_DEFAULT)) {
        $newHash = password_hash($password, PASSWORD_DEFAULT);
        db()->prepare('UPDATE admin_users SET password_hash = ? WHERE id = ?')
            ->execute([$newHash, $user['id']]);
    }

    // Log last login
    db()->prepare('UPDATE admin_users SET last_login_at = NOW() WHERE id = ?')
        ->execute([$user['id']]);

    start_session();
    session_regenerate_id(true);
    $_SESSION['admin'] = [
        'id'       => (int)$user['id'],
        'username' => $user['username'],
        'role'     => $user['role'],
    ];

    // Audit log
    try {
        db()->prepare('INSERT INTO audit_logs (actor_type, actor_id, action, target_type, target_id, meta_json, ip)
                       VALUES (?, ?, ?, ?, ?, ?, ?)')
            ->execute([
                'admin', $user['id'], 'admin_login', 'admin_user', $user['id'],
                json_encode(['username' => $user['username']]),
                $_SERVER['REMOTE_ADDR'] ?? null,
            ]);
    } catch (Throwable $e) {
        error_log('audit_log login failed: ' . $e->getMessage());
    }

    return true;
}

function admin_logout(): void
{
    start_session();
    unset($_SESSION['admin']);
    session_regenerate_id(true);
}