<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

$qrToken = $_GET['qr'] ?? null;
$staticQrToken = $_GET['static_qr'] ?? null;
$errorMsg = null;
$machine = null;

if ($staticQrToken) {
    $tokenHash = hash('sha256', $staticQrToken);
    $stmt = db()->prepare("SELECT id, machine_code, name FROM machines WHERE api_token_hash = ? LIMIT 1");
    $stmt->execute([$tokenHash]);
    $machine = $stmt->fetch();
    if (!$machine) $errorMsg = "Invalid Static QR.";
    else {
        $_SESSION['active_machine_id'] = $machine['id'];
        $_SESSION['qr_type'] = 'static';
    }
} elseif ($qrToken) {
    $tokenHash = hash('sha256', $qrToken);
    $stmt = db()->prepare("SELECT q.id as qr_id, q.machine_id, q.expires_at, q.used_at, m.machine_code, m.name FROM qr_sessions q JOIN machines m ON q.machine_id = m.id WHERE q.token_hash = ? LIMIT 1");
    $stmt->execute([$tokenHash]);
    $qrData = $stmt->fetch();
    if (!$qrData) $errorMsg = "Invalid QR code.";
    elseif ($qrData['used_at'] !== null) $errorMsg = "QR already used.";
    elseif (strtotime($qrData['expires_at']) < time()) $errorMsg = "QR expired.";
    else {
        $machine = $qrData;
        $_SESSION['active_qr_id'] = $qrData['qr_id'];
        $_SESSION['active_machine_id'] = $qrData['machine_id'];
        $_SESSION['qr_type'] = 'dynamic';
    }
} else {
    $errorMsg = "No QR token provided.";
}

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action']) && $_POST['action'] === 'login_request' && $machine) {
    csrf_check();
    $phone = trim($_POST['phone'] ?? '');
    if (!preg_match('/^[6-9]\d{9}$/', $phone)) {
        $errorMsg = "Please enter a valid 10-digit mobile number.";
    } else {
        $_SESSION['demo_otp_phone'] = $phone;
        $_SESSION['demo_otp_time'] = time();
        $otpHash = hash('sha256', '123456');
        $expiresAt = date('Y-m-d H:i:s', time() + 300);
        db()->prepare("INSERT INTO otp_sessions (phone, otp_hash, expires_at) VALUES (?, ?, ?)")->execute([$phone, $otpHash, $expiresAt]);
        redirect('/orange_photocopy/public/otp.php');
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Login — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;800&display=swap" rel="stylesheet">
<style>
  :root { color-scheme: dark; --orange: #ff5500; }
  body { 
      margin:0; font-family: 'Poppins', sans-serif; 
      background: #000; color:#fff; min-height:100vh; 
      display:flex; align-items:center; justify-content:center; padding:20px;
      position: relative; overflow: hidden;
  }
  
  /* Background Animation */
  .bg-bubble { position: absolute; background: rgba(255, 85, 0, 0.1); border-radius: 50%; animation: float 10s infinite; }
  .bg-bubble:nth-child(1) { width: 300px; height: 300px; top: -100px; left: -100px; animation-delay: 0s; }
  .bg-bubble:nth-child(2) { width: 200px; height: 200px; bottom: -50px; right: -50px; animation-delay: 2s; }
  @keyframes float { 0% { transform: translateY(0); } 50% { transform: translateY(-20px); } 100% { transform: translateY(0); } }

  /* Glassmorphism Card */
  .glass-card { 
      background: rgba(20, 20, 25, 0.6); 
      border: 1px solid rgba(255, 255, 255, 0.1); 
      backdrop-filter: blur(20px); 
      -webkit-backdrop-filter: blur(20px);
      border-radius: 24px; padding: 40px 30px; max-width: 400px; width: 100%; 
      box-shadow: 0 15px 35px rgba(0,0,0,0.5); 
      text-align: center; position: relative; z-index: 1;
      animation: slideUp 0.8s ease-out;
  }
  @keyframes slideUp { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }

  .logo-header { display: flex; align-items: center; justify-content: center; gap: 10px; margin-bottom: 20px; }
  .logo-header img { height: 60px; }
  .logo-header h1 { font-size:24px; margin:0; letter-spacing:1px; }
  .logo-header h1 span { color:var(--orange); }
  
  p { color:#aaa; font-size:15px; margin-bottom:25px; }
  label { display:block; font-size:14px; color:#ccc; margin-bottom:8px; text-align:left; }
  
  /* Neon Glow Input */
  input[type="tel"] { 
      width:100%; padding:15px; border-radius:12px; 
      border:1px solid rgba(255,255,255,0.1); 
      background: rgba(0,0,0,0.5); color:#fff; font-size:16px; 
      box-sizing:border-box; margin-bottom:20px; 
      transition: 0.3s;
  }
  input[type="tel"]:focus { 
      outline:none; border-color: var(--orange); 
      box-shadow: 0 0 20px rgba(255, 85, 0, 0.4); 
      background: rgba(0,0,0,0.8);
  }
  
  /* Animated Button */
  .btn { 
      width:100%; padding:15px; border-radius:12px; border:none; 
      background: var(--orange); color:#000; font-weight:bold; font-size:16px; 
      cursor:pointer; transition: 0.3s; position: relative; overflow: hidden;
  }
  .btn:hover { background: #fff; color: #000; }
  .btn::before { content: ''; position: absolute; top: 0; left: -100%; width: 100%; height: 100%; background: linear-gradient(90deg, transparent, rgba(255,255,255,0.4), transparent); transition: 0.5s; }
  .btn:hover::before { left: 100%; }
  
  .error { background:rgba(248,113,113,.1); border:1px solid rgba(248,113,113,.35); color:#fca5a5; padding:14px; border-radius:12px; font-size:14px; margin-bottom:20px; }
  .machine-badge { display:inline-block; background:rgba(255,85,0,.1); color:var(--orange); padding:6px 12px; border-radius:20px; font-size:13px; margin-bottom:20px; border:1px solid rgba(255,85,0,.3); }
</style>
</head>
<body>
  <div class="bg-bubble"></div>
  <div class="bg-bubble"></div>

  <div class="glass-card">
    <div class="logo-header">
        <img src="/orange_photocopy/assets/main_logo.png" alt="Logo" onerror="this.style.display='none';">
        <h1><span>ORANGE</span>//PRINT</h1>
    </div>
    
    <?php if ($errorMsg): ?>
      <div class="error"><?= e($errorMsg) ?></div>
    <?php elseif ($machine): ?>
      <div class="machine-badge">📍 <?= e($machine['name']) ?> (<?= e($machine['machine_code']) ?>)</div>
      <p>Enter your mobile number to start.</p>
      <form method="post">
        <?= csrf_field() ?>
        <input type="hidden" name="action" value="login_request">
        <label for="phone">Mobile Number</label>
        <input type="tel" id="phone" name="phone" pattern="[6-9][0-9]{9}" placeholder="9876543210" required autofocus>
        <button type="submit" class="btn">Get OTP</button>
      </form>
    <?php endif; ?>
  </div>
</body>
</html>