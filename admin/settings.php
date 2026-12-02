<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/../app/auth.php';

admin_require_login();
$successMsg = flash('success');

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $keys = ['queue_expiry_mins', 'document_retention_hours', 'notify_before_mins', 'dynamic_qr_time_hours', 'storage_charge_per_hour'];
    foreach ($keys as $k) {
        if (isset($_POST[$k])) {
            $val = trim($_POST[$k]);
            db()->prepare("UPDATE system_settings SET setting_value = ? WHERE setting_key = ?")->execute([$val, $k]);
        }
    }
    flash('success', 'Settings updated successfully.');
    redirect('/orange_photocopy/admin/settings.php');
}

$stmt = db()->query("SELECT * FROM system_settings");
$settings = [];
while ($row = $stmt->fetch()) {
    $settings[$row['setting_key']] = $row['setting_value'];
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Settings — ORANGE//PRINT</title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font-family: system-ui, sans-serif; background:#0b0b0f; color:#f5f5f5; padding:24px; }
  .wrap { max-width:700px; margin:0 auto; }
  .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; }
  h1 { margin:0; font-size:22px; }
  h1 span { color:#ff7a1a; }
  a.back { color:#ff7a1a; text-decoration:none; font-size:14px; }
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:14px; padding:24px; }
  label { display:block; font-size:14px; color:#c0c4cc; margin-top:16px; margin-bottom:8px; }
  input { width:100%; padding:12px; border-radius:10px; border:1px solid #2a2a36; background:#0f0f15; color:#fff; font-size:15px; box-sizing:border-box; }
  input:focus { outline:none; border-color:#ff7a1a; }
  .btn { background:#ff7a1a; color:#0b0b0f; border:none; padding:14px 20px; border-radius:10px; font-weight:bold; font-size:15px; cursor:pointer; margin-top:24px; width:100%; }
  .btn:hover { filter:brightness(1.1); }
  .success { background:rgba(74,222,128,.1); border:1px solid rgba(74,222,128,.35); color:#86efac; padding:12px; border-radius:10px; margin-bottom:20px; font-size:14px; }
  .hint { font-size:12px; color:#6b7280; margin-top:4px; }
</style>
</head>
<body>
<div class="wrap">
  <div class="header">
    <h1><span>ORANGE</span>//PRINT — Settings</h1>
    <a href="/orange_photocopy/admin/dashboard.php" class="back">← Dashboard</a>
  </div>

  <?php if ($successMsg): ?><div class="success"><?= e($successMsg) ?></div><?php endif; ?>

  <div class="card">
    <form method="post">
      <?= csrf_field() ?>
      
      <label>Queue Expiry (Minutes)</label>
      <input type="number" name="queue_expiry_mins" value="<?= e($settings['queue_expiry_mins'] ?? '15') ?>" required>
      <div class="hint">Job evlo neram queue-la irukkanum (expiry).</div>

      <label>Document Retention (Hours)</label>
      <input type="number" name="document_retention_hours" value="<?= e($settings['document_retention_hours'] ?? '1') ?>" required>
      <div class="hint">Print mudinjadhum/expire aana pinne file evlo neram vachirukkanum.</div>

      <label>Notify Before Expiry (Minutes)</label>
      <input type="number" name="notify_before_mins" value="<?= e($settings['notify_before_mins'] ?? '5') ?>" required>
      <div class="hint">Expire aagardhukku ethana nimisham munnadi warning kaattanum.</div>

      <label>Dynamic QR Max Time (Hours)</label>
      <input type="number" name="dynamic_qr_time_hours" value="<?= e($settings['dynamic_qr_time_hours'] ?? '24') ?>" required>
      <div class="hint">Max hours for dynamic QR pre-booking.</div>

      <label>Storage Charge per Hour (₹)</label>
      <input type="number" step="0.01" name="storage_charge_per_hour" value="<?= e($settings['storage_charge_per_hour'] ?? '10') ?>" required>
      <div class="hint">Dynamic QR-la extra time vachukka charge.</div>

      <button type="submit" class="btn">Save Settings</button>
    </form>
  </div>
</div>
</body>
</html>