<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();
if (empty($_SESSION['customer_id'])) redirect('/orange_photocopy/public/portal.php');

$customerId = $_SESSION['customer_id'];
$errorMsg = null;
$successMsg = flash('success');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    unset($_SESSION['active_document_id'], $_SESSION['active_page_count'], $_SESSION['print_options']);
}

// Handle AJAX Upload
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_FILES['pdf_file'])) {
    header('Content-Type: application/json');
    csrf_check();
    
    $file = $_FILES['pdf_file'];
    if ($file['error'] !== UPLOAD_ERR_OK) {
        echo json_encode(['error' => "Upload failed. Error code: " . $file['error']]); exit;
    }
    if ($file['size'] > 20 * 1024 * 1024) {
        echo json_encode(['error' => "File is too large (Max 20MB)."]); exit;
    }

    $finfo = finfo_open(FILEINFO_MIME_TYPE);
    $mime = finfo_file($finfo, $file['tmp_name']);
    finfo_close($finfo);

    if ($mime !== 'application/pdf') {
        echo json_encode(['error' => "Invalid file type. Please upload a PDF only."]); exit;
    }

    $pdfContent = file_get_contents($file['tmp_name']);
    $pageCount = preg_match_all("/\/Type\s*\/Page[^s]/i", $pdfContent);
    if ($pageCount === 0) $pageCount = 1;

    $storedName = bin2hex(random_bytes(16)) . '.pdf';
    $destination = UPLOAD_PATH . DIRECTORY_SEPARATOR . $storedName;

    if (move_uploaded_file($file['tmp_name'], $destination)) {
        $sha256 = hash_file('sha256', $destination);
        $originalName = basename($file['name']);
        $deleteAfter = date('Y-m-d H:i:s', time() + 86400);

        $stmt = db()->prepare("INSERT INTO documents (customer_id, original_name, stored_name, size_bytes, page_count, sha256, delete_after) VALUES (?, ?, ?, ?, ?, ?, ?)");
        $stmt->execute([$customerId, $originalName, $storedName, $file['size'], $pageCount, $sha256, $deleteAfter]);
        
        $_SESSION['active_document_id'] = db()->lastInsertId();
        $_SESSION['active_page_count'] = $pageCount;

        echo json_encode(['success' => true, 'redirect' => '/orange_photocopy/public/options.php']); exit;
    } else {
        echo json_encode(['error' => "Failed to save file. Check permissions."]); exit;
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Upload PDF — <?= e(APP_NAME) ?></title>
<!-- FAVICON: Ithu tab-la kaattum -->
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  :root { color-scheme: dark; }
  body { margin:0; font-family: system-ui, sans-serif; background:#0b0b0f; color:#f5f5f5; min-height:100vh; display:flex; align-items:center; justify-content:center; padding:20px; }
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:20px; padding:30px; max-width:400px; width:100%; text-align:center; box-shadow:0 20px 60px rgba(0,0,0,.5); }
  h1 { font-size:24px; margin:0 0 10px; }
  h1 span { color:#ff7a1a; }
  p { color:#9aa0a6; font-size:15px; margin-bottom:24px; }
  
  .drop-zone { border: 2px dashed #ff7a1a; border-radius: 16px; padding: 40px 20px; margin-bottom: 24px; cursor: pointer; background: rgba(255,122,26,0.05); display:block; transition:0.2s; }
  .drop-zone:hover { background: rgba(255,122,26,0.1); }
  .drop-zone input[type="file"] { display: none; }
  .btn { width:100%; padding:14px; border-radius:12px; border:none; background:#ff7a1a; color:#0b0b0f; font-weight:bold; font-size:16px; cursor:pointer; transition:0.2s; }
  .btn:hover { filter:brightness(1.1); }
  .error { background:rgba(248,113,113,.1); border:1px solid rgba(248,113,113,.35); color:#fca5a5; padding:14px; border-radius:12px; font-size:14px; margin-bottom:20px; text-align:left; }
  
  .file-name { margin-top: 16px; font-size: 16px; color: #ff7a1a; font-weight: bold; word-break: break-all; display: none; background: #1f1f29; padding: 10px; border-radius: 8px; border: 1px solid #2a2a36; }

  /* --- ORANGE FILL ANIMATION CSS --- */
  #loading-screen { display: none; flex-direction: column; align-items: center; }
  .orange-container {
      width: 120px; height: 120px; border-radius: 50%;
      background: #0f0f15; border: 4px solid #2a2a36;
      position: relative; overflow: hidden; margin-bottom: 20px;
  }
  /* The background wave that fills up */
  .orange-fill {
      position: absolute; bottom: 0; left: 0; width: 100%; height: 0%;
      background: #ff7a1a; transition: height 0.3s ease-out;
  }
  /* The wave effect on top of the fill */
  .orange-fill::before, .orange-fill::after {
      content: ''; position: absolute; width: 200%; height: 200%;
      top: -190%; left: 50%; transform: translateX(-50%);
      background: #15151c; border-radius: 45%;
      animation: spin 3s linear infinite;
  }
  .orange-fill::after { border-radius: 40%; animation: spin 4s linear infinite; opacity: 0.5; }
  @keyframes spin { 100% { transform: translateX(-50%) rotate(360deg); } }
  
  .percent-text { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); font-size: 24px; font-weight: bold; z-index: 10; color: #fff; mix-blend-mode: difference; }
</style>
</head>
<body>
  <div class="card">
    <div class="logo-header" style="display: flex; align-items: center; justify-content: center; gap: 15px; margin-bottom: 20px;">
    <img src="/orange_photocopy/assets/main_logo.png" alt="Logo" style="height: 70px; width: auto;">
    <h1 style="margin: 0;"><span>ORANGE</span>//PRINT</h1>
</div>
    
    <div id="upload-ui">
        <p>Select a PDF document to print.</p>
        <?php if ($errorMsg): ?><div class="error"><?= e($errorMsg) ?></div><?php endif; ?>
        <?php if ($successMsg): ?><div class="error" style="background:rgba(74,222,128,.1); color:#86efac;"><?= e($successMsg) ?></div><?php endif; ?>
        
        <form id="uploadForm" enctype="multipart/form-data">
          <?= csrf_field() ?>
          <label class="drop-zone" for="pdf_file" id="dropZone">
            <span style="font-size: 32px;" id="fileIcon">📄</span>
            <div style="font-size: 16px; font-weight: bold; color: #fff;" id="dropText">Tap to Browse</div>
            <div style="font-size: 13px; color: #9aa0a6; margin-top: 5px;">PDF only (Max 20MB)</div>
            <div class="file-name" id="fileName"></div>
            <input type="file" id="pdf_file" name="pdf_file" accept=".pdf,application/pdf" required onchange="updateFileDisplay(this)">
          </label>
          <button type="submit" class="btn" id="submitBtn">Upload & Continue</button>
        </form>
    </div>

    <!-- The Orange Fill Animation Screen -->
    <div id="loading-screen">
        <div class="orange-container">
            <div class="orange-fill" id="orangeFill"></div>
            <div class="percent-text" id="percentText">0%</div>
        </div>
        <h2 style="color:#ff7a1a; margin:0;">Squeezing...</h2>
        <p style="font-size:13px;">Uploading your document</p>
    </div>
  </div>

  <script>
    function updateFileDisplay(input) {
      if (input.files && input.files.length > 0) {
        document.getElementById('fileName').innerText = input.files[0].name;
        document.getElementById('fileName').style.display = 'block';
        document.getElementById('dropText').innerText = "File Selected";
        document.getElementById('fileIcon').innerText = "✅";
      }
    }

    document.getElementById('uploadForm').onsubmit = function(e) {
      e.preventDefault(); // Prevent normal form submit
      
      const form = this;
      const formData = new FormData(form);
      
      // Switch UI to Loading Screen
      document.getElementById('upload-ui').style.display = 'none';
      document.getElementById('loading-screen').style.display = 'flex';

      const xhr = new XMLHttpRequest();
      xhr.open('POST', '', true);

      // Track Upload Progress
      xhr.upload.onprogress = function(event) {
        if (event.lengthComputable) {
          const percent = Math.round((event.loaded / event.total) * 100);
          document.getElementById('percentText').innerText = percent + '%';
          document.getElementById('orangeFill').style.height = percent + '%';
        }
      };

      xhr.onload = function() {
        if (xhr.status === 200) {
          try {
            const res = JSON.parse(xhr.responseText);
            if (res.success) {
              // File processed successfully by server
              document.getElementById('orangeFill').style.height = '100%';
              document.getElementById('percentText').innerText = '100%';
              setTimeout(() => { window.location.href = res.redirect; }, 500);
            } else {
              alert(res.error);
              location.reload();
            }
          } catch(e) {
            alert("Server error. Please try again.");
            location.reload();
          }
        } else {
          alert("Upload failed. Status: " + xhr.status);
          location.reload();
        }
      };

      xhr.send(formData);
    };
  </script>
</body>
</html>
