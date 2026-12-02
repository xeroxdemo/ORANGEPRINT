<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/../app/auth.php';

admin_require_login();
$admin = admin_current();

// Handle Manual Print Trigger
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action']) && $_POST['action'] === 'force_print') {
    csrf_check();
    $jobId = (int)($_POST['job_id'] ?? 0);
    if ($jobId > 0) {
        // Update state to queued so the agent picks it up
        db()->prepare("UPDATE print_jobs SET state = 'queued' WHERE id = ? AND state IN ('printing', 'failed')")->execute([$jobId]);
        flash('success', 'Job queued for printing. Ensure the Print Agent is running.');
    }
    redirect('/orange_photocopy/admin/jobs.php');
}

$success = flash('success');

$stmt = db()->query("
    SELECT j.id, j.job_code, j.state, j.amount, j.created_at, 
           j.paper_size, j.print_side, j.copies, j.page_range,
           d.original_name,
           c.phone as customer_phone,
           m.machine_code
    FROM print_jobs j
    LEFT JOIN documents d ON j.document_id = d.id
    LEFT JOIN customers c ON j.customer_id = c.id
    LEFT JOIN machines m ON j.machine_id = m.id
    ORDER BY j.created_at DESC
");
$jobs = $stmt->fetchAll();
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Print Jobs — ORANGE//PRINT</title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font-family: system-ui, sans-serif; background:#0b0b0f; color:#f5f5f5; padding:24px; }
  .wrap { max-width:1100px; margin:0 auto; }
  .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; }
  h1 { margin:0; font-size:22px; }
  h1 span { color:#ff7a1a; }
  a.back { color:#ff7a1a; text-decoration:none; font-size:14px; }
  a.back:hover { text-decoration:underline; }
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:14px; padding:20px; }
  .success { background:rgba(74,222,128,.1); border:1px solid rgba(74,222,128,.35); color:#86efac; padding:10px 14px; border-radius:10px; margin-bottom:16px; font-size:13px; }
  table { width:100%; border-collapse:collapse; font-size:14px; }
  th, td { text-align:left; padding:12px 8px; border-bottom:1px solid #23232f; }
  th { color:#9aa0a6; font-weight:normal; font-size:12px; text-transform:uppercase; }
  .status { display:inline-block; padding:4px 8px; border-radius:6px; font-size:12px; background:#333; }
  .status.queued { background:rgba(255,122,26,.15); color:#ff7a1a; }
  .status.printing { background:rgba(59,130,246,.15); color:#60a5fa; }
  .status.completed { background:rgba(74,222,128,.15); color:#86efac; }
  .status.failed { background:rgba(248,113,113,.15); color:#fca5a5; }
  .status.cancelled { background:rgba(156,163,175,.15); color:#9ca3af; }
  .amount { font-weight: bold; color: #fff; }
  .small { font-size:12px; color:#9aa0a6; }
  .btn-sm { padding:6px 10px; border-radius:6px; border:1px solid #ff7a1a; background:transparent; color:#ff7a1a; font-size:12px; cursor:pointer; }
  .btn-sm:hover { background:rgba(255,122,26,0.1); }
</style>
</head>
<body>
<div class="wrap">
  <div class="header">
    <h1><span>ORANGE</span>//PRINT — Print Jobs</h1>
    <a href="/orange_photocopy/admin/dashboard.php" class="back">← Dashboard</a>
  </div>

  <?php if ($success): ?><div class="success"><?= e($success) ?></div><?php endif; ?>

  <div class="card">
    <table>
      <thead>
        <tr>
          <th>Job Code</th>
          <th>Customer</th>
          <th>Document</th>
          <th>Options</th>
          <th>Amount</th>
          <th>Status</th>
          <th>Time</th>
          <th>Action</th>
        </tr>
      </thead>
      <tbody>
        <?php if (empty($jobs)): ?>
          <tr><td colspan="8" style="text-align:center; color:#9aa0a6; padding:20px;">No jobs yet.</td></tr>
        <?php else: ?>
          <?php foreach ($jobs as $j): ?>
          <tr>
            <td><strong><?= e($j['job_code']) ?></strong><br><span class="small"><?= e($j['machine_code']) ?></span></td>
            <td><?= e($j['customer_phone']) ?></td>
            <td><span style="max-width:120px; display:inline-block; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;"><?= e($j['original_name']) ?></span></td>
            <td>
              <?= e($j['paper_size']) ?> / <?= e($j['print_side'] === 'double' ? 'Duplex' : 'Single') ?><br>
              <span class="small"><?= (int)$j['copies'] ?> copies | Pages: <?= e($j['page_range']) ?></span>
            </td>
            <td class="amount">₹<?= number_format($j['amount'], 2) ?></td>
            <td><span class="status <?= e($j['state']) ?>"><?= e(ucfirst($j['state'])) ?></span></td>
            <td class="small"><?= e(date('d M, H:i', strtotime($j['created_at']))) ?></td>
            <td>
              <?php if (in_array($j['state'], ['printing', 'failed'])): ?>
                <form method="post" style="margin:0;">
                  <?= csrf_field() ?>
                  <input type="hidden" name="action" value="force_print">
                  <input type="hidden" name="job_id" value="<?= $j['id'] ?>">
                  <button type="submit" class="btn-sm">Force Print</button>
                </form>
              <?php endif; ?>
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