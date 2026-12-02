<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

// 1. AJAX Background Check for Login Status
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

// 2. Machine Setup
$machine = db()->query("SELECT id, machine_code, name FROM machines WHERE enabled = 1 LIMIT 1")->fetch();
if (!$machine) die("No machine registered.");

// 3. Auto Unlock Stuck Jobs
db()->prepare("UPDATE print_jobs SET state = 'failed' WHERE machine_id = ? AND state = 'printing' AND updated_at < NOW() - INTERVAL 5 MINUTE")->execute([$machine['id']]);
$stmt = db()->prepare("SELECT id FROM print_jobs WHERE machine_id = ? AND state = 'printing' LIMIT 1");
$stmt->execute([$machine['id']]);
$isPrinting = $stmt->fetch() ? true : false;

// 4. Generate QR
$qrToken = '';
$qrImageUrl = '';
if (!$isPrinting) {
    if (isset($_SESSION['kiosk_qr_raw'], $_SESSION['kiosk_qr_expires']) && $_SESSION['kiosk_qr_expires'] > time()) {
        $qrToken = $_SESSION['kiosk_qr_raw'];
    } else {
        $qrToken = bin2hex(random_bytes(32));
        $tokenHash = hash('sha256', $qrToken);
        $expiresAt = date('Y-m-d H:i:s', time() + 180);
        db()->prepare('INSERT INTO qr_sessions (machine_id, token_hash, expires_at) VALUES (?, ?, ?)')->execute([$machine['id'], $tokenHash, $expiresAt]);
        $_SESSION['kiosk_qr_raw'] = $qrToken;
        $_SESSION['kiosk_qr_expires'] = time() + 180;
    }
    $customerUrl = BASE_URL . '/public/portal.php?qr=' . urlencode($qrToken);
    $qrImageUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=400x400&data=' . urlencode($customerUrl);
}

// 5. Handle POST actions
$message = null;
$messageType = 'error';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $action = $_POST['action'] ?? '';

    if ($action === 'check_phone') {
        $phone = trim($_POST['phone'] ?? '');
        if (!preg_match('/^[6-9]\d{9}$/', $phone)) {
            $message = "Invalid phone number.";
        } else {
            $stmt = db()->prepare("SELECT id, name FROM customers WHERE phone = ? LIMIT 1");
            $stmt->execute([$phone]);
            $customer = $stmt->fetch();
            if ($customer) {
                $stmt = db()->prepare("SELECT COUNT(*) as c FROM print_jobs WHERE customer_id = ? AND state IN ('queued', 'failed')");
                $stmt->execute([$customer['id']]);
                if ($stmt->fetch()['c'] > 0) {
                    $_SESSION['kiosk_customer_name'] = $customer['name'] ?: 'Customer';
                    // Here you would typically redirect or show a job list
                    $message = "Found pending jobs for " . htmlspecialchars($phone) . ". Please use the Print Code to proceed.";
                    $messageType = 'success';
                } else {
                    $message = "No pending or failed jobs found.";
                }
            } else {
                $message = "Phone number not found.";
            }
        }
    } elseif ($action === 'verify_pin') {
        $pin = trim($_POST['pin'] ?? '');
        if (strlen($pin) !== 6 || !is_numeric($pin)) {
            $message = "Invalid code. Please enter 6 digits.";
        } else {
            $stmt = db()->prepare("SELECT j.id, j.job_code, j.amount, j.state, j.retry_count, d.original_name FROM print_jobs j LEFT JOIN documents d ON j.document_id = d.id WHERE j.pin = ? AND j.state IN ('queued', 'failed') LIMIT 1");
            $stmt->execute([$pin]);
            $job = $stmt->fetch();
            if ($job) {
                if ($job['state'] === 'failed' && $job['retry_count'] >= 1) {
                    $message = "Max retry limit reached. Contact operator.";
                } else {
                    // In a real app, you'd show job details and a "Print" button here
                    // For simplicity, we'll just trigger the print immediately
                    $newRetry = $job['retry_count'] + ($job['state'] === 'failed' ? 1 : 0);
                    db()->prepare("UPDATE print_jobs SET state = 'printing', retry_count = ? WHERE id = ?")->execute([$newRetry, $job['id']]);
                    $message = "Success! Sending to printer...";
                    $messageType = 'success';
                    // Redirect to a print status page or show a spinner
                }
            } else {
                $message = "Invalid code or job already completed.";
            }
        }
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Kiosk — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">

<!-- Auto-refresh every 3 seconds -->
<?php if (!$isPrinting): ?>
<meta http-equiv="refresh" content="3;url=/orange_photocopy/public/index.php">
<?php endif; ?>

<style>
  :root { color-scheme: dark; --orange: #ff7a1a; --dark-bg: #0b0b0f; --card-bg: #15151c; --border: #2a2a36; }
  body { margin:0; font-family: system-ui, sans-serif; background: radial-gradient(circle at 50% 0%, rgba(255,122,26,0.12) 0%, var(--dark-bg) 60%); color:#f5f5f5; min-height:100vh; display:flex; flex-direction:column; padding:20px; }
  
  .header { display: flex; align-items: center; justify-content: space-between; padding: 10px 0 20px; border-bottom: 1px solid var(--border); margin-bottom: 30px; }
  .header-left { display: flex; align-items: center; gap: 15px; }
  .header-left img { height: 50px; }
  .header-left h1 { font-size: 24px; margin:0; letter-spacing:1px; font-weight:800; }
  .header-left h1 span { color: var(--orange); }
  .header-right { font-size: 13px; color: #9aa0a6; text-align: right; }

  .main-layout { display: flex; gap: 30px; flex: 1; }
  .column-left { flex: 1; background: var(--card-bg); border: 1px solid var(--border); border-radius: 20px; padding: 30px; text-align: center; display: flex; flex-direction: column; align-items: center; justify-content: center; }
  .column-left h2 { font-size: 22px; margin: 0 0 20px; color: var(--orange); }
  .column-right { flex: 1; display: flex; flex-direction: column; gap: 20px; }
  
  .action-card { background: var(--card-bg); border: 1px solid var(--border); border-radius: 16px; padding: 25px; }
  .action-card h3 { font-size: 16px; margin: 0 0 15px; color: #fff; }
  .action-card p { font-size: 13px; color: #9aa0a6; margin-bottom: 15px; }

  .qr-wrapper { position: relative; display: inline-block; margin-bottom: 20px; }
  .qr-wrapper::after { content: ''; position: absolute; bottom: -15px; left: 10%; width: 80%; height: 20px; background: rgba(255,122,26,0.4); filter: blur(20px); z-index: 0; border-radius: 50%; }
  .qr-container { position: relative; display: inline-block; background: #fff; padding: 15px; border-radius: 20px; box-shadow: 0 15px 35px rgba(0,0,0,0.4); width: 200px; height: 200px; z-index: 1; border: 2px solid rgba(255,122,26,0.5); }
  .qr-img { display: block; width: 100%; height: 100%; border-radius: 10px; }
  .qr-logo { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); width: 70px; height: 70px; display: flex; align-items: center; justify-content: center; z-index: 999; }
  .qr-logo img { width: 100%; height: 100%; object-fit: contain; filter: drop-shadow(0px 4px 6px rgba(0,0,0,0.3)); }

  .input-box { width: 100%; padding: 14px; font-size: 18px; text-align: center; letter-spacing: 3px; border-radius: 10px; border: 1px solid var(--border); background: #0f0f15; color: #fff; margin-bottom: 12px; box-sizing: border-box; transition: 0.3s; }
  .input-box:focus { outline: none; border-color: var(--orange); box-shadow: 0 0 15px rgba(255,122,26,0.2); }
  
  .btn { width: 100%; padding: 14px; border-radius: 10px; border: none; background: var(--orange); color: #0b0b0f; font-weight: 800; font-size: 15px; cursor: pointer; transition: 0.3s; }
  .btn:hover { filter: brightness(1.1); box-shadow: 0 5px 20px rgba(255,122,26,0.4); }
  .btn-outline { background: transparent; border: 1px solid var(--border); color: #9aa0a6; }
  .btn-outline:hover { background: #2a2a36; color: #fff; }

  .message { padding: 12px; border-radius: 10px; font-size: 13px; text-align: center; margin-bottom: 15px; }
  .message.error { background: rgba(248,113,113,.1); color: #fca5a5; border: 1px solid rgba(248,113,113,.3); }
  .message.success { background: rgba(74,222,128,.1); color: #86efac; border: 1px solid rgba(74,222,128,.3); }
  
  .footer { text-align: center; font-size: 12px; color: #6b7280; padding-top: 20px; border-top: 1px solid var(--border); margin-top: 30px; }

  .locked-screen { display: flex; flex-direction: column; align-items: center; justify-content: center; flex: 1; text-align: center; padding: 50px 20px; }
  .locked-screen h2 { color: var(--orange); font-size: 30px; margin: 20px 0; }
  .locked-screen p { color: #9aa0a6; font-size: 16px; }
  .orange-spinner { width: 100px; height: 100px; border-radius: 50%; background: var(--orange); position: relative; animation: pulse 2s infinite; }
  .orange-spinner::after { content: ''; position: absolute; top: 0; left: 0; width: 100%; height: 100%; border-radius: 50%; border: 6px solid #15151c; border-top-color: transparent; animation: spin 1s linear infinite; box-sizing: border-box; }
  @keyframes spin { 100% { transform: rotate(360deg); } }
  @keyframes pulse { 0% { box-shadow: 0 0 0 0 rgba(255,122,26,0.7); } 70% { box-shadow: 0 0 0 20px rgba(255,122,26,0); } 100% { box-shadow: 0 0 0 0 rgba(255,122,26,0); } }
</style>
</head>
<body>

<?php if ($isPrinting): ?>
  <div class="locked-screen">
    <div class="orange-spinner"></div>
    <h2>Printing in progress...</h2>
    <p>Please wait and collect your document from the tray.</p>
    <p style="font-size:13px; color:#fca5a5; margin-top:20px;">⚠️ Kiosk Locked. Please wait...</p>
  </div>
  <meta http-equiv="refresh" content="8;url=/orange_photocopy/public/index.php">
<?php else: ?>

  <div class="header">
    <div class="header-left">
        <img src="/orange_photocopy/assets/main_logo.png" alt="Logo" onerror="this.style.display='none';">
        <h1><span>ORANGE</span>//PRINT</h1>
    </div>
    <div class="header-right">
        Machine: <?= e($machine['name']) ?><br>
        <?= e($machine['machine_code']) ?>
    </div>
  </div>

  <div class="main-layout">
    
    <!-- LEFT: DYNAMIC QR -->
    <div class="column-left">
      <h2>📱 Scan to Print</h2>
      
      <div class="qr-wrapper">
          <div class="qr-container">
            <img src="<?= e($qrImageUrl) ?>" alt="QR Code" class="qr-img">
            <div class="qr-logo">
                <img src="/orange_photocopy/assets/logo.png" alt="Logo" onerror="this.style.display='none'; this.parentElement.innerHTML='🍊';">
            </div>
          </div>
      </div>
      
      <p style="color:#9aa0a6; font-size:14px;">Open phone camera & scan the code</p>
      
      <a href="/orange_photocopy/public/index.php?reset=1" class="btn btn-outline" style="margin-top:15px;">🔄 Refresh QR Code</a>
    </div>

    <!-- RIGHT: ACTIONS -->
    <div class="column-right">
        
        <!-- 1. Enter Print Code -->
        <div class="action-card">
          <h3>🔢 Enter Print Code</h3>
          <p>Already paid online? Enter your 6-digit code here.</p>
          
          <?php if ($message): ?><div class="message <?= $messageType ?>"><?= e($message) ?></div><?php endif; ?>
          
          <form method="post">
            <?= csrf_field() ?>
            <input type="hidden" name="action" value="verify_pin">
            <input type="text" name="pin" class="input-box" placeholder="------" maxlength="6" required autocomplete="off">
            <button type="submit" class="btn">Verify Code</button>
          </form>
        </div>
        
        <!-- 2. Enter Mobile Number -->
        <div class="action-card">
          <h3>📱 Find My Print</h3>
          <p>Enter your mobile number to find pending jobs.</p>
          
          <form method="post">
            <?= csrf_field() ?>
            <input type="hidden" name="action" value="check_phone">
            <input type="tel" name="phone" class="input-box" placeholder="9876543210" maxlength="10" required>
            <button type="submit" class="btn btn-outline">Find My Print</button>
          </form>
        </div>

        <!-- 3. Static QR Note -->
        <div class="action-card" style="background: rgba(255,255,255,0.02);">
          <h3>🔗 Static QR Users</h3>
          <p>If you scanned the permanent QR on the kiosk body, enter your mobile number above to find your job.</p>
        </div>
        
    </div>
  </div>

  <div class="footer">
    Powered by ORANGE//PRINT &nbsp; | &nbsp; Support: help@orange-print.com
  </div>

  <!-- AJAX Polling -->
  <script>
    let pollCount = 0;
    const pollInterval = setInterval(function() {
        fetch('/orange_photocopy/public/index.php?check_status=1')
            .then(response => response.json())
            .then(data => {
                if (data.status === 'logged_in') {
                    clearInterval(pollInterval);
                    window.location.reload(); 
                }
            })
            .catch(err => console.log(err));
        pollCount++;
        if (pollCount > 90) clearInterval(pollInterval);
    }, 2000);
  </script>

<?php endif; ?>

</body>
</html>