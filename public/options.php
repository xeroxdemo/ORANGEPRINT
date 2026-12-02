<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

if (empty($_SESSION['customer_id']) || empty($_SESSION['active_document_id'])) {
    redirect('/orange_photocopy/public/upload.php');
}

$docId = $_SESSION['active_document_id'];
$stmt = db()->prepare("SELECT id, original_name, page_count, size_bytes FROM documents WHERE id = ?");
$stmt->execute([$docId]);
$doc = $stmt->fetch();

if (!$doc) {
    flash('error', 'Document not found. Please upload again.');
    redirect('/orange_photocopy/public/upload.php');
}

$stmt = db()->prepare("SELECT * FROM pricing_versions WHERE active = 1 ORDER BY id DESC LIMIT 1");
$stmt->execute();
$pricing = $stmt->fetch();

$errorMsg = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    
    $copies = (int)($_POST['copies'] ?? 1);
    $printSide = $_POST['print_side'] ?? 'single';
    $orientation = $_POST['orientation'] ?? 'auto';
    $pageRange = trim($_POST['page_range'] ?? 'all');
    
    if ($copies < 1 || $copies > 50) {
        $errorMsg = "Copies must be between 1 and 50.";
    } else {
        $totalDocPages = (int)$doc['page_count'];
        $pagesToPrint = $totalDocPages;
        
        if (strtolower($pageRange) !== 'all' && !empty($pageRange)) {
            $pagesToPrint = 0;
            $parts = explode(',', $pageRange);
            foreach ($parts as $part) {
                $part = trim($part);
                if (strpos($part, '-') !== false) {
                    list($start, $end) = explode('-', $part);
                    $start = (int)$start; $end = (int)$end;
                    if ($start < 1 || $end > $totalDocPages || $start > $end) {
                        $errorMsg = "Invalid range '$part'. Your PDF only has $totalDocPages pages.";
                        break;
                    }
                    $pagesToPrint += ($end - $start + 1);
                } else {
                    $pageNum = (int)$part;
                    if ($pageNum < 1 || $pageNum > $totalDocPages) {
                        $errorMsg = "Page $pageNum does not exist. Your PDF only has $totalDocPages pages.";
                        break;
                    }
                    $pagesToPrint += 1;
                }
            }
        }

        if (!$errorMsg) {
            $priceSingle = (float)$pricing['bw_a4_per_page'];
            $priceDuplex = (float)$pricing['bw_a4_duplex_per_page'];
            
            $costPerCopy = 0;
            if ($printSide === 'single') {
                $costPerCopy = $pagesToPrint * $priceSingle;
            } else {
                $pairs = floor($pagesToPrint / 2);
                $oddPages = $pagesToPrint % 2;
                $costPerCopy = ($pairs * $priceDuplex) + ($oddPages * $priceSingle);
            }

            $totalAmount = $costPerCopy * $copies;

            $optionsData = [
                'copies' => $copies,
                'print_side' => $printSide,
                'orientation' => $orientation,
                'page_range' => $pageRange,
                'pages_to_print' => $pagesToPrint,
                'amount' => $totalAmount,
                'pricing_id' => $pricing['id']
            ];

            // SAVE IN DATABASE
            $stmt = db()->prepare("UPDATE documents SET print_options = ? WHERE id = ?");
            $stmt->execute([json_encode($optionsData), $docId]);

            redirect('/orange_photocopy/public/confirm.php');
        }
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Print Options — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font-family: system-ui, sans-serif; background:#0b0b0f; color:#f5f5f5; min-height:100vh; display:flex; align-items:center; justify-content:center; padding:20px; }
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:20px; padding:30px; max-width:420px; width:100%; box-shadow:0 20px 60px rgba(0,0,0,.5); }
  .logo-header { display: flex; align-items: center; justify-content: center; gap: 10px; margin-bottom: 20px; }
  .logo-header img { height: 50px; width: auto; }
  .logo-header h1 { font-size:20px; margin:0; letter-spacing:.5px; }
  .logo-header h1 span { color:#ff7a1a; }
  .doc-info { background:#0f0f15; border-radius:12px; padding:15px; margin-bottom:20px; font-size:14px; }
  .doc-info div { display:flex; justify-content:space-between; margin-bottom:8px; }
  .doc-info div:last-child { margin-bottom:0; }
  .doc-info span { color:#9aa0a6; }
  .doc-info strong { color:#f5f5f5; }
  label { display:block; font-size:13px; color:#c0c4cc; margin-bottom:6px; margin-top:14px; }
  input[type="number"], input[type="text"] { width:100%; padding:12px; border-radius:10px; border:1px solid #2a2a36; background:#0f0f15; color:#fff; font-size:15px; box-sizing:border-box; }
  input:focus { outline:none; border-color:#ff7a1a; }
  .hint { font-size:11px; color:#6b7280; margin-top:4px; display:block; }
  .radio-group { display:flex; gap:8px; margin-bottom:10px; flex-wrap:wrap; }
  .radio-btn { flex:1; min-width:60px; border:1px solid #2a2a36; border-radius:10px; padding:12px; text-align:center; cursor:pointer; background:#0f0f15; font-size:13px; font-weight:bold; color:#9aa0a6; transition:0.2s; }
  .radio-btn input { display:none; }
  .radio-btn.active { border-color:#ff7a1a; background:rgba(255,122,26,0.1); color:#ff7a1a; }
  .btn { width:100%; padding:14px; border-radius:12px; border:none; background:#ff7a1a; color:#0b0b0f; font-weight:bold; font-size:16px; cursor:pointer; margin-top:20px; }
  .btn:hover { filter:brightness(1.1); }
  .error { background:rgba(248,113,113,.1); border:1px solid rgba(248,113,113,.35); color:#fca5a5; padding:14px; border-radius:12px; font-size:14px; margin-bottom:20px; }
</style>
</head>
<body>
  <div class="card">
    <div class="logo-header">
        <img src="/orange_photocopy/assets/main_logo.png" alt="Logo" onerror="this.style.display='none';">
        <h1><span>ORANGE</span>//PRINT</h1>
    </div>
    
    <div class="doc-info">
      <div><span>File</span><strong style="max-width:160px; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;"><?= e($doc['original_name']) ?></strong></div>
      <div><span>Total Pages</span><strong><?= (int)$doc['page_count'] ?></strong></div>
      <div><span>Rates</span><strong>Single ₹<?= number_format($pricing['bw_a4_per_page'], 2) ?> | Duplex ₹<?= number_format($pricing['bw_a4_duplex_per_page'], 2) ?></strong></div>
    </div>

    <?php if ($errorMsg): ?><div class="error"><?= e($errorMsg) ?></div><?php endif; ?>

    <form method="post">
      <?= csrf_field() ?>
      
      <label>Orientation</label>
      <div class="radio-group">
        <label class="radio-btn active" onclick="setActive(this)"><input type="radio" name="orientation" value="auto" checked> Auto</label>
        <label class="radio-btn" onclick="setActive(this)"><input type="radio" name="orientation" value="portrait"> Portrait</label>
        <label class="radio-btn" onclick="setActive(this)"><input type="radio" name="orientation" value="landscape"> Landscape</label>
      </div>

      <label>Print Side</label>
      <div class="radio-group">
        <label class="radio-btn active" onclick="setActive(this)"><input type="radio" name="print_side" value="single" checked> Front Only</label>
        <label class="radio-btn" onclick="setActive(this)"><input type="radio" name="print_side" value="double"> Front & Back</label>
      </div>

      <label for="copies">Number of Copies</label>
      <input type="number" id="copies" name="copies" min="1" max="50" value="1" required>
      
      <label for="page_range">Page Range</label>
      <input type="text" id="page_range" name="page_range" placeholder="e.g. all, 1-3, 5">
      <span class="hint">Leave blank to print all pages. Max: <?= (int)$doc['page_count'] ?>.</span>

      <button type="submit" class="btn">Calculate & Continue</button>
    </form>
  </div>

  <script>
    function setActive(element) {
      const group = element.parentElement;
      group.querySelectorAll('.radio-btn').forEach(btn => btn.classList.remove('active'));
      element.classList.add('active');
    }
  </script>
</body>
</html>