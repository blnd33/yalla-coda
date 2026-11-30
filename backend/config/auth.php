<?php
/**
 * Player authentication helpers (bearer tokens).
 * The DB stores only sha256(token); the raw token is given to the app once.
 */
declare(strict_types=1);

require_once __DIR__ . '/db.php';

function new_token(): array
{
    $raw = bin2hex(random_bytes(32));          // 64 hex chars sent to the app
    return [$raw, hash('sha256', $raw)];       // [raw, hash stored in DB]
}

function bearer_token(): ?string
{
    $header = $_SERVER['HTTP_AUTHORIZATION']
        ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION']
        ?? null;

    // Apache + mod_php sometimes hides Authorization from $_SERVER.
    if ($header === null && function_exists('getallheaders')) {
        foreach (getallheaders() as $name => $value) {
            if (strcasecmp($name, 'Authorization') === 0) {
                $header = $value;
                break;
            }
        }
    }
    if ($header !== null && preg_match('/^\s*Bearer\s+([A-Za-z0-9]+)\s*$/i', $header, $m)) {
        return $m[1];
    }
    // Fallback header for servers that strip Authorization entirely.
    $alt = $_SERVER['HTTP_X_AUTH_TOKEN'] ?? '';
    return preg_match('/^[A-Za-z0-9]{64}$/', $alt) ? $alt : null;
}

/**
 * Returns the logged-in user row (public columns only) or sends 401.
 * Banned users are still returned - callers decide what a ban blocks.
 */
function require_user(): array
{
    $token = bearer_token();
    if ($token === null) {
        json_error('Missing auth token', 401);
    }
    $stmt = db()->prepare('SELECT ' . PUBLIC_USER_COLUMNS . ' FROM users WHERE auth_token = ? LIMIT 1');
    $stmt->execute([hash('sha256', $token)]);
    $user = $stmt->fetch();
    if (!$user) {
        json_error('Invalid or expired token. Please log in again.', 401);
    }
    return $user;
}
