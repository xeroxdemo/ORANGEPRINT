<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

$jobCode = $_GET['job'] ?? null;
if (!$jobCode) die("Invalid Job");

$stmt = db()->prepare("
    SELECT j.id, j.pin, j.amount, j.state, j.created_at, j.qr_type, 
           c.name as customer_name, c.phone as customer_phone 
    FROM print_jobs j 
    LEFT JOIN customers c ON j.customer_id = c.id 
    WHERE j.job_code = ? LIMIT 1
");
$stmt->execute([$jobCode]);
$job = $stmt->fetch();
if (!$job) die("Job not found");

$createdTime = strtotime($job['created_at']);
$qrType = $job['qr_type'] ?? 'dynamic';

if ($qrType === 'dynamic') {
    $safeZoneEnd = date('h:i A', $createdTime + (1 * 60));
    $redZoneEnd  = date('h:i A', $createdTime + (15 * 60));
} else {
    $safeZoneEnd = date('h:i A', $createdTime + (15 * 60));
    $redZoneEnd  = date('h:i A', $createdTime + (60 * 60));
}
$printDate = date('d M Y, h:i A', $createdTime);
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Receipt — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
<style>
    @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;800&display=swap');

    :root {
        --orange: #ff7a1a;
        --dark-bg: #0b0b0f;
    }

    body {
        margin: 0;
        font-family: 'Poppins', sans-serif;
        background-color: #222;
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        min-height: 100vh;
        padding: 20px;
    }

    /* DARK RECEIPT CARD */
    .receipt-card {
        background-color: var(--dark-bg);
        width: 100%;
        max-width: 450px;
        border-radius: 24px;
        padding: 40px 30px;
        box-shadow: 0 20px 50px rgba(0,0,0,0.5);
        position: relative;
        overflow: hidden;
        color: #f5f5f5;
        border: 2px solid var(--orange);
    }

    /* WATERMARK LAYER (LOGO.PNG with 30% opacity) */
    .watermark-layer {
        position: absolute;
        top: 0; left: 0; right: 0; bottom: 0;
        display: flex;
        align-items: center;
        justify-content: center;
        z-index: 0;
    }
    .watermark-layer img {
        width: 70%;
        opacity: 0.3; /* 30% Transparency */
        mix-blend-mode: multiply; /* Removes white background */
    }

    /* CONTENT LAYER */
    .content-layer {
        position: relative;
        z-index: 1;
    }

    /* HEADER */
    .header { display: flex; align-items: center; gap: 15px; border-bottom: 2px dashed #333; padding-bottom: 20px; margin-bottom: 25px; }
    .header img { height: 60px; }
    .header h1 { margin: 0; font-size: 24px; font-weight: 800; letter-spacing: 1px; color: #fff; }
    .header h1 span { color: var(--orange); }

    .title { text-align: center; font-size: 18px; color: var(--orange); font-weight: 600; margin-bottom: 25px; text-transform: uppercase; letter-spacing: 2px; }

    .details-row { display: flex; justify-content: space-between; margin-bottom: 12px; font-size: 14px; border-bottom: 1px solid #2a2a36; padding-bottom: 8px; }
    .details-row span { color: #9aa0a6; }
    .details-row strong { color: #fff; text-align: right; max-width: 60%; word-break: break-word; }

    .pin-box { background: rgba(255,122,26,0.1); border: 2px dashed var(--orange); border-radius: 16px; padding: 20px; text-align: center; margin: 25px 0; }
    .pin-box p { margin: 0 0 10px; font-size: 12px; color: #9aa0a6; text-transform: uppercase; letter-spacing: 1px; }
    .pin-box h2 { margin: 0; font-size: 38px; color: var(--orange); letter-spacing: 8px; font-weight: 800; }

    .time-grid { display: flex; gap: 10px; margin-bottom: 30px; }
    .time-box { flex: 1; padding: 12px; border-radius: 12px; text-align: center; font-size: 12px; }
    .time-box.safe { background: rgba(74,222,128,0.1); border: 1px solid rgba(74,222,128,0.3); }
    .time-box.safe strong { color: #4ade80; font-size: 14px; display: block; margin-bottom: 4px; }
    .time-box.red { background: rgba(248,113,113,0.1); border: 1px solid rgba(248,113,113,0.3); }
    .time-box.red strong { color: #f87171; font-size: 14px; display: block; margin-bottom: 4px; }

    .footer { text-align: center; margin-top: 10px; }
    .footer p { margin: 5px 0; font-size: 11px; color: #9aa0a6; }
    .footer a { color: var(--orange); text-decoration: none; font-weight: bold; }

    /* ACTIONS */
    .actions { margin-top: 30px; display: flex; gap: 10px; width: 100%; max-width: 450px; }
    .btn { flex: 1; padding: 14px; border-radius: 10px; border: none; font-weight: 600; font-size: 14px; cursor: pointer; text-align: center; text-decoration: none; transition: 0.3s; }
    .btn-download { background: var(--orange); color: #0b0b0f; }
    .btn-download:hover { filter: brightness(1.1); }
    .btn-close { background: transparent; border: 1px solid #555; color: #fff; }
    .btn-close:hover { background: #444; }

    @media print {
        body { background: #fff; padding: 0; }
        .receipt-card { box-shadow: none; border: none; width: 100%; max-width: 100%; }
        .actions { display: none; }
    }
</style>
</head>
<body>

    <div class="receipt-card" id="receiptCard">
        
        <!-- Background Watermark (Logo.png at 30% opacity) -->
        <div class="watermark-layer">
            <img src="/orange_photocopy/assets/logo.png" alt="Watermark">
        </div>

        <div class="content-layer">
            
            <div class="header">
                <img src="/orange_photocopy/assets/main_logo.png" alt="Logo" onerror="this.style.display='none';">
                <h1><span>ORANGE</span>//PRINT</h1>
            </div>

            <div class="title">Payment Receipt</div>

            <div class="details-row"><span>Customer Name</span><strong><?= e($job['customer_name'] ?: 'Guest') ?></strong></div>
            <div class="details-row"><span>Mobile Number</span><strong><?= e($job['customer_phone']) ?></strong></div>
            <div class="details-row"><span>Job Code</span><strong><?= e($jobCode) ?></strong></div>
            <div class="details-row"><span>Date & Time</span><strong><?= e($printDate) ?></strong></div>
            <div class="details-row"><span>Status</span><strong style="color: #4ade80;">PAID / QUEUED</strong></div>
            <div class="details-row"><span>Total Amount</span><strong>₹<?= number_format($job['amount'], 2) ?></strong></div>

            <div class="pin-box">
                <p>Your 6-Digit Print Code</p>
                <h2><?= e($job['pin']) ?></h2>
            </div>

            <div class="time-grid">
                <div class="time-box safe">
                    <strong>SAFE ZONE</strong>
                    Until <?= e($safeZoneEnd) ?>
                </div>
                <div class="time-box red">
                    <strong>RED ZONE</strong>
                    Expires at <?= e($redZoneEnd) ?>
                </div>
            </div>

            <div class="footer">
                <p><strong>Support:</strong> help@orange-print.com</p>
                <p><strong>Website:</strong> <a href="<?= BASE_URL ?>"><?= BASE_URL ?></a></p>
                <p style="margin-top: 15px; color: var(--orange); font-weight: bold;">Thank you for using ORANGE//PRINT!</p>
                <p style="font-size: 10px;">Please keep this receipt for future reference.</p>
            </div>

        </div>
    </div>

    <div class="actions">
        <button class="btn btn-download" onclick="downloadReceipt()">📥 Download Receipt</button>
        <a href="/orange_photocopy/public/success.php?job=<?= e($jobCode) ?>" class="btn btn-close">Back</a>
    </div>

    <script>
        function downloadReceipt() {
            const receipt = document.getElementById('receiptCard');
            html2canvas(receipt, {
                scale: 2,
                backgroundColor: '#0b0b0f',
                useCORS: true
            }).then(canvas => {
                const link = document.createElement('a');
                link.download = 'OrangePrint_Receipt_<?= e($jobCode) ?>.png';
                link.href = canvas.toDataURL('image/png');
                link.click();
            });
        }
    </script>
</body>
</html>