<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/phpqrcode/qrlib.php';

$token = $_GET['token'] ?? '';
if (empty($token)) die('No token');

$customerUrl = BASE_URL . '/public/portal.php?qr=' . urlencode($token);

// Generate QR
ob_start();
QRcode::png($customerUrl, false, QR_ECLEVEL_H, 10, 2);
$qrData = ob_get_clean();

header('Content-Type: image/png');
echo $qrData;
exit;