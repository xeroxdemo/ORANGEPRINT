<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/../app/auth.php';

admin_require_login();
$admin = admin_current();
$success = flash('success');
$error = flash('error');

// Add Machine
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action']) && $_POST['action'] === 'add') {
    csrf_check();
    $name = trim($_POST['name'] ?? '');
    $location = trim($_POST['location'] ?? '');
    $clientUsername = trim($_POST['client_username'] ?? '');
    $clientPassword = trim($_POST['client_password'] ?? '');
    $isSold = isset($_POST['is_sold']) ? 1 : 0; // Bypass logic

    $kioskImage = null;
    $kioskVideo = null;

    if (isset($_FILES['kiosk_image']) && $_FILES['kiosk_image']['error'] === UPLOAD_ERR_OK) {
        $ext = pathinfo($_FILES['kiosk_image']['name'], PATHINFO_EXTENSION);
        $storedName = 'kiosk_' . uniqid() . '.' . $ext;
        $dest = __DIR__ . '/../storage/uploads/kiosk/' . $storedName;
        if (!is_dir(dirname($dest))) mkdir(dirname($dest), 0777, true);
        if (move_uploaded_file($_FILES['kiosk_image']['tmp_name'], $dest)) $kioskImage = $storedName;
    }
    if (isset($_FILES['kiosk_video']) && $_FILES['kiosk_video']['error'] === UPLOAD_ERR_OK) {
        $ext = pathinfo($_FILES['kiosk_video']['name'], PATHINFO_EXTENSION);
        $storedName = 'video_' . uniqid() . '.' . $ext;
        $dest = __DIR__ . '/../storage/uploads/kiosk/' . $storedName;
        if (move_uploaded_file($_FILES['kiosk_video']['tmp_name'], $dest)) $kioskVideo = $storedName;
    }

    if ($name !== '' && $clientUsername !== '' && $clientPassword !== '') {
        $machineCode = 'OP-' . strtoupper(substr(bin2hex(random_bytes(3)), 0, 6));
        $rawToken = bin2hex(random_bytes(32)); 
        $tokenHash = hash('sha256', $rawToken);

        try {
            db()->beginTransaction();
            $stmt = db()->prepare('INSERT INTO machines (machine_code, name, location, kiosk_image, kiosk_video, api_token_hash, status, is_sold) VALUES (?, ?, ?, ?, ?, ?, ?, ?)');
            $stmt->execute([$machineCode, $name, $location, $kioskImage, $kioskVideo, $tokenHash, 'offline', $isSold]);
            $machineId = db()->lastInsertId();

            $clientHash = password_hash($clientPassword, PASSWORD_DEFAULT);
            $stmt = db()->prepare('INSERT INTO machine_admins (machine_id, username, password_hash) VALUES (?, ?, ?)');
            $stmt->execute([$machineId, $clientUsername, $clientHash]);

            db()->commit();
            $_SESSION['new_machine_token'] = ['code' => $machineCode, 'token' => $rawToken];
            flash('success', 'Machine & Client Login created successfully!');
        } catch (Throwable $e) {
            db()->rollBack();
            flash('error', 'Failed: ' . $e->getMessage());
        }
    }
    redirect('/orange_photocopy/admin/machines.php');
}

// Toggle Bypass (Is Sold)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action']) && $_POST['action'] === 'toggle_bypass') {
    csrf_check();
    $id = (int)($_POST['id'] ?? 0);
    $isSold = (int)($_POST['is_sold'] ?? 1);
    db()->prepare('UPDATE machines SET is_sold = ? WHERE id = ?')->execute([$isSold, $id]);
    flash('success', 'Machine bypass status updated!');
    redirect('/orange_photocopy/admin/machines.php');
}

// Delete Machine
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action']) && $_POST['action'] === 'delete') {
    csrf_check();
    $id = (int)($_POST['id'] ?? 0);
    if ($id > 0) {
        $stmt = db()->prepare("SELECT kiosk_image, kiosk_video FROM machines WHERE id = ?");
        $stmt->execute([$id]);
        $m = $stmt->fetch();
        if ($m && $m['kiosk_image'] && file_exists(__DIR__ . '/../storage/uploads/kiosk/' . $m['kiosk_image'])) unlink(__DIR__ . '/../storage/uploads/kiosk/' . $m['kiosk_image']);
        if ($m && $m['kiosk_video'] && file_exists(__DIR__ . '/../storage/uploads/kiosk/' . $m['kiosk_video'])) unlink(__DIR__ . '/../storage/uploads/kiosk/' . $m['kiosk_video']);
        db()->prepare('DELETE FROM machines WHERE id = ?')->execute([$id]);
        flash('success', 'Machine deleted.');
    }
    redirect('/orange_photocopy/admin/machines.php');
}

$machines = db()->query('SELECT * FROM machines ORDER BY created_at DESC')->fetchAll();
$newTokenData = $_SESSION['new_machine_token'] ?? null;
unset($_SESSION['new_machine_token']);
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Machines — ORANGE//PRINT</title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<link href="https://fonts.googleapis.com/css2?family=DotGothic16&display=swap" rel="stylesheet">
<style>
  :root { color-scheme: dark; --orange: #ff5500; --bg: #000; --card: #111; --border: #222; }
  body { margin:0; font-family: system-ui, sans-serif; background: var(--bg); color:#fff; padding:24px; }
  .wrap { max-width:1000px; margin:0 auto; }
  .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; }
  h1 { margin:0; font-size:24px; font-family: 'DotGothic16', monospace;}
  h1 span { color: var(--orange); }
  a.back { color: var(--orange); text-decoration:none; font-size:14px; }
  .card { background: var(--card); border:1px solid var(--border); border-radius:14px; padding:20px; margin-bottom:20px; }
  label { display:block; font-size:13px; color:#888; margin-bottom:6px; }
  input[type="text"], input[type="password"], input[type="file"] { width:100%; padding:10px; border-radius:8px; border:1px solid var(--border); background: var(--bg); color:#fff; margin-bottom:16px; }
  button { background: var(--orange); border:none; border-radius:8px; padding:10px 18px; font-weight:bold; color:#000; cursor:pointer; }
  button:hover { filter:brightness(1.2); }
  table { width:100%; border-collapse:collapse; margin-top:12px; font-size:14px; }
  th, td { text-align:left; padding:12px 8px; border-bottom:1px solid var(--border); }
  th { color:#888; font-weight:normal; font-size:12px; text-transform:uppercase; }
  .status { display:inline-block; padding:4px 8px; border-radius:4px; font-size:12px; background:#333; }
  .status.online { background: rgba(74,222,128,.2); color: #4ade80; }
  .status.offline { background: rgba(248,113,113,.2); color: #f87171; }
  .btn-del { background: transparent; color: #f87171; border: 1px solid #f87171; padding:4px 8px; border-radius:4px; font-size:12px; cursor:pointer; }
  .btn-edit { background: transparent; color: #fbbf24; border: 1px solid #fbbf24; padding:4px 8px; border-radius:4px; font-size:12px; text-decoration:none; }
  .machine-link { color: #fff; text-decoration: none; font-weight: bold; display: block; margin-bottom: 5px; }
  .machine-link:hover { color: var(--orange); }
  
  /* Bypass Toggle */
  .switch { position: relative; display: inline-block; width: 40px; height: 20px; }
  .switch input { opacity: 0; width: 0; height: 0; }
  .slider { position: absolute; cursor: pointer; top: 0; left: 0; right: 0; bottom: 0; background-color: #333; transition: .4s; border-radius: 20px; }
  .slider:before { position: absolute; content: ""; height: 14px; width: 14px; left: 3px; bottom: 3px; background-color: white; transition: .4s; border-radius: 50%; }
  input:checked + .slider { background-color: var(--orange); }
  input:checked + .slider:before { transform: translateX(20px); }
</style>
</head>
<body>
<div class="wrap">
  <div class="header">
    <h1><span>ORANGE</span>//PRINT — Machines</h1>
    <a href="/orange_photocopy/admin/dashboard.php" class="back">← Dashboard</a>
  </div>

  <?php if ($success): ?><div class="card" style="border-color: #4ade80; color: #4ade80;"><?= e($success) ?></div><?php endif; ?>

  <div class="card">
    <h2 style="margin-top:0;">Add New Machine & Client</h2>
    <form method="post" enctype="multipart/form-data">
      <?= csrf_field() ?>
      <input type="hidden" name="action" value="add">
      
      <label>Machine Name</label>
      <input type="text" name="name" required placeholder="Main Store Printer">
      <label>Location (Optional)</label>
      <input type="text" name="location" placeholder="Ground floor">
      
      <label>Client Username (Machine Admin)</label>
      <input type="text" name="client_username" required placeholder="client123">
      <label>Client Password</label>
      <input type="password" name="client_password" required placeholder="••••••••">

      <label>Kiosk Background Image (Optional)</label>
      <input type="file" name="kiosk_image" accept="image/*">
      <label>Kiosk Background Video (Optional - MP4)</label>
      <input type="file" name="kiosk_video" accept="video/mp4">

      <!-- BYPASS OPTION (Is Sold) -->
      <label style="display:flex; align-items:center; gap:10px; margin-top:15px; cursor:pointer;">
        <input type="checkbox" name="is_sold" checked style="width:auto; margin:0;">
        Machine is Sold (Bypass Admin View)
      </label>

      <button type="submit" style="margin-top:15px;">Add Machine & Create Login</button>
    </form>

    <?php if ($newTokenData): ?>
    <div style="background:#0f0f15; border:1px dashed var(--orange); padding:16px; border-radius:8px; margin-top:16px;">
      <strong style="color: var(--orange);">API TOKEN (Save this):</strong><br><br>
      Machine Code: <?= e($newTokenData['code']) ?><br>
      Token: <span style="color:var(--orange); word-break:break-all;"><?= e($newTokenData['token']) ?></span>
    </div>
    <?php endif; ?>
  </div>

  <div class="card">
    <h2 style="margin-top:0;">Registered Machines</h2>
    <table>
      <thead>
        <tr>
          <th>Machine</th>
          <th>Media</th>
          <th>Bypass (Sold)</th>
          <th>Status</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <?php if (empty($machines)): ?>
          <tr><td colspan="5" style="text-align:center; color:#888;">No machines yet.</td></tr>
        <?php else: ?>
          <?php foreach ($machines as $m): ?>
          <tr>
            <td>
                <!-- CLICKABLE MACHINE NAME -->
                <a href="/orange_photocopy/admin/machine_settings.php?id=<?= $m['id'] ?>" class="machine-link">
                    <?= e($m['name']) ?>
                </a>
                <span style="font-size:12px; color:#888;"><?= e($m['machine_code']) ?></span>
            </td>
            <td>
                <?php if ($m['kiosk_video']): ?>
                    <span style="color:var(--orange);">🎥 Video</span>
                <?php elseif ($m['kiosk_image']): ?>
                    <img src="/orange_photocopy/storage/uploads/kiosk/<?= e($m['kiosk_image']) ?>" style="height:40px; border-radius:4px;">
                <?php else: ?>
                    <span style="color:#888;">None</span>
                <?php endif; ?>
            </td>
            <td>
                <!-- BYPASS TOGGLE -->
                <form method="post" style="display:inline;">
                    <?= csrf_field() ?>
                    <input type="hidden" name="action" value="toggle_bypass">
                    <input type="hidden" name="id" value="<?= $m['id'] ?>">
                    <input type="hidden" name="is_sold" value="<?= $m['is_sold'] ? 0 : 1 ?>">
                    <label class="switch" title="Toggle Bypass">
                        <input type="checkbox" <?= $m['is_sold'] ? 'checked' : '' ?> onchange="this.form.submit()">
                        <span class="slider"></span>
                    </label>
                </form>
                <span style="font-size:12px; color:#888; margin-left:5px;"><?= $m['is_sold'] ? 'Sold' : 'Not Sold' ?></span>
            </td>
            <td><span class="status <?= e($m['status']) ?>"><?= e(ucfirst($m['status'])) ?></span></td>
            <td>
              <form method="post" style="display:inline;" onsubmit="return confirm('Delete this machine?');">
                <?= csrf_field() ?>
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="id" value="<?= (int)$m['id'] ?>">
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