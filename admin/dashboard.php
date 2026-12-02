<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/../app/auth.php';

admin_require_login();
$admin = admin_current();
$success = flash('success');

// Fetch Global Stats
$totalMachines = db()->query("SELECT COUNT(*) FROM machines")->fetchColumn();
$onlineMachines = db()->query("SELECT COUNT(*) FROM machines WHERE status = 'online'")->fetchColumn();
$totalJobs = db()->query("SELECT COUNT(*) FROM print_jobs")->fetchColumn();
$totalRevenue = db()->query("SELECT SUM(amount) FROM print_jobs WHERE state IN ('completed', 'printing', 'queued')")->fetchColumn();
$totalClients = db()->query("SELECT COUNT(*) FROM machine_admins")->fetchColumn();
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Global Dashboard — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<link href="https://fonts.googleapis.com/css2?family=DotGothic16&display=swap" rel="stylesheet">
<style>
  :root { 
      --bg: #050505; --cobalt: #0047AB; --acid-lime: #CCFF00; 
      --card: #111111; --border: #1B1B1B; --text-sub: #BFC3C9;
  }
  body { margin:0; font-family: 'DotGothic16', monospace; background: var(--bg); color:#fff; padding:24px; }
  .wrap { max-width:1000px; margin:0 auto; }
  .top { display:flex; justify-content:space-between; align-items:center; margin-bottom:24px; }
  h1 { margin:0; font-size:24px; font-family: system-ui;}
  h1 span { color: var(--cobalt); }
  .who { color: var(--text-sub); font-size:13px; margin-top: 5px; font-family: system-ui;}
  .who strong { color: var(--acid-lime); }
  .logout { color: #fca5a5; text-decoration:none; font-size:13px; border:1px solid rgba(248,113,113,.35); padding:6px 12px; border-radius:8px; font-family: system-ui;}
  .logout:hover { background:rgba(248,113,113,.08); }
  .stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 15px; margin-bottom: 30px; }
  .stat-card { background: var(--card); border: 1px solid var(--border); border-radius: 14px; padding: 20px; text-align: center; }
  .stat-card h3 { margin: 0 0 10px; font-size: 13px; color: var(--text-sub); font-weight: normal; font-family: system-ui;}
  .stat-card p { margin: 0; font-size: 24px; font-weight: bold; color: var(--cobalt); font-family: system-ui;}
  .grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(240px,1fr)); gap:14px; }
  .tile { display:block; background: var(--card); border:1px solid var(--border); border-radius:14px; padding:18px; text-decoration:none; color:inherit; transition:0.2s; }
  .tile:hover { border-color: var(--cobalt); background: #1a1a24; box-shadow: 0 0 15px rgba(0,71,171,0.3); }
  .tile h2 { margin:0 0 6px; font-size:15px; color:#fff; font-family: system-ui;}
  .tile:hover h2 { color: var(--acid-lime); }
  .tile p { margin:0; color:var(--text-sub); font-size:12.5px; font-family: system-ui;}
  .success { background:rgba(74,222,128,.1); border:1px solid rgba(74,222,128,.35); color:#86efac; padding:10px 14px; border-radius:10px; margin-bottom:16px; font-size:13px; font-family: system-ui;}
</style>
</head>
<body>
<div class="wrap">
  <div class="top">
    <div>
      <h1><span>ORANGE</span>//PRINT — Admin</h1>
      <div class="who">Logged in as <strong><?= e($admin['username']) ?></strong></div>
    </div>
    <a class="logout" href="/orange_photocopy/admin/logout.php">Logout</a>
  </div>

  <?php if ($success): ?><div class="success"><?= e($success) ?></div><?php endif; ?>

  <div class="stats">
    <div class="stat-card"><h3>Total Machines</h3><p><?= $totalMachines ?></p></div>
    <div class="stat-card"><h3>Online Now</h3><p><?= $onlineMachines ?></p></div>
    <div class="stat-card"><h3>Total Jobs</h3><p><?= $totalJobs ?></p></div>
    <div class="stat-card"><h3>Total Revenue</h3><p>₹<?= number_format($totalRevenue ?: 0, 0) ?></p></div>
    <div class="stat-card"><h3>Total Clients</h3><p><?= $totalClients ?></p></div>
  </div>

  <div class="grid">
    <a href="/orange_photocopy/admin/machines.php" class="tile">
      <h2>Machines</h2>
      <p>Manage machines & client accounts</p>
    </a>
    <a href="/orange_photocopy/admin/jobs.php" class="tile">
      <h2>Jobs</h2>
      <p>View live print jobs</p>
    </a>
    <a href="/orange_photocopy/admin/ads.php" class="tile">
      <h2>Kiosk Media (Ads)</h2>
      <p>Upload images/videos for background</p>
    </a>
    <a href="/orange_photocopy/admin/settings.php" class="tile">
      <h2>Settings</h2>
      <p>Global system controls</p>
    </a>
    <a href="/orange_photocopy/admin/feedback.php" class="tile">
      <h2>Feedback</h2>
      <p>View customer ratings</p>
    </a>
  </div>
</div>
</body>
</html>