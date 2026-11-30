<?php
/**
 * POST username, password   (username field also accepts the email)
 * -> { ok, token, user }   A fresh token is issued on every login.
 */
declare(strict_types=1);

require_once __DIR__ . '/../config/cors.php';
require_once __DIR__ . '/../config/auth.php';

require_method('POST');

$username = input_str('username');
$password = (string) (read_input()['password'] ?? '');

if ($username === '' || $password === '') {
    json_error('Username and password are required', 422);
}

$pdo  = db();
$stmt = $pdo->prepare('SELECT id, password_hash, status FROM users WHERE username = ? OR email = ? LIMIT 1');
$stmt->execute([$username, $username]);
$row = $stmt->fetch();

if (!$row || !password_verify($password, $row['password_hash'])) {
    json_error('Wrong username or password', 401);
}
if ($row['status'] === 'banned') {
    json_error('This account has been banned', 403);
}

// Transparently upgrade old hashes if PHP's default algorithm changes.
if (password_needs_rehash($row['password_hash'], PASSWORD_DEFAULT)) {
    $pdo->prepare('UPDATE users SET password_hash = ? WHERE id = ?')
        ->execute([password_hash($password, PASSWORD_DEFAULT), $row['id']]);
}

[$rawToken, $tokenHash] = new_token();
$pdo->prepare('UPDATE users SET auth_token = ? WHERE id = ?')->execute([$tokenHash, $row['id']]);

$stmt = $pdo->prepare('SELECT ' . PUBLIC_USER_COLUMNS . ' FROM users WHERE id = ?');
$stmt->execute([$row['id']]);

json_response(['ok' => true, 'token' => $rawToken, 'user' => format_user($stmt->fetch())]);
