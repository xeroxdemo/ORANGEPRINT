<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';

start_session();

// Clear customer session data
unset($_SESSION['customer_id']);
unset($_SESSION['customer_phone']);
unset($_SESSION['active_document_id']);
unset($_SESSION['active_page_count']);
unset($_SESSION['print_options']);
unset($_SESSION['active_qr_id']);
unset($_SESSION['active_machine_id']);

session_regenerate_id(true);

// Redirect to the new exit page
redirect('/orange_photocopy/public/exit.php');