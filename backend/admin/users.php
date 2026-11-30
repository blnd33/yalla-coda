<?php
/**
 * GET ?q=search  -> { ok, users:[...], stats:{...}, server_time }
 * Search matches username / email (partial) or exact id.
 */
declare(strict_types=1);

require_once __DIR__ . '/_session.php';

require_method('GET');
require_admin_api();

$q   = trim((string) ($_GET['q'] ?? ''));
$pdo = db();

$sql    = 'SELECT ' . PUBLIC_USER_COLUMNS . ' FROM users';
$params = [];
if ($q !== '') {
    $like = '%' . addcslashes($q, '%_\\') . '%';
    $sql .= ' WHERE username LIKE ? OR email LIKE ?';
    $params = [$like, $like];
    if (ctype_digit(ltrim($q, '#'))) {
        $sql .= ' OR id = ?';
        $params[] = (int) ltrim($q, '#');
    }
}
$sql .= ' ORDER BY id DESC LIMIT 1000';

$stmt = $pdo->prepare($sql);
$stmt->execute($params);
$users = array_map('format_user', $stmt->fetchAll());

$stats = $pdo->query(
    "SELECT COUNT(*) AS total,
            COALESCE(SUM(status = 'banned'), 0) AS banned,
            COALESCE(SUM(coins), 0) AS coins,
            COALESCE(SUM(gems), 0) AS gems,
            COALESCE(SUM(games_played), 0) AS games
       FROM users"
)->fetch();

json_response([
    'ok'          => true,
    'users'       => $users,
    'stats'       => array_map('intval', $stats),
    'server_time' => date('H:i:s'),
]);
