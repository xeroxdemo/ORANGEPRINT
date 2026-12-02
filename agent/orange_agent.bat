@echo off
cd /d D:\xampp\htdocs\orange_photocopy\agent
:loop
D:\xampp\php\php.exe print_agent.php
D:\xampp\php\php.exe cleanup.php
timeout /t 10 /nobreak >nul
goto loop
