<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

if (empty($_SESSION['customer_id'])) {
    redirect('/orange_photocopy/public/upload.php');
}

$opts = [
    'copies' => 1, 'print_side' => 'single', 'orientation' => 'auto',
    'page_range' => 'all', 'pages_to_print' => 1, 'amount' => 0, 'pricing_id' => 0
];

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['amount'])) {
    $opts = [
        'copies' => (int)$_POST['copies'],
        'print_side' => $_POST['print_side'],
        'orientation' => $_POST['orientation'],
        'page_range' => $_POST['page_range'],
        'pages_to_print' => (int)$_POST['pages_to_print'],
        'amount' => (float)$_POST['amount'],
        'pricing_id' => (int)$_POST['pricing_id'],
    ];
    $_SESSION['active_document_id'] = (int)$_POST['active_document_id'];
} else {
    flash('error', 'Please complete your order first.');
    redirect('/orange_photocopy/public/confirm.php');
}

$errorMsg = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    
    try {
        db()->beginTransaction();

        $stmt = db()->query("SELECT id FROM machines WHERE enabled = 1 LIMIT 1");
        $machine = $stmt->fetch();
        if (!$machine) throw new Exception("No active machine found.");

        $jobCode = 'OPJ-' . date('Ymd') . '-' . strtoupper(bin2hex(random_bytes(2)));
        $jobPin = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);
        $qrType = $_SESSION['qr_type'] ?? 'dynamic';

        $stmt = db()->prepare("
            INSERT INTO print_jobs 
            (job_code, pin, customer_id, machine_id, document_id, pricing_id, paper_size, print_mode, print_side, orientation, copies, page_range, qr_type, pages_to_print, amount, state, customer_confirmed_at) 
            VALUES (?, ?, ?, ?, ?, ?, 'A4', 'bw', ?, ?, ?, ?, ?, ?, ?, 'queued', NOW())
        ");
        $stmt->execute([
            $jobCode, $jobPin, $_SESSION['customer_id'], $machine['id'],
            $_SESSION['active_document_id'], $opts['pricing_id'], $opts['print_side'],
            $opts['orientation'], $opts['copies'], $opts['page_range'], $qrType,
            $opts['pages_to_print'], $opts['amount']
        ]);
        
        $jobId = db()->lastInsertId();

        $stmt = db()->prepare("INSERT INTO payments (job_id, provider, amount, status, verification_method, paid_at) VALUES (?, 'demo', ?, 'paid', 'demo', NOW())");
        $stmt->execute([$jobId, $opts['amount']]);

        db()->commit();

        unset($_SESSION['print_options'], $_SESSION['active_document_id'], $_SESSION['active_page_count']);

        // Redirect to success page
        redirect('/orange_photocopy/public/success.php?job=' . urlencode($jobCode));

    } catch (Throwable $e) {
        db()->rollBack();
        $errorMsg = "Payment failed. Error: " . $e->getMessage();
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Payment — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font-family: system-ui, sans-serif; background:#0b0b0f; color:#f5f5f5; min-height:100vh; display:flex; align-items:center; justify-content:center; padding:20px; }
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:20px; padding:30px; max-width:400px; width:100%; text-align:center; box-shadow:0 20px 60px rgba(0,0,0,.5); }
  .logo-header { display: flex; align-items: center; justify-content: center; gap: 10px; margin-bottom: 20px; }
  .logo-header img { height: 50px; }
  .logo-header h1 { font-size:22px; margin:0; }
  .logo-header h1 span { color:#ff7a1a; }
  .amount { font-size: 36px; font-weight: bold; color: #fff; margin: 20px 0; }
  .demo-tag { background: rgba(255,122,26,0.1); color: #ff7a1a; padding: 8px 16px; border-radius: 20px; display: inline-block; font-size: 12px; margin-bottom: 20px; border: 1px solid rgba(255,122,26,0.3); }
  .btn { width:100%; padding:14px; border-radius:12px; border:none; background:#ff7a1a; color:#0b0b0f; font-weight:bold; font-size:16px; cursor:pointer; margin-top:10px; box-sizing:border-box; }
  .btn:hover { filter:brightness(1.1); }
  .btn:disabled { background:#555; color:#999; cursor:not-allowed; }
  .error { background:rgba(248,113,113,.1); border:1px solid rgba(248,113,113,.35); color:#fca5a5; padding:14px; border-radius:12px; font-size:14px; margin-bottom:20px; text-align: left; }
</style>
</head>
<body>
  <div class="card">
    <div class="logo-header">
        <img src="/orange_photocopy/assets/main_logo.png" alt="Logo" onerror="this.style.display='none';">
        <h1><span>ORANGE</span>//PRINT</h1>
    </div>
    <div class="demo-tag">💳 DEMO PAYMENT MODE</div>
    <p style="color:#9aa0a6; font-size:14px;">Amount to pay:</p>
    <div class="amount">₹<?= number_format($opts['amount'], 2) ?></div>
    <?php if ($errorMsg): ?><div class="error"><?= e($errorMsg) ?></div><?php endif; ?>
    <form method="post" id="payForm">
      <?= csrf_field() ?>
      <input type="hidden" name="copies" value="<?= (int)$opts['copies'] ?>">
      <input type="hidden" name="print_side" value="<?= e($opts['print_side']) ?>">
      <input type="hidden" name="orientation" value="<?= e($opts['orientation']) ?>">
      <input type="hidden" name="page_range" value="<?= e($opts['page_range']) ?>">
      <input type="hidden" name="pages_to_print" value="<?= (int)$opts['pages_to_print'] ?>">
      <input type="hidden" name="amount" value="<?= e($opts['amount']) ?>">
      <input type="hidden" name="pricing_id" value="<?= (int)$opts['pricing_id'] ?>">
      <input type="hidden" name="active_document_id" value="<?= (int)$_SESSION['active_document_id'] ?>">
      <button type="submit" class="btn" id="payBtn">Simulate Successful Payment</button>
    </form>
  </div>
  <script>
    document.getElementById('payForm').onsubmit = function() {
      const btn = document.getElementById('payBtn');
      btn.disabled = true;
      btn.innerText = "Processing...";
    };
  </script>
</body>
</html>