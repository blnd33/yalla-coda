<?php
/**
 * POST id, field, value
 * field is allow-listed: coins | gems | level | xp | status | username | avatar
 * -> { ok, user }
 */
declare(strict_types=1);

require_once __DIR__ . '/_session.php';

require_method('POST');
$admin = require_admin_api();

$id    = input_int('id');
$field = input_str('field');

if ($id === null || $id < 1) {
    json_error('Missing player id', 422);
}

$allowed = ['coins', 'gems', 'level', 'xp', 'status', 'username', 'avatar'];
if (!in_array($field, $allowed, true)) {
    json_error('Field not editable', 422);
}

// ---- validate the new value per field --------------------------------
switch ($field) {
    case 'coins':
    case 'gems':
    case 'xp':
        $value = input_int('value');
        if ($value === null || $value < 0 || $value > MAX_BALANCE) {
            json_error(ucfirst($field) . ' must be a whole number from 0 to ' . number_format(MAX_BALANCE), 422);
        }
        break;

    case 'level':
        $value = input_int('value');
        if ($value === null || $value < 1 || $value > MAX_LEVEL) {
            json_error('Level must be from 1 to ' . MAX_LEVEL, 422);
        }
        break;

    case 'status':
        $value = input_str('value');
        if (!in_array($value, ['active', 'banned'], true)) {
            json_error('Status must be active or banned', 422);
        }
        break;

    case 'username':
        $value = input_str('value');
        if (!preg_match('/^[A-Za-z0-9_]{3,20}$/', $value)) {
            json_error('Username must be 3-20 characters: letters, numbers or _', 422);
        }
        $stmt = db()->prepare('SELECT id FROM users WHERE username = ? AND id <> ?');
        $stmt->execute([$value, $id]);
        if ($stmt->fetch()) {
            json_error('That username is already taken', 409);
        }
        break;

    case 'avatar':
        $value = input_str('value');
        if (!in_array($value, AVATARS, true)) {
            json_error('Unknown avatar. Allowed: ' . implode(', ', AVATARS), 422);
        }
        break;
}

$before = fetch_player($id);

// $field is from the allow-list above, so it is safe to interpolate.
try {
    db()->prepare("UPDATE users SET `$field` = ? WHERE id = ?")->execute([$value, $id]);
} catch (PDOException $e) {
    if ($e->getCode() === '23000') {
        json_error('That value is already used by another player', 409);
    }
    throw $e;
}

$action = $field === 'status' ? ($value === 'banned' ? 'ban' : 'unban') : 'set_' . $field;
admin_log($admin, $id, $action, sprintf('%s: %s -> %s', $field, $before[$field], $value));

json_response(['ok' => true, 'user' => format_user(fetch_player($id))]);
