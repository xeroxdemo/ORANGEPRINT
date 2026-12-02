# ORANGE//PRINT — MASTER PROJECT CONTEXT
**Last Updated:** 2026-11-30
**Project Path:** D:\xampp\htdocs\orange_photocopy\
**Database Name:** orange_photocopy
**Environment:** Windows + XAMPP (Apache 2.4, PHP 8.0.30, MariaDB)
**LAN IP (current):** 10.240.186.7
**Base URL:** http://10.240.186.7/orange_photocopy

---

## 1. PROJECT OVERVIEW

ORANGE//PRINT is a self-service Xerox/PDF printing vending system with:
- Customer phone portal (QR → OTP → Upload → Pay → PIN)
- Kiosk PC interface (QR display, PIN entry, printing status)
- Local Print Agent (Windows spooler, auto-print)
- Admin panel (multi-tenant SaaS — Main Admin + Machine Admin/Clients)
- Ads/Media manager for Kiosk background (image/video with effects)

**Roles:**
1. **Main Admin (SaaS Owner)** — Full control over all machines, clients, ads, jobs, settings.
2. **Machine Admin (Client)** — Controls only their own machine (ads, features, view jobs).
3. **Customer** — Uses kiosk via phone; no admin access.
4. **Print Agent** — Background service on kiosk PC; prints queued jobs.

---

## 2. TECH STACK (FINAL — DO NOT CHANGE)

- **Backend:** PHP 8.0.30 (Procedural + PDO, no framework)
- **Database:** MariaDB (via XAMPP), InnoDB, utf8mb4
- **Frontend:** Vanilla HTML + CSS + JavaScript (NO React/Vue/build tools)
- **Font:** DotGothic16 (Google Fonts) — Nothing OS style
- **QR Generation (Kiosk):** https://api.qrserver.com/v1/create-qr-code/
- **Print Tool:** SumatraPDF.exe (in agent/ folder)
- **PDF page count:** PHP regex (server-side, `/Type /Page`)
- **Print Agent:** PHP CLI via Windows Task Scheduler / Startup .bat
- **Version control:** Git (recommended, not yet set up)

---

## 3. COLOR PALETTES

### Main Admin & Machine Admin (Control Room Theme)
| Use | HEX |
|---|---|
| Background | #050505 |
| Menu (Cobalt Blue) | #0047AB |
| On-Click / Accent (Acid Lime) | #CCFF00 |
| Cards | #111111 |
| Border | #1B1B1B |
| Main text | #FFFFFF |
| Secondary text | #BFC3C9 |

### Kiosk / Customer Portal (Premium Theme)
| Use | HEX |
|---|---|
| Deep Black bg | #050505 |
| Neon Orange | #FF6A00 |
| Bright Orange | #FF8C00 |
| Golden Yellow glow | #FFD000 |
| Pure White text | #FFFFFF |
| Silver | #BFC3C9 |
| Dark Grey cards | #1B1B1B |
| Neon Green (online) | #7CFF00 |
| Electric Cyan (active) | #00D9FF |

**Brand:** `ORANGE` in #FF6A00, `PRINT` in #FFFFFF, `SMART PRINTING SYSTEM` subtitle in #BFC3C9.

---

## 4. FILE STRUCTURE
orange_photocopy/
├── admin/
│ ├── login.php ✅ Working
│ ├── dashboard.php ✅ Cobalt/acid-lime theme, client count, ads tile, jobs tile
│ ├── machines.php ✅ Add/delete machines, token, bypass toggle, machine name clickable → machine_settings.php
│ ├── machine_settings.php ✅ Edit machine media/features
│ ├── print_qr.php ✅ Static QR print page
│ ├── ads.php ✅ NEW — Main admin media manager (image/video, time, effects, default)
│ ├── jobs.php ✅ Job list (force print option)
│ ├── feedback.php ✅ Star ratings list
│ ├── settings.php ✅ System settings (expiry, retention, notify)
│ ├── logout.php ✅
│ └── auth.php ✅ (actually in /app/auth.php)
├── app/
│ ├── auth.php ✅ Admin auth helpers
│ └── helpers.php ✅ e(), redirect(), start_session(), csrf_*, flash(), get_setting()
├── agent/
│ ├── print_agent.php ✅ Reads queued jobs, calls SumatraPDF, updates DB
│ ├── cleanup.php ✅ Expires jobs, deletes old files
│ └── SumatraPDF.exe ✅ (download separately)
├── config/
│ ├── config.php ✅ DB creds, LAN_IP, BASE_URL, paths
│ └── db.php ✅ PDO singleton
├── kiosk/
│ ├── index.php ✅ Nothing OS theme, wall hook + rope + roll + glass QR, shatter effect, ads background, glassmorphism
│ └── qr_generator.php ⚠️ Exists but not currently used (kiosk uses API URL directly)
├── machine_admin/
│ ├── login.php ✅ Client login
│ ├── dashboard.php ✅ Cobalt/acid-lime theme, stats, feature toggles, ads link
│ ├── jobs.php ✅ Client's own jobs
│ ├── ads.php ✅ NEW — Client media manager (upload only, no time/effects yet)
│ └── logout.php ✅
├── public/
│ ├── portal.php ✅ QR validate → phone login
│ ├── otp.php ✅ OTP verify (demo: 123456)
│ ├── name.php ✅ First-time name entry
│ ├── upload.php ✅ PDF upload + AJAX orange fill animation
│ ├── options.php ✅ Copies, duplex, page range, orientation, pricing calc
│ ├── confirm.php ✅ Order summary
│ ├── pay.php ✅ Demo payment → creates job + 6-digit PIN
│ ├── success.php ✅ Shows PIN, QR type timings, receipt download
│ ├── receipt.php ✅ Premium dark card receipt (html2canvas → PNG download)
│ ├── feedback.php ✅ Star rating + comment (one-time per job)
│ ├── exit.php ✅ Thank you → feedback redirect
│ └── logout.php ✅
├── storage/
│ ├── uploads/
│ │ ├── *.pdf ✅ Customer PDFs (deleted after 24h)
│ │ ├── kiosk/ ✅ Machine background images/videos
│ │ └── ads/ ✅ NEW — Ad media files (image/video)
│ └── logs/ ✅ PHP error logs
├── assets/
│ ├── logo.png ✅ Small orange slice (QR center overlay)
│ └── main_logo.png ✅ Big orange slice (header, favicon)
└── database/
└── schema.sql ✅ Full 15-table schema (see §5)

---

## 5. DATABASE SCHEMA (CURRENT STATE)

**15 tables + additions:**

1. **customers** — id, phone (unique), name, created_at, last_login_at
2. **otp_sessions** — id, customer_id, phone, otp_hash, purpose, attempts, expires_at, verified_at, created_at
3. **machines** — id, machine_code (unique), name, location, **kiosk_image, kiosk_video**, api_token_hash, status, **last_seen_at**, **enable_static_qr**, **enable_pin_entry**, **is_sold** (bypass), **custom_price_a4**, enabled, created_at
4. **machine_admins** — id, machine_id (FK), username (unique), password_hash, created_at
5. **qr_sessions** — id, machine_id (FK), token_hash (unique), purpose, expires_at, used_at, created_at
6. **pricing_versions** — id, **machine_id** (nullable), version_label (unique), bw_a4_per_page, bw_a4_duplex_per_page, color_a4_per_page, color_a3_per_page, color_enabled, active, created_at
7. **documents** — id, customer_id, original_name, stored_name, mime_type, size_bytes, page_count, sha256, uploaded_at, delete_after, deleted_at
8. **print_jobs** — id, job_code (unique), **pin** (6-digit), customer_id, machine_id, document_id, pricing_id, paper_size, print_mode, print_side, **orientation**, copies, page_range, **qr_type** (dynamic/static), pages_to_print, amount, state (ENUM: created, uploaded, awaiting_payment, paid, confirmed, queued, printing, completed, failed, cancelled, needs_review, expired), **retry_count**, customer_confirmed_at, created_at, updated_at
9. **print_job_events** — id, job_id, from_state, to_state, note, actor, created_at
10. **payments** — id, job_id, provider, provider_ref, amount, currency, status, verification_method, created_at, paid_at
11. **feedback** — id, job_id, customer_id, rating, **comment**, created_at
12. **community_posts** — id, customer_id, body, status, likes, created_at, moderated_at (unused yet)
13. **moderation_reports** — id, post_id, reporter_id, reason, status, created_at (unused yet)
14. **admin_users** — id, username (unique), password_hash, role (admin/operator), enabled, last_login_at, created_at
15. **alerts** — id, machine_id, severity, code, message, resolved_at, created_at (unused yet)
16. **audit_logs** — id, actor_type, actor_id, action, target_type, target_id, meta_json, ip, created_at (unused yet)
17. **system_settings** — setting_key (PK), setting_value, description, updated_at
18. **ads** — **NEW** — id, admin_id (FK), machine_id (nullable FK), image_path, **media_type** (image/video), effect_type, transparency, blur_amount, start_time, end_time, **auto_delete**, is_active, **is_default**, created_at

---

## 6. KEY FLOWS

### A. Customer Flow
1. Scan QR (dynamic 3 min OR static permanent)
2. Phone number → OTP (demo `123456`) → login
3. Name entry (first time only)
4. PDF upload → server regex page count
5. Options: copies, side (single/duplex), orientation, page range
6. Price = pages × copies × (single ₹2 or duplex ₹3 with odd-page logic)
7. Demo payment → job created (queued) + 6-digit PIN generated
8. Success page: PIN + QR-type timings + receipt download
9. Kiosk: enter PIN → job transitions to `printing`
10. Print Agent: queued → printing → completed/failed
11. Kiosk shows Thank You, resets to QR
12. Customer: Finish & Exit → feedback page (stars + comment)

### B. Admin Flow
- **Main Admin:** login → dashboard (stats) → machines (add/edit/delete, bypass toggle) → machine_settings (media/features) → jobs (force print) → ads (global media) → settings → feedback
- **Machine Admin:** login → dashboard (own stats) → jobs → ads (own media) → feature toggles (static QR, PIN entry)

### C. Print Agent (every 10s via Task Scheduler)
- Lock file → fetch oldest queued job → set to `printing` → call SumatraPDF → success = `completed`, fail = `failed`
- cleanup.php every 2 min: expire queued > 15 min, mark stuck printing > 5 min as failed, delete documents past delete_after

---

## 7. KEY BUSINESS RULES (LOCKED IN)

| Rule | Value | Source |
|---|---|---|
| Demo OTP | `123456` | dev |
| Queue expiry | 15 min (dynamic), configurable via `system_settings` | settings |
| Dynamic QR TTL | 180 seconds (3 min) | kiosk |
| Static QR | Permanent (drawn from machine's `api_token_hash`) | machine |
| Safe Zone (dynamic) | 1 min | success.php |
| Red Zone (dynamic) | 14 min | success.php |
| Safe Zone (static) | 15 min | success.php |
| Red Zone (static) | 45 min | success.php |
| BW A4 single | ₹2.00 | pricing_versions |
| BW A4 duplex | ₹3.00 | pricing_versions |
| Duplex odd page | Last page charged as single | options.php |
| Document retention | 1 hour after completed/failed/cancelled/expired | cleanup.php |
| Print stuck timeout | 5 min → auto-fail | kiosk + cleanup |
| Max retry | 1 per failed job | kiosk |
| PIN | 6-digit, per job | pay.php |
| Default PIN demo | — | — |

---

## 8. FEATURES (DONE ✅ / PENDING ⚠️ / BROKEN ❌)

### Core
- ✅ QR scan → portal → OTP → upload → options → pay → PIN → print
- ✅ Dynamic + Static QR
- ✅ PDF page count (server-side)
- ✅ Duplex pricing with odd-page logic
- ✅ Orientation (auto/portrait/landscape) selected but not applied to printer yet ⚠️
- ✅ Demo payment
- ✅ Print Agent (manual CMD works, Task Scheduler .bat NOT set up ⚠️)
- ✅ Job state machine with events table (events not yet written on every transition ⚠️)

### Admin
- ✅ Admin login (setup_admin.php must be run once, then deleted)
- ✅ Machines CRUD + token (raw token shown once)
- ✅ Bypass toggle (is_sold: filters jobs/revenue from Main Admin view)
- ✅ Machine settings (media upload/remove, feature toggles)
- ✅ Jobs list + force print
- ✅ Feedback list
- ✅ Settings (queue_expiry, retention, notify, dynamic QR time, storage charge)
- ✅ Ads manager (Main Admin: full options — upload, time, effects, default, auto-delete)
- ⚠️ Client (Machine Admin): can upload ads but **cannot yet set time/effects/default** (basic upload only)
- ⚠️ Client password change (not implemented; Main Admin must set it on creation)
- ⚠️ Audit logs (table exists, writes only on login)

### Kiosk
- ✅ Nothing OS theme (DotGothic16, black, neon orange)
- ✅ Wall hook + rope + roll + hanging card animation
- ✅ Glassmorphism QR card
- ✅ OTP-triggered shatter/drop animation (rope releases, glass falls)
- ✅ Ads background (image or video, with effects from `ads` table)
- ✅ Menu: Scan QR / Enter PIN (respects `enable_pin_entry`)
- ✅ Thank You + auto reset after print
- ⚠️ QR "Refresh" button reloads page and creates new QR (works)
- ⚠️ "Back to Menu" from QR view works

### Customer Portal
- ✅ Full flow as above
- ✅ Premium receipt (html2canvas PNG, dark card, orange logo watermark, customer name, date, support)
- ✅ Feedback (one-time per job, stars + comment 200 char)

### Print Agent
- ✅ Reads queued jobs, calls SumatraPDF
- ✅ Updates state (printing → completed/failed)
- ✅ cleanup.php (expiry + 5-min stuck + 24h → retention)
- ⚠️ Task Scheduler / Startup .bat NOT configured on the PC yet

---

## 9. ENVIRONMENT / SECURITY NOTES

- **.env pattern not used** — all creds in `config/config.php` (acceptable for local kiosk, NOT for production)
- **CSRF** implemented via `csrf_field()` + `csrf_check()`
- **Passwords** hashed via `password_hash()` / `password_verify()`
- **Tokens** (QR + machine) stored as SHA-256 hashes in DB
- **Session** regenerated on login, HttpOnly cookies
- **File uploads** validated by MIME (finfo) — also enforce extension whitelist in newer steps
- **Never expose** `setup_admin.php` after running
- **Never** put `LAN_IP=localhost` in QR (phone can't reach it)
- **Do NOT disable firewall** — open only port 80 for LAN on Private profile

---

## 10. KNOWN BUGS / ISSUES

| ID | Issue | Status |
|---|---|---|
| B1 | Kiosk QR "Refresh" previously sent user back to dashboard | ✅ Fixed — now `window.location.reload()` |
| B2 | Verify PIN page looped to kiosk home | ✅ Fixed — session-based confirmation |
| B3 | Admin Dashboard feedback tile not appearing | ✅ Fixed — added tile |
| B4 | Client ads upload page lacks time/effects/default controls | ⚠️ Pending — needs full `ads.php` clone of admin version with machine filter |
| B5 | Client dashboard feature toggles may not POST to correct handler | ⚠️ Verify POST handler exists in `machine_admin/dashboard.php` |
| B6 | Print agent .bat not yet in Startup folder | ⚠️ Pending — user must do it |
| B7 | `setup_admin.php` may still be present | ⚠️ MUST delete after first use |
| B8 | Orientation (portrait/landscape) not applied to SumatraPDF | ⚠️ Pending — SumatraPDF doesn't directly accept orientation flag; may need per-page rotation or printer-side setting |
| B9 | `qr_generator.php` legacy file unused | ℹ️ Can delete |

---

## 11. PENDING WORK (NEXT CHAT PRIORITY ORDER)

**Priority 1 — Polish & Fix**
1. Fix `machine_admin/ads.php` — add time, effects, is_default, auto_delete (copy from `admin/ads.php` with machine filter).
2. Verify `machine_admin/dashboard.php` POST handler for `update_features` exists and works.
3. Delete `setup_admin.php` if present.
4. Delete `kiosk/qr_generator.php` (unused).

**Priority 2 — Auto Print**
5. Create `agent/orange_agent.bat`: