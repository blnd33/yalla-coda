<?php
/**
 * POST username, email (optional), password, avatar (optional character key)
 * -> { ok, token, user }
 */
declare(strict_types=1);

require_once __DIR__ . '/../config/cors.php';
require_once __DIR__ . '/../config/auth.php';

require_method('POST');

$username = input_str('username');
$email    = input_str('email');
$password = (string) (read_input()['password'] ?? '');

if (!preg_match('/^[A-Za-z0-9_]{3,20}$/', $username)) {
    json_error('Username must be 3-20 characters: letters, numbers or _', 422);
}
if ($email !== '' && (strlen($email) > 191 || !filter_var($email, FILTER_VALIDATE_EMAIL))) {
    json_error('Please enter a valid email address (or leave it empty)', 422);
}
if (strlen($password) < 6 || strlen($password) > 72) {
    json_error('Password must be 6-72 characters', 422);
}

$pdo = db();

$stmt = $pdo->prepare('SELECT username, email FROM users WHERE username = ? OR (email IS NOT NULL AND email = ?) LIMIT 1');
$stmt->execute([$username, $email]);
if ($row = $stmt->fetch()) {
    json_error(strcasecmp($row['username'], $username) === 0
        ? 'That username is already taken'
        : 'That email is already registered', 409);
}

[$rawToken, $tokenHash] = new_token();
$avatar = input_str('avatar');
if (!in_array($avatar, AVATARS, true)) {
    $avatar = AVATARS[array_rand(AVATARS)];   // no / unknown choice -> random character
}

try {
    // coins / gems / level use the table defaults (1000 / 50 / 1).
    $stmt = $pdo->prepare(
        'INSERT INTO users (username, email, password_hash, avatar, auth_token) VALUES (?, ?, ?, ?, ?)'
    );
    $stmt->execute([
        $username,
        $email === '' ? null : $email,
        password_hash($password, PASSWORD_DEFAULT),
        $avatar,
        $tokenHash,
    ]);
} catch (PDOException $e) {
    if ($e->getCode() === '23000') {               // unique key race
        json_error('Username or email already taken', 409);
    }
    error_log('register failed: ' . $e->getMessage());
    json_error('Could not create account', 500);
}

$id   = (int) $pdo->lastInsertId();
$stmt = $pdo->prepare('SELECT ' . PUBLIC_USER_COLUMNS . ' FROM users WHERE id = ?');
$stmt->execute([$id]);

json_response(['ok' => true, 'token' => $rawToken, 'user' => format_user($stmt->fetch())], 201);
