<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();
if (empty($_SESSION['machine_admin_id'])) redirect('/orange_photocopy/machine_admin/login.php');

$machineId = $_SESSION['machine_admin_machine_id'];
$adminId = $_SESSION['machine_admin_id'];

$success = flash('success');
$error = flash('error');

// Upload Media
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action']) && $_POST['action'] === 'add') {
    csrf_check();
    $mediaType = $_POST['media_type'] ?? 'image';
    
    if (isset($_FILES['media_file']) && $_FILES['media_file']['error'] === UPLOAD_ERR_OK) {
        $file = $_FILES['media_file'];
        $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
        
        $allowedImages = ['jpg', 'jpeg', 'png', 'webp'];
        $allowedVideos = ['mp4', 'webm'];
        $isValid = ($mediaType === 'image' && in_array($ext, $allowedImages)) || 
                   ($mediaType === 'video' && in_array($ext, $allowedVideos));

        if ($isValid) {
            $storedName = 'ad_' . uniqid() . '.' . $ext;
            $dest = __DIR__ . '/../storage/uploads/ads/' . $storedName;
            if (!is_dir(dirname($dest))) mkdir(dirname($dest), 0777, true);
            
            if (move_uploaded_file($file['tmp_name'], $dest)) {
                $stmt = db()->prepare("INSERT INTO ads (admin_id, machine_id, image_path, media_type, is_active) VALUES (?, ?, ?, ?, 1)");
                $stmt->execute([$adminId, $machineId, $storedName, $mediaType]);
                flash('success', 'Media uploaded!');
            }
        } else { flash('error', 'Invalid file type.'); }
    }
    redirect('/orange_photocopy/machine_admin/ads.php');
}

// Delete Media
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action']) && $_POST['action'] === 'delete') {
    csrf_check();
    $id = (int)($_POST['id'] ?? 0);
    // Ensure they can only delete their own machine's ads
    $stmt = db()->prepare("SELECT image_path FROM ads WHERE id = ? AND machine_id = ?");
    $stmt->execute([$id, $machineId]);
    $ad = $stmt->fetch();
    if ($ad && file_exists(__DIR__ . '/../storage/uploads/ads/' . $ad['image_path'])) {
        unlink(__DIR__ . '/../storage/uploads/ads/' . $ad['image_path']);
    }
    db()->prepare("DELETE FROM ads WHERE id = ? AND machine_id = ?")->execute([$id, $machineId]);
    flash('success', 'Media deleted.');
    redirect('/orange_photocopy/machine_admin/ads.php');
}

// Fetch Media for THIS Machine ONLY
$stmt = db()->prepare("SELECT * FROM ads WHERE machine_id = ? ORDER BY created_at DESC");
$stmt->execute([$machineId]);
$ads = $stmt->fetchAll();
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>My Ads — <?= e(APP_NAME) ?></title>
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
  a.back { color: var(--cobalt); text-decoration:none; font-size:14px; font-family: system-ui;}
  .card { background: var(--card); border:1px solid var(--border); border-radius:14px; padding:20px; margin-bottom:20px; }
  h2 { margin-top:0; font-size:18px; color: #fff; border-bottom: 1px solid var(--border); padding-bottom: 10px; font-family: system-ui;}
  label { display:block; font-size:13px; color:var(--text-sub); margin-bottom:6px; font-family: system-ui;}
  select, input[type="file"] { width:100%; padding:10px; border-radius:8px; border:1px solid var(--border); background: var(--bg); color:#fff; margin-bottom:16px; box-sizing:border-box; font-family: system-ui;}
  button { background: var(--cobalt); border:none; border-radius:8px; padding:10px 18px; font-weight:bold; color:#fff; cursor:pointer; font-family: system-ui;}
  button:hover { filter:brightness(1.2); }
  table { width:100%; border-collapse:collapse; margin-top:12px; font-size:14px; font-family: system-ui;}
  th, td { text-align:left; padding:12px 8px; border-bottom:1px solid var(--border); }
  th { color:var(--text-sub); font-weight:normal; font-size:12px; text-transform:uppercase; }
  .btn-del { background: transparent; color: #f87171; border: 1px solid #f87171; padding:4px 8px; border-radius:4px; font-size:12px; cursor:pointer; }
  .success { background:rgba(74,222,128,.1); border:1px solid rgba(74,222,128,.35); color:#86efac; padding:10px 14px; border-radius:10px; margin-bottom:16px; font-size:13px; }
  .error { background:rgba(248,113,113,.1); border:1px solid rgba(248,113,113,.35); color:#fca5a5; padding:10px 14px; border-radius:10px; margin-bottom:16px; font-size:13px; }
</style>
</head>
<body>
<div class="wrap">
  <div class="header">
    <h1><span>ORANGE</span>//PRINT — My Ads</h1>
    <a href="/orange_photocopy/machine_admin/dashboard.php" class="back">← Dashboard</a>
  </div>

  <?php if ($success): ?><div class="success"><?= e($success) ?></div><?php endif; ?>
  <?php if ($error = flash('error')): ?><div class="error"><?= e($error) ?></div><?php endif; ?>

  <div class="card">
    <h2>Upload Media</h2>
    <form method="post" enctype="multipart/form-data">
      <?= csrf_field() ?>
      <input type="hidden" name="action" value="add">
      <label>Media Type</label>
      <select name="media_type">
        <option value="image">Image</option>
        <option value="video">Video</option>
      </select>
      <label>File</label>
      <input type="file" name="media_file" required>
      <button type="submit">Upload</button>
    </form>
  </div>

  <div class="card">
    <h2>My Uploaded Media</h2>
    <table>
      <thead>
        <tr><th>File</th><th>Type</th><th>Date</th><th>Action</th></tr>
      </thead>
      <tbody>
        <?php if (empty($ads)): ?>
          <tr><td colspan="4" style="text-align:center; color:#888;">No media yet.</td></tr>
        <?php else: ?>
          <?php foreach ($ads as $a): ?>
          <tr>
            <td><?= e($a['image_path']) ?></td>
            <td><?= e(ucfirst($a['media_type'])) ?></td>
            <td><?= date('d M H:i', strtotime($a['created_at'])) ?></td>
            <td>
              <form method="post" style="display:inline;" onsubmit="return confirm('Delete this media?');">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="id" value="<?= (int)$a['id'] ?>">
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
</body>
</html>