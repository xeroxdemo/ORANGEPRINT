<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/../app/auth.php';

admin_require_login();
$admin = admin_current();

$id = (int)($_GET['id'] ?? 0);
if ($id === 0) die("Invalid Machine ID");

$stmt = db()->prepare("SELECT * FROM machines WHERE id = ? LIMIT 1");
$stmt->execute([$id]);
$machine = $stmt->fetch();
if (!$machine) die("Machine not found.");

$success = flash('success');

// Handle Form Submission
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $action = $_POST['action'] ?? '';

    if ($action === 'update_media') {
        $kioskImage = $machine['kiosk_image'];
        $kioskVideo = $machine['kiosk_video'];

        // Handle Image Upload
        if (isset($_FILES['kiosk_image']) && $_FILES['kiosk_image']['error'] === UPLOAD_ERR_OK) {
            $ext = pathinfo($_FILES['kiosk_image']['name'], PATHINFO_EXTENSION);
            $storedName = 'kiosk_' . uniqid() . '.' . $ext;
            $dest = __DIR__ . '/../storage/uploads/kiosk/' . $storedName;
            if (move_uploaded_file($_FILES['kiosk_image']['tmp_name'], $dest)) {
                if ($kioskImage && file_exists(__DIR__ . '/../storage/uploads/kiosk/' . $kioskImage)) unlink(__DIR__ . '/../storage/uploads/kiosk/' . $kioskImage);
                $kioskImage = $storedName;
            }
        }

        // Handle Video Upload
        if (isset($_FILES['kiosk_video']) && $_FILES['kiosk_video']['error'] === UPLOAD_ERR_OK) {
            $ext = pathinfo($_FILES['kiosk_video']['name'], PATHINFO_EXTENSION);
            $storedName = 'video_' . uniqid() . '.' . $ext;
            $dest = __DIR__ . '/../storage/uploads/kiosk/' . $storedName;
            if (move_uploaded_file($_FILES['kiosk_video']['tmp_name'], $dest)) {
                if ($kioskVideo && file_exists(__DIR__ . '/../storage/uploads/kiosk/' . $kioskVideo)) unlink(__DIR__ . '/../storage/uploads/kiosk/' . $kioskVideo);
                $kioskVideo = $storedName;
            }
        }

        db()->prepare("UPDATE machines SET kiosk_image = ?, kiosk_video = ? WHERE id = ?")->execute([$kioskImage, $kioskVideo, $id]);
        flash('success', 'Media updated successfully!');
        redirect("/orange_photocopy/admin/machine_settings.php?id=$id");
    }
    elseif ($action === 'remove_media') {
        // Remove Image
        if ($machine['kiosk_image'] && file_exists(__DIR__ . '/../storage/uploads/kiosk/' . $machine['kiosk_image'])) {
            unlink(__DIR__ . '/../storage/uploads/kiosk/' . $machine['kiosk_image']);
        }
        // Remove Video
        if ($machine['kiosk_video'] && file_exists(__DIR__ . '/../storage/uploads/kiosk/' . $machine['kiosk_video'])) {
            unlink(__DIR__ . '/../storage/uploads/kiosk/' . $machine['kiosk_video']);
        }
        db()->prepare("UPDATE machines SET kiosk_image = NULL, kiosk_video = NULL WHERE id = ?")->execute([$id]);
        flash('success', 'Media removed successfully!');
        redirect("/orange_photocopy/admin/machine_settings.php?id=$id");
    }
    elseif ($action === 'update_features') {
        $enableStaticQr = isset($_POST['enable_static_qr']) ? 1 : 0;
        $enablePinEntry = isset($_POST['enable_pin_entry']) ? 1 : 0;

        db()->prepare("UPDATE machines SET enable_static_qr = ?, enable_pin_entry = ? WHERE id = ?")->execute([$enableStaticQr, $enablePinEntry, $id]);
        flash('success', 'Features updated successfully!');
        redirect("/orange_photocopy/admin/machine_settings.php?id=$id");
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Machine Settings — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; --orange: #ff5500; --bg: #000; --card: #111; --border: #222; }
  body { margin:0; font-family: system-ui, sans-serif; background: var(--bg); color:#fff; padding:24px; }
  .wrap { max-width:700px; margin:0 auto; }
  .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; }
  h1 { margin:0; font-size:22px; }
  h1 span { color: var(--orange); }
  a.back { color: var(--orange); text-decoration:none; font-size:14px; }
  .card { background: var(--card); border:1px solid var(--border); border-radius:14px; padding:20px; margin-bottom:20px; }
  h2 { margin-top:0; font-size:18px; color: #fff; border-bottom: 1px solid var(--border); padding-bottom: 10px; }
  label { display:block; font-size:13px; color:#888; margin-bottom:6px; }
  input[type="text"], input[type="file"] { width:100%; padding:10px; border-radius:8px; border:1px solid var(--border); background: var(--bg); color:#fff; margin-bottom:16px; }
  .btn { width:100%; padding:12px; border-radius:8px; border:none; background: var(--orange); color:#000; font-weight:bold; cursor:pointer; margin-top: 10px; }
  .btn:hover { filter:brightness(1.2); }
  .success { background: rgba(74,222,128,.1); border:1px solid rgba(74,222,128,.35); color: #86efac; padding:10px; border-radius:8px; margin-bottom:20px; }
  
  /* Toggle Switch */
  .switch { position: relative; display: inline-block; width: 50px; height: 24px; vertical-align: middle; margin-right: 10px; }
  .switch input { opacity: 0; width: 0; height: 0; }
  .slider { position: absolute; cursor: pointer; top: 0; left: 0; right: 0; bottom: 0; background-color: #333; transition: .4s; border-radius: 24px; }
  .slider:before { position: absolute; content: ""; height: 18px; width: 18px; left: 3px; bottom: 3px; background-color: white; transition: .4s; border-radius: 50%; }
  input:checked + .slider { background-color: var(--orange); }
  input:checked + .slider:before { transform: translateX(26px); }
  .feature-row { display: flex; align-items: center; justify-content: space-between; margin-bottom: 15px; padding: 10px; background: #1a1a1a; border-radius: 8px; }
</style>
</head>
<body>
<div class="wrap">
  <div class="header">
    <h1><span>ORANGE</span>//PRINT — Machine Settings</h1>
    <a href="/orange_photocopy/admin/machines.php" class="back">← Back to Machines</a>
  </div>

  <?php if ($success): ?><div class="success"><?= e($success) ?></div><?php endif; ?>

  <div class="card">
    <h2>🖼️ Kiosk Media</h2>
    
    <?php if ($machine['kiosk_video']): ?>
        <p style="color: #86efac; font-size: 13px;">✅ Video is currently active.</p>
    <?php elseif ($machine['kiosk_image']): ?>
        <img src="/orange_photocopy/storage/uploads/kiosk/<?= e($machine['kiosk_image']) ?>" style="height: 100px; border-radius: 8px; margin-bottom: 15px;">
    <?php else: ?>
        <p style="color: #fca5a5; font-size: 13px;">⚠️ No media uploaded. Default background will be used.</p>
    <?php endif; ?>

    <form method="post" enctype="multipart/form-data">
      <?= csrf_field() ?>
      <input type="hidden" name="action" value="update_media">
      <label>Upload New Background Image (JPG/PNG)</label>
      <input type="file" name="kiosk_image" accept="image/*">
      <label>Upload New Background Video (MP4)</label>
      <input type="file" name="kiosk_video" accept="video/mp4">
      <button type="submit" class="btn">Upload & Update Media</button>
    </form>

    <?php if ($machine['kiosk_image'] || $machine['kiosk_video']): ?>
    <form method="post" style="margin-top: 10px;">
        <?= csrf_field() ?>
        <input type="hidden" name="action" value="remove_media">
        <button type="submit" class="btn" style="background: #f87171; color: #000;">🗑️ Remove Current Media</button>
    </form>
    <?php endif; ?>
  </div>

  <div class="card">
    <h2>⚙️ Feature Controls</h2>
    <form method="post">
      <?= csrf_field() ?>
      <input type="hidden" name="action" value="update_features">
      
      <div class="feature-row">
        <div>
          <strong style="font-size: 14px;">Static QR Login</strong>
          <div style="font-size: 11px; color: #888;">Allow permanent QR scan on kiosk body.</div>
        </div>
        <label class="switch">
          <input type="checkbox" name="enable_static_qr" <?= $machine['enable_static_qr'] ? 'checked' : '' ?>>
          <span class="slider"></span>
        </label>
      </div>

      <div class="feature-row">
        <div>
          <strong style="font-size: 14px;">PIN Entry (Manual)</strong>
          <div style="font-size: 11px; color: #888;">Allow 6-digit code entry on screen.</div>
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