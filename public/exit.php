<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

$jobCode = $_GET['job'] ?? null;

if (!$jobCode) {
    redirect('/orange_photocopy/public/portal.php');
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta http-equiv="refresh" content="3;url=/orange_photocopy/public/feedback.php?job=<?= e($jobCode) ?>">
<title>Thank You — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font-family: system-ui, sans-serif; background:#0b0b0f; color:#f5f5f5; min-height:100vh; display:flex; align-items:center; justify-content:center; padding:20px; text-align:center; }
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:20px; padding:40px 30px; max-width:400px; width:100%; box-shadow:0 20px 60px rgba(0,0,0,.5); }
  h1 { font-size:26px; margin:0 0 10px; color:#ff7a1a; }
  p { color:#9aa0a6; font-size:16px; line-height:1.5; }
  .icon { font-size: 60px; margin-bottom: 20px; }
  .loader { margin-top: 30px; font-size: 14px; color: #6b7280; }
  .spinner { width: 40px; height: 40px; border: 4px solid #ff7a1a; border-top-color: transparent; border-radius: 50%; animation: spin 1s linear infinite; margin: 20px auto; }
  @keyframes spin { 100% { transform: rotate(360deg); } }
</style>
</head>
<body>
  <div class="card">
    <div class="icon">👋</div>
    <h1>Thank You!</h1>
    <p>Your session has ended securely.</p>
    <p>Please collect your printout from the machine.</p>
    
    <div class="spinner"></div>
    <div class="loader">Redirecting to feedback...</div>
  </div>
</body>
</html>