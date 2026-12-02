<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

if (empty($_SESSION['customer_id'])) {
    redirect('/orange_photocopy/public/portal.php');
}

$errorMsg = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $name = trim($_POST['name'] ?? '');
    if (strlen($name) < 2) {
        $errorMsg = "Please enter a valid name.";
    } else {
        $stmt = db()->prepare("UPDATE customers SET name = ? WHERE id = ?");
        $stmt->execute([$name, $_SESSION['customer_id']]);
        redirect('/orange_photocopy/public/upload.php');
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Your Name — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font-family: system-ui, sans-serif; background:#0b0b0f; color:#f5f5f5; min-height:100vh; display:flex; align-items:center; justify-content:center; padding:20px; }
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:20px; padding:30px; max-width:400px; width:100%; text-align:center; box-shadow:0 20px 60px rgba(0,0,0,.5); }
  h1 { font-size:24px; margin:0 0 10px; }
  h1 span { color:#ff7a1a; }
  p { color:#9aa0a6; font-size:15px; margin-bottom:24px; }
  input { width:100%; padding:14px; border-radius:12px; border:1px solid #2a2a36; background:#0f0f15; color:#fff; font-size:16px; box-sizing:border-box; margin-bottom:20px; }
  input:focus { outline:none; border-color:#ff7a1a; }
  button { width:100%; padding:14px; border-radius:12px; border:none; background:#ff7a1a; color:#0b0b0f; font-weight:bold; font-size:16px; cursor:pointer; }
  button:hover { filter:brightness(1.1); }
  .error { background:rgba(248,113,113,.1); border:1px solid rgba(248,113,113,.35); color:#fca5a5; padding:14px; border-radius:12px; font-size:14px; margin-bottom:20px; }
</style>
</head>
<body>
  <div class="card">
    <h1><span>ORANGE</span>//PRINT</h1>
    <p>Welcome! Please tell us your name.</p>
    <?php if ($errorMsg): ?><div class="error"><?= e($errorMsg) ?></div><?php endif; ?>
    <form method="post">
      <?= csrf_field() ?>
      <input type="text" name="name" placeholder="Your Name" required autofocus>
      <button type="submit">Save & Continue</button>
    </form>
  </div>
</body>
</html>