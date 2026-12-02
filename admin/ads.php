<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/../app/auth.php';

admin_require_login();
$admin = admin_current();
$success = flash('success');

// Upload Media
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action']) && $_POST['action'] === 'add') {
    csrf_check();
    $machineId = !empty($_POST['machine_id']) ? (int)$_POST['machine_id'] : null;
    $mediaType = $_POST['media_type'] ?? 'image';
    $effect = $_POST['effect_type'] ?? 'none';
    $transparency = (float)($_POST['transparency'] ?? 1.00);
    $blur = (int)($_POST['blur_amount'] ?? 0);
    $startTime = !empty($_POST['start_time']) ? $_POST['start_time'] : null;
    $endTime = !empty($_POST['end_time']) ? $_POST['end_time'] : null;
    $autoDelete = isset($_POST['auto_delete']) ? 1 : 0;
    $isDefault = isset($_POST['is_default']) ? 1 : 0;

    if (isset($_FILES['media_file']) && $_FILES['media_file']['error'] === UPLOAD_ERR_OK) {
        $file = $_FILES['media_file'];
        $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
        
        // Validate File Type
        $allowedImages = ['jpg', 'jpeg', 'png', 'webp'];
        $allowedVideos = ['mp4', 'webm'];
        
        $isValid = false;
        if ($mediaType === 'image' && in_array($ext, $allowedImages)) $isValid = true;
        if ($mediaType === 'video' && in_array($ext, $allowedVideos)) $isValid = true;

        if ($isValid) {
            $storedName = 'ad_' . uniqid() . '.' . $ext;
            $dest = __DIR__ . '/../storage/uploads/ads/' . $storedName;
            if (!is_dir(dirname($dest))) mkdir(dirname($dest), 0777, true);
            
            if (move_uploaded_file($file['tmp_name'], $dest)) {
                // If is_default, unset other defaults for this machine
                if ($isDefault) {
                    db()->prepare("UPDATE ads SET is_default = 0 WHERE machine_id = ? OR machine_id IS NULL")->execute([$machineId]);
                }

                $stmt = db()->prepare("
                    INSERT INTO ads (admin_id, machine_id, image_path, media_type, effect_type, transparency, blur_amount, start_time, end_time, auto_delete, is_default) 
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                ");
                $stmt->execute([$admin['id'], $machineId, $storedName, $mediaType, $effect, $transparency, $blur, $startTime, $endTime, $autoDelete, $isDefault]);
                flash('success', 'Media uploaded successfully!');
            }
        } else {
            flash('error', 'Invalid file type for selected media type.');
        }
    }
    redirect('/orange_photocopy/admin/ads.php');
}

// Delete Media
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action']) && $_POST['action'] === 'delete') {
    csrf_check();
    $id = (int)($_POST['id'] ?? 0);
    $stmt = db()->prepare("SELECT image_path FROM ads WHERE id = ?");
    $stmt->execute([$id]);
    $ad = $stmt->fetch();
    if ($ad && file_exists(__DIR__ . '/../storage/uploads/ads/' . $ad['image_path'])) {
        unlink(__DIR__ . '/../storage/uploads/ads/' . $ad['image_path']);
    }
    db()->prepare("DELETE FROM ads WHERE id = ?")->execute([$id]);
    flash('success', 'Media deleted.');
    redirect('/orange_photocopy/admin/ads.php');
}

$machines = db()->query("SELECT id, name FROM machines ORDER BY name ASC")->fetchAll();
$ads = db()->query("SELECT a.*, m.name as machine_name FROM ads a LEFT JOIN machines m ON a.machine_id = m.id ORDER BY a.is_default DESC, a.created_at DESC")->fetchAll();
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Kiosk Media — ORANGE//PRINT</title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; --orange: #ff5500; --bg: #000; --card: #111; --border: #222; }
  body { margin:0; font-family: system-ui, sans-serif; background: var(--bg); color:#fff; padding:24px; }
  .wrap { max-width:1000px; margin:0 auto; }
  .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; }
  h1 { margin:0; font-size:24px; }
  h1 span { color: var(--orange); }
  a.back { color: var(--orange); text-decoration:none; font-size:14px; }
  .card { background: var(--card); border:1px solid var(--border); border-radius:14px; padding:20px; margin-bottom:20px; }
  label { display:block; font-size:13px; color:#888; margin-bottom:6px; }
  input[type="text"], input[type="number"], input[type="datetime-local"], select, input[type="file"] { width:100%; padding:10px; border-radius:8px; border:1px solid var(--border); background: var(--bg); color:#fff; margin-bottom:16px; box-sizing:border-box; }
  button { background: var(--orange); border:none; border-radius:8px; padding:10px 18px; font-weight:bold; color:#000; cursor:pointer; }
  button:hover { filter:brightness(1.2); }
  table { width:100%; border-collapse:collapse; margin-top:12px; font-size:14px; }
  th, td { text-align:left; padding:12px 8px; border-bottom:1px solid var(--border); }
  th { color:#888; font-weight:normal; font-size:12px; text-transform:uppercase; }
  .btn-del { background: transparent; color: #f87171; border: 1px solid #f87171; padding:4px 8px; border-radius:4px; font-size:12px; cursor:pointer; }
  .success { background:rgba(74,222,128,.1); border:1px solid rgba(74,222,128,.35); color:#86efac; padding:10px 14px; border-radius:10px; margin-bottom:16px; font-size:13px; }
  .error { background:rgba(248,113,113,.1); border:1px solid rgba(248,113,113,.35); color:#fca5a5; padding:10px 14px; border-radius:10px; margin-bottom:16px; font-size:13px; }
  .grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; }
</style>
</head>
<body>
<div class="wrap">
  <div class="header">
    <h1><span>ORANGE</span>//PRINT — Kiosk Media</h1>
    <a href="/orange_photocopy/admin/dashboard.php" class="back">← Dashboard</a>
  </div>

  <?php if ($success): ?><div class="success"><?= e($success) ?></div><?php endif; ?>
  <?php if ($error = flash('error')): ?><div class="error"><?= e($error) ?></div><?php endif; ?>

  <div class="card">
    <h2 style="margin-top:0;">Upload New Media</h2>
    <form method="post" enctype="multipart/form-data">
      <?= csrf_field() ?>
      <input type="hidden" name="action" value="add">
      
      <div class="grid-2">
        <div>
            <label>Select Machine (Optional)</label>
            <select name="machine_id">
                <option value="">All Machines</option>
                <?php foreach ($machines as $m): ?>
                    <option value="<?= $m['id'] ?>"><?= e($m['name']) ?></option>
                <?php endforeach; ?>
            </select>
        </div>
        <div>
            <label>Media Type</label>
            <select name="media_type" onchange="toggleFileAccept(this.value)">
                <option value="image">Image</option>
                <option value="video">Video</option>
            </select>
        </div>
      </div>

      <label>Upload File (Image: JPG/PNG, Video: MP4)</label>
      <input type="file" name="media_file" id="media_file" accept="image/*" required>

      <div class="grid-2">
        <div>
            <label>Effect Type</label>
            <select name="effect_type">
                <option value="none">None</option>
                <option value="vignette">Vignette (Dark Edges)</option>
                <option value="blur">Blur</option>
            </select>
        </div>
        <div>
            <label>Transparency (0.1 to 1.0)</label>
            <input type="number" name="transparency" value="1.0" min="0.1" max="1.0" step="0.1">
        </div>
      </div>
      
      <div class="grid-2">
        <div>
            <label>Blur Amount (0-10)</label>
            <input type="number" name="blur_amount" value="0" min="0" max="10">
        </div>
        <div>
            <label>Auto-Delete (After End Time)</label>
            <label style="display:flex; align-items:center; gap:10px; cursor:pointer;">
                <input type="checkbox" name="auto_delete" checked> Yes, auto-delete
            </label>
        </div>
      </div>

      <div class="grid-2">
        <div>
            <label>Start Time (Optional)</label>
            <input type="datetime-local" name="start_time">
        </div>
        <div>
            <label>End Time (Optional)</label>
            <input type="datetime-local" name="end_time">
        </div>
      </div>

      <label style="display:flex; align-items:center; gap:10px; cursor:pointer; margin-top:10px;">
        <input type="checkbox" name="is_default"> Set as Default Media
      </label>

      <button type="submit" style="margin-top:15px;">Upload Media</button>
    </form>
  </div>

  <div class="card">
    <h2 style="margin-top:0;">Uploaded Media</h2>
    <table>
      <thead>
        <tr>
          <th>File</th>
          <th>Machine</th>
          <th>Type</th>
          <th>Effect</th>
          <th>Duration</th>
          <th>Default</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <?php if (empty($ads)): ?>
          <tr><td colspan="7" style="text-align:center; color:#888;">No media uploaded.</td></tr>
        <?php else: ?>
          <?php foreach ($ads as $a): ?>
          <tr>
            <td><span style="font-weight:bold; color:#fff;"><?= e($a['image_path']) ?></span></td>
            <td><?= $a['machine_id'] ? e($a['machine_name']) : 'All Machines' ?></td>
            <td><?= e(ucfirst($a['media_type'])) ?></td>
            <td><?= e(ucfirst($a['effect_type'])) ?> (<?= $a['transparency'] * 100 ?>%)</td>
            <td>
                <?php if($a['start_time'] && $a['end_time']): ?>
                    <?= date('d M H:i', strtotime($a['start_time'])) ?> to <?= date('d M H:i', strtotime($a['end_time'])) ?>
                <?php else: ?>
                    Always Active
                <?php endif; ?>
            </td>
            <td><?= $a['is_default'] ? '⭐ Yes' : 'No' ?></td>
            <td>
              <form method="post" style="display:inline;" onsubmit="return confirm('Delete this media?');">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="id" value="<?= $a['id'] ?>">
                <button type="submit" class="btn-del">Delete</button>
              </form>
            </td>
          </tr>
          <?php endforeach; ?>
        <?php endif; ?>
      </tbody>
    </table>
  </div>
</div>

<script>
function toggleFileAccept(type) {
    const input = document.getElementById('media_file');
    if(type === 'video') {
        input.accept = 'video/mp4,video/webm';
    } else {
        input.accept = 'image/jpeg,image/png,image/jpg,image/webp';
    }
}
</script>
</body>
</html>