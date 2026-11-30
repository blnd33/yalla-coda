<?php
/**
 * POST won (bool), stake (int)   (Authorization: Bearer <token>)
 * -> { ok, user, result }
 *
 * Win: +stake coins, +50 xp.  Loss: -stake coins (never below 0), +15 xp.
 * NOTE: the Ludo match runs on the device, so the server trusts the reported
 * result. That is fine for a single-device game; a real online mode would need
 * the server to run the match itself.
 */
declare(strict_types=1);

require_once __DIR__ . '/../config/cors.php';
require_once __DIR__ . '/../config/auth.php';

require_method('POST');

const XP_WIN  = 50;
const XP_LOSS = 15;
const MAX_STAKE = 10000000;

$user = require_user();
if ($user['status'] === 'banned') {
    json_error('This account has been banned', 403);
}

$input = read_input();
$won   = filter_var($input['won'] ?? null, FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE);
$stake = filter_var($input['stake'] ?? null, FILTER_VALIDATE_INT);

if ($won === null) {
    json_error('"won" must be true or false', 422);
}
if ($stake === false || $stake < 1 || $stake > MAX_STAKE) {
    json_error('"stake" must be a whole number between 1 and ' . MAX_STAKE, 422);
}

$pdo = db();
$pdo->beginTransaction();
try {
    // Lock the row so a parallel admin grant / second result can't be lost.
    $stmt = $pdo->prepare('SELECT coins, xp, level FROM users WHERE id = ? FOR UPDATE');
    $stmt->execute([$user['id']]);
    $row = $stmt->fetch();

    $coins = (int) $row['coins'];
    if ($stake > $coins) {
        $pdo->rollBack();
        json_error('Stake is higher than your coin balance', 422);
    }

    $newCoins = $won ? min(MAX_BALANCE, $coins + $stake) : $coins - $stake;
    $newXp    = (int) $row['xp'] + ($won ? XP_WIN : XP_LOSS);
    // Keep any level the admin granted; only ever level *up* from XP.
    $newLevel = max((int) $row['level'], level_for_xp($newXp));

    $pdo->prepare(
        'UPDATE users
            SET coins = ?, xp = ?, level = ?,
                games_played = games_played + 1,
                games_won = games_won + ?
          WHERE id = ?'
    )->execute([$newCoins, $newXp, $newLevel, $won ? 1 : 0, $user['id']]);

    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    error_log('game_result failed: ' . $e->getMessage());
    json_error('Could not save game result', 500);
}

$stmt = $pdo->prepare('SELECT ' . PUBLIC_USER_COLUMNS . ' FROM users WHERE id = ?');
$stmt->execute([$user['id']]);

json_response([
    'ok'     => true,
    'result' => [
        'won'         => $won,
        'coin_change' => $won ? $newCoins - $coins : -$stake,
        'xp_gained'   => $won ? XP_WIN : XP_LOSS,
        'leveled_up'  => $newLevel > (int) $row['level'],
    ],
    'user'   => format_user($stmt->fetch()),
]);
