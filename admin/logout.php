<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../app/helpers.php';
require_once __DIR__ . '/../app/auth.php';

admin_logout();
flash('success', 'You have been signed out.');
redirect('/orange_photocopy/admin/login.php');