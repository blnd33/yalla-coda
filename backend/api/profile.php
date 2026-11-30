<?php
/**
 * GET  (Authorization: Bearer <token>)
 * -> { ok, user }   Read LIVE from the DB on every call - the app polls this
 *                   every few seconds, so admin-panel edits show up in-game.
 */
declare(strict_types=1);

require_once __DIR__ . '/../config/cors.php';
require_once __DIR__ . '/../config/auth.php';

require_method('GET', 'POST');

$user = require_user();

json_response(['ok' => true, 'user' => format_user($user)]);
