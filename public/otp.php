<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

$phone = $_SESSION['demo_otp_phone'] ?? null;
if (!$phone) redirect('/orange_photocopy/public/portal.php');

$customerName = null;
$customerId = null;
$stmt = db()->prepare("SELECT id, name FROM customers WHERE phone = ? LIMIT 1");
$stmt->execute([$phone]);
$customer = $stmt->fetch();
if ($customer) {
    $customerName = $customer['name'];
    $customerId = $customer['id'];
}

$errorMsg = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $enteredOtp = trim($_POST['otp'] ?? '');
    
    if ($enteredOtp === '123456') {
        if (!$customerId) {
            db()->prepare("INSERT INTO customers (phone) VALUES (?)")->execute([$phone]);
            $customerId = db()->lastInsertId();
        } else {
            db()->prepare("UPDATE customers SET last_login_at = NOW() WHERE id = ?")->execute([$customerId]);
        }

        if (isset($_SESSION['active_qr_id'])) {
            db()->prepare("UPDATE qr_sessions SET used_at = NOW() WHERE id = ?")->execute([$_SESSION['active_qr_id']]);
        }

        $_SESSION['customer_id'] = $customerId;
        $_SESSION['customer_phone'] = $phone;
        
        unset($_SESSION['demo_otp_phone']);
        unset($_SESSION['demo_otp_time']);

        if (empty($customerName)) {
            redirect('/orange_photocopy/public/name.php');
        }

        redirect('/orange_photocopy/public/upload.php');
    } else {
        $errorMsg = "Invalid OTP. Try again. (Demo OTP is 123456)";
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Enter OTP — <?= e(APP_NAME) ?></title>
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
  
  .bg-bubble { position: absolute; background: rgba(255, 85, 0, 0.1); border-radius: 50%; animation: float 10s infinite; }
  .bg-bubble:nth-child(1) { width: 300px; height: 300px; top: -100px; left: -100px; animation-delay: 0s; }
  .bg-bubble:nth-child(2) { width: 200px; height: 200px; bottom: -50px; right: -50px; animation-delay: 2s; }
  @keyframes float { 0% { transform: translateY(0); } 50% { transform: translateY(-20px); } 100% { transform: translateY(0); } }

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
  
  h2 { color:#86efac; margin-bottom:10px; font-size:22px; }
  p { color:#aaa; font-size:15px; margin-bottom:25px; }
  label { display:block; font-size:14px; color:#ccc; margin-bottom:8px; text-align:left; }
  
  input[type="text"] { 
      width:100%; padding:15px; border-radius:12px; 
      border:1px solid rgba(255,255,255,0.1); 
      background: rgba(0,0,0,0.5); color:#fff; font-size:24px; 
      box-sizing:border-box; margin-bottom:20px; letter-spacing:10px; text-align:center;
      transition: 0.3s;
  }
  input[type="text"]:focus { 
      outline:none; border-color: var(--orange); 
      box-shadow: 0 0 20px rgba(255, 85, 0, 0.4); 
      background: rgba(0,0,0,0.8);
  }
  
  .btn { 
      width:100%; padding:15px; border-radius:12px; border:none; 
      background: var(--orange); color:#000; font-weight:bold; font-size:16px; 
      cursor:pointer; transition: 0.3s; position: relative; overflow: hidden;
  }
  .btn:hover { background: #fff; color: #000; }
  
  .error { background:rgba(248,113,113,.1); border:1px solid rgba(248,113,113,.35); color:#fca5a5; padding:14px; border-radius:12px; font-size:14px; margin-bottom:20px; }
  .demo-hint { font-size:12px; color:var(--orange); background:rgba(255,85,0,.1); padding:10px; border-radius:8px; margin-bottom:20px; }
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
    <h2>Hi, <?= e($customerName ?: 'Customer') ?>! 👋</h2>
    <p>Enter the 6-digit OTP sent to <strong><?= e($phone) ?></strong></p>
    <div class="demo-hint">💡 Demo mode: Use OTP <strong>123456</strong></div>
    <?php if ($errorMsg): ?><div class="error"><?= e($errorMsg) ?></div><?php endif; ?>
    <form method="post">
      <?= csrf_field() ?>
      <label for="otp">OTP</label>
      <input type="text" id="otp" name="otp" maxlength="6" placeholder="------" required autofocus autocomplete="one-time-code">
      <button type="submit" class="btn">Verify & Continue</button>
    </form>
  </div>
</body>
</html>