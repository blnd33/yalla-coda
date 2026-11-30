<?php
/** GET ?limit=30 -> { ok, entries:[...] }  Most recent admin actions. */
declare(strict_types=1);

require_once __DIR__ . '/_session.php';

require_method('GET');
require_admin_api();

$limit = max(1, min(200, (int) ($_GET['limit'] ?? 30)));
$stmt  = db()->prepare(
    'SELECT l.id, l.admin_user, l.user_id, u.username, l.action, l.details, l.created_at
       FROM admin_log l LEFT JOIN users u ON u.id = l.user_id
      ORDER BY l.id DESC LIMIT ' . $limit
);
$stmt->execute();

json_response(['ok' => true, 'entries' => $stmt->fetchAll()]);
