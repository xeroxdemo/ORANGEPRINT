<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

$jobCode = $_GET['job'] ?? null;
if (!$jobCode) die("Invalid Job");

// Get Job Details and check if feedback already given
$stmt = db()->prepare("
    SELECT j.id as job_id, j.pin, c.id as customer_id 
    FROM print_jobs j 
    LEFT JOIN customers c ON j.customer_id = c.id 
    WHERE j.job_code = ? LIMIT 1
");
$stmt->execute([$jobCode]);
$job = $stmt->fetch();

if (!$job) die("Job not found");

// Check if feedback already exists for this job
$stmt = db()->prepare("SELECT id FROM feedback WHERE job_id = ? LIMIT 1");
$stmt->execute([$job['job_id']]);
$feedbackExists = $stmt->fetch();

$message = null;
$messageType = 'success';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && !$feedbackExists) {
    csrf_check();
    $rating = (int)($_POST['rating'] ?? 0);
    $comment = trim($_POST['comment'] ?? '');

    if ($rating < 1 || $rating > 5) {
        $message = "Please select a star rating.";
        $messageType = 'error';
    } elseif (strlen($comment) > 200) {
        $message = "Comment too long. Max 200 characters.";
        $messageType = 'error';
    } else {
        // Save Feedback
        $stmt = db()->prepare("INSERT INTO feedback (job_id, customer_id, rating, comment) VALUES (?, ?, ?, ?)");
        $stmt->execute([$job['job_id'], $job['customer_id'], $rating, $comment]);

        // Clear session to prevent loop
        unset($_SESSION['customer_id']);
        unset($_SESSION['customer_phone']);
        unset($_SESSION['active_document_id']);
        unset($_SESSION['print_options']);
        unset($_SESSION['active_qr_id']);
        unset($_SESSION['active_machine_id']);
        
        $message = "Thank you for your valuable feedback!";
        $feedbackExists = true; // Disable form
    }
}
?>
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Feedback — <?= e(APP_NAME) ?></title>
<link rel="icon" type="image/png" href="/orange_photocopy/assets/main_logo.png">
<style>
  @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;800&display=swap');

  :root { color-scheme: dark; --orange: #ff7a1a; }
  body { margin:0; font-family: 'Poppins', sans-serif; background:#0b0b0f; color:#f5f5f5; min-height:100vh; display:flex; align-items:center; justify-content:center; padding:20px; text-align:center; }
  
  .card { background:#15151c; border:1px solid #2a2a36; border-radius:24px; padding:40px 30px; max-width:450px; width:100%; box-shadow:0 30px 80px rgba(0,0,0,.6); position:relative; overflow:hidden; }
  
  /* Animation */
  .check-icon { font-size: 60px; margin-bottom: 20px; animation: bounce 1s ease infinite alternate; }
  @keyframes bounce { from { transform: translateY(0); } to { transform: translateY(-10px); } }

  h1 { font-size: 24px; margin: 0 0 10px; }
  h1 span { color: var(--orange); }
  p { color: #9aa0a6; font-size: 14px; margin-bottom: 30px; }

  .stars { font-size: 40px; color: #444; cursor: pointer; display: flex; justify-content: center; gap: 10px; margin-bottom: 20px; }
  .stars span:hover, .stars span.active { color: #ffd700; text-shadow: 0 0 15px rgba(255, 215, 0, 0.6); transition: 0.2s; transform: scale(1.2); }

  textarea { width: 100%; padding: 14px; border-radius: 12px; border: 1px solid #2a2a36; background: #0f0f15; color: #fff; font-size: 14px; box-sizing: border-box; margin-bottom: 10px; resize: none; height: 100px; }
  textarea:focus { outline: none; border-color: var(--orange); }

  .btn { width: 100%; padding: 14px; border-radius: 12px; border: none; background: var(--orange); color: #0b0b0f; font-weight: bold; font-size: 16px; cursor: pointer; margin-top: 10px; }
  .btn:hover { filter: brightness(1.1); }

  .message { padding: 14px; border-radius: 10px; font-size: 14px; margin-bottom: 20px; }
  .message.success { background: rgba(74,222,128,.1); color: #86efac; border: 1px solid rgba(74,222,128,.3); }
  .message.error { background: rgba(248,113,113,.1); color: #fca5a5; border: 1px solid rgba(248,113,113,.3); }

  .disable-form { opacity: 0.5; pointer-events: none; }

  /* Confetti Animation */
  .confetti { position: absolute; width: 10px; height: 10px; background: var(--orange); opacity: 0; animation: confetti 3s ease-out forwards; }
  @keyframes confetti {
    0% { transform: translateY(0) rotate(0deg); opacity: 1; }
    100% { transform: translateY(-300px) rotate(720deg); opacity: 0; }
  }
</style>
</head>
<body>

  <div class="card">
    
    <!-- Confetti container -->
    <div id="confetti-container"></div>

    <div class="check-icon" style="color: #4ade80;">✅</div>
    <h1><span>ORANGE</span>//PRINT</h1>
    <p>Thank you for printing with us!</p>

    <?php if ($message): ?>
      <div class="message <?= $messageType ?>"><?= e($message) ?></div>
    <?php endif; ?>

    <?php if (!$feedbackExists): ?>
        <!-- FEEDBACK FORM -->
        <form method="post" id="feedbackForm">
          <?= csrf_field() ?>
          
          <div class="stars" id="starRating">
              <span data-value="1">★</span>
              <span data-value="2">★</span>
              <span data-value="3">★</span>
              <span data-value="4">★</span>
              <span data-value="5">★</span>
          </div>
          <input type="hidden" name="rating" id="ratingValue" required>

          <textarea name="comment" placeholder="Tell us what you think (Optional, Max 200 chars)" maxlength="200"></textarea>
          
          <button type="submit" class="btn">Submit Feedback</button>
        </form>
    <?php else: ?>
        <!-- THANK YOU MESSAGE (If already given or submitted) -->
        <div style="margin-top: 30px;">
            <p style="font-size: 16px; color: #86efac;">Your feedback has been recorded. We hope to see you again!</p>
            <a href="/orange_photocopy/public/portal.php" class="btn" style="text-decoration:none; display:inline-block; margin-top:20px;">Finish</a>
        </div>
    <?php endif; ?>

  </div>

  <script>
    // Star Rating Logic
    const stars = document.querySelectorAll('#starRating span');
    const ratingInput = document.getElementById('ratingValue');

    stars.forEach(star => {
        star.addEventListener('mouseover', function() {
            const value = this.getAttribute('data-value');
            stars.forEach(s => {
                s.style.color = (s.getAttribute('data-value') <= value) ? '#ffd700' : '#444';
            });
        });

        star.addEventListener('mouseout', function() {
            const currentRating = ratingInput.value || 0;
            stars.forEach(s => {
                s.style.color = (s.getAttribute('data-value') <= currentRating) ? '#ffd700' : '#444';
            });
        });

        star.addEventListener('click', function() {
            const value = this.getAttribute('data-value');
            ratingInput.value = value;
            stars.forEach(s => {
                if (s.getAttribute('data-value') <= value) {
                    s.classList.add('active');
                } else {
                    s.classList.remove('active');
                }
            });
        });
    });

    // Confetti Effect on Submit
    document.getElementById('feedbackForm')?.addEventListener('submit', function(e) {
        // Only show confetti if a rating is selected
        if(ratingInput.value) {
            createConfetti();
        }
    });

    function createConfetti() {
        const colors = ['#ff7a1a', '#ffd700', '#4ade80', '#f87171'];
        for (let i = 0; i < 50; i++) {
            const confetti = document.createElement('div');
            confetti.classList.add('confetti');
            confetti.style.left = Math.random() * 100 + '%';
            confetti.style.top = '100%';
            confetti.style.backgroundColor = colors[Math.floor(Math.random() * colors.length)];
            confetti.style.animationDelay = Math.random() * 2 + 's';
            document.getElementById('confetti-container').appendChild(confetti);
            
            setTimeout(() => confetti.remove(), 4000);
        }
    }
  </script>
</body>
</html>