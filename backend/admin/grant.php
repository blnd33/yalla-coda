<?php
/**
 * POST id, currency (coins|gems), amount (int, may be negative to remove)
 * Atomically adds to the balance, clamped to 0..MAX_BALANCE.
 * -> { ok, user, added }
 */
declare(strict_types=1);

require_once __DIR__ . '/_session.php';

require_method('POST');
$admin = require_admin_api();

$id       = input_int('id');
$currency = input_str('currency');
$amount   = input_int('amount');

if ($id === null || $id < 1) {
    json_error('Missing player id', 422);
}
if (!in_array($currency, ['coins', 'gems'], true)) {
    json_error('Currency must be coins or gems', 422);
}
if ($amount === null || $amount === 0 || abs($amount) > MAX_BALANCE) {
    json_error('Amount must be a non-zero whole number up to ' . number_format(MAX_BALANCE), 422);
}

$pdo = db();
$pdo->beginTransaction();
try {
    $stmt = $pdo->prepare("SELECT `$currency` FROM users WHERE id = ? FOR UPDATE");
    $stmt->execute([$id]);
    $old = $stmt->fetchColumn();
    if ($old === false) {
        $pdo->rollBack();
        json_error('Player not found', 404);
    }

    // Single atomic UPDATE; CAST avoids UNSIGNED underflow on negative grants.
    $pdo->prepare(
        "UPDATE users SET `$currency` = LEAST(?, GREATEST(0, CAST(`$currency` AS SIGNED) + ?)) WHERE id = ?"
    )->execute([MAX_BALANCE, $amount, $id]);

    $stmt = $pdo->prepare("SELECT `$currency` FROM users WHERE id = ?");
    $stmt->execute([$id]);
    $new = (int) $stmt->fetchColumn();

    admin_log($admin, $id, 'grant_' . $currency,
        sprintf('%+d %s (%d -> %d)', $amount, $currency, (int) $old, $new));

    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    error_log('grant failed: ' . $e->getMessage());
    json_error('Grant failed', 500);
}

json_response(['ok' => true, 'added' => $new - (int) $old, 'user' => format_user(fetch_player($id))]);
