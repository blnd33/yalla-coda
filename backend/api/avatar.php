<?php
/**
 * POST avatar   (Authorization: Bearer <token>)
 * Lets a player choose their Coda Crew character.
 * avatar must be one of AVATARS (fox, owl, cat, panda, lion, frog, robot, alien).
 * -> { ok, user }
 */
declare(strict_types=1);

require_once __DIR__ . '/../config/cors.php';
require_once __DIR__ . '/../config/auth.php';

require_method('POST');

$user = require_user();
if ($user['status'] === 'banned') {
    json_error('This account has been banned', 403);
}

$avatar = input_str('avatar');
if (!in_array($avatar, AVATARS, true)) {
    json_error('Unknown character. Allowed: ' . implode(', ', AVATARS), 422);
}

db()->prepare('UPDATE users SET avatar = ? WHERE id = ?')->execute([$avatar, $user['id']]);

$stmt = db()->prepare('SELECT ' . PUBLIC_USER_COLUMNS . ' FROM users WHERE id = ?');
$stmt->execute([$user['id']]);

json_response(['ok' => true, 'user' => format_user($stmt->fetch())]);
