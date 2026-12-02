<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

if (empty($_SESSION['machine_admin_id'])) {
    redirect('/orange_photocopy/machine_admin/login.php');
}

$machineId = $_SESSION['machine_admin_machine_id'];
$stmt = db()->prepare("SELECT * FROM machines WHERE id = ? LIMIT 1");
$stmt->execute([$machineId]);
$machine = $stmt->fetch();
if (!$machine) die("Machine not found.");

$success = flash('success');

// Handle Feature Update
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action']) && $_POST['action'] === 'update_features') {
    csrf_check();
    $enableStaticQr = isset($_POST['enable_static_qr']) ? 1 : 0;
    $enablePinEntry = isset($_POST['enable_pin_entry']) ? 1 : 0;
    
    db()->prepare("UPDATE machines SET enable_static_qr = ?, enable_pin_entry = ? WHERE id = ?")->execute([$enableStaticQr, $enablePinEntry, $machineId]);
    flash('success', 'Features updated successfully!');
    redirect('/orange_photocopy/machine_admin/dashboard.php');
}

// Fetch Stats
$stmt = db()->prepare("SELECT COUNT(*) FROM print_jobs WHERE machine_id = ?");
$stmt->execute([$machineId]);
$totalJobs = $stmt->fetchColumn();

$stmt = db()->prepare("SELECT SUM(amount) FROM print_jobs WHERE machine_id = ? AND state IN ('completed', 'printing', 'queued')");
$stmt->execute([$machineId]);
$totalRevenue = $stmt->fetchColumn();

$stmt = db()->prepare("SELECT COUNT(*) FROM print_jobs WHERE machine_id = ? AND state = 'queued'");
$stmt->execute([$machineId]);
$queuedJobs = $stmt->fetchColumn();
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Client Dashboard — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<link href="https://fonts.googleapis.com/css2?family=DotGothic16&display=swap" rel="stylesheet">
<style>
  :root { 
      --bg: #050505; --cobalt: #0047AB; --acid-lime: #CCFF00; 
      --card: #111111; --border: #1B1B1B; --text-sub: #BFC3C9;
  }
  body { margin:0; font-family: 'DotGothic16', monospace; background: var(--bg); color:#fff; padding:24px; }
  .wrap { max-width:800px; margin:0 auto; }
  .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; }
  h1 { margin:0; font-size:22px; font-family: system-ui;}
  h1 span { color: var(--cobalt); }
  a.logout { color:#fca5a5; text-decoration:none; font-size:14px; border:1px solid #fca5a5; padding:6px 12px; border-radius:8px; font-family: system-ui;}
  .card { background: var(--card); border:1px solid var(--border); border-radius:14px; padding:20px; margin-bottom:20px; }
  h2 { margin-top:0; font-size:18px; color: var(--text-main); border-bottom: 1px solid var(--border); padding-bottom: 10px; font-family: system-ui;}
  .stats { display: flex; gap: 10px; margin-bottom: 20px; }
  .stat-box { flex: 1; background: #1a1a1a; padding: 15px; border-radius: 8px; text-align: center; }
  .stat-box h4 { margin: 0 0 5px; font-size: 12px; color: var(--text-sub); font-weight: normal; font-family: system-ui;}
  .stat-box p { margin: 0; font-size: 20px; font-weight: bold; color: var(--acid-lime); font-family: system-ui;}
  .btn { width:100%; padding:12px; border-radius:8px; border:none; background: var(--cobalt); color:#fff; font-weight:bold; cursor:pointer; margin-top: 10px; text-decoration:none; display:inline-block; box-sizing:border-box; text-align:center; font-family: system-ui;}
  .btn:hover { filter:brightness(1.2); box-shadow: 0 0 15px rgba(0,71,171,0.5); }
  .btn-lime { background: var(--acid-lime); color: #000; }
  .success { background: rgba(74,222,128,.1); border:1px solid rgba(74,222,128,.35); color: #86efac; padding:10px; border-radius:8px; margin-bottom:20px; font-family: system-ui;}
  
  .switch { position: relative; display: inline-block; width: 50px; height: 24px; vertical-align: middle; margin-right: 10px; }
  .switch input { opacity: 0; width: 0; height: 0; }
  .slider { position: absolute; cursor: pointer; top: 0; left: 0; right: 0; bottom: 0; background-color: #333; transition: .4s; border-radius: 24px; }
  .slider:before { position: absolute; content: ""; height: 18px; width: 18px; left: 3px; bottom: 3px; background-color: white; transition: .4s; border-radius: 50%; }
  input:checked + .slider { background-color: var(--acid-lime); }
  input:checked + .slider:before { transform: translateX(26px); }
  .feature-row { display: flex; align-items: center; justify-content: space-between; margin-bottom: 15px; padding: 10px; background: #1a1a1a; border-radius: 8px; }
</style>
</head>
<body>
<div class="wrap">
  <div class="header">
    <h1><span>ORANGE</span>//PRINT — Client Panel</h1>
    <a href="/orange_photocopy/machine_admin/logout.php" class="logout">Logout</a>
  </div>

  <?php if ($success): ?><div class="success"><?= e($success) ?></div><?php endif; ?>

  <div class="card" style="text-align:center;">
    <h2 style="border:none; margin-bottom:5px; font-family: system-ui;"><?= e($machine['name']) ?></h2>
    <p style="color:var(--text-sub); margin:0; margin-bottom:15px; font-family: system-ui;"><?= e($machine['machine_code']) ?> | <?= e($machine['location'] ?? 'No Location') ?></p>

    <div class="stats">
        <div class="stat-box"><h4>Total Jobs</h4><p><?= $totalJobs ?></p></div>
        <div class="stat-box"><h4>Revenue</h4><p>₹<?= number_format($totalRevenue ?: 0, 0) ?></p></div>
        <div class="stat-box"><h4>Queued</h4><p><?= $queuedJobs ?></p></div>
    </div>

    <a href="/orange_photocopy/machine_admin/jobs.php" class="btn btn-lime">📋 View My Jobs</a>
    <a href="/orange_photocopy/machine_admin/ads.php" class="btn btn-lime" style="margin-top:10px; background: var(--cobalt); color: #fff;">🖼️ Manage My Ads</a>
  </div>

  <div class="card">
    <h2 style="font-family: system-ui;">⚙️ Feature Controls</h2>
    <form method="post">
      <?= csrf_field() ?>
      <input type="hidden" name="action" value="update_features">
      
      <div class="feature-row">
        <div>
          <strong style="font-size: 14px; font-family: system-ui;">Static QR Login</strong>
          <div style="font-size: 11px; color: var(--text-sub); font-family: system-ui;">Allow permanent QR scan</div>
        </div>
        <label class="switch">
          <input type="checkbox" name="enable_static_qr" <?= $machine['enable_static_qr'] ? 'checked' : '' ?>>
          <span class="slider"></span>
        </label>
      </div>

      <div class="feature-row">
        <div>
          <strong style="font-size: 14px; font-family: system-ui;">PIN Entry (Manual)</strong>
          <div style="font-size: 11px; color: var(--text-sub); font-family: system-ui;">Allow 6-digit code entry</div>
        </div>
        <label class="switch">
          <input type="checkbox" name="enable_pin_entry" <?= $machine['enable_pin_entry'] ? 'checked' : '' ?>>
          <span class="slider"></span>
        </label>
      </div>

      <button type="submit" class="btn" style="margin-top: 20px;">Save Feature Settings</button>
    </form>
  </div>
</div>
</body>
</html>