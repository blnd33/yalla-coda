<?php
/**
 * Yalla Coda - shared database connection + JSON helpers.
 * Included by every API and admin endpoint.
 *
 * XAMPP defaults: MySQL user "root" with an EMPTY password.
 */
declare(strict_types=1);

const DB_HOST = '127.0.0.1';
const DB_PORT = 3306;
const DB_NAME = 'yalla_coda';
const DB_USER = 'root';
const DB_PASS = '';

// Game balance limits (shared by API and admin panel).
const MAX_BALANCE = 999999999;   // "MAX" button value / hard cap for coins & gems
const MAX_LEVEL   = 9999;

// Avatars the app knows how to draw (keys map to emoji in the Flutter app).
const AVATARS = ['fox', 'owl', 'cat', 'panda', 'lion', 'frog', 'robot', 'alien'];

// Columns that are safe to return to clients (never password_hash / auth_token).
const PUBLIC_USER_COLUMNS = 'id, username, email, avatar, coins, gems, level, xp, '
                          . 'games_played, games_won, status, created_at, updated_at';

ini_set('display_errors', '0');   // never print PHP errors into JSON output
error_reporting(E_ALL);

// Any uncaught error becomes a clean JSON 500 instead of an HTML page.
set_exception_handler(function (Throwable $e): void {
    error_log('Uncaught: ' . $e->getMessage() . ' @ ' . $e->getFile() . ':' . $e->getLine());
    json_error('Server error', 500);
});

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $dsn = sprintf('mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4', DB_HOST, DB_PORT, DB_NAME);
        try {
            $pdo = new PDO($dsn, DB_USER, DB_PASS, [
                PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES   => false,
                PDO::ATTR_STRINGIFY_FETCHES  => false,
            ]);
        } catch (PDOException $e) {
            error_log('DB connection failed: ' . $e->getMessage());
            json_error('Database connection failed. Is MySQL running and schema.sql imported?', 500);
        }
    }
    return $pdo;
}

/** Send a JSON response and stop. */
function json_response(array $data, int $status = 200): void  // always exits
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function json_error(string $message, int $status = 400): void  // always exits
{
    json_response(['ok' => false, 'error' => $message], $status);
}

/** Only allow the given HTTP method(s). */
function require_method(string ...$methods): void
{
    $m = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    if (!in_array($m, $methods, true)) {
        header('Allow: ' . implode(', ', $methods));
        json_error('Method not allowed', 405);
    }
}

/** Read request input from a JSON body or a normal form post. */
function read_input(): array
{
    static $input = null;
    if ($input !== null) {
        return $input;
    }
    $input = [];
    $type = $_SERVER['CONTENT_TYPE'] ?? '';
    if (stripos($type, 'application/json') !== false) {
        $decoded = json_decode((string) file_get_contents('php://input'), true);
        if (is_array($decoded)) {
            $input = $decoded;
        }
    } else {
        $input = $_POST;
    }
    return $input;
}

function input_str(string $key): string
{
    $v = read_input()[$key] ?? '';
    return is_scalar($v) ? trim((string) $v) : '';
}

/** Cast DB numeric columns to real ints for clean JSON. */
function format_user(array $u): array
{
    foreach (['id', 'coins', 'gems', 'level', 'xp', 'games_played', 'games_won'] as $k) {
        if (isset($u[$k])) {
            $u[$k] = (int) $u[$k];
        }
    }
    // Never leak secrets even if a caller selected them by mistake.
    unset($u['password_hash'], $u['auth_token']);

    $u['xp_next_level'] = xp_for_level(((int) ($u['level'] ?? 1)) + 1);
    return $u;
}

/**
 * Simple level curve: total XP needed to reach level L is 100 * (L-1)^2.
 *   L2 = 100xp, L3 = 400xp, L4 = 900xp, L5 = 1600xp ...
 */
function xp_for_level(int $level): int
{
    $l = max(1, $level) - 1;
    return 100 * $l * $l;
}

function level_for_xp(int $xp): int
{
    return min(MAX_LEVEL, (int) floor(sqrt(max(0, $xp) / 100)) + 1);
}
