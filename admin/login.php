<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/../app/auth.php';

if (admin_current()) {
    redirect('/orange_photocopy/admin/dashboard.php');
}

$error = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    if (!rate_limit('admin_login', 5, 300)) {
        $error = 'Too many attempts. Try again in 5 minutes.';
    } else {
        $username = $_POST['username'] ?? '';
        $password = $_POST['password'] ?? '';
        if (admin_login($username, $password)) {
            flash('success', 'Welcome back, ' . $username . '!');
            redirect('/orange_photocopy/admin/dashboard.php');
        }
        $error = 'Invalid username or password.';
    }
}

$flashSuccess = flash('success');
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Admin Login — <?= e(APP_NAME) ?></title>
<!-- FAVICON: Ithu tab-la kaattum -->
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif;
         background:#0b0b0f; color:#f5f5f5; min-height:100vh;
         display:grid; place-items:center; padding:24px; }
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:16px;
          max-width:380px; width:100%; padding:28px; box-shadow:0 20px 60px rgba(0,0,0,.4); }
  h1 { margin:0 0 4px; font-size:22px; letter-spacing:.5px; }
  h1 span { color:#ff7a1a; }
  .sub { color:#9aa0a6; font-size:13px; margin-bottom:20px; }
  label { display:block; font-size:13px; color:#c0c4cc; margin:12px 0 6px; }
  input { width:100%; padding:10px 12px; border-radius:10px; border:1px solid #2a2a36;
          background:#0f0f15; color:#f5f5f5; font-size:14px; box-sizing:border-box; }
  input:focus { outline:none; border-color:#ff7a1a; }
  button { margin-top:18px; width:100%; padding:11px; border-radius:10px; border:none;
           background:#ff7a1a; color:#0b0b0f; font-weight:700; font-size:14px; cursor:pointer; }
  button:hover { filter:brightness(1.08); }
  .error { margin-top:14px; padding:10px 12px; border-radius:10px;
           background:rgba(248,113,113,.1); border:1px solid rgba(248,113,113,.35);
           color:#fca5a5; font-size:13px; }
  .success { margin-top:14px; padding:10px 12px; border-radius:10px;
             background:rgba(74,222,128,.1); border:1px solid rgba(74,222,128,.35);
             color:#86efac; font-size:13px; }
  .foot { margin-top:20px; color:#6b7280; font-size:12px; text-align:center; }
</style>
</head>
<body>
  <form class="card" method="post" autocomplete="off">
    <div class="logo-header" style="display: flex; align-items: center; justify-content: center; gap: 15px; margin-bottom: 20px;">
    <img src="/orange_photocopy/assets/main_logo.png" alt="Logo" style="height: 70px; width: auto;">
    <h1 style="margin: 0;"><span>ORANGE</span>//PRINT</h1>
</div>
    <div class="sub">Admin sign-in</div>

    <?= csrf_field() ?>

    <label for="username">Username</label>
    <input id="username" name="username" type="text" required autofocus>

    <label for="password">Password</label>
    <input id="password" name="password" type="password" required>

    <button type="submit">Sign in</button>

    <?php if ($error): ?>
      <div class="error"><?= e($error) ?></div>
    <?php endif; ?>
    <?php if ($flashSuccess): ?>
      <div class="success"><?= e($flashSuccess) ?></div>
    <?php endif; ?>

    <div class="foot">Step 3 — Admin authentication</div>
  </form>
</body>
</html>