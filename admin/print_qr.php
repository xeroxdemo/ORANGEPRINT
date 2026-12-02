<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/../app/auth.php';

admin_require_login();

$id = (int)($_GET['id'] ?? 0);
if ($id === 0) die("Invalid Machine ID");

// 1. Fetch Machine Details
$stmt = db()->prepare("SELECT machine_code, name, api_token_hash FROM machines WHERE id = ? LIMIT 1");
$stmt->execute([$id]);
$machine = $stmt->fetch();

if (!$machine) die("Machine not found.");

// 2. Generate a new static token for this machine (Update DB)
$rawToken = bin2hex(random_bytes(32));
$tokenHash = hash('sha256', $rawToken);
db()->prepare("UPDATE machines SET api_token_hash = ? WHERE id = ?")->execute([$tokenHash, $id]);

// 3. The URL the QR will point to
$customerUrl = BASE_URL . '/public/portal.php?static_qr=' . urlencode($rawToken);

// 4. Generate the QR image (using API)
$qrImageUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=400x400&data=' . urlencode($customerUrl);
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Print QR — <?= e($machine['name']) ?></title>
<style>
  /* ORANGE//PRINT Premium Sticker Theme */
  :root { 
      color-scheme: dark; 
      --orange: #ff7a1a; 
      --dark-bg: #0f0f13; 
      --card-bg: #1a1a24;
  }
  
  body { 
      margin:0; 
      font-family: system-ui, -apple-system, sans-serif; 
      background: #444; /* Dark grey background to show the sticker edge */
      min-height:100vh; 
      display:flex; 
      flex-direction:column; 
      align-items:center; 
      justify-content:center; 
      padding:40px 20px; 
  }

  /* THE STICKER */
  .sticker {
      background: var(--dark-bg);
      border: 3px solid var(--orange);
      border-radius: 30px;
      padding: 40px 30px;
      max-width: 380px;
      width: 100%;
      box-shadow: 0 20px 50px rgba(0,0,0,0.6), 0 0 40px rgba(255,122,26,0.15);
      text-align: center;
      position: relative;
      overflow: hidden;
  }

  /* Subtle background design */
  .sticker::before {
      content: '';
      position: absolute;
      top: -50px; right: -50px;
      width: 200px; height: 200px;
      background: radial-gradient(circle, rgba(255,122,26,0.1) 0%, transparent 70%);
      border-radius: 50%;
  }

  .logo-header { 
      display: flex; 
      align-items: center; 
      justify-content: center; 
      gap: 12px; 
      margin-bottom: 5px; 
      position: relative; 
      z-index: 2;
  }
  .logo-header img { height: 60px; width: auto; }
  .logo-header h1 { font-size:26px; margin:0; letter-spacing:1px; color:#fff; }
  .logo-header h1 span { color:var(--orange); }

  .machine-name {
      font-size: 14px;
      color: #9aa0a6;
      text-transform: uppercase;
      letter-spacing: 2px;
      margin-bottom: 25px;
      font-weight: bold;
  }
  
  /* QR Container */
  .qr-container { 
      position: relative; 
      display: inline-block; 
      background: #fff; 
      padding: 15px; 
      border-radius: 20px; 
      box-shadow: 0 10px 25px rgba(0,0,0,0.4); 
      margin-bottom: 25px; 
      width: 240px; 
      height: 240px;
      z-index: 2;
  }
  .qr-img { display: block; width: 100%; height: 100%; }
  
  /* The Logo Overlay */
  .qr-logo { 
      position: absolute; 
      top: 50%; 
      left: 50%; 
      transform: translate(-50%, -50%); 
      width: 80px; 
      height: auto; 
      z-index: 99; 
  }

  /* Instructions */
  .instructions { 
      font-size: 18px; 
      font-weight: bold; 
      color: #fff; 
      margin-bottom: 8px; 
      position: relative; 
      z-index: 2;
  }
  .instructions span { color: var(--orange); }
  
  .subtext { 
      font-size: 13px; 
      color: #9aa0a6; 
      margin-bottom: 25px;
      position: relative; 
      z-index: 2;
  }

  .divider {
      height: 1px;
      background: linear-gradient(90deg, transparent, rgba(255,122,26,0.5), transparent);
      margin: 20px 0;
  }

  /* Footer Area */
  .footer {
      font-size: 11px;
      color: #6b7280;
      letter-spacing: 1px;
      position: relative;
      z-index: 2;
  }

  /* Print Button (Hidden when printing) */
  .print-btn { 
      margin-top: 40px;
      padding: 14px 30px; 
      font-size: 16px; 
      font-weight: bold; 
      background: var(--orange); 
      color: #000; 
      border: none; 
      border-radius: 12px; 
      cursor: pointer;
      box-shadow: 0 4px 15px rgba(255,122,26,0.3);
      transition: 0.2s;
  }
  .print-btn:hover { filter: brightness(1.1); transform: translateY(-2px); }

  /* PRINT SETTINGS */
  @media print {
    body { 
        background: #fff; 
        padding: 0; 
        margin: 0; 
        display: block;
    }
    .print-btn { display: none; }
    
    .sticker {
        box-shadow: none;
        border: 4px dashed #ff7a1a; /* Dashed border for cutting */
        margin: 20px auto;
        page-break-inside: avoid;
        background: #0f0f13 !important; 
        -webkit-print-color-adjust: exact; 
        print-color-adjust: exact;
    }
  }
</style>
</head>
<body>

  <!-- THE STICKER DESIGN -->
  <div class="sticker">
      
      <div class="logo-header">
          <img src="/orange_photocopy/assets/main_logo.png" alt="Logo" onerror="this.style.display='none';">
          <h1><span>ORANGE</span>//PRINT</h1>
      </div>
      
      <div class="machine-name"><?= e($machine['machine_code']) ?> • <?= e($machine['name']) ?></div>
      
      <div class="qr-container">
        <img src="<?= e($qrImageUrl) ?>" alt="QR Code" class="qr-img">
        <img src="/orange_photocopy/assets/logo.png" alt="Logo" class="qr-logo" onerror="this.style.display='none';">
      </div>
      
      <div class="instructions">SCAN TO <span>PRINT</span></div>
      <div class="subtext">Open phone camera & scan the code</div>
      
      <div class="divider"></div>
      
      <div class="footer">
        NO APP NEEDED • 100% SECURE
      </div>
      
  </div>

  <!-- Print Button -->
  <button class="print-btn" onclick="window.print()">🖨️ Print Sticker</button>

</body>
</html>