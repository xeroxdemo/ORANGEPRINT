<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

if (empty($_SESSION['customer_id'])) {
    redirect('/orange_photocopy/public/portal.php');
}

$jobCode = $_GET['job'] ?? null;
if (!$jobCode) {
    redirect('/orange_photocopy/public/upload.php');
}

$stmt = db()->prepare("SELECT id, pin, amount, state, created_at, qr_type FROM print_jobs WHERE job_code = ? LIMIT 1");
$stmt->execute([$jobCode]);
$job = $stmt->fetch();

if (!$job) die("Job not found.");

$createdTime = strtotime($job['created_at']);
$qrType = $job['qr_type'] ?? 'dynamic';

if ($qrType === 'dynamic') {
    $safeZoneEnd = date('H:i', $createdTime + (1 * 60));
    $redZoneEnd  = date('H:i', $createdTime + (15 * 60));
} else {
    $safeZoneEnd = date('H:i', $createdTime + (15 * 60));
    $redZoneEnd  = date('H:i', $createdTime + (60 * 60));
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Print Queued — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; --orange: #ff7a1a; }
  body { margin:0; font-family: system-ui, sans-serif; background:#0b0b0f; color:#f5f5f5; min-height:100vh; display:flex; align-items:center; justify-content:center; padding:20px; }
  .receipt-card { background:#15151c; border:1px solid #2a2a36; border-radius:20px; padding:40px 30px; max-width:400px; width:100%; text-align:center; box-shadow:0 20px 60px rgba(0,0,0,.5); position: relative; overflow: hidden; }
  .receipt-card::after { content: 'ORANGE//PRINT'; position: absolute; bottom: 20px; left: 0; width: 100%; font-size: 40px; font-weight: 900; color: rgba(255,255,255,0.02); transform: rotate(-15deg); pointer-events: none; }
  .logo-header { display: flex; align-items: center; justify-content: center; gap: 10px; margin-bottom: 20px; }
  .logo-header img { height: 50px; }
  .logo-header h1 { font-size:22px; margin:0; }
  .logo-header h1 span { color:var(--orange); }
  .icon { font-size: 60px; margin-bottom: 10px; }
  h2 { color:#86efac; margin-bottom:5px; }
  p { color:#9aa0a6; font-size:14px; margin-bottom:20px; }
  .pin-box { background:#0f0f15; border:2px dashed var(--orange); border-radius:16px; padding:20px; margin:20px 0; }
  .pin-code { font-size:42px; font-weight:bold; color:var(--orange); letter-spacing:8px; font-family:monospace; }
  .receipt-details { text-align: left; background: #0f0f15; padding: 15px; border-radius: 12px; font-size: 13px; margin-bottom:20px; }
  .receipt-details div { display: flex; justify-content: space-between; margin-bottom: 8px; }
  .receipt-details span { color: #9aa0a6; }
  .time-indicator { display:flex; gap:5px; margin-bottom:20px; }
  .time-box { flex:1; padding:10px; border-radius:8px; font-size:11px; text-align:center; }
  .time-box.safe { background: rgba(74,222,128,0.1); border:1px solid rgba(74,222,128,0.3); color:#86efac; }
  .time-box.red { background: rgba(248,113,113,0.1); border:1px solid rgba(248,113,113,0.3); color:#fca5a5; }
  .btn { width:100%; padding:14px; border-radius:12px; border:none; background:var(--orange); color:#0b0b0f; font-weight:bold; font-size:15px; cursor:pointer; margin-top:10px; text-decoration:none; display:inline-block; box-sizing:border-box; }
  .btn:hover { filter:brightness(1.1); }
  .btn-outline { background:transparent; color:#9aa0a6; border:1px solid #2a2a36; }
  @media print {
    body { background: #fff; color: #000; }
    .receipt-card { box-shadow: none; border: 1px solid #ccc; background: #fff; color: #000; }
    .pin-box { border-color: #000; background: #f9f9f9; }
    .pin-code { color: #000; }
    .receipt-details { background: #f9f9f9; }
    .receipt-details strong { color: #000; }
    .btn { display: none; }
  }
</style>
</head>
<body>
  <div class="receipt-card">
    <div class="logo-header">
        <img src="/orange_photocopy/assets/main_logo.png" alt="Logo" onerror="this.style.display='none';">
        <h1><span>ORANGE</span>//PRINT</h1>
    </div>
    <div class="icon">🎉</div>
    <h2>Payment Successful!</h2>
    <p>Thank you for trusting us. Your document is queued.</p>
    
    <div class="pin-box">
      <div style="font-size:12px; color:#9aa0a6; text-transform:uppercase; letter-spacing:1px; margin-bottom:8px;">Your Print Code</div>
      <div class="pin-code"><?= e($job['pin']) ?></div>
    </div>

    <?php if ($qrType === 'dynamic'): ?>
        <div class="time-indicator">
            <div class="time-box safe"><strong>SAFE ZONE (1M)</strong><br>Until <?= e($safeZoneEnd) ?></div>
            <div class="time-box red"><strong>RED ZONE (14M)</strong><br>Expires at <?= e($redZoneEnd) ?></div>
        </div>
    <?php else: ?>
        <div class="time-indicator">
            <div class="time-box safe"><strong>SAFE ZONE (15M)</strong><br>Until <?= e($safeZoneEnd) ?></div>
            <div class="time-box red"><strong>RED ZONE (45M)</strong><br>Expires at <?= e($redZoneEnd) ?></div>
        </div>
    <?php endif; ?>

    <div class="receipt-details">
      <div><span>Job Code</span><strong><?= e($jobCode) ?></strong></div>
      <div><span>Amount Paid</span><strong>₹<?= number_format($job['amount'], 2) ?></strong></div>
      <div><span>Status</span><strong style="color:var(--orange);">Queued</strong></div>
      <div><span>Support</span><strong>help@orange-print.com</strong></div>
    </div>

    <a href="/orange_photocopy/public/receipt.php?job=<?= e($jobCode) ?>" class="btn" style="background:#4ade80; color:#000; text-decoration:none; margin-bottom:10px;">📥 Download Receipt (JPEG)</a>
    <a href="/orange_photocopy/public/upload.php" class="btn btn-outline">Print Another Document</a>
    <a href="/orange_photocopy/public/feedback.php?job=<?= e($jobCode) ?>" class="btn btn-outline">Finish & Exit</a>
  </div>
</body>
</html>