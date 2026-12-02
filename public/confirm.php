<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

if (empty($_SESSION['customer_id']) || empty($_SESSION['active_document_id'])) {
    redirect('/orange_photocopy/public/upload.php');
}

$docId = $_SESSION['active_document_id'];
$stmt = db()->prepare("SELECT original_name, page_count, print_options FROM documents WHERE id = ?");
$stmt->execute([$docId]);
$doc = $stmt->fetch();

if (!$doc || empty($doc['print_options'])) {
    flash('error', 'Print options not found. Please try again.');
    redirect('/orange_photocopy/public/options.php');
}

$opts = json_decode($doc['print_options'], true);
if (!$opts) {
    flash('error', 'Invalid print options data.');
    redirect('/orange_photocopy/public/options.php');
}

$sideText = ($opts['print_side'] === 'double') ? 'Front & Back' : 'Front Only';
$orientText = ucfirst($opts['orientation'] ?? 'Auto');
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Confirm Order — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font-family: system-ui, sans-serif; background:#0b0b0f; color:#f5f5f5; min-height:100vh; display:flex; align-items:center; justify-content:center; padding:20px; }
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:20px; padding:30px; max-width:400px; width:100%; text-align:center; box-shadow:0 20px 60px rgba(0,0,0,.5); }
  .logo-header { display: flex; align-items: center; justify-content: center; gap: 10px; margin-bottom: 20px; }
  .logo-header img { height: 50px; }
  .logo-header h1 { font-size:20px; margin:0; }
  .logo-header h1 span { color:#ff7a1a; }
  .stat { margin: 20px 0; padding: 15px; background: #0f0f15; border-radius: 12px; text-align: left; }
  .stat div { display: flex; justify-content: space-between; margin-bottom: 10px; font-size: 14px; }
  .stat div:last-child { margin-bottom: 0; }
  .stat span { color: #9aa0a6; }
  .stat strong { color: #ff7a1a; }
  .total { font-size: 22px; font-weight: bold; color: #ff7a1a; margin-top: 20px; padding-top: 15px; border-top: 1px dashed #2a2a36; }
  .btn { width:100%; padding:14px; border-radius:12px; border:none; background:#ff7a1a; color:#0b0b0f; font-weight:bold; font-size:16px; cursor:pointer; margin-top:20px; text-decoration:none; display:inline-block; box-sizing:border-box; }
  .btn:hover { filter:brightness(1.1); }
  .btn-outline { background:transparent; color:#9aa0a6; border:1px solid #2a2a36; margin-top:10px; }
</style>
</head>
<body>
  <div class="card">
    <div class="logo-header">
        <img src="/orange_photocopy/assets/main_logo.png" alt="Logo" onerror="this.style.display='none';">
        <h1><span>ORANGE</span>//PRINT</h1>
    </div>
    
    <p style="color:#86efac;">✅ Review your order</p>
    
    <div class="stat">
      <div><span>Document</span><strong style="max-width:150px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;"><?= e($doc['original_name']) ?></strong></div>
      <div><span>Pages to Print</span><strong><?= (int)$opts['pages_to_print'] ?></strong></div>
      <div><span>Copies</span><strong><?= (int)$opts['copies'] ?></strong></div>
      <div><span>Print Side</span><strong><?= e($sideText) ?></strong></div>
      <div><span>Orientation</span><strong><?= e($orientText) ?></strong></div>
    </div>

    <div class="total">Total Amount: ₹<?= number_format($opts['amount'], 2) ?></div>

    <!-- PROCEED TO PAY FORM -->
    <form action="/orange_photocopy/public/pay.php" method="post" style="display:block;">
      <?= csrf_field() ?>
      <input type="hidden" name="copies" value="<?= (int)$opts['copies'] ?>">
      <input type="hidden" name="print_side" value="<?= e($opts['print_side']) ?>">
      <input type="hidden" name="orientation" value="<?= e($opts['orientation'] ?? 'auto') ?>">
      <input type="hidden" name="page_range" value="<?= e($opts['page_range']) ?>">
      <input type="hidden" name="pages_to_print" value="<?= (int)$opts['pages_to_print'] ?>">
      <input type="hidden" name="amount" value="<?= e($opts['amount']) ?>">
      <input type="hidden" name="pricing_id" value="<?= (int)$opts['pricing_id'] ?>">
      <input type="hidden" name="active_document_id" value="<?= (int)$_SESSION['active_document_id'] ?>">
      
      <button type="submit" class="btn">Proceed to Pay</button>
    </form>
    <a href="/orange_photocopy/public/options.php" class="btn btn-outline">Go Back</a>
  </div>
</body>
</html>