<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

$lockFile = __DIR__ . '/agent.lock';
$fp = fopen($lockFile, 'w');
if (!flock($fp, LOCK_EX | LOCK_NB)) {
    exit("Agent is already running.\n");
}

$printerName = "Microsoft Print to PDF"; // Change to your real printer
$sumatraPath = __DIR__ . DIRECTORY_SEPARATOR . "SumatraPDF.exe";
$outputFolder = "D:\\xampp\\htdocs\\orange_photocopy\\agent\\printed_output";
if (!is_dir($outputFolder)) mkdir($outputFolder, 0777, true);

echo "[" . date('Y-m-d H:i:s') . "] Checking for jobs...\n";

try {
    $pdo = db();
    
    // Get oldest queued job
    $stmt = $pdo->query("
        SELECT j.id, j.job_code, j.copies, j.print_side, j.page_range, d.stored_name
        FROM print_jobs j
        JOIN documents d ON j.document_id = d.id
        WHERE j.state = 'queued'
        ORDER BY j.created_at ASC
        LIMIT 1
    ");
    $job = $stmt->fetch();

    if (!$job) {
        echo "No queued jobs found.\n";
        flock($fp, LOCK_UN);
        fclose($fp);
        exit;
    }

    echo "Found job: {$job['job_code']}\n";

    // Mark as printing
    $pdo->beginTransaction();
    $stmt = $pdo->prepare("UPDATE print_jobs SET state = 'printing', updated_at = NOW() WHERE id = ? AND state = 'queued'");
    $stmt->execute([$job['id']]);
    if ($stmt->rowCount() === 0) {
        $pdo->rollBack();
        exit;
    }
    $pdo->commit();

    $pdfPath = UPLOAD_PATH . DIRECTORY_SEPARATOR . $job['stored_name'];
    
    if (!file_exists($pdfPath)) {
        throw new Exception("PDF not found: $pdfPath");
    }

    $printSettings = [];
    if ($job['copies'] > 1) $printSettings[] = $job['copies'] . 'x';
    if ($job['print_side'] === 'double') $printSettings[] = 'duplexlong';
    if (strtolower($job['page_range']) !== 'all' && !empty($job['page_range'])) $printSettings[] = $job['page_range'];
    
    $settingsStr = implode(',', $printSettings);
    $cmd = sprintf('"%s" -print-to "%s" -silent %s "%s"', $sumatraPath, $printerName, empty($settingsStr) ? '' : '-print-settings "' . $settingsStr . '"', $pdfPath);

    echo "Executing: $cmd\n";
    exec($cmd, $output, $returnVar);

    if ($returnVar === 0) {
        $pdo->prepare("UPDATE print_jobs SET state = 'completed', updated_at = NOW() WHERE id = ?")->execute([$job['id']]);
        echo "Print command sent successfully.\n";
    } else {
        throw new Exception("SumatraPDF failed: $returnVar");
    }

} catch (Throwable $e) {
    echo "ERROR: " . $e->getMessage() . "\n";
    if (isset($job['id'])) {
        db()->prepare("UPDATE print_jobs SET state = 'failed', updated_at = NOW() WHERE id = ?")->execute([$job['id']]);
    }
}

flock($fp, LOCK_UN);
fclose($fp);