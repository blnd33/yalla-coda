<?php
/** Admin login (session based). */
declare(strict_types=1);

require_once __DIR__ . '/_session.php';

if (admin_user() !== null) {
    header('Location: dashboard.php');
    exit;
}

$error = '';
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'POST') {
    // Tiny brute-force brake: 5 failures -> wait 30s.
    $fails = $_SESSION['login_fails'] ?? 0;
    $until = $_SESSION['login_lock_until'] ?? 0;

    if (time() < $until) {
        $error = 'Too many attempts. Wait ' . ($until - time()) . ' seconds.';
    } else {
        $username = trim((string) ($_POST['username'] ?? ''));
        $password = (string) ($_POST['password'] ?? '');

        $stmt = db()->prepare('SELECT username, password_hash FROM admins WHERE username = ? LIMIT 1');
        $stmt->execute([$username]);
        $admin = $stmt->fetch();

        if ($admin && password_verify($password, $admin['password_hash'])) {
            session_regenerate_id(true);
            $_SESSION = ['admin_user' => $admin['username']];
            csrf_token();
            admin_log($admin['username'], null, 'login', 'Admin signed in from ' . ($_SERVER['REMOTE_ADDR'] ?? '?'));
            header('Location: dashboard.php');
            exit;
        }

        $fails++;
        $_SESSION['login_fails'] = $fails;
        if ($fails >= 5) {
            $_SESSION['login_fails'] = 0;
            $_SESSION['login_lock_until'] = time() + 30;
        }
        $error = 'Wrong username or password.';
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Yalla Coda Admin</title>
<style>
  :root { --bg:#0d1117; --card:#161b22; --line:#2a313c; --text:#e6edf3; --muted:#8b949e; --accent:#14b8a6; --danger:#f87171; }
  * { box-sizing: border-box; }
  body { margin:0; min-height:100vh; display:grid; place-items:center; background:var(--bg); color:var(--text);
         font:15px/1.5 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; padding:16px; }
  .card { width:100%; max-width:360px; background:var(--card); border:1px solid var(--line); border-radius:14px; padding:28px; }
  .brand { display:flex; align-items:center; gap:10px; margin-bottom:22px; }
  .logo { width:38px; height:38px; border-radius:10px; display:grid; place-items:center; font-weight:800;
          background:linear-gradient(135deg,#14b8a6,#6366f1); color:#fff; }
  h1 { font-size:18px; margin:0; } .sub { color:var(--muted); font-size:13px; }
  label { display:block; font-size:13px; color:var(--muted); margin:14px 0 6px; }
  input { width:100%; padding:10px 12px; background:var(--bg); border:1px solid var(--line); border-radius:8px; color:var(--text); font-size:15px; }
  input:focus { outline:none; border-color:var(--accent); }
  button { width:100%; margin-top:20px; padding:11px; border:0; border-radius:8px; background:var(--accent); color:#04201d; font-weight:700; font-size:15px; cursor:pointer; }
  .err { margin-top:14px; padding:10px 12px; border-radius:8px; background:#3b1a1a; color:var(--danger); font-size:14px; }
</style>
</head>
<body>
  <form class="card" method="post" autocomplete="off">
    <div class="brand">
      <div class="logo">YC</div>
      <div><h1>Yalla Coda</h1><div class="sub">Admin control panel</div></div>
    </div>
    <label for="u">Username</label>
    <input id="u" name="username" required autofocus>
    <label for="p">Password</label>
    <input id="p" name="password" type="password" required>
    <button type="submit">Sign in</button>
    <?php if ($error !== ''): ?>
      <div class="err"><?= htmlspecialchars($error, ENT_QUOTES) ?></div>
    <?php endif; ?>
  </form>
</body>
</html>
