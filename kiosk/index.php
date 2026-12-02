<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

// 1. AJAX Check for OTP Login
if (isset($_GET['check_status'])) {
    header('Content-Type: application/json');
    if (isset($_SESSION['kiosk_qr_raw'])) {
        $tokenHash = hash('sha256', $_SESSION['kiosk_qr_raw']);
        $stmt = db()->prepare("SELECT used_at FROM qr_sessions WHERE token_hash = ? LIMIT 1");
        $stmt->execute([$tokenHash]);
        $qr = $stmt->fetch();
        if ($qr && $qr['used_at'] !== null) {
            echo json_encode(['status' => 'logged_in']);
            exit;
        }
    }
    echo json_encode(['status' => 'waiting']);
    exit;
}

$machine = db()->query("SELECT * FROM machines WHERE enabled = 1 LIMIT 1")->fetch();
if (!$machine) die("No machine registered.");

$enablePin = $machine['enable_pin_entry'];

// 2. Fetch Active Media for this Machine
$now = date('Y-m-d H:i:s');
$mediaQuery = db()->prepare("
    SELECT * FROM ads 
    WHERE (machine_id = ? OR machine_id IS NULL) 
    AND is_active = 1 
    AND (start_time IS NULL OR start_time <= ?) 
    AND (end_time IS NULL OR end_time >= ?)
    ORDER BY is_default DESC, created_at DESC 
    LIMIT 1
");
$mediaQuery->execute([$machine['id'], $now, $now]);
$activeMedia = $mediaQuery->fetch();

$bgImage = '';
$bgVideo = '';
$effectStyle = '';

if ($activeMedia) {
    $mediaPath = '/orange_photocopy/storage/uploads/ads/' . $activeMedia['image_path'];
    if ($activeMedia['media_type'] === 'video') {
        $bgVideo = $mediaPath;
    } else {
        $bgImage = $mediaPath;
    }
    
    // Apply Effects
    if ($activeMedia['effect_type'] === 'blur') {
        $effectStyle .= 'filter: blur(' . $activeMedia['blur_amount'] . 'px); ';
    }
    // Transparency will be applied to an overlay div
    $overlayOpacity = 1 - $activeMedia['transparency']; // 0.0 (solid) to 0.9 (transparent)

} else {
    // Fallback if no media
    $bgImage = $machine['kiosk_image'] ? '/orange_photocopy/storage/uploads/kiosk/' . $machine['kiosk_image'] : '';
    $bgVideo = $machine['kiosk_video'] ? '/orange_photocopy/storage/uploads/kiosk/' . $machine['kiosk_video'] : '';
    $overlayOpacity = 0.6; // Default dark overlay
}

// 3. Check Machine State
$stmt = db()->prepare("SELECT id, state FROM print_jobs WHERE machine_id = ? AND state = 'printing' ORDER BY updated_at DESC LIMIT 1");
$stmt->execute([$machine['id']]);
$activeJob = $stmt->fetch();
$step = $activeJob ? 'printing' : 'scan';

$qrImageUrl = '';
if ($step === 'scan') {
    $qrToken = bin2hex(random_bytes(32));
    $tokenHash = hash('sha256', $qrToken);
    $expiresAt = date('Y-m-d H:i:s', time() + 180);
    db()->prepare('INSERT INTO qr_sessions (machine_id, token_hash, expires_at) VALUES (?, ?, ?)')->execute([$machine['id'], $tokenHash, $expiresAt]);
    $_SESSION['kiosk_qr_raw'] = $qrToken;
    
    $customerUrl = BASE_URL . '/public/portal.php?qr=' . urlencode($qrToken);
    $qrImageUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=400x400&data=' . urlencode($customerUrl);
}

$message = null;
$messageType = 'error';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $action = $_POST['action'] ?? '';
    if ($action === 'verify_pin') {
        $pin = trim($_POST['pin'] ?? '');
        if (strlen($pin) === 6 && is_numeric($pin)) {
            $stmt = db()->prepare("SELECT id, state, retry_count FROM print_jobs WHERE pin = ? AND state IN ('queued', 'failed') LIMIT 1");
            $stmt->execute([$pin]);
            $job = $stmt->fetch();
            if ($job) {
                $newRetry = $job['retry_count'] + ($job['state'] === 'failed' ? 1 : 0);
                db()->prepare("UPDATE print_jobs SET state = 'printing', retry_count = ? WHERE id = ?")->execute([$newRetry, $job['id']]);
                $message = "Success! Sending to printer...";
                $messageType = 'success';
            } else {
                $message = "Invalid code or job already completed.";
            }
        } else {
            $message = "Invalid code.";
        }
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Kiosk — ORANGE//PRINT</title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<link href="https://fonts.googleapis.com/css2?family=DotGothic16&display=swap" rel="stylesheet">
<style>
  :root { 
      --bg: #050505;
      --neon-orange: #FF6A00;
      --silver: #BFC3C9;
      --dark-grey: #1B1B1B;
  }
  body { 
      margin:0; font-family: 'DotGothic16', monospace; background-color: var(--bg); 
      color:#fff; min-height:100vh; display:flex; flex-direction:column; padding:20px; position: relative; overflow: hidden;
  }
  
  /* Background Media with Effects */
  .bg-media {
      position: absolute;
      top: 50%; left: 50%;
      min-width: 100%; min-height: 100%;
      width: auto; height: auto;
      transform: translateX(-50%) translateY(-50%);
      z-index: -2;
      object-fit: cover;
      <?= $effectStyle ?>
  }

  /* Overlay for Transparency & Dark Shade */
  body::before { 
      content: ''; 
      position: absolute; 
      top:0; left:0; right:0; bottom:0; 
      background: rgba(0, 0, 0, <?= $overlayOpacity ?>); 
      backdrop-filter: blur(3px); 
      -webkit-backdrop-filter: blur(3px); 
      z-index: -1; 
  }

  .header, .main-layout, .footer, .locked-screen { position: relative; z-index: 1; }
  .header { display: flex; align-items: center; justify-content: space-between; padding: 10px 0 20px; border-bottom: 1px solid #333; margin-bottom: 30px; }
  .header-left { display: flex; align-items: center; gap: 15px; }
  .header-left img { height: 50px; }
  .header-left h1 { font-size: 28px; margin:0; letter-spacing:2px; font-weight:800; font-family: system-ui; }
  .header-left h1 span { color: var(--neon-orange); }
  .header-right { font-size: 14px; color: var(--silver); text-align: right; font-family: system-ui; }
  
  .main-layout { display: flex; gap: 30px; flex: 1; justify-content: center; align-items: center; }
  
  /* Hanging Menu Style */
  .dashboard-menu { display: flex; gap: 50px; width: 100%; max-width: 900px; flex-wrap: wrap; justify-content: center; align-items: flex-start; padding-top: 60px;}
  
  .hanging-wrapper {
      position: relative;
      display: flex;
      flex-direction: column;
      align-items: center;
      transform-origin: top center;
      animation: dropAndBounce 1.5s cubic-bezier(0.25, 1, 0.5, 1) forwards, swing 4s 1.5s ease-in-out infinite alternate;
  }

  .wall-hook {
      position: absolute;
      top: -70px;
      width: 20px; height: 30px;
      border: 3px solid #888;
      border-radius: 10px 10px 0 0;
      border-bottom: none;
      z-index: 10;
  }
  .wall-hook::after {
      content: '';
      position: absolute;
      bottom: 0; left: 50%;
      transform: translateX(-50%);
      width: 10px; height: 10px;
      background: #888;
      border-radius: 50%;
  }

  .rope {
      width: 4px; height: 100px;
      background: repeating-linear-gradient(45deg, #FFD000, #FFD000 5px, #FF8C00 5px, #FF8C00 10px);
      box-shadow: 0 0 5px rgba(0,0,0,0.5);
      transition: height 1.5s ease, opacity 1.5s ease;
  }

  .roll {
      width: 40px; height: 20px;
      background: #333;
      border: 2px solid #555;
      border-radius: 10px;
      margin-bottom: 10px;
      box-shadow: 0 5px 15px rgba(0,0,0,0.5);
  }

  @keyframes dropAndBounce {
      0% { transform: translateY(-800px) rotate(0deg); opacity: 0; }
      60% { transform: translateY(30px) rotate(15deg); opacity: 1; }
      80% { transform: translateY(-15px) rotate(-8deg); }
      90% { transform: translateY(5px) rotate(3deg); }
      100% { transform: translateY(0) rotate(0deg); }
  }

  @keyframes swing {
      0% { transform: rotate(-3deg); }
      100% { transform: rotate(3deg); }
  }

  .menu-tile { 
      background: linear-gradient(135deg, #FF8C00 0%, #FF6A00 60%, #CC5500 100%);
      border: 1px solid rgba(255,255,255,0.2); 
      border-radius: 20px; padding: 30px; text-align: center; width: 250px;
      backdrop-filter: blur(12px); box-shadow: 0 15px 35px rgba(0, 0, 0, 0.5);
      cursor: pointer; transition: 0.3s; 
  }
  .menu-tile:hover { transform: scale(1.05); box-shadow: 0 20px 45px rgba(255, 106, 0, 0.4); }
  .menu-tile h3 { font-size: 20px; margin: 0 0 10px; color: #fff; font-family: system-ui;}
  .menu-tile p { font-size: 14px; color: #fff; opacity: 0.8; font-family: system-ui;}

  .qr-view { display: none; flex-direction: column; align-items: center; margin: 0 auto; }
  
  /* Glass QR Code */
  .glass-qr {
      position: relative;
      background: linear-gradient(135deg, rgba(255,255,255,0.4), rgba(255,255,255,0.1));
      padding: 20px; border-radius: 24px; 
      box-shadow: 0 15px 35px rgba(0,0,0,0.6), inset 0 0 20px rgba(255,255,255,0.5);
      width: 250px; height: 250px;
      border: 2px solid rgba(255,255,255,0.6);
      backdrop-filter: blur(10px);
      transition: transform 1.5s cubic-bezier(0.6, 0.04, 0.98, 0.335), opacity 1.5s ease;
  }
  .qr-img { display: block; width: 100%; height: 100%; border-radius: 10px; background: #fff; padding: 10px; box-sizing: border-box; }
  .qr-logo { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); width: 70px; height: 70px; display: flex; align-items: center; justify-content: center; z-index: 999; }
  .qr-logo img { width: 100%; height: 100%; object-fit: contain; }

  /* SHATTER ANIMATION */
  .shatter-active .rope { height: 0px; opacity: 0; }
  .shatter-active .glass-qr {
      transform: translateY(600px) rotateZ(25deg) scale(0.8);
      opacity: 0;
  }

  .pin-view { display: none; flex-direction: column; align-items: center; background: var(--dark-grey); padding: 40px; border-radius: 24px; border: 1px solid #333; backdrop-filter: blur(12px); max-width: 400px; margin: 0 auto; opacity: 0; transform: translateY(20px); transition: all 0.8s ease; }
  .pin-view.show { opacity: 1; transform: translateY(0); }
  .pin-view h2 { font-size: 24px; color: var(--neon-orange); margin-bottom: 10px; }
  .pin-view p { color: var(--silver); font-size: 14px; margin-bottom: 20px; font-family: system-ui; text-align: center;}
  .input-box { width: 100%; padding: 16px; font-size: 24px; text-align: center; letter-spacing: 8px; border-radius: 12px; border: 1px solid #333; background: #000; color: var(--neon-orange); margin-bottom: 20px; box-sizing: border-box; font-weight: bold; }
  .input-box:focus { outline: none; border-color: var(--neon-orange); box-shadow: 0 0 20px rgba(255,106,0,0.3); }
  
  .btn { width: 100%; padding: 14px; border-radius: 12px; border: none; background: var(--neon-orange); color: #000; font-weight: 800; font-size: 16px; cursor: pointer; font-family: system-ui;}
  .btn:hover { filter: brightness(1.2); }
  .btn-outline { background: transparent; border: 1px solid var(--neon-orange); color: var(--neon-orange); margin-top: 10px; }
  
  .message { padding: 14px; border-radius: 10px; font-size: 14px; text-align: center; margin-bottom: 20px; font-family: system-ui; width: 100%;}
  .message.error { background: rgba(248,113,113,.1); color: #fca5a5; border: 1px solid rgba(248,113,113,.3); }
  .message.success { background: rgba(124,255,0,.1); color: #7CFF00; border: 1px solid rgba(124,255,0,.3); }

  .footer { text-align: center; font-size: 13px; color: var(--silver); padding-top: 20px; border-top: 1px solid #333; margin-top: 30px; font-family: system-ui; }

  .locked-screen { display: flex; flex-direction: column; align-items: center; justify-content: center; flex: 1; text-align: center; padding: 50px 20px; }
  .locked-screen h2 { color: var(--neon-orange); font-size: 36px; margin: 20px 0; font-family: system-ui; }
  .orange-spinner { width: 120px; height: 120px; border-radius: 50%; background: var(--neon-orange); position: relative; animation: pulse 2s infinite; box-shadow: 0 0 40px rgba(255,106,0,0.4); }
  .orange-spinner::after { content: ''; position: absolute; top: 0; left: 0; width: 100%; height: 100%; border-radius: 50%; border: 8px solid #000; border-top-color: transparent; animation: spin 1s linear infinite; box-sizing: border-box; }
  @keyframes spin { 100% { transform: rotate(360deg); } }
  @keyframes pulse { 0% { box-shadow: 0 0 0 0 rgba(255,106,0,0.7); } 70% { box-shadow: 0 0 0 30px rgba(255,106,0,0); } 100% { box-shadow: 0 0 0 0 rgba(255,106,0,0); } }
</style>
</head>
<body>

<!-- Render Background Video or Image with Effects -->
<?php if ($bgVideo): ?>
  <video autoplay loop muted playsinline class="bg-media"><source src="<?= $bgVideo ?>" type="video/mp4"></video>
<?php elseif ($bgImage): ?>
  <img src="<?= $bgImage ?>" class="bg-media" alt="Background">
<?php endif; ?>

<?php if ($step === 'printing'): ?>
  <div class="locked-screen">
    <div class="orange-spinner"></div>
    <h2>Printing in progress...</h2>
    <p style="color:var(--silver);">Please wait and collect your document from the tray.</p>
  </div>
  <meta http-equiv="refresh" content="5;url=/orange_photocopy/kiosk/index.php">
<?php else: ?>
  <div class="header">
    <div class="header-left">
        <img src="/orange_photocopy/assets/main_logo.png" alt="Logo">
        <h1><span>ORANGE</span>//PRINT</h1>
    </div>
    <div class="header-right">Machine: <?= e($machine['name']) ?><br><?= e($machine['machine_code']) ?></div>
  </div>

  <!-- MENU DASHBOARD -->
  <div class="main-layout" id="dashboardView">
    <div class="dashboard-menu">
        <div class="hanging-wrapper">
            <div class="wall-hook"></div>
            <div class="rope"></div>
            <div class="roll"></div>
            <div class="menu-tile" onclick="showView('qrView')">
                <h3>📱 Scan QR</h3>
                <p>Upload & Print via phone</p>
            </div>
        </div>
        
        <?php if ($enablePin): ?>
        <div class="hanging-wrapper" style="animation-delay: 0.2s;">
            <div class="wall-hook"></div>
            <div class="rope"></div>
            <div class="roll"></div>
            <div class="menu-tile" onclick="showView('pinView')">
                <h3>🔢 Enter Code</h3>
                <p>Already paid? Enter PIN</p>
            </div>
        </div>
        <?php endif; ?>
    </div>
  </div>

  <!-- QR VIEW -->
  <div class="qr-view" id="qrView">
    <h2 style="color: var(--neon-orange); margin-top:0; font-family: system-ui; text-shadow: 0 0 10px rgba(255,106,0,0.5); margin-bottom:20px;">Scan to Print</h2>
    
    <div class="hanging-wrapper" id="qr-mechanism">
        <div class="wall-hook"></div>
        <div class="rope"></div>
        <div class="roll"></div>
        
        <div class="glass-qr" id="glass-qr-target">
            <img src="<?= e($qrImageUrl) ?>" alt="QR Code" class="qr-img">
            <div class="qr-logo">
                <img src="/orange_photocopy/assets/logo.png" alt="Logo" onerror="this.style.display='none'; this.parentElement.innerHTML='🍊';">
            </div>
        </div>
    </div>

    <p style="color:var(--silver); font-size:14px; margin:20px 0;">Open camera & scan</p>
    <button onclick="window.location.reload();" class="btn btn-outline">🔄 Refresh QR</button>
    <button onclick="showView('dashboardView')" class="btn btn-outline" style="margin-top:10px; border-color: #555; color: #aaa;">Back to Menu</button>
  </div>

  <!-- PIN VIEW -->
  <?php if ($enablePin): ?>
  <div class="pin-view" id="pinView">
    <h2>Enter Print Code</h2>
    <p>Your document is ready to print!</p>
    <?php if ($message): ?><div class="message <?= $messageType ?>"><?= e($message) ?></div><?php endif; ?>
    <form method="post">
        <?= csrf_field() ?>
        <input type="hidden" name="action" value="verify_pin">
        <input type="text" name="pin" class="input-box" placeholder="------" maxlength="6" required autocomplete="off">
        <button type="submit" class="btn">Verify Code</button>
    </form>
    <button onclick="showView('dashboardView')" class="btn btn-outline" style="margin-top:10px; border-color: #555; color: #aaa;">Back to Menu</button>
  </div>
  <?php endif; ?>

  <div class="footer">
    SMART PRINTING SYSTEM &nbsp; | &nbsp; Support: help@orange-print.com
  </div>

  <script>
    let isLoggedIn = false;

    setInterval(function() {
        if(isLoggedIn) return;
        fetch('/orange_photocopy/kiosk/index.php?check_status=1')
            .then(response => response.json())
            .then(data => {
                if (data.status === 'logged_in') {
                    isLoggedIn = true;
                    triggerShatter();
                }
            });
    }, 3000);

    function triggerShatter() {
        const mechanism = document.getElementById('qr-mechanism');
        if(!mechanism) return;

        mechanism.classList.add('shatter-active');

        setTimeout(() => {
            showView('pinView');
        }, 1500); 
    }

    function showView(viewId) {
        document.getElementById('dashboardView').style.display = 'none';
        document.getElementById('qrView').style.display = 'none';
        if(document.getElementById('pinView')) document.getElementById('pinView').style.display = 'none';
        
        if(document.getElementById(viewId)) {
            document.getElementById(viewId).style.display = 'flex';
            
            if(viewId === 'qrView') {
                const mechanism = document.getElementById('qr-mechanism');
                mechanism.classList.remove('shatter-active');
                mechanism.style.animation = 'none';
                mechanism.offsetHeight; 
                mechanism.style.animation = 'dropAndBounce 1.5s cubic-bezier(0.25, 1, 0.5, 1) forwards, swing 4s 1.5s ease-in-out infinite alternate';
            }
            
            if(viewId === 'pinView') {
                const pinView = document.getElementById('pinView');
                pinView.classList.add('show');
            }
        }
    }
  </script>
<?php endif; ?>
</body>
</html>