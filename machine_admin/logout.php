<?php
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/../app/helpers.php';
start_session();
unset($_SESSION['machine_admin_id']);
unset($_SESSION['machine_admin_machine_id']);
session_regenerate_id(true);
redirect('/orange_photocopy/machine_admin/login.php');