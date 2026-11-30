<?php
/**
 * Admin session + CSRF + audit-log helpers. Included by every admin file.
 */
declare(strict_types=1);

require_once __DIR__ . '/../config/db.php';

if (session_status() !== PHP_SESSION_ACTIVE) {
    session_name('YCADMIN');
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'httponly' => true,
        'samesite' => 'Strict',
        'secure'   => !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off',
    ]);
    session_start();
}

function admin_user(): ?string
{
    return $_SESSION['admin_user'] ?? null;
}

function csrf_token(): string
{
    if (empty($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf'];
}

/** For HTML pages: bounce to the login form if not signed in. */
function require_admin_page(): string
{
    $admin = admin_user();
    if ($admin === null) {
        header('Location: index.php');
        exit;
    }
    return $admin;
}

/** For JSON endpoints: 401 if not signed in; POSTs must carry the CSRF header. */
function require_admin_api(): string
{
    header('X-Content-Type-Options: nosniff');
    $admin = admin_user();
    if ($admin === null) {
        json_error('Admin session expired. Please log in again.', 401);
    }
    if (($_SERVER['REQUEST_METHOD'] ?? 'GET') !== 'GET') {
        $sent = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? '';
        if (!hash_equals(csrf_token(), $sent)) {
            json_error('Invalid CSRF token. Reload the dashboard.', 403);
        }
    }
    return $admin;
}

function admin_log(string $admin, ?int $userId, string $action, string $details): void
{
    db()->prepare('INSERT INTO admin_log (admin_user, user_id, action, details) VALUES (?, ?, ?, ?)')
        ->execute([$admin, $userId, $action, $details]);
}

/** Load one player's public columns, or 404. */
function fetch_player(int $id): array
{
    $stmt = db()->prepare('SELECT ' . PUBLIC_USER_COLUMNS . ' FROM users WHERE id = ?');
    $stmt->execute([$id]);
    $u = $stmt->fetch();
    if (!$u) {
        json_error('Player not found', 404);
    }
    return $u;
}

function input_int(string $key): ?int
{
    $v = read_input()[$key] ?? null;
    if (is_string($v)) {
        $v = str_replace([',', ' ', '_'], '', $v);   // allow "1,000,000"
    }
    $i = filter_var($v, FILTER_VALIDATE_INT);
    return $i === false ? null : $i;
}
