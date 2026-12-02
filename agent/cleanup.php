<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

$expiryMins = (int)get_setting('queue_expiry_mins', 15);
$retentionHours = (int)get_setting('document_retention_hours', 1);

echo "[" . date('Y-m-d H:i:s') . "] Cleanup started (Expiry: {$expiryMins}m, Retention: {$retentionHours}h)\n";

try {
    $pdo = db();

    // 1. Expire old queued jobs
    $stmt = $pdo->prepare("UPDATE print_jobs SET state = 'expired', updated_at = NOW() WHERE state = 'queued' AND created_at < NOW() - INTERVAL ? MINUTE");
    $stmt->execute([$expiryMins]);
    $expiredCount = $stmt->rowCount();
    if ($expiredCount > 0) echo "Expired {$expiredCount} queued jobs.\n";

    // 2. Clear stuck printing jobs (older than 5 mins)
    $stmt = $pdo->prepare("UPDATE print_jobs SET state = 'failed', updated_at = NOW() WHERE state = 'printing' AND updated_at < NOW() - INTERVAL 5 MINUTE");
    $stmt->execute();
    $failedCount = $stmt->rowCount();
    if ($failedCount > 0) echo "Cleared {$failedCount} stuck printing jobs.\n";

    // 3. Delete old document files
    $stmt = $pdo->prepare("
        SELECT d.id, d.stored_name 
        FROM documents d
        LEFT JOIN print_jobs j ON d.id = j.document_id
        WHERE d.delete_after < NOW() 
        AND d.deleted_at IS NULL
        AND (j.state IN ('completed', 'cancelled', 'failed', 'expired') OR j.id IS NULL)
        GROUP BY d.id
    ");
    $stmt->execute();
    $docs = $stmt->fetchAll();

    foreach ($docs as $doc) {
        $filePath = UPLOAD_PATH . DIRECTORY_SEPARATOR . $doc['stored_name'];
        if (file_exists($filePath)) {
            unlink($filePath);
        }
        $pdo->prepare("UPDATE documents SET deleted_at = NOW() WHERE id = ?")->execute([$doc['id']]);
        echo "Deleted document #{$doc['id']}\n";
    }

} catch (Throwable $e) {
    echo "ERROR: " . $e->getMessage() . "\n";
}