<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/../app/auth.php';

admin_require_login();
$admin = admin_current();

$stmt = db()->query("
    SELECT f.id, f.rating, f.comment, f.created_at,
           c.name as customer_name, c.phone as customer_phone,
           j.job_code
    FROM feedback f
    LEFT JOIN customers c ON f.customer_id = c.id
    LEFT JOIN print_jobs j ON f.job_id = j.id
    ORDER BY f.created_at DESC
");
$feedbacks = $stmt->fetchAll();
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Customer Feedback — ORANGE//PRINT</title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font-family: system-ui, sans-serif; background:#0b0b0f; color:#f5f5f5; padding:24px; }
  .wrap { max-width:900px; margin:0 auto; }
  .header { display:flex; justify-content:space-between; align-items:center; margin-bottom:20px; }
  h1 { margin:0; font-size:22px; }
  h1 span { color:#ff7a1a; }
  a.back { color:#ff7a1a; text-decoration:none; font-size:14px; }
  a.back:hover { text-decoration:underline; }
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:14px; padding:20px; }
  table { width:100%; border-collapse:collapse; font-size:14px; }
  th, td { text-align:left; padding:12px 8px; border-bottom:1px solid #23232f; }
  th { color:#9aa0a6; font-weight:normal; font-size:12px; text-transform:uppercase; }
  .stars { color: #ffd700; font-size: 18px; letter-spacing: 2px; }
  .small { font-size:12px; color:#9aa0a6; }
</style>
</head>
<body>
<div class="wrap">
  <div class="header">
    <h1><span>ORANGE</span>//PRINT — Customer Feedback</h1>
    <a href="/orange_photocopy/admin/dashboard.php" class="back">← Dashboard</a>
  </div>

  <div class="card">
    <table>
      <thead>
        <tr>
          <th>Date</th>
          <th>Customer</th>
          <th>Job Code</th>
          <th>Rating</th>
        </tr>
      </thead>
      <tbody>
        <?php if (empty($feedbacks)): ?>
          <tr><td colspan="4" style="text-align:center; color:#9aa0a6; padding:20px;">No feedback yet.</td></tr>
        <?php else: ?>
          <?php foreach ($feedbacks as $f): ?>
          <tr>
            <td class="small"><?= e(date('d M, H:i', strtotime($f['created_at']))) ?></td>
            <td>
              <strong><?= e($f['customer_name'] ?: 'Guest') ?></strong><br>
              <span class="small"><?= e($f['customer_phone']) ?></span>
            </td>
            <td><strong><?= e($f['job_code']) ?></strong></td>
            <td class="stars">
              <?php 
                $stars = str_repeat('★', (int)$f['rating']);
                $emptyStars = str_repeat('☆', 5 - (int)$f['rating']);
                echo $stars . $emptyStars;
              ?>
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