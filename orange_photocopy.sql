-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 01, 2026 at 09:59 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `orange_photocopy`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin_users`
--

CREATE TABLE `admin_users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('admin','operator') NOT NULL DEFAULT 'admin',
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `last_login_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin_users`
--

INSERT INTO `admin_users` (`id`, `username`, `password_hash`, `role`, `enabled`, `last_login_at`, `created_at`) VALUES
(1, 'admin', '$2y$10$Ijq95pkhsJv5JjFtJicGMOfZX/sCnttycXsPdlAvSwBGSTslSoXUq', 'admin', 1, '2026-11-27 11:35:59', '2026-10-21 20:28:51');

-- --------------------------------------------------------

--
-- Table structure for table `ads`
--

CREATE TABLE `ads` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `admin_id` bigint(20) UNSIGNED NOT NULL,
  `machine_id` bigint(20) UNSIGNED DEFAULT NULL,
  `image_path` varchar(255) NOT NULL,
  `media_type` enum('image','video') DEFAULT 'image',
  `effect_type` varchar(50) DEFAULT 'none',
  `transparency` decimal(3,2) DEFAULT 1.00,
  `blur_amount` int(11) DEFAULT 0,
  `start_time` datetime DEFAULT NULL,
  `end_time` datetime DEFAULT NULL,
  `auto_delete` tinyint(1) DEFAULT 1,
  `is_active` tinyint(1) DEFAULT 1,
  `is_default` tinyint(1) DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ads`
--

INSERT INTO `ads` (`id`, `admin_id`, `machine_id`, `image_path`, `media_type`, `effect_type`, `transparency`, `blur_amount`, `start_time`, `end_time`, `auto_delete`, `is_active`, `is_default`, `created_at`) VALUES
(10, 1, NULL, 'ad_6afc428d0f315.jpg', 'image', 'none', 1.00, 0, NULL, NULL, 1, 1, 0, '2026-11-17 17:33:25'),
(11, 1, NULL, 'ad_6afe7aaa456d1.webp', 'image', 'none', 1.00, 0, NULL, NULL, 1, 1, 0, '2026-11-19 09:57:22');

-- --------------------------------------------------------

--
-- Table structure for table `alerts`
--

CREATE TABLE `alerts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `machine_id` bigint(20) UNSIGNED DEFAULT NULL,
  `severity` enum('info','warning','error','critical') NOT NULL DEFAULT 'info',
  `code` varchar(50) NOT NULL,
  `message` varchar(500) NOT NULL,
  `resolved_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `actor_type` enum('customer','admin','machine','system') NOT NULL,
  `actor_id` bigint(20) UNSIGNED DEFAULT NULL,
  `action` varchar(64) NOT NULL,
  `target_type` varchar(32) DEFAULT NULL,
  `target_id` bigint(20) UNSIGNED DEFAULT NULL,
  `meta_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta_json`)),
  `ip` varchar(45) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `audit_logs`
--

INSERT INTO `audit_logs` (`id`, `actor_type`, `actor_id`, `action`, `target_type`, `target_id`, `meta_json`, `ip`, `created_at`) VALUES
(1, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-10-21 21:01:13'),
(2, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-10-21 21:02:27'),
(3, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-10-21 21:03:12'),
(4, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '10.240.186.18', '2026-10-21 21:05:34'),
(5, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-10-21 21:06:36'),
(6, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-10-21 21:22:29'),
(7, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-10-21 23:39:50'),
(8, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-10-23 22:14:35'),
(9, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-10-30 11:50:58'),
(10, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-11-07 09:03:54'),
(11, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-11-08 23:02:45'),
(12, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-11-09 09:05:43'),
(13, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-11-09 19:31:40'),
(14, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-11-11 20:10:14'),
(15, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-11-17 17:30:36'),
(16, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-11-19 09:56:59'),
(17, 'admin', 1, 'admin_login', 'admin_user', 1, '{\"username\":\"admin\"}', '::1', '2026-11-27 11:35:59');

-- --------------------------------------------------------

--
-- Table structure for table `community_posts`
--

CREATE TABLE `community_posts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `customer_id` bigint(20) UNSIGNED DEFAULT NULL,
  `body` text NOT NULL,
  `status` enum('pending','approved','rejected','hidden') NOT NULL DEFAULT 'pending',
  `likes` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `moderated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `customers`
--

CREATE TABLE `customers` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `phone` varchar(15) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `last_login_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `customers`
--

INSERT INTO `customers` (`id`, `phone`, `name`, `created_at`, `last_login_at`) VALUES
(1, '9898656521', 'Tester', '2026-10-21 21:45:25', '2026-11-09 10:27:20'),
(2, '9123456789', 'Thaduka', '2026-10-26 16:02:35', '2026-11-01 23:29:40'),
(3, '9876543210', 'Surya', '2026-11-27 11:31:52', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `documents`
--

CREATE TABLE `documents` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `customer_id` bigint(20) UNSIGNED DEFAULT NULL,
  `original_name` varchar(255) NOT NULL,
  `stored_name` varchar(255) NOT NULL,
  `mime_type` varchar(64) NOT NULL DEFAULT 'application/pdf',
  `size_bytes` bigint(20) UNSIGNED NOT NULL,
  `page_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `print_options` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`print_options`)),
  `sha256` char(64) NOT NULL,
  `uploaded_at` datetime NOT NULL DEFAULT current_timestamp(),
  `delete_after` datetime NOT NULL,
  `deleted_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `documents`
--

INSERT INTO `documents` (`id`, `customer_id`, `original_name`, `stored_name`, `mime_type`, `size_bytes`, `page_count`, `print_options`, `sha256`, `uploaded_at`, `delete_after`, `deleted_at`) VALUES
(1, 1, 'BOOSTER PANEL WIRING 7.pdf', '105f17ac602914d50a1caf823031f1c2.pdf', 'application/pdf', 149611, 1, NULL, 'a86e3993ee688911278d0867e2d2057ce463524033f2a9e4f5ad29c0a1645281', '2026-10-21 22:05:00', '2026-10-22 22:05:00', '2026-10-23 23:06:45'),
(2, 1, 'BOOSTER PANEL WIRING 8.pdf', 'd288f72ffee63378dc745853f4a49686.pdf', 'application/pdf', 149611, 1, NULL, '7857d4d733de6804356e3c22c6cfe7c1778886dbcfff772ba5d5a9ac35e3562e', '2026-10-21 22:05:19', '2026-10-22 22:05:19', '2026-10-23 23:06:45'),
(3, 1, 'BOOSTER PANEL WIRING 8.pdf', '508605c4d48017e9ac5906826e81f6a6.pdf', 'application/pdf', 149611, 1, NULL, '7857d4d733de6804356e3c22c6cfe7c1778886dbcfff772ba5d5a9ac35e3562e', '2026-10-21 22:05:35', '2026-10-22 22:05:35', '2026-10-23 23:06:45'),
(4, 1, '1-MEMSIFT NTU CONTROL PANEL R1 -28.09.26 (1).pdf', 'fa4db4796daf87396b76109e9ebd1dc0.pdf', 'application/pdf', 997170, 10, NULL, 'aafbeb33be04fdba5fcc37a4c89127fb59ccf2583ed55bbb63fa61c65bf2ac43', '2026-10-21 22:05:52', '2026-10-22 22:05:52', '2026-10-23 23:06:45'),
(5, 1, 'Air & Oxygen Generation Panel Drawing.pdf', '075c82f71e29d28f2a31d32dae3aae4a.pdf', 'application/pdf', 1284592, 10, NULL, '19e6e64b329ae2a759c205529b874a541b8ccd688800bc19b046be485cfcd47f', '2026-10-21 22:06:06', '2026-10-22 22:06:06', '2026-10-23 23:06:45'),
(6, 1, 'CARDIONICS Job Description.pdf', '2114c8024e84c8c04a6b2a971121f539.pdf', 'application/pdf', 822268, 2, NULL, '6987d37b36e3743814bf3c2a4f10056c252ad787a07588baade6ed60d813e687', '2026-10-21 22:06:28', '2026-10-22 22:06:28', '2026-10-23 23:06:45'),
(7, 1, 'TFOTM-24V-5 SEN NEW 25-8-2026.pdf', '52612ffaef02f171453fdc782f9ab8a8.pdf', 'application/pdf', 525690, 1, NULL, '7339cd286c53ef59ca74e30c012aca52ad2f5871b9eb111f88fdb6bae9636d06', '2026-10-21 22:07:16', '2026-10-22 22:07:16', '2026-10-23 23:06:45'),
(8, 1, 'Notification_for_Project_Fellow..pdf', '2cdd2ee22b2964c684842a4ef15e2a14.pdf', 'application/pdf', 300704, 3, NULL, '9a313b38c62e6639ebc5f5683c42a989f9abac0a208501cccbef13e7fdd52316', '2026-10-21 22:09:05', '2026-10-22 22:09:05', '2026-10-23 23:06:45'),
(9, 1, '03_Prototype_Specification.pdf', '4c70acebe245e308483c9bd52aa82fc8.pdf', 'application/pdf', 28505, 2, NULL, 'd50569ec06e0e5f9a8797ef4f548e6f1db264807fb9f93d95ed35e215e08f3db', '2026-10-21 22:11:51', '2026-10-22 22:11:51', '2026-10-23 23:06:45'),
(10, 1, 'MEMSIFT -SI CONTROL PANEL DRAWING -25.09.2026 (1).pdf', '8fef4bbc0483c9816e2612cbb561714e.pdf', 'application/pdf', 1049884, 10, NULL, 'd72e3a029be073e7505607b0560948513838806024e18694bf59b0f571a38260', '2026-10-21 22:15:26', '2026-10-22 22:15:26', '2026-10-23 23:06:45'),
(11, 1, '1-MEMSIFT NTU CONTROL PANEL R1 -28.09.26 (1).pdf', '030dd25232a654a3df21465b797d69d7.pdf', 'application/pdf', 997170, 10, NULL, 'aafbeb33be04fdba5fcc37a4c89127fb59ccf2583ed55bbb63fa61c65bf2ac43', '2026-10-21 22:27:44', '2026-10-22 22:27:44', '2026-10-23 23:06:45'),
(12, 1, 'Notification_for_Project_Fellow..pdf', 'f0d5ff132e1ba56513f1bc8cbd350fc0.pdf', 'application/pdf', 300704, 3, NULL, '9a313b38c62e6639ebc5f5683c42a989f9abac0a208501cccbef13e7fdd52316', '2026-10-21 22:29:13', '2026-10-22 22:29:13', '2026-10-23 23:06:45'),
(13, 1, 'Nexus_Automations_Employee_Advance_Form.pdf', '159c72b6f5ad313da39135fd89193371.pdf', 'application/pdf', 227168, 1, NULL, 'b1adb54d7979979389ccf3b78c206c700b448294adfd24e191f9dd18e371cd0a', '2026-10-21 22:42:36', '2026-10-22 22:42:36', '2026-10-23 23:06:45'),
(14, 1, '468300940_R00_TUNNEL PAINTBOOTH-CONTROLLED COPY.pdf', '578ec180420105a728be8cdd06695d11.pdf', 'application/pdf', 8836659, 1, NULL, '20ce8a53331f0796d3741940062fe460097d22d24b57bd2ea5e14ef163bfbaeb', '2026-10-21 22:43:50', '2026-10-22 22:43:50', '2026-10-23 23:06:45'),
(15, 1, 'New Doc 10-04-2026 21.05.pdf', 'f41607c69721c3b5fe89c15e1d3152b2.pdf', 'application/pdf', 513119, 1, NULL, '91458d49542f0a7c08d99c693bfe5ae89d82bc1829ed2cca3ad820676c7593d7', '2026-10-21 22:52:06', '2026-10-22 22:52:06', '2026-10-23 23:06:45'),
(16, 1, 'CARDIONICS Job Description.pdf', '9cc03a0a4c6446f55b89200ae11d3faa.pdf', 'application/pdf', 822268, 2, NULL, '6987d37b36e3743814bf3c2a4f10056c252ad787a07588baade6ed60d813e687', '2026-10-21 22:52:35', '2026-10-22 22:52:35', '2026-10-23 23:06:45'),
(17, 1, 'DOC-20261004-WA0038.pdf', '49385333bb39e2a3b9460493af701e2b.pdf', 'application/pdf', 241247, 1, NULL, 'dffcd8be8046c876c7e58ea04f755303219f0ea9aedd62b15166dd13a54d5577', '2026-10-21 22:55:56', '2026-10-22 22:55:56', '2026-10-23 23:06:45'),
(18, 1, '01_Idea.pdf', '1b18732020c84f71564bd10b8cf9288e.pdf', 'application/pdf', 27395, 1, NULL, '22e5140ec15ec8281ccf599fc64c89ad35a863a8524a9161c73fdaedf28eb136', '2026-10-21 22:56:30', '2026-10-22 22:56:30', '2026-10-23 23:06:45'),
(19, 1, 'Air & Oxygen Generation Panel Drawing.pdf', '3ff0f778d0a72d02cbfad53222eab7d3.pdf', 'application/pdf', 1284592, 10, NULL, '19e6e64b329ae2a759c205529b874a541b8ccd688800bc19b046be485cfcd47f', '2026-10-21 22:56:42', '2026-10-22 22:56:42', '2026-10-23 23:06:45'),
(20, 1, 'sample-5-page-pdf-a4-size.pdf', 'f187d593b65bb07aefe3a7108d90c7b4.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-21 23:07:01', '2026-10-22 23:07:01', '2026-10-23 23:06:45'),
(21, 1, 'sample-5-page-pdf-a4-size.pdf', 'cd7b05a8c029f384c250a671e3bd9b80.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-21 23:24:51', '2026-10-22 23:24:51', '2026-10-23 23:06:45'),
(22, 1, 'sample-5-page-pdf-a4-size.pdf', '8bc008edd5e12d746d60a7d2dcd6ece3.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-21 23:27:21', '2026-10-22 23:27:21', '2026-10-23 23:06:45'),
(23, 1, 'sample-5-page-pdf-a4-size.pdf', 'e79be947a6cf33fa5316ea6a2c210fff.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-21 23:47:49', '2026-10-22 23:47:49', '2026-10-23 23:06:45'),
(24, 1, 'sample-5-page-pdf-a4-size.pdf', '22af51983a1a7254561618374c177193.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 00:01:45', '2026-10-23 00:01:45', '2026-10-23 23:06:45'),
(25, 1, 'sample-5-page-pdf-a4-size.pdf', 'e54e6641e40761199ae8c29fcbfe9f8b.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 00:08:24', '2026-10-23 00:08:24', '2026-10-23 23:06:45'),
(26, 1, 'sample-5-page-pdf-a4-size.pdf', 'fde00380f42df986be99f49f85d5c931.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 00:09:17', '2026-10-23 00:09:17', '2026-10-23 23:06:45'),
(27, 1, 'sample-5-page-pdf-a4-size.pdf', 'd2024db22ccb38ccf4ccda76b78c64aa.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 00:09:28', '2026-10-23 00:09:28', '2026-10-23 23:06:45'),
(28, 1, 'sample-5-page-pdf-a4-size.pdf', '58b9a24e07b14940f2bad254649226cf.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 00:12:20', '2026-10-23 00:12:20', '2026-10-23 23:06:45'),
(29, 1, 'sample-5-page-pdf-a4-size.pdf', '7b289731d6a2ba6294549186b2f27a19.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 00:12:38', '2026-10-23 00:12:38', '2026-10-23 23:06:45'),
(30, 1, 'sample-5-page-pdf-a4-size.pdf', '175c4ef1d0ce10ea45e8b7a33bca5306.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 01:27:18', '2026-10-23 01:27:18', '2026-10-23 23:06:45'),
(31, 1, '03_Prototype_Specification.pdf', '695990ec67962e10a1a7bac218ccbb3c.pdf', 'application/pdf', 28505, 2, NULL, 'd50569ec06e0e5f9a8797ef4f548e6f1db264807fb9f93d95ed35e215e08f3db', '2026-10-22 16:46:45', '2026-10-23 16:46:45', '2026-10-23 23:06:45'),
(32, 1, 'U_884118726502663RPOS.pdf', 'a67f59b29ecca7b9765b11047127776e.pdf', 'application/pdf', 3460, 2, NULL, '19281f153e9ac1192cbb6e4da50d6a0c1401074e7ac5865bdd6ae7c2913dc118', '2026-10-22 16:47:44', '2026-10-23 16:47:44', '2026-10-23 23:06:45'),
(33, 1, '.trashed-1795253047-Acct Statement_7165_07102026_18.37.31.pdf', 'a3c4ec9174cd0b3a11d83c19932557d8.pdf', 'application/pdf', 34715, 1, NULL, '30f30d63848e7847855c5549fb9519a66f1af18b21c5efb53daa451eef84b409', '2026-10-22 17:41:08', '2026-10-23 17:41:08', '2026-10-23 23:06:45'),
(34, 1, 'sample-5-page-pdf-a4-size.pdf', '24a5a8249db690dced397004ba507cb5.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 17:46:29', '2026-10-23 17:46:29', '2026-10-23 23:06:45'),
(35, 1, 'sample-5-page-pdf-a4-size.pdf', 'fba6ba97b8e2193b413263f0374943d9.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 23:43:03', '2026-10-23 23:43:03', '2026-11-07 22:33:16'),
(36, 1, 'sample-5-page-pdf-a4-size.pdf', 'e13b2493eef2161d2a391427ced0e658.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 23:46:21', '2026-10-23 23:46:21', '2026-11-07 22:33:16'),
(37, 1, 'sample-5-page-pdf-a4-size.pdf', 'b971af3dffd629254c17e69d3ee9eff4.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 23:48:06', '2026-10-23 23:48:06', '2026-11-07 22:33:16'),
(38, 1, 'sample-5-page-pdf-a4-size.pdf', '9fcc11293427bd89b286dc5b9edc7bba.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 23:49:05', '2026-10-23 23:49:05', '2026-11-07 22:33:16'),
(39, 1, 'sample-5-page-pdf-a4-size.pdf', 'c52a2844d1981a2d3b45429e8993b70a.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 23:54:20', '2026-10-23 23:54:20', '2026-11-07 22:33:16'),
(40, 1, 'sample-5-page-pdf-a4-size.pdf', '1360a01cf429f271e825370ba11c6aa6.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-22 23:59:34', '2026-10-23 23:59:34', '2026-11-07 22:33:16'),
(41, 1, 'sample-5-page-pdf-a4-size.pdf', 'ec6a797634dd93c6fb3f9aef9d34c4dc.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-23 00:03:23', '2026-10-24 00:03:23', '2026-11-07 22:33:16'),
(42, 1, 'sample-5-page-pdf-a4-size.pdf', 'a97bf6a6fa1cb8948723cf4b0c73edc4.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-23 00:39:32', '2026-10-24 00:39:32', '2026-11-07 22:33:16'),
(43, 1, 'sample-5-page-pdf-a4-size.pdf', '26b5b427060d6032faf9466f73d7fab0.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-24 00:26:37', '2026-10-25 00:26:37', '2026-11-07 22:33:16'),
(44, 1, 'sample-5-page-pdf-a4-size.pdf', 'ce615c9b6e858f2359887799e21598ed.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-24 00:28:35', '2026-10-25 00:28:35', '2026-11-07 22:33:16'),
(45, 1, 'Print Queued — ORANGE__PRINT.pdf', 'ece0b0e0e32b9ad6dc60a803806994d8.pdf', 'application/pdf', 289205, 2, NULL, '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-10-24 00:41:25', '2026-10-25 00:41:25', '2026-11-07 22:33:16'),
(46, 1, 'Print Queued — ORANGE__PRINT.pdf', '15bdff20cf74280c45e930973be7855f.pdf', 'application/pdf', 289205, 2, NULL, '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-10-24 00:43:33', '2026-10-25 00:43:33', '2026-11-07 22:33:16'),
(47, 1, 'Print Queued — ORANGE__PRINT.pdf', 'd144d647c1c9909657924d86d3b2f8f3.pdf', 'application/pdf', 289205, 2, NULL, '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-10-24 00:48:23', '2026-10-25 00:48:23', '2026-11-07 22:33:16'),
(48, 1, 'Print Queued — ORANGE__PRINT.pdf', '9ea723e82a7dd2910df2946255a2806b.pdf', 'application/pdf', 289205, 2, NULL, '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-10-24 00:51:03', '2026-10-25 00:51:03', '2026-11-07 22:33:16'),
(49, 1, 'sample-5-page-pdf-a4-size.pdf', '2b5da3065d76c7a4aa7a86c535f1eb31.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-24 00:56:10', '2026-10-25 00:56:10', '2026-11-07 22:33:16'),
(50, 1, 'U_884118726502663RPOS.pdf', '6adcfe5a93738f79749ead0755896551.pdf', 'application/pdf', 3460, 2, NULL, '19281f153e9ac1192cbb6e4da50d6a0c1401074e7ac5865bdd6ae7c2913dc118', '2026-10-24 00:57:32', '2026-10-25 00:57:32', '2026-11-07 22:33:16'),
(51, 1, 'Print Queued — ORANGE__PRINT.pdf', '2ebc5ad0ad341d44e0ebbd0f03a1adbd.pdf', 'application/pdf', 289205, 2, NULL, '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-10-26 15:21:17', '2026-10-27 15:21:17', '2026-11-07 22:33:16'),
(52, 1, 'NU710331181306282_Eticket.pdf', '61015db6471fa9b49f8a42145dfe6291.pdf', 'application/pdf', 43290, 2, NULL, 'badccd75214fa8601f16c2923dad84a1c93041715b2aef6ec2bfc9d069b0ae00', '2026-10-26 15:28:27', '2026-10-27 15:28:27', '2026-11-07 22:33:16'),
(53, 1, 'sample-5-page-pdf-a4-size.pdf', '68f0d8450bca0db6b5877c12af87e2e7.pdf', 'application/pdf', 123179, 5, NULL, 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-26 15:31:18', '2026-10-27 15:31:18', '2026-11-07 22:33:16'),
(54, 1, '.trashed-1795253047-Acct Statement_7165_07102026_18.37.31.pdf', 'e95fc285086378adb6e62f4aa2eb9f70.pdf', 'application/pdf', 34715, 1, NULL, '30f30d63848e7847855c5549fb9519a66f1af18b21c5efb53daa451eef84b409', '2026-10-26 15:43:43', '2026-10-27 15:43:43', '2026-11-07 22:33:16'),
(55, 1, 'U_884118726502663RPOS.pdf', 'bece2108db58bc936fa6ec50eec8a267.pdf', 'application/pdf', 3460, 2, NULL, '19281f153e9ac1192cbb6e4da50d6a0c1401074e7ac5865bdd6ae7c2913dc118', '2026-10-26 15:56:43', '2026-10-27 15:56:43', '2026-11-07 22:33:16'),
(56, 2, 'image-doc (1).pdf', '98a4ee0677aec16540e1c42ce78ba5f5.pdf', 'application/pdf', 8361227, 6, NULL, '89d41043d0f7a411545a67c18a7caeae472dbb307561564704603747730f8cbf', '2026-10-26 16:06:47', '2026-10-27 16:06:47', '2026-11-07 22:33:16'),
(57, 2, 'image-doc (1).pdf', 'ed50c48c5321a2cd1b52a5adef3b6af8.pdf', 'application/pdf', 8361227, 6, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":6,\"amount\":12,\"pricing_id\":1}', '89d41043d0f7a411545a67c18a7caeae472dbb307561564704603747730f8cbf', '2026-10-26 16:11:37', '2026-10-27 16:11:37', '2026-11-07 22:33:16'),
(58, 1, 'Print Queued — ORANGE__PRINT.pdf', 'b48f8ad325a8db471ffbb802c42b4a35.pdf', 'application/pdf', 289205, 2, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":2,\"amount\":4,\"pricing_id\":1}', '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-10-26 17:00:00', '2026-10-27 17:00:00', '2026-11-07 22:33:16'),
(59, 1, 'sample-5-page-pdf-a4-size.pdf', '5a37244960feb1d28fea57c86e100e72.pdf', 'application/pdf', 123179, 5, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":5,\"amount\":10,\"pricing_id\":1}', 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-26 18:11:31', '2026-10-27 18:11:31', '2026-11-07 22:33:16'),
(60, 1, 'sample-5-page-pdf-a4-size.pdf', '404d2d327d842b7b593973b04574b4e8.pdf', 'application/pdf', 123179, 5, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":5,\"amount\":10,\"pricing_id\":1}', 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-26 18:49:30', '2026-10-27 18:49:30', '2026-11-07 22:33:16'),
(61, 1, 'Print Queued — ORANGE__PRINT.pdf', '811a3124ee7369fa9db688c878ccc62d.pdf', 'application/pdf', 289205, 2, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":2,\"amount\":4,\"pricing_id\":1}', '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-10-26 19:04:34', '2026-10-27 19:04:34', '2026-11-07 22:33:16'),
(62, 1, 'Print Queued — ORANGE__PRINT.pdf', 'd6be536ce650b823ce4db8ec2901a678.pdf', 'application/pdf', 289205, 2, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":2,\"amount\":4,\"pricing_id\":1}', '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-10-26 20:45:51', '2026-10-27 20:45:51', '2026-11-07 22:33:16'),
(63, 1, 'TN POLICE VERIFICATION CERTIFICATE .pdf', '9feac6148b3e0c592fac620b33529a13.pdf', 'application/pdf', 53014, 1, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":1,\"amount\":2,\"pricing_id\":1}', '04f3b1e00ffc6f981fd4a6c434ab42a93004d302fd6c2dc8c38c63ee9aed4bd2', '2026-10-26 20:50:04', '2026-10-27 20:50:04', '2026-11-07 22:33:16'),
(64, 1, 'TN POLICE VERIFICATION CERTIFICATE .pdf', '16de7d51b75094c5ef8c1cbf323ac7b1.pdf', 'application/pdf', 53014, 1, NULL, '04f3b1e00ffc6f981fd4a6c434ab42a93004d302fd6c2dc8c38c63ee9aed4bd2', '2026-10-26 20:54:05', '2026-10-27 20:54:05', '2026-11-07 22:33:16'),
(65, 1, 'sample-5-page-pdf-a4-size.pdf', '6694aba40a0a5c1ff03ff823de58ff0e.pdf', 'application/pdf', 123179, 5, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":5,\"amount\":10,\"pricing_id\":1}', 'f48bc569b1e96bb9c3d952b71876bdb747620320fa143e4beaaa436113bda572', '2026-10-26 22:24:49', '2026-10-27 22:24:49', '2026-11-07 22:33:16'),
(66, 1, 'Print Queued — ORANGE__PRINT.pdf', 'ef8dd195ddd0181db92159ab1a921981.pdf', 'application/pdf', 289205, 2, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":2,\"amount\":4,\"pricing_id\":1}', '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-10-26 23:14:59', '2026-10-27 23:14:59', '2026-11-07 22:33:16'),
(67, 1, 'Print Queued — ORANGE__PRINT.pdf', 'dcefad62dde8194c74b6520caa320a2a.pdf', 'application/pdf', 289205, 2, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":2,\"amount\":4,\"pricing_id\":1}', '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-10-30 11:55:46', '2026-10-31 11:55:46', '2026-11-07 22:33:16'),
(68, 1, 'Print Queued — ORANGE__PRINT.pdf', 'ddecb20ccb8ec7ee29363fdb7bfce4c0.pdf', 'application/pdf', 289205, 2, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":2,\"amount\":4,\"pricing_id\":1}', '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-11-01 17:21:29', '2026-11-02 17:21:29', '2026-11-07 22:33:16'),
(69, 1, 'Print Queued — ORANGE__PRINT.pdf', '517be33b61726af92cd3195cff89063d.pdf', 'application/pdf', 289205, 2, NULL, '3b259cf144020770639c51d600ea02475347c9e9fedf0e9f3e33430f55b1542f', '2026-11-01 17:59:36', '2026-11-02 17:59:36', '2026-11-07 22:33:16'),
(70, 2, 'image-doc (1).pdf', '8bbac6938f998a463cb52cf44e4115a0.pdf', 'application/pdf', 8361227, 6, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":6,\"amount\":12,\"pricing_id\":1}', '89d41043d0f7a411545a67c18a7caeae472dbb307561564704603747730f8cbf', '2026-11-01 22:37:33', '2026-11-02 22:37:33', '2026-11-07 22:33:16'),
(71, 2, 'image-doc (1).pdf', '144f3eb1495420e032c628f911de907f.pdf', 'application/pdf', 8361227, 6, NULL, '89d41043d0f7a411545a67c18a7caeae472dbb307561564704603747730f8cbf', '2026-11-01 22:50:25', '2026-11-02 22:50:25', '2026-11-07 22:33:16'),
(72, 2, 'image-doc (1).pdf', 'f82ca229f704a47977fcf5f20791c90d.pdf', 'application/pdf', 8361227, 6, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"6\",\"pages_to_print\":1,\"amount\":2,\"pricing_id\":1}', '89d41043d0f7a411545a67c18a7caeae472dbb307561564704603747730f8cbf', '2026-11-01 22:58:45', '2026-11-02 22:58:45', '2026-11-07 22:33:16'),
(73, 2, 'image-doc (1).pdf', '7576c2162b83d8ab220f06746d12c0aa.pdf', 'application/pdf', 8361227, 6, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":6,\"amount\":12,\"pricing_id\":1}', '89d41043d0f7a411545a67c18a7caeae472dbb307561564704603747730f8cbf', '2026-11-01 23:13:07', '2026-11-02 23:13:07', '2026-11-07 22:33:16'),
(74, 2, 'image-doc (1).pdf', '94978cfdecd36c633e97096bdd208fb2.pdf', 'application/pdf', 8361227, 6, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":6,\"amount\":12,\"pricing_id\":1}', '89d41043d0f7a411545a67c18a7caeae472dbb307561564704603747730f8cbf', '2026-11-01 23:16:50', '2026-11-02 23:16:50', '2026-11-07 22:33:16'),
(75, 2, 'image-doc (1).pdf', 'a4c76fdabf4ef16256ce9b62aee746f1.pdf', 'application/pdf', 8361227, 6, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":6,\"amount\":12,\"pricing_id\":1}', '89d41043d0f7a411545a67c18a7caeae472dbb307561564704603747730f8cbf', '2026-11-01 23:21:44', '2026-11-02 23:21:44', '2026-11-07 22:33:16'),
(76, 2, 'image-doc (1).pdf', '2ef9c88a5227c2f9225470b7041651b2.pdf', 'application/pdf', 8361227, 6, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":6,\"amount\":12,\"pricing_id\":1}', '89d41043d0f7a411545a67c18a7caeae472dbb307561564704603747730f8cbf', '2026-11-01 23:27:13', '2026-11-02 23:27:13', '2026-11-07 22:33:16'),
(77, 2, 'image-doc (1).pdf', '547a9a3ff52c76086457a2f20856e670.pdf', 'application/pdf', 8361227, 6, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":6,\"amount\":12,\"pricing_id\":1}', '89d41043d0f7a411545a67c18a7caeae472dbb307561564704603747730f8cbf', '2026-11-01 23:29:46', '2026-11-02 23:29:46', '2026-11-07 22:33:16'),
(78, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', 'db1eb57ecc0c2a739d7f44ba63661f0f.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 09:34:00', '2026-11-08 09:34:00', '2026-11-27 11:28:19'),
(79, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', '63fd7b89eef0e4665e14c0939f4a611f.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 10:39:18', '2026-11-08 10:39:18', '2026-11-27 11:28:19'),
(80, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', '4badb59c58688e5c806329bbb639794e.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 10:48:27', '2026-11-08 10:48:27', '2026-11-27 11:28:19'),
(81, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', '0beedd5e9e08b742b6e9156abf0636c2.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 11:20:37', '2026-11-08 11:20:37', '2026-11-27 11:28:19'),
(82, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', '82ac65d6a0e9f24b8ca3213c88a4d30a.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 11:45:27', '2026-11-08 11:45:27', '2026-11-27 11:28:19'),
(83, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', 'a0a988f68596437eb42f8d41d2f73659.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 12:01:26', '2026-11-08 12:01:26', '2026-11-27 11:28:19'),
(84, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', '00adb4c0a0dd7e8b86567af7696473e9.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 13:21:02', '2026-11-08 13:21:02', '2026-11-27 11:28:19'),
(85, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', '97b7f24d86cd6f75f75620769828e8cf.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 13:27:54', '2026-11-08 13:27:54', '2026-11-27 11:28:20'),
(86, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', 'ba76f2fb5a6782fef120473737a440e8.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 13:39:09', '2026-11-08 13:39:09', '2026-11-27 11:28:20'),
(87, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', '86baafd0c6159182e00f36090015c76b.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 13:42:12', '2026-11-08 13:42:12', '2026-11-27 11:28:20'),
(88, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', '3dd8e504b5d536515523896fa05beca2.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-07 13:59:18', '2026-11-08 13:59:18', '2026-11-27 11:28:20'),
(89, 1, 'WORKMEN COMPENSATION POLICY 1716822725P118645935 (1).pdf', '7ebc00ca8e945824eea9ce6d5385110a.pdf', 'application/pdf', 111890, 4, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":4,\"amount\":8,\"pricing_id\":1}', '7fc8091c1e644946584beff5f858f59d7554ff42f61843439e7188f89421794b', '2026-11-09 01:33:33', '2026-11-10 01:33:33', '2026-11-27 11:28:20'),
(90, 1, 'ui-animation-components.pdf', 'a2bd18607ff1ac1757cb69c6f5603566.pdf', 'application/pdf', 2145604, 28, '{\"copies\":1,\"print_side\":\"single\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":28,\"amount\":56,\"pricing_id\":1}', 'fcf4919d176cf85ef91b26940164bffd64f4506f21c7e3092219f47e8cdf91da', '2026-11-09 10:27:29', '2026-11-10 10:27:29', '2026-11-27 11:28:20'),
(91, 3, 'TNPSC-Group-4-Qualification.pdf', '5be5e915611c10cf964984c1af9a4355.pdf', 'application/pdf', 228740, 5, '{\"copies\":1,\"print_side\":\"double\",\"orientation\":\"auto\",\"page_range\":\"\",\"pages_to_print\":5,\"amount\":8,\"pricing_id\":1}', '6575f92d6d536d90dd596b03d380ac85022032aca5583de7ff1c9dcb58f5b2cb', '2026-11-27 11:32:15', '2026-11-28 11:32:15', '2026-11-28 16:43:09');

-- --------------------------------------------------------

--
-- Table structure for table `feedback`
--

CREATE TABLE `feedback` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `job_id` bigint(20) UNSIGNED DEFAULT NULL,
  `customer_id` bigint(20) UNSIGNED DEFAULT NULL,
  `rating` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `comment` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `feedback`
--

INSERT INTO `feedback` (`id`, `job_id`, `customer_id`, `rating`, `comment`, `created_at`) VALUES
(1, 47, 1, 5, NULL, '2026-11-07 10:39:33');

-- --------------------------------------------------------

--
-- Table structure for table `machines`
--

CREATE TABLE `machines` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `machine_code` varchar(32) NOT NULL,
  `name` varchar(100) NOT NULL,
  `location` varchar(200) DEFAULT NULL,
  `kiosk_image` varchar(255) DEFAULT NULL,
  `kiosk_video` varchar(255) DEFAULT NULL,
  `api_token_hash` char(64) NOT NULL,
  `status` enum('online','offline','unknown','error') NOT NULL DEFAULT 'unknown',
  `enable_static_qr` tinyint(1) DEFAULT 1,
  `enable_pin_entry` tinyint(1) DEFAULT 1,
  `is_sold` tinyint(1) DEFAULT 1,
  `custom_price_a4` decimal(8,2) DEFAULT NULL,
  `printer_ready` tinyint(1) NOT NULL DEFAULT 0,
  `last_seen_at` datetime DEFAULT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `machines`
--

INSERT INTO `machines` (`id`, `machine_code`, `name`, `location`, `kiosk_image`, `kiosk_video`, `api_token_hash`, `status`, `enable_static_qr`, `enable_pin_entry`, `is_sold`, `custom_price_a4`, `printer_ready`, `last_seen_at`, `enabled`, `created_at`) VALUES
(1, 'OP-A3EE85', 'Orange demo', 'Coimbatore', 'kiosk_6af1d1cf94960.webp', NULL, '6924e0033ad912421941b1352d927f93525d22a49087bcafe7939a3759e1c88f', 'offline', 1, 1, 0, NULL, 0, NULL, 1, '2026-10-21 21:26:58');

-- --------------------------------------------------------

--
-- Table structure for table `machine_admins`
--

CREATE TABLE `machine_admins` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `machine_id` bigint(20) UNSIGNED NOT NULL,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `moderation_reports`
--

CREATE TABLE `moderation_reports` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED NOT NULL,
  `reporter_id` bigint(20) UNSIGNED DEFAULT NULL,
  `reason` varchar(200) NOT NULL,
  `status` enum('open','reviewed','dismissed') NOT NULL DEFAULT 'open',
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `otp_sessions`
--

CREATE TABLE `otp_sessions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `customer_id` bigint(20) UNSIGNED DEFAULT NULL,
  `phone` varchar(15) NOT NULL,
  `otp_hash` char(64) NOT NULL,
  `purpose` varchar(32) NOT NULL DEFAULT 'login',
  `attempts` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `max_attempts` tinyint(3) UNSIGNED NOT NULL DEFAULT 5,
  `expires_at` datetime NOT NULL,
  `verified_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `otp_sessions`
--

INSERT INTO `otp_sessions` (`id`, `customer_id`, `phone`, `otp_hash`, `purpose`, `attempts`, `max_attempts`, `expires_at`, `verified_at`, `created_at`) VALUES
(1, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 21:47:50', NULL, '2026-10-21 21:42:50'),
(2, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 21:49:11', NULL, '2026-10-21 21:44:11'),
(3, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 21:49:28', NULL, '2026-10-21 21:44:28'),
(4, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 21:50:20', NULL, '2026-10-21 21:45:20'),
(5, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 21:53:17', NULL, '2026-10-21 21:48:17'),
(6, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 22:09:25', NULL, '2026-10-21 22:04:25'),
(7, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 22:16:34', NULL, '2026-10-21 22:11:34'),
(8, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 22:19:37', NULL, '2026-10-21 22:14:37'),
(9, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 22:32:29', NULL, '2026-10-21 22:27:29'),
(10, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 22:47:20', NULL, '2026-10-21 22:42:20'),
(11, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 22:48:38', NULL, '2026-10-21 22:43:38'),
(12, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 22:56:49', NULL, '2026-10-21 22:51:49'),
(13, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 23:11:21', NULL, '2026-10-21 23:06:21'),
(14, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 23:32:12', NULL, '2026-10-21 23:27:12'),
(15, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-21 23:52:40', NULL, '2026-10-21 23:47:40'),
(16, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 00:06:27', NULL, '2026-10-22 00:01:27'),
(17, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 00:13:15', NULL, '2026-10-22 00:08:15'),
(18, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 00:15:28', NULL, '2026-10-22 00:10:28'),
(19, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 00:17:11', NULL, '2026-10-22 00:12:11'),
(20, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 00:18:08', NULL, '2026-10-22 00:13:08'),
(21, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 01:32:02', NULL, '2026-10-22 01:27:02'),
(22, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 16:51:25', NULL, '2026-10-22 16:46:25'),
(23, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 17:45:34', NULL, '2026-10-22 17:40:34'),
(24, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 17:51:18', NULL, '2026-10-22 17:46:18'),
(25, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 17:57:10', NULL, '2026-10-22 17:52:10'),
(26, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 18:02:09', NULL, '2026-10-22 17:57:09'),
(27, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 23:47:30', NULL, '2026-10-22 23:42:30'),
(28, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 23:51:08', NULL, '2026-10-22 23:46:08'),
(29, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 23:53:56', NULL, '2026-10-22 23:48:56'),
(30, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-22 23:59:11', NULL, '2026-10-22 23:54:11'),
(31, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-23 00:04:22', NULL, '2026-10-22 23:59:22'),
(32, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-23 00:08:14', NULL, '2026-10-23 00:03:14'),
(33, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-23 00:44:24', NULL, '2026-10-23 00:39:24'),
(34, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-24 00:31:22', NULL, '2026-10-24 00:26:22'),
(35, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-24 00:33:23', NULL, '2026-10-24 00:28:23'),
(36, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-24 00:46:11', NULL, '2026-10-24 00:41:11'),
(37, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-24 00:48:11', NULL, '2026-10-24 00:43:11'),
(38, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-24 00:53:13', NULL, '2026-10-24 00:48:13'),
(39, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-24 00:55:55', NULL, '2026-10-24 00:50:55'),
(40, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-24 01:00:59', NULL, '2026-10-24 00:55:59'),
(41, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-24 01:01:40', NULL, '2026-10-24 00:56:40'),
(42, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-24 01:02:14', NULL, '2026-10-24 00:57:14'),
(43, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 15:26:01', NULL, '2026-10-26 15:21:01'),
(44, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 15:33:10', NULL, '2026-10-26 15:28:10'),
(45, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 15:36:05', NULL, '2026-10-26 15:31:05'),
(46, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 15:48:33', NULL, '2026-10-26 15:43:33'),
(47, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 16:01:21', NULL, '2026-10-26 15:56:21'),
(48, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 16:07:28', NULL, '2026-10-26 16:02:28'),
(49, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 16:11:29', NULL, '2026-10-26 16:06:29'),
(50, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 16:16:18', NULL, '2026-10-26 16:11:18'),
(51, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 17:04:47', NULL, '2026-10-26 16:59:47'),
(52, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 18:16:20', NULL, '2026-10-26 18:11:20'),
(53, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 18:34:27', NULL, '2026-10-26 18:29:27'),
(54, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 18:34:52', NULL, '2026-10-26 18:29:52'),
(55, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 18:54:19', NULL, '2026-10-26 18:49:19'),
(56, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 19:08:36', NULL, '2026-10-26 19:03:36'),
(57, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 20:50:37', NULL, '2026-10-26 20:45:37'),
(58, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 20:54:24', NULL, '2026-10-26 20:49:24'),
(59, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 20:58:50', NULL, '2026-10-26 20:53:50'),
(60, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 21:10:54', NULL, '2026-10-26 21:05:54'),
(61, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 21:11:02', NULL, '2026-10-26 21:06:02'),
(62, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 21:11:15', NULL, '2026-10-26 21:06:15'),
(63, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 21:20:14', NULL, '2026-10-26 21:15:14'),
(64, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 21:23:57', NULL, '2026-10-26 21:18:57'),
(65, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 21:42:01', NULL, '2026-10-26 21:37:01'),
(66, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 21:46:23', NULL, '2026-10-26 21:41:23'),
(67, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:10:53', NULL, '2026-10-26 22:05:53'),
(68, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:13:13', NULL, '2026-10-26 22:08:13'),
(69, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:21:39', NULL, '2026-10-26 22:16:39'),
(70, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:29:34', NULL, '2026-10-26 22:24:34'),
(71, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:32:13', NULL, '2026-10-26 22:27:13'),
(72, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:37:08', NULL, '2026-10-26 22:32:08'),
(73, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:39:13', NULL, '2026-10-26 22:34:13'),
(74, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:42:18', NULL, '2026-10-26 22:37:18'),
(75, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:44:59', NULL, '2026-10-26 22:39:59'),
(76, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:47:52', NULL, '2026-10-26 22:42:52'),
(77, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:57:15', NULL, '2026-10-26 22:52:15'),
(78, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 22:57:15', NULL, '2026-10-26 22:52:15'),
(79, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:16:08', NULL, '2026-10-26 23:11:08'),
(80, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:19:30', NULL, '2026-10-26 23:14:30'),
(81, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:22:42', NULL, '2026-10-26 23:17:42'),
(82, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:24:54', NULL, '2026-10-26 23:19:54'),
(83, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:28:41', NULL, '2026-10-26 23:23:41'),
(84, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:31:07', NULL, '2026-10-26 23:26:07'),
(85, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:33:21', NULL, '2026-10-26 23:28:21'),
(86, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:35:31', NULL, '2026-10-26 23:30:31'),
(87, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:39:15', NULL, '2026-10-26 23:34:15'),
(88, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:42:36', NULL, '2026-10-26 23:37:36'),
(89, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-26 23:47:15', NULL, '2026-10-26 23:42:15'),
(90, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-10-30 12:00:31', NULL, '2026-10-30 11:55:31'),
(91, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 17:26:13', NULL, '2026-11-01 17:21:13'),
(92, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 17:57:14', NULL, '2026-11-01 17:52:14'),
(93, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 18:04:22', NULL, '2026-11-01 17:59:22'),
(94, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 18:04:22', NULL, '2026-11-01 17:59:22'),
(95, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 18:06:24', NULL, '2026-11-01 18:01:24'),
(96, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 18:08:13', NULL, '2026-11-01 18:03:13'),
(97, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 18:11:15', NULL, '2026-11-01 18:06:15'),
(98, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 18:12:48', NULL, '2026-11-01 18:07:48'),
(99, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 22:41:22', NULL, '2026-11-01 22:36:22'),
(100, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 22:42:11', NULL, '2026-11-01 22:37:11'),
(101, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 22:55:04', NULL, '2026-11-01 22:50:04'),
(102, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 22:55:54', NULL, '2026-11-01 22:50:54'),
(103, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 22:59:23', NULL, '2026-11-01 22:54:23'),
(104, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 23:03:18', NULL, '2026-11-01 22:58:18'),
(105, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 23:17:56', NULL, '2026-11-01 23:12:56'),
(106, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 23:21:35', NULL, '2026-11-01 23:16:35'),
(107, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 23:26:27', NULL, '2026-11-01 23:21:27'),
(108, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 23:32:01', NULL, '2026-11-01 23:27:01'),
(109, NULL, '9123456789', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-01 23:34:33', NULL, '2026-11-01 23:29:33'),
(110, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 09:37:51', NULL, '2026-11-07 09:32:51'),
(111, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 10:44:04', NULL, '2026-11-07 10:39:04'),
(112, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 10:53:14', NULL, '2026-11-07 10:48:14'),
(113, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 11:25:28', NULL, '2026-11-07 11:20:28'),
(114, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 11:50:15', NULL, '2026-11-07 11:45:15'),
(115, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 12:05:51', NULL, '2026-11-07 12:00:51'),
(116, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 12:06:16', NULL, '2026-11-07 12:01:16'),
(117, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 12:06:16', NULL, '2026-11-07 12:01:16'),
(118, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 13:25:55', NULL, '2026-11-07 13:20:55'),
(119, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 13:32:46', NULL, '2026-11-07 13:27:46'),
(120, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 13:44:01', NULL, '2026-11-07 13:39:01'),
(121, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 13:47:04', NULL, '2026-11-07 13:42:04'),
(122, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-07 14:04:10', NULL, '2026-11-07 13:59:10'),
(123, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-09 01:38:07', NULL, '2026-11-09 01:33:07'),
(124, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-09 09:33:05', NULL, '2026-11-09 09:28:05'),
(125, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-09 09:39:22', NULL, '2026-11-09 09:34:22'),
(126, NULL, '9898656521', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-09 10:32:15', NULL, '2026-11-09 10:27:15'),
(127, NULL, '9876543210', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'login', 0, 5, '2026-11-27 11:36:46', NULL, '2026-11-27 11:31:46');

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `job_id` bigint(20) UNSIGNED NOT NULL,
  `provider` enum('demo','razorpay','phonepe','manual') NOT NULL DEFAULT 'demo',
  `provider_ref` varchar(120) DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `currency` char(3) NOT NULL DEFAULT 'INR',
  `status` enum('created','pending','paid','failed','refunded','cancelled') NOT NULL DEFAULT 'created',
  `verification_method` varchar(32) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `paid_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`id`, `job_id`, `provider`, `provider_ref`, `amount`, `currency`, `status`, `verification_method`, `created_at`, `paid_at`) VALUES
(1, 1, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-10-21 23:24:32', '2026-10-21 23:24:32'),
(2, 2, 'demo', NULL, 10.00, 'INR', 'paid', 'demo', '2026-10-21 23:25:00', '2026-10-21 23:25:00'),
(3, 3, 'demo', NULL, 18.00, 'INR', 'paid', 'demo', '2026-10-21 23:28:11', '2026-10-21 23:28:11'),
(4, 4, 'demo', NULL, 24.00, 'INR', 'paid', 'demo', '2026-10-21 23:49:03', '2026-10-21 23:49:03'),
(5, 5, 'demo', NULL, 30.00, 'INR', 'paid', 'demo', '2026-10-22 00:02:07', '2026-10-22 00:02:07'),
(6, 6, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-10-22 00:08:42', '2026-10-22 00:08:42'),
(7, 7, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-22 01:27:31', '2026-10-22 01:27:31'),
(8, 8, 'demo', NULL, 3.00, 'INR', 'paid', 'demo', '2026-10-22 16:47:28', '2026-10-22 16:47:28'),
(9, 9, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-22 16:47:51', '2026-10-22 16:47:51'),
(10, 10, 'demo', NULL, 2.00, 'INR', 'paid', 'demo', '2026-10-22 17:41:20', '2026-10-22 17:41:20'),
(11, 11, 'demo', NULL, 10.00, 'INR', 'paid', 'demo', '2026-10-22 17:46:54', '2026-10-22 17:46:54'),
(12, 12, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-10-22 23:43:17', '2026-10-22 23:43:17'),
(13, 13, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-10-22 23:46:48', '2026-10-22 23:46:48'),
(14, 14, 'demo', NULL, 10.00, 'INR', 'paid', 'demo', '2026-10-23 00:03:29', '2026-10-23 00:03:29'),
(15, 15, 'demo', NULL, 10.00, 'INR', 'paid', 'demo', '2026-10-23 00:39:41', '2026-10-23 00:39:41'),
(16, 16, 'demo', NULL, 30.00, 'INR', 'paid', 'demo', '2026-10-24 00:29:20', '2026-10-24 00:29:20'),
(17, 17, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-24 00:41:31', '2026-10-24 00:41:31'),
(18, 18, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-24 00:43:36', '2026-10-24 00:43:36'),
(19, 19, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-24 00:48:29', '2026-10-24 00:48:29'),
(20, 20, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-24 00:51:12', '2026-10-24 00:51:12'),
(21, 21, 'demo', NULL, 10.00, 'INR', 'paid', 'demo', '2026-10-24 00:56:15', '2026-10-24 00:56:15'),
(22, 22, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-24 00:57:37', '2026-10-24 00:57:37'),
(23, 23, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-26 15:21:27', '2026-10-26 15:21:27'),
(24, 24, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-26 15:28:35', '2026-10-26 15:28:35'),
(25, 25, 'demo', NULL, 10.00, 'INR', 'paid', 'demo', '2026-10-26 15:31:22', '2026-10-26 15:31:22'),
(26, 26, 'demo', NULL, 2.00, 'INR', 'paid', 'demo', '2026-10-26 15:43:48', '2026-10-26 15:43:48'),
(27, 27, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-26 15:56:49', '2026-10-26 15:56:49'),
(28, 28, 'demo', NULL, 12.00, 'INR', 'paid', 'demo', '2026-10-26 16:06:54', '2026-10-26 16:06:54'),
(29, 29, 'demo', NULL, 12.00, 'INR', 'paid', 'demo', '2026-10-26 16:11:59', '2026-10-26 16:11:59'),
(30, 30, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-26 17:00:05', '2026-10-26 17:00:05'),
(31, 31, 'demo', NULL, 10.00, 'INR', 'paid', 'demo', '2026-10-26 18:11:34', '2026-10-26 18:11:34'),
(32, 32, 'demo', NULL, 10.00, 'INR', 'paid', 'demo', '2026-10-26 18:49:36', '2026-10-26 18:49:36'),
(33, 33, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-26 20:07:38', '2026-10-26 20:07:38'),
(34, 34, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-26 20:45:54', '2026-10-26 20:45:54'),
(35, 35, 'demo', NULL, 2.00, 'INR', 'paid', 'demo', '2026-10-26 20:50:09', '2026-10-26 20:50:09'),
(36, 36, 'demo', NULL, 10.00, 'INR', 'paid', 'demo', '2026-10-26 22:24:53', '2026-10-26 22:24:53'),
(37, 37, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-26 23:15:04', '2026-10-26 23:15:04'),
(38, 38, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-10-30 11:56:04', '2026-10-30 11:56:04'),
(39, 39, 'demo', NULL, 4.00, 'INR', 'paid', 'demo', '2026-11-01 17:21:32', '2026-11-01 17:21:32'),
(40, 40, 'demo', NULL, 12.00, 'INR', 'paid', 'demo', '2026-11-01 22:37:45', '2026-11-01 22:37:45'),
(41, 41, 'demo', NULL, 12.00, 'INR', 'paid', 'demo', '2026-11-01 23:13:11', '2026-11-01 23:13:11'),
(42, 42, 'demo', NULL, 12.00, 'INR', 'paid', 'demo', '2026-11-01 23:16:54', '2026-11-01 23:16:54'),
(43, 43, 'demo', NULL, 12.00, 'INR', 'paid', 'demo', '2026-11-01 23:21:47', '2026-11-01 23:21:47'),
(44, 44, 'demo', NULL, 12.00, 'INR', 'paid', 'demo', '2026-11-01 23:27:16', '2026-11-01 23:27:16'),
(45, 45, 'demo', NULL, 12.00, 'INR', 'paid', 'demo', '2026-11-01 23:29:48', '2026-11-01 23:29:48'),
(46, 46, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 09:34:04', '2026-11-07 09:34:04'),
(47, 47, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 10:39:21', '2026-11-07 10:39:21'),
(48, 48, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 10:48:30', '2026-11-07 10:48:30'),
(49, 49, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 11:23:09', '2026-11-07 11:23:09'),
(50, 50, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 11:45:30', '2026-11-07 11:45:30'),
(51, 51, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 12:01:32', '2026-11-07 12:01:32'),
(52, 52, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 13:21:06', '2026-11-07 13:21:06'),
(53, 53, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 13:27:56', '2026-11-07 13:27:56'),
(54, 54, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 13:39:11', '2026-11-07 13:39:11'),
(55, 55, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 13:42:14', '2026-11-07 13:42:14'),
(56, 56, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-07 14:00:47', '2026-11-07 14:00:47'),
(57, 57, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-09 01:33:38', '2026-11-09 01:33:38'),
(58, 58, 'demo', NULL, 56.00, 'INR', 'paid', 'demo', '2026-11-09 10:27:45', '2026-11-09 10:27:45'),
(59, 59, 'demo', NULL, 8.00, 'INR', 'paid', 'demo', '2026-11-27 11:32:57', '2026-11-27 11:32:57');

-- --------------------------------------------------------

--
-- Table structure for table `pricing_versions`
--

CREATE TABLE `pricing_versions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `machine_id` bigint(20) UNSIGNED DEFAULT NULL,
  `version_label` varchar(32) NOT NULL,
  `bw_a4_per_page` decimal(8,2) NOT NULL DEFAULT 2.00,
  `bw_a4_duplex_per_page` decimal(8,2) NOT NULL DEFAULT 3.00,
  `bw_a3_per_page` decimal(8,2) NOT NULL DEFAULT 4.00,
  `color_a4_per_page` decimal(8,2) NOT NULL DEFAULT 10.00,
  `color_a3_per_page` decimal(8,2) NOT NULL DEFAULT 20.00,
  `color_enabled` tinyint(1) NOT NULL DEFAULT 0,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pricing_versions`
--

INSERT INTO `pricing_versions` (`id`, `machine_id`, `version_label`, `bw_a4_per_page`, `bw_a4_duplex_per_page`, `bw_a3_per_page`, `color_a4_per_page`, `color_a3_per_page`, `color_enabled`, `active`, `created_at`) VALUES
(1, NULL, '2026-10-v1', 2.00, 3.00, 4.00, 10.00, 20.00, 0, 1, '2026-10-21 20:28:51');

-- --------------------------------------------------------

--
-- Table structure for table `print_jobs`
--

CREATE TABLE `print_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `job_code` varchar(40) NOT NULL,
  `pin` char(6) DEFAULT NULL,
  `customer_id` bigint(20) UNSIGNED DEFAULT NULL,
  `machine_id` bigint(20) UNSIGNED NOT NULL,
  `document_id` bigint(20) UNSIGNED NOT NULL,
  `pricing_id` bigint(20) UNSIGNED NOT NULL,
  `paper_size` enum('A4','A3') NOT NULL DEFAULT 'A4',
  `print_mode` enum('bw','color') NOT NULL DEFAULT 'bw',
  `print_side` enum('single','double') NOT NULL DEFAULT 'single',
  `orientation` enum('auto','portrait','landscape') NOT NULL DEFAULT 'auto',
  `copies` smallint(5) UNSIGNED NOT NULL DEFAULT 1,
  `page_range` varchar(200) NOT NULL DEFAULT 'all',
  `qr_type` enum('dynamic','static') NOT NULL DEFAULT 'dynamic',
  `pages_to_print` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `state` enum('created','uploaded','awaiting_payment','paid','confirmed','queued','printing','completed','failed','cancelled','needs_review','expired') NOT NULL DEFAULT 'created',
  `customer_confirmed_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `print_jobs`
--

INSERT INTO `print_jobs` (`id`, `job_code`, `pin`, `customer_id`, `machine_id`, `document_id`, `pricing_id`, `paper_size`, `print_mode`, `print_side`, `orientation`, `copies`, `page_range`, `qr_type`, `pages_to_print`, `amount`, `state`, `customer_confirmed_at`, `created_at`, `updated_at`) VALUES
(1, 'OPJ-20261021-E1CF', NULL, 1, 1, 20, 1, 'A4', 'bw', 'double', 'auto', 1, '', 'dynamic', 5, 8.00, 'completed', '2026-10-21 23:24:32', '2026-10-21 23:24:32', '2026-10-22 01:18:01'),
(2, 'OPJ-20261021-4A2A', NULL, 1, 1, 21, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 5, 10.00, 'completed', '2026-10-21 23:25:00', '2026-10-21 23:25:00', '2026-10-22 01:30:32'),
(3, 'OPJ-20261021-499D', NULL, 1, 1, 22, 1, 'A4', 'bw', 'double', 'auto', 3, '1-4', 'dynamic', 4, 18.00, 'completed', '2026-10-21 23:28:11', '2026-10-21 23:28:11', '2026-10-23 00:15:32'),
(4, 'OPJ-20261021-EDE9', NULL, 1, 1, 23, 1, 'A4', 'bw', 'single', 'auto', 6, '2,3', 'dynamic', 2, 24.00, 'completed', '2026-10-21 23:49:03', '2026-10-21 23:49:03', '2026-10-23 00:22:05'),
(5, 'OPJ-20261022-3589', NULL, 1, 1, 24, 1, 'A4', 'bw', 'single', 'auto', 3, '', 'dynamic', 5, 30.00, 'completed', '2026-10-22 00:02:07', '2026-10-22 00:02:07', '2026-10-23 00:51:05'),
(6, 'OPJ-20261022-22D8', NULL, 1, 1, 25, 1, 'A4', 'bw', 'double', 'auto', 1, '', 'dynamic', 5, 8.00, 'completed', '2026-10-22 00:08:42', '2026-10-22 00:08:42', '2026-10-23 22:17:27'),
(7, 'OPJ-20261022-86CB', NULL, 1, 1, 30, 1, 'A4', 'bw', 'single', 'auto', 1, '1,3', 'dynamic', 2, 4.00, 'completed', '2026-10-22 01:27:31', '2026-10-22 01:27:31', '2026-10-23 22:15:31'),
(8, 'OPJ-20261022-F1D1', NULL, 1, 1, 31, 1, 'A4', 'bw', 'double', 'auto', 1, '', 'dynamic', 2, 3.00, 'failed', '2026-10-22 16:47:28', '2026-10-22 16:47:28', '2026-10-23 23:06:45'),
(9, 'OPJ-20261022-80C2', NULL, 1, 1, 32, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'failed', '2026-10-22 16:47:51', '2026-10-22 16:47:51', '2026-10-23 23:06:45'),
(10, 'OPJ-20261022-1B34', NULL, 1, 1, 33, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 1, 2.00, 'failed', '2026-10-22 17:41:20', '2026-10-22 17:41:20', '2026-10-23 22:20:17'),
(11, 'OPJ-20261022-96A5', NULL, 1, 1, 34, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 5, 10.00, 'failed', '2026-10-22 17:46:54', '2026-10-22 17:46:54', '2026-10-23 22:21:18'),
(12, 'OPJ-20261022-D970', NULL, 1, 1, 35, 1, 'A4', 'bw', 'double', 'auto', 1, '', 'dynamic', 5, 8.00, 'failed', '2026-10-22 23:43:17', '2026-10-22 23:43:17', '2026-10-23 23:06:45'),
(13, 'OPJ-20261022-849C', NULL, 1, 1, 36, 1, 'A4', 'bw', 'double', 'auto', 1, '', 'dynamic', 5, 8.00, 'failed', '2026-10-22 23:46:48', '2026-10-22 23:46:48', '2026-10-23 22:23:18'),
(14, 'OPJ-20261023-CA8B', '644987', 1, 1, 41, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 5, 10.00, 'completed', '2026-10-23 00:03:29', '2026-10-23 00:03:29', '2026-10-23 00:20:58'),
(15, 'OPJ-20261023-4BA7', '975370', 1, 1, 42, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 5, 10.00, 'completed', '2026-10-23 00:39:41', '2026-10-23 00:39:41', '2026-10-23 00:47:53'),
(16, 'OPJ-20261024-6FED', '130918', 1, 1, 44, 1, 'A4', 'bw', 'single', 'auto', 3, '', 'dynamic', 5, 30.00, 'failed', '2026-10-24 00:29:20', '2026-10-24 00:29:20', '2026-10-24 00:43:01'),
(17, 'OPJ-20261024-0CB4', '302721', 1, 1, 45, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'static', 2, 4.00, 'completed', '2026-10-24 00:41:31', '2026-10-24 00:41:31', '2026-10-24 00:42:33'),
(18, 'OPJ-20261024-A96C', '399301', 1, 1, 46, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'completed', '2026-10-24 00:43:36', '2026-10-24 00:43:36', '2026-10-24 00:44:27'),
(19, 'OPJ-20261024-637D', '901228', 1, 1, 47, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'static', 2, 4.00, 'completed', '2026-10-24 00:48:29', '2026-10-24 00:48:29', '2026-10-24 00:51:28'),
(20, 'OPJ-20261024-A952', '625125', 1, 1, 48, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'completed', '2026-10-24 00:51:12', '2026-10-24 00:51:12', '2026-10-24 00:52:35'),
(21, 'OPJ-20261024-677B', '782219', 1, 1, 49, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'static', 5, 10.00, 'completed', '2026-10-24 00:56:15', '2026-10-24 00:56:15', '2026-10-24 00:57:36'),
(22, 'OPJ-20261024-177F', '500478', 1, 1, 50, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'completed', '2026-10-24 00:57:37', '2026-10-24 00:57:37', '2026-10-24 00:58:22'),
(23, 'OPJ-20261026-8740', '508224', 1, 1, 51, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'expired', '2026-10-26 15:21:27', '2026-10-26 15:21:27', '2026-11-07 22:33:16'),
(24, 'OPJ-20261026-B05F', '793117', 1, 1, 52, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'expired', '2026-10-26 15:28:35', '2026-10-26 15:28:35', '2026-11-07 22:33:16'),
(25, 'OPJ-20261026-A1EF', '914196', 1, 1, 53, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 5, 10.00, 'expired', '2026-10-26 15:31:22', '2026-10-26 15:31:22', '2026-11-07 22:33:16'),
(26, 'OPJ-20261026-8837', '104334', 1, 1, 54, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 1, 2.00, 'expired', '2026-10-26 15:43:48', '2026-10-26 15:43:48', '2026-11-07 22:33:16'),
(27, 'OPJ-20261026-0C4E', '152403', 1, 1, 55, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'expired', '2026-10-26 15:56:49', '2026-10-26 15:56:49', '2026-11-07 22:33:16'),
(28, 'OPJ-20261026-9BCF', '988021', 2, 1, 56, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 6, 12.00, 'expired', '2026-10-26 16:06:54', '2026-10-26 16:06:54', '2026-11-07 22:33:16'),
(29, 'OPJ-20261026-9DE0', '601833', 2, 1, 57, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 6, 12.00, 'expired', '2026-10-26 16:11:59', '2026-10-26 16:11:59', '2026-11-07 22:33:16'),
(30, 'OPJ-20261026-AD48', '514595', 1, 1, 58, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'expired', '2026-10-26 17:00:05', '2026-10-26 17:00:05', '2026-11-07 22:33:16'),
(31, 'OPJ-20261026-F859', '837598', 1, 1, 59, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 5, 10.00, 'expired', '2026-10-26 18:11:34', '2026-10-26 18:11:34', '2026-11-07 22:33:16'),
(32, 'OPJ-20261026-E522', '380267', 1, 1, 60, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 5, 10.00, 'expired', '2026-10-26 18:49:36', '2026-10-26 18:49:36', '2026-11-07 22:33:16'),
(33, 'OPJ-20261026-3377', '299371', 1, 1, 61, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'expired', '2026-10-26 20:07:38', '2026-10-26 20:07:38', '2026-11-07 22:33:16'),
(34, 'OPJ-20261026-8DAF', '162812', 1, 1, 62, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'expired', '2026-10-26 20:45:54', '2026-10-26 20:45:54', '2026-11-07 22:33:16'),
(35, 'OPJ-20261026-1143', '350460', 1, 1, 63, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 1, 2.00, 'expired', '2026-10-26 20:50:09', '2026-10-26 20:50:09', '2026-11-07 22:33:16'),
(36, 'OPJ-20261026-6D2E', '817944', 1, 1, 65, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 5, 10.00, 'expired', '2026-10-26 22:24:53', '2026-10-26 22:24:53', '2026-11-07 22:33:16'),
(37, 'OPJ-20261026-AFB0', '217003', 1, 1, 66, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'expired', '2026-10-26 23:15:04', '2026-10-26 23:15:04', '2026-11-07 22:33:16'),
(38, 'OPJ-20261030-6005', '323383', 1, 1, 67, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'expired', '2026-10-30 11:56:04', '2026-10-30 11:56:04', '2026-11-07 22:33:16'),
(39, 'OPJ-20261101-BA00', '340645', 1, 1, 68, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 2, 4.00, 'expired', '2026-11-01 17:21:32', '2026-11-01 17:21:32', '2026-11-07 22:33:16'),
(40, 'OPJ-20261101-EC9F', '383106', 2, 1, 70, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 6, 12.00, 'expired', '2026-11-01 22:37:45', '2026-11-01 22:37:45', '2026-11-07 22:33:16'),
(41, 'OPJ-20261101-2455', '200950', 2, 1, 73, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 6, 12.00, 'expired', '2026-11-01 23:13:11', '2026-11-01 23:13:11', '2026-11-07 22:33:16'),
(42, 'OPJ-20261101-0BC6', '588060', 2, 1, 74, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 6, 12.00, 'expired', '2026-11-01 23:16:54', '2026-11-01 23:16:54', '2026-11-07 22:33:16'),
(43, 'OPJ-20261101-AFB9', '390634', 2, 1, 75, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 6, 12.00, 'expired', '2026-11-01 23:21:47', '2026-11-01 23:21:47', '2026-11-07 22:33:16'),
(44, 'OPJ-20261101-8EEA', '987986', 2, 1, 76, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 6, 12.00, 'expired', '2026-11-01 23:27:16', '2026-11-01 23:27:16', '2026-11-07 22:33:16'),
(45, 'OPJ-20261101-FB8F', '805489', 2, 1, 77, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 6, 12.00, 'expired', '2026-11-01 23:29:48', '2026-11-01 23:29:48', '2026-11-07 22:33:16'),
(46, 'OPJ-20261107-FEDC', '511290', 1, 1, 78, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 09:34:04', '2026-11-07 09:34:04', '2026-11-07 22:33:16'),
(47, 'OPJ-20261107-ADE4', '329511', 1, 1, 79, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 10:39:21', '2026-11-07 10:39:21', '2026-11-07 22:33:16'),
(48, 'OPJ-20261107-05B2', '359792', 1, 1, 80, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 10:48:30', '2026-11-07 10:48:30', '2026-11-07 22:33:16'),
(49, 'OPJ-20261107-F908', '031532', 1, 1, 81, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 11:23:09', '2026-11-07 11:23:09', '2026-11-07 22:33:16'),
(50, 'OPJ-20261107-66A5', '758173', 1, 1, 82, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 11:45:30', '2026-11-07 11:45:30', '2026-11-07 22:33:16'),
(51, 'OPJ-20261107-6918', '397794', 1, 1, 83, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 12:01:32', '2026-11-07 12:01:32', '2026-11-07 22:33:16'),
(52, 'OPJ-20261107-9D41', '856388', 1, 1, 84, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 13:21:06', '2026-11-07 13:21:06', '2026-11-07 22:33:16'),
(53, 'OPJ-20261107-DACB', '481612', 1, 1, 85, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 13:27:56', '2026-11-07 13:27:56', '2026-11-07 22:33:16'),
(54, 'OPJ-20261107-C92A', '618105', 1, 1, 86, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 13:39:11', '2026-11-07 13:39:11', '2026-11-07 22:33:16'),
(55, 'OPJ-20261107-838B', '923648', 1, 1, 87, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 13:42:14', '2026-11-07 13:42:14', '2026-11-07 22:33:16'),
(56, 'OPJ-20261107-5AB9', '356053', 1, 1, 88, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-07 14:00:47', '2026-11-07 14:00:47', '2026-11-07 22:33:16'),
(57, 'OPJ-20261109-4CE0', '765865', 1, 1, 89, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 4, 8.00, 'expired', '2026-11-09 01:33:38', '2026-11-09 01:33:38', '2026-11-27 11:28:19'),
(58, 'OPJ-20261109-E5C4', '541605', 1, 1, 90, 1, 'A4', 'bw', 'single', 'auto', 1, '', 'dynamic', 28, 56.00, 'expired', '2026-11-09 10:27:45', '2026-11-09 10:27:45', '2026-11-27 11:28:19'),
(59, 'OPJ-20261127-9F76', '491403', 3, 1, 91, 1, 'A4', 'bw', 'double', 'auto', 1, '', 'dynamic', 5, 8.00, 'completed', '2026-11-27 11:32:57', '2026-11-27 11:32:57', '2026-11-27 11:34:45');

-- --------------------------------------------------------

--
-- Table structure for table `print_job_events`
--

CREATE TABLE `print_job_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `job_id` bigint(20) UNSIGNED NOT NULL,
  `from_state` varchar(32) DEFAULT NULL,
  `to_state` varchar(32) NOT NULL,
  `note` varchar(255) DEFAULT NULL,
  `actor` varchar(32) NOT NULL DEFAULT 'system',
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `qr_sessions`
--

CREATE TABLE `qr_sessions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `machine_id` bigint(20) UNSIGNED NOT NULL,
  `token_hash` char(64) NOT NULL,
  `purpose` varchar(32) NOT NULL DEFAULT 'start_job',
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `qr_sessions`
--

INSERT INTO `qr_sessions` (`id`, `machine_id`, `token_hash`, `purpose`, `expires_at`, `used_at`, `created_at`) VALUES
(1, 1, '510f43ac155e63eb09ceff2fe524667e27ce547f0c45eae452ced1f675a93dda', 'start_job', '2026-10-21 21:33:48', NULL, '2026-10-21 21:30:48'),
(2, 1, 'dcc78e2b39e0c370e36efccdcb778ac4a94004a722f32557172f5cb679b6dfb1', 'start_job', '2026-10-21 21:45:04', NULL, '2026-10-21 21:42:04'),
(3, 1, 'e75c9fbfe71f27f3775532fc412292b86864915e77352d9776ce5da54256cf93', 'start_job', '2026-10-21 21:47:56', '2026-10-21 21:45:25', '2026-10-21 21:44:56'),
(4, 1, '9006e10bad8fc72fef3aa483f9ff9947e7fc36c52af5011af6de997a52da824b', 'start_job', '2026-10-21 21:51:00', '2026-10-21 21:48:22', '2026-10-21 21:48:00'),
(5, 1, '8ac5117fd0a9aaf2313089a7c224c1d9ed56134c68d0916e68ab9e26a1451af4', 'start_job', '2026-10-21 21:52:25', NULL, '2026-10-21 21:49:25'),
(6, 1, '407c0a6418468a35abd538c3f08acb7e85856c3849e1d84148d6bf31aab8a373', 'start_job', '2026-10-21 21:52:31', NULL, '2026-10-21 21:49:31'),
(7, 1, '0d1cf406300537a6b292cc38bd8c5925adbcdff4cec558a216ac90ffd2a7fcfa', 'start_job', '2026-10-21 22:05:34', '2026-10-21 22:04:31', '2026-10-21 22:02:34'),
(8, 1, 'e88897ed1ece8bef98bcda2f80bede9ae9d41e1990645b21347075b7013d741b', 'start_job', '2026-10-21 22:14:10', '2026-10-21 22:11:39', '2026-10-21 22:11:10'),
(9, 1, '72d5916b8cb147e265bfc465f1e35be4bb7a83e04edc592222460646bdcda281', 'start_job', '2026-10-21 22:17:27', '2026-10-21 22:15:01', '2026-10-21 22:14:27'),
(10, 1, '42cd927439d775da1d16fb3e05271bd573fde4d0e304c1cf225a8960ae713c2d', 'start_job', '2026-10-21 22:18:33', NULL, '2026-10-21 22:15:33'),
(11, 1, '47636918ae22aad6b34d23688121cd415f9217cd3d59c1bb9a3ce9358be79a4c', 'start_job', '2026-10-21 22:30:06', '2026-10-21 22:27:36', '2026-10-21 22:27:06'),
(12, 1, '17bddff85e785e7b5364ab4b9df9696d956afab5c28efe25a05b7f082d341ca9', 'start_job', '2026-10-21 22:44:53', '2026-10-21 22:42:23', '2026-10-21 22:41:53'),
(13, 1, '4e7bdb46b1b9d16cf51c2fc6c5b99a2a8dc85ff34e2d05b80dc7431638e6098b', 'start_job', '2026-10-21 22:46:24', '2026-10-21 22:43:42', '2026-10-21 22:43:24'),
(14, 1, 'c86506d16b507eac557350c751e6af231a8127a48c18027ca6b7bc04ea2f500d', 'start_job', '2026-10-21 22:54:32', '2026-10-21 22:51:59', '2026-10-21 22:51:32'),
(15, 1, '912b430c5a731c68187e2bfbaa78ce74a4431ad845ebba238157118dd184b623', 'start_job', '2026-10-21 23:08:37', '2026-10-21 23:06:35', '2026-10-21 23:05:37'),
(16, 1, '4e002dbd1aa086f06ec59abfed06c7330dfe2c3f0660c862e5e02dca6417d5b6', 'start_job', '2026-10-21 23:27:09', NULL, '2026-10-21 23:24:09'),
(17, 1, '42d5bfb72f868e623ad098dc040a91c37dd71326fdee00b5f083d4bf02ea9a68', 'start_job', '2026-10-21 23:29:45', '2026-10-21 23:27:18', '2026-10-21 23:26:45'),
(18, 1, '579d3306e6e37119fec1db07c744a3e8b82ef7437170b6d8f3537b11b856a42e', 'start_job', '2026-10-21 23:50:31', '2026-10-21 23:47:45', '2026-10-21 23:47:31'),
(19, 1, 'a21a23ccab6d62c11be2f27b663872e46cff2e37fc97e6f6761982a67241258e', 'start_job', '2026-10-22 00:03:57', '2026-10-22 00:01:31', '2026-10-22 00:00:57'),
(20, 1, '7d68772c18ad6838bb0a68ab3dd9526d15bcb5b52df9c1e533c404c5019bb0c5', 'start_job', '2026-10-22 00:10:47', '2026-10-22 00:08:20', '2026-10-22 00:07:47'),
(21, 1, '7f3adeb49580dcc987220550847930dec8e0c13b647122fe84978e7ab71a7c79', 'start_job', '2026-10-22 00:13:21', '2026-10-22 00:10:32', '2026-10-22 00:10:21'),
(22, 1, '048d10103f4f332fc27ab0d1a7c364ad53a7bec94087180b374e62fddad79a57', 'start_job', '2026-10-22 00:14:58', '2026-10-22 00:12:15', '2026-10-22 00:11:58'),
(23, 1, '3264c26e464ca454af29a42a4e876c3211ac1e6d5bf44a06cd4643809984d91b', 'start_job', '2026-10-22 00:15:52', '2026-10-22 00:13:12', '2026-10-22 00:12:52'),
(24, 1, '2acf7673a653e202b0f4466d71053ae21e3dd10f61361be845181085555eb34d', 'start_job', '2026-10-22 01:29:49', '2026-10-22 01:27:08', '2026-10-22 01:26:49'),
(25, 1, 'f188866c197786c58a6f7ff9ef8e5414b59a74ddb591fc1ee3430b4a066646ae', 'start_job', '2026-10-22 15:56:29', NULL, '2026-10-22 15:53:29'),
(26, 1, '568cba0a167d336e3660ea364814c3c49b69a8f9d118065f0eb36c6a20fb1b47', 'start_job', '2026-10-22 16:02:48', NULL, '2026-10-22 15:59:48'),
(27, 1, '438ace2cb98895c0014af436d07fb8764d92a6ba2eaf66467b9e563327bde686', 'start_job', '2026-10-22 16:18:53', NULL, '2026-10-22 16:15:53'),
(28, 1, '43e83dcaaee04bc99b55cefc57099fcedbbd16b30fc8ee89853c78eebf688031', 'start_job', '2026-10-22 16:47:45', NULL, '2026-10-22 16:44:45'),
(29, 1, 'f17b5da3c20fcb7edae2a4ad906e8facb2b96b15e1628f0efd0196426a93044f', 'start_job', '2026-10-22 16:48:29', '2026-10-22 16:46:31', '2026-10-22 16:45:29'),
(30, 1, '3ba98da77aa4d24405ab7272b39b09c791281a54d57bb2b6438e8b57b8d64311', 'start_job', '2026-10-22 16:51:18', NULL, '2026-10-22 16:48:18'),
(31, 1, '03326b98e251f34adb9afc408d1cc94b154c10f6dcf903025040bd6ce7840287', 'start_job', '2026-10-22 16:51:23', NULL, '2026-10-22 16:48:23'),
(32, 1, 'e299c0cb818d7eeadf88967d43ec160937842d549e6d802677f22343c4a98153', 'start_job', '2026-10-22 16:56:52', NULL, '2026-10-22 16:53:52'),
(33, 1, 'f72bda72e52aa4ad2a5b41af369748fa4784f9bd82ab7dc5d140d49aeffa2ff6', 'start_job', '2026-10-22 17:00:15', NULL, '2026-10-22 16:57:15'),
(34, 1, 'e1aede9774400ceb6073f33c06b0f4d42f216acba38d07a8e44ce4aa962d7bec', 'start_job', '2026-10-22 17:05:37', NULL, '2026-10-22 17:02:37'),
(35, 1, '239d0e17c444f4dd4faef52221bef3fa25a1ba763738e6822acddc972d729996', 'start_job', '2026-10-22 17:10:55', NULL, '2026-10-22 17:07:55'),
(36, 1, '3b6df873169c8af95f6ba28bdb427357d54d3bcd0900caafc6c764780763b25c', 'start_job', '2026-10-22 17:22:28', NULL, '2026-10-22 17:19:28'),
(37, 1, '33fd55c1bd436e833c80ab20d832966aafbd7ea2568ceacbd9d4f931918778f8', 'start_job', '2026-10-22 17:36:55', NULL, '2026-10-22 17:33:55'),
(38, 1, '8a51284a1607d97323a709f3af6689d38c2664cc8aa3edcf89a3f87960ec7833', 'start_job', '2026-10-22 17:42:49', NULL, '2026-10-22 17:39:49'),
(39, 1, '5e7f138cf0a54ea5dcfcfd34da9da323a2ba9437ee90773bfb4af180804f2510', 'start_job', '2026-10-22 17:43:19', '2026-10-22 17:40:55', '2026-10-22 17:40:19'),
(40, 1, '273a58a4b763f4150ea5c886caab52b80a9d835d2ffa3015b6334f848ea2dd8e', 'start_job', '2026-10-22 17:48:44', NULL, '2026-10-22 17:45:44'),
(41, 1, '448440b28fcafce9f8958f1f38bcd9c14ca531a1123c751374bba9e778d2eb71', 'start_job', '2026-10-22 17:48:47', '2026-10-22 17:46:23', '2026-10-22 17:45:47'),
(42, 1, 'fe31b8dee404d386da8fb2607b8276f0a7e9047107159945412db69bdb290ceb', 'start_job', '2026-10-22 17:54:27', NULL, '2026-10-22 17:51:27'),
(43, 1, '81b2a10aade46dc87f8fa17f241727913fb9ad7295534f27caaf39dc2ee88ed3', 'start_job', '2026-10-22 17:54:48', '2026-10-22 17:52:14', '2026-10-22 17:51:48'),
(44, 1, '66b6886db8664f26415bba26bb484819c6f4502f5185bdc644299725164cb5ad', 'start_job', '2026-10-22 17:59:48', '2026-10-22 17:57:25', '2026-10-22 17:56:48'),
(45, 1, '9127be5954c27331fdd8d27d897522169f36dc9d2a2e070f6be9547b37323007', 'start_job', '2026-10-22 18:05:03', NULL, '2026-10-22 18:02:03'),
(46, 1, 'ea140b753a0f825d4a7589a0b038106a0e3dfc8f3cc56104bea82445f2eccf7c', 'start_job', '2026-10-22 18:08:05', NULL, '2026-10-22 18:05:05'),
(47, 1, '37ce0241567680e3ca9de6a83587aa2675e74710acd4f52c6a5f97a60bba6700', 'start_job', '2026-10-22 21:18:50', NULL, '2026-10-22 21:15:50'),
(48, 1, 'a0113361abe24d21f5e56e49c2cc89e0e274d72e73ee390eb33d1541d14b3d1b', 'start_job', '2026-10-22 21:22:16', NULL, '2026-10-22 21:19:16'),
(49, 1, 'b7a6c9382edb9a4853fa545eaba40b9eb8d40f749961005e74c69199ebb8fa35', 'start_job', '2026-10-22 21:30:55', NULL, '2026-10-22 21:27:55'),
(50, 1, '6dbcf6d839ac65bdcd66d65b80641f652fef162aba94062a73be16684f2d6f89', 'start_job', '2026-10-22 21:34:27', NULL, '2026-10-22 21:31:27'),
(51, 1, 'f9ba1e84d1374ad6cb3872008fe9a918d24ed1ac6de3bee6d5aebf2715e5fd6c', 'start_job', '2026-10-22 22:04:40', NULL, '2026-10-22 22:01:40'),
(52, 1, '82b809898a3dc8a32bca3b856b6cee4ea878eeff0ee4eba42b0f8b93249c2497', 'start_job', '2026-10-22 22:08:31', NULL, '2026-10-22 22:05:31'),
(53, 1, 'cdcbf075a956399f0c9e90b8852a9968edfc8dc73446c5ca45be96a247cef535', 'start_job', '2026-10-22 22:20:45', NULL, '2026-10-22 22:17:45'),
(54, 1, '840419ad9e701a212dbd208316aa00fe29c263aad474e79479481f997a55e530', 'start_job', '2026-10-22 22:24:14', NULL, '2026-10-22 22:21:14'),
(55, 1, 'c11d129d0e4f5acb598da53cb1627cdcc43350a215d7e1a73176514b5e2207b4', 'start_job', '2026-10-22 22:27:59', NULL, '2026-10-22 22:24:59'),
(56, 1, 'b84b48e84a0d05951c58f5c303e60328376c4fdeacf2766103bbec642d670122', 'start_job', '2026-10-22 22:36:16', NULL, '2026-10-22 22:33:16'),
(57, 1, 'ebccfdc1244c3702e83df821fc0b75b3a686800a1c2c69ae27b1e9b6768f6caf', 'start_job', '2026-10-22 22:41:07', NULL, '2026-10-22 22:38:07'),
(58, 1, '861cfc129ba4359af4fb6087d347148a9af9f9e4da3d26403c7c39336e675127', 'start_job', '2026-10-22 22:44:49', NULL, '2026-10-22 22:41:49'),
(59, 1, '5877390cd68ce0dceba5ce5f7613ee0240f4e6880f04cc4176b072e7b5f2b500', 'start_job', '2026-10-22 22:51:36', NULL, '2026-10-22 22:48:36'),
(60, 1, 'f3f2d32411e33e8bfc75ee72fd2fdaedcc181b97df11cc0046cde19273a02d42', 'start_job', '2026-10-22 22:58:00', NULL, '2026-10-22 22:55:00'),
(61, 1, 'b83e5418540f97e3093e5a600f8ae63f8bce2f5ad8b1a60bab591794ecf9a4a3', 'start_job', '2026-10-22 23:01:31', NULL, '2026-10-22 22:58:31'),
(62, 1, '27fb56415c6cc3ca1320aad9902ded52113e2193c7e8f86633d8f5e0d610e9d9', 'start_job', '2026-10-22 23:05:35', NULL, '2026-10-22 23:02:35'),
(63, 1, 'c31b8d403b8b25dcd44b3a3b91bd90b1767ff53dea33dfd9e59d72deecf8a497', 'start_job', '2026-10-22 23:09:03', NULL, '2026-10-22 23:06:03'),
(64, 1, '1a2a10136f265344e927ad800233425b6429f2528c0d90eacf1fe4a378da7377', 'start_job', '2026-10-22 23:13:20', NULL, '2026-10-22 23:10:20'),
(65, 1, 'de2625f14da9215e96101be864ba0b52ecbdf2e8db6bc4ca6fa31f1aa5f1f38f', 'start_job', '2026-10-22 23:16:53', NULL, '2026-10-22 23:13:53'),
(66, 1, 'c13fcace53185250287a73711a448b0223c026fc66900e0c7f6204b7ac22ca87', 'start_job', '2026-10-22 23:22:39', NULL, '2026-10-22 23:19:39'),
(67, 1, 'd817203595602fdb5c5c148b48189f84780c3a9cb7601405f39659d530306fea', 'start_job', '2026-10-22 23:26:47', NULL, '2026-10-22 23:23:47'),
(68, 1, 'b7541cb273d95b576313d0514a4b9afafc3a702d040cfc16809ed840d66b912f', 'start_job', '2026-10-22 23:33:57', NULL, '2026-10-22 23:30:57'),
(69, 1, '65c9fca3fa64af4fd1bf841425b80c6146d70b076edefbbcfc3d5ac38b01122e', 'start_job', '2026-10-22 23:37:46', NULL, '2026-10-22 23:34:46'),
(70, 1, 'd411e0616f9e29236554e29e899c72b8c0e0309f9d183b7cde578244538837b6', 'start_job', '2026-10-22 23:44:27', '2026-10-22 23:42:40', '2026-10-22 23:41:27'),
(71, 1, 'ade704f04b041d600e87bf266349822cfe04f72098193488a4125faab8700721', 'start_job', '2026-10-22 23:47:13', '2026-10-22 23:46:13', '2026-10-22 23:44:13'),
(72, 1, 'b955cb73a8ef217a9ac28012c90fd7a51e7f091ce213d85e7c4d681dc9d2c024', 'start_job', '2026-10-22 23:51:39', '2026-10-22 23:49:00', '2026-10-22 23:48:39'),
(73, 1, '0652db7588d006ed26d39515b329ab7994b6a3f920ceddf7dde3b5b64baf9cb9', 'start_job', '2026-10-22 23:56:41', '2026-10-22 23:54:15', '2026-10-22 23:53:41'),
(74, 1, '87fea16b7ec36876b3cea977599ac33d5f5237d7e1d9c01ed5c22a1bbd9e27c3', 'start_job', '2026-10-23 00:01:56', '2026-10-22 23:59:30', '2026-10-22 23:58:56'),
(75, 1, '98849b28b41bb62a40e48e649db87524acb2135ad9a1e4bb17b2319707a5386c', 'start_job', '2026-10-23 00:05:58', '2026-10-23 00:03:18', '2026-10-23 00:02:58'),
(76, 1, 'd5d88f72ebc6b67e8f6a820b2c82515a11db4996f6850da9678eccdf99b450bd', 'start_job', '2026-10-23 00:24:06', NULL, '2026-10-23 00:21:06'),
(77, 1, 'bfad694e79766a55caad87d8213e28bf743462cc69ae5cb8f7538358c573e671', 'start_job', '2026-10-23 00:41:17', '2026-10-23 00:39:28', '2026-10-23 00:38:17'),
(78, 1, '404448e68bd060f13236ee88d5bb625666110d9c7a1461ba5b15c2da83e421c5', 'start_job', '2026-10-24 00:16:54', NULL, '2026-10-24 00:13:54'),
(79, 1, '477d04938595ef8982ccd9949637d823b5efca14d90c81a04154964809d0078d', 'start_job', '2026-10-24 00:18:54', NULL, '2026-10-24 00:15:54'),
(80, 1, '44a1391b782542c0c5979427d31e30e443c0b7f02c02632f651f6ff2520d06a6', 'start_job', '2026-10-24 00:28:23', NULL, '2026-10-24 00:25:23'),
(81, 1, 'a14cdfd63a42afa8fa26c236bb2145c93bb0accffb9c9724cbe4f52a5fd9d1fd', 'start_job', '2026-10-24 00:28:48', NULL, '2026-10-24 00:25:48'),
(82, 1, '7e1bdd32ed959e0c700a548fdc23f467c953bf7552f0fa5ef54fd26c925db03b', 'start_job', '2026-10-24 00:29:03', '2026-10-24 00:26:26', '2026-10-24 00:26:03'),
(83, 1, '64e471d441055e4292efe12ee845d336c6943ebaa024ff6b594be771b802ec40', 'start_job', '2026-10-24 00:31:10', '2026-10-24 00:28:27', '2026-10-24 00:28:10'),
(84, 1, 'de361da8055a0d669074db10a70bf1128bdf2ef5e9ec500c505b502d9f4ebfc5', 'start_job', '2026-10-24 00:46:01', '2026-10-24 00:43:20', '2026-10-24 00:43:01'),
(85, 1, '2073fe96bed5abfa7858ee1f87d1b09de07709d8e04526fc0ee66aca259f6ec5', 'start_job', '2026-10-24 00:50:36', NULL, '2026-10-24 00:47:36'),
(86, 1, 'e54f9ed08540c4a4a48f0bdebc88da48cf9f7d74be397306f56d434dcb81f820', 'start_job', '2026-10-24 00:51:29', NULL, '2026-10-24 00:48:29'),
(87, 1, 'a2279aeec8c3e7fff13f94adf11396441d5c788a2c11963c61a490180e741b3b', 'start_job', '2026-10-24 00:53:28', '2026-10-24 00:50:59', '2026-10-24 00:50:28'),
(88, 1, 'f5ef827a227a7938983e398552d46dddba98cc3c399d22be8163f2081a07c071', 'start_job', '2026-10-24 00:59:15', NULL, '2026-10-24 00:56:15'),
(89, 1, '947e6151319b6b9fccdb0330d95e9b5104021ea9e831cf3a5ee11dc6deaca738', 'start_job', '2026-10-24 00:59:32', '2026-10-24 00:56:43', '2026-10-24 00:56:32'),
(90, 1, 'bc221ecc305ab95a470ee8f59a34b278338cde3bcd0249d8b8a10bdf1cde25b3', 'start_job', '2026-10-24 01:00:01', '2026-10-24 00:57:20', '2026-10-24 00:57:01'),
(91, 1, 'a271193ec84bd00334fcc217845842a20435f4f3defefadace7abe8ae8d827f3', 'start_job', '2026-10-24 01:00:37', NULL, '2026-10-24 00:57:37'),
(92, 1, '932128f035c5226c6b72e748db94edf355f5988115f3ee2f9e662d5a8fb0cefe', 'start_job', '2026-10-26 15:09:56', NULL, '2026-10-26 15:06:56'),
(93, 1, '8647c087e5de2ee37ea72ff021e66d305745db43bf670af0c374429a784b0394', 'start_job', '2026-10-26 15:09:57', NULL, '2026-10-26 15:06:57'),
(94, 1, '01a2b9b5c5eff5bab60fbe0d0d89d226eb02f8d48d7068266150c2b41b3679ad', 'start_job', '2026-10-26 15:14:08', NULL, '2026-10-26 15:11:08'),
(95, 1, 'c460aaf4ffaab24b47cbde4e285cbdef533f0e44c82c22073e46a48584a7e170', 'start_job', '2026-10-26 15:14:22', NULL, '2026-10-26 15:11:22'),
(96, 1, '89b7c2ce60d625db73f9da7331b8c8cf9b0dbde9f7e386f6486dffd2dcfcdde0', 'start_job', '2026-10-26 15:21:28', NULL, '2026-10-26 15:18:28'),
(97, 1, '5110ce191522a9e355a2e5866ab0600e5d623c44350aeea7addc4e7e63add0d2', 'start_job', '2026-10-26 15:23:37', '2026-10-26 15:21:05', '2026-10-26 15:20:37'),
(98, 1, '4d4516f4b88bc50b5cf0f6a447b35b920d1a7c0f032b88591efeed068ca2319d', 'start_job', '2026-10-26 15:24:27', NULL, '2026-10-26 15:21:27'),
(99, 1, '217e2a675962f0e0bee08b83017456abb03c1283a3c20e45ee65eaee564f37e3', 'start_job', '2026-10-26 15:30:38', '2026-10-26 15:28:18', '2026-10-26 15:27:38'),
(100, 1, '40f0028b9120b0855712a1da178febacb68ce028d52fc2c24b7603d4103875d5', 'start_job', '2026-10-26 15:31:35', NULL, '2026-10-26 15:28:35'),
(101, 1, 'a43f5acb9440b16f05b630122c2e8ffee95ccedb024fa22da507664cfd1a25e2', 'start_job', '2026-10-26 15:33:23', '2026-10-26 15:31:11', '2026-10-26 15:30:23'),
(102, 1, 'cb8e715f51f99be5fe97d59f9bdf3303b992b924e2fa690cb8e7eb70f3f709fb', 'start_job', '2026-10-26 15:46:19', '2026-10-26 15:43:37', '2026-10-26 15:43:19'),
(103, 1, '01e9aced3ce42813620d284a0dd2a131d4e5d73d5f6ea3afbf7da5a282f95b64', 'start_job', '2026-10-26 15:46:49', NULL, '2026-10-26 15:43:49'),
(104, 1, '5b9faf90179244fd2d2a02bfe80e447c40f1e57b0cac4ef6e2135fdb9dded1fb', 'start_job', '2026-10-26 15:46:59', NULL, '2026-10-26 15:43:59'),
(105, 1, '53265e86f26e653255c4fcca5791db0c63d178e25c68c9a4c7af373549f94f2b', 'start_job', '2026-10-26 15:59:04', '2026-10-26 15:56:26', '2026-10-26 15:56:04'),
(106, 1, 'deda2ebded299d0eba5a2aa4debec19ca5684c8632f6deda3014511e482d0888', 'start_job', '2026-10-26 15:59:19', NULL, '2026-10-26 15:56:19'),
(107, 1, '80fb7495593639cfb63221c6cdcb7ccf4adfb9de5d6d962a36cf75e8708a1fa8', 'start_job', '2026-10-26 15:59:49', NULL, '2026-10-26 15:56:49'),
(108, 1, '53fd0d22cd338550032440e41a3957e7cd6cd5cb5e31d6a793f0ab1e851a9c5f', 'start_job', '2026-10-26 16:04:06', '2026-10-26 16:02:35', '2026-10-26 16:01:06'),
(109, 1, '1aab1bfb12fd5436ff9a844f13d7426836d098897be359ab026d6928c878ba2f', 'start_job', '2026-10-26 16:09:18', '2026-10-26 16:06:38', '2026-10-26 16:06:18'),
(110, 1, 'a608e1bb6fef12e845b684254f3020a742ee6bf1439e04ce8299cf4fef9fa9b5', 'start_job', '2026-10-26 16:09:54', NULL, '2026-10-26 16:06:54'),
(111, 1, '1d42c3facc8f5423eb2b685df908840fe870bcf3fe4faadc826d6f31818715a8', 'start_job', '2026-10-26 16:13:58', '2026-10-26 16:11:24', '2026-10-26 16:10:58'),
(112, 1, 'e5e94088685d39da305b0fde2323745243e815839c83a7160d22aeafd7c71499', 'start_job', '2026-10-26 16:14:59', NULL, '2026-10-26 16:11:59'),
(113, 1, '3ef4f86f21dcef37d674583b442229f6862f89618ebe613f522ca227386631f3', 'start_job', '2026-10-26 16:56:42', NULL, '2026-10-26 16:53:42'),
(114, 1, 'b150dd604c388dc479aeb109c458571acf12ddef6dfdf0900ac4792fa8bf28f4', 'start_job', '2026-10-26 16:56:47', NULL, '2026-10-26 16:53:47'),
(115, 1, 'a55028ffb2c323f40d1af019a1ebb9fed6b9e968f32a773cf2681b82fb0dee71', 'start_job', '2026-10-26 17:02:03', NULL, '2026-10-26 16:59:03'),
(116, 1, '5b627c9c8c61aee2458c7ff4955b0205e74f8cad0aa8d70a3644c8052b5740df', 'start_job', '2026-10-26 17:02:10', '2026-10-26 16:59:53', '2026-10-26 16:59:10'),
(117, 1, '3fbac65cd411be832fc38f99cb1ef9a4fce7012d04b41b9c4af5bd6bb8ef608c', 'start_job', '2026-10-26 17:03:05', NULL, '2026-10-26 17:00:05'),
(118, 1, 'b83445d8d25a017f039277426904bd23f62e3f8153f90256ce8d216205610119', 'start_job', '2026-10-26 17:39:38', NULL, '2026-10-26 17:36:38'),
(119, 1, '23d7f154e2ab5096332ef32794c0a1e570114940d91872e0d84568e3a56f247e', 'start_job', '2026-10-26 18:09:09', NULL, '2026-10-26 18:06:09'),
(120, 1, '1077559185c2d6c6411ffa2a7b70d0fb68682811565db5e011467f1494b0c26a', 'start_job', '2026-10-26 18:12:41', NULL, '2026-10-26 18:09:41'),
(121, 1, 'd9d00eb8861a129ae4f98d72709c08a970acfa32955ae7d5aaef163388e04fd5', 'start_job', '2026-10-26 18:12:59', NULL, '2026-10-26 18:09:59'),
(122, 1, '51d3e8a061dbbc8c28a2a9065d67989a9443295fddc45fe16faf608c3016b0ac', 'start_job', '2026-10-26 18:13:34', '2026-10-26 18:11:24', '2026-10-26 18:10:34'),
(123, 1, '8e910f5ad2e45bcc5ebd998764e0f30c2c21f57e99af962edd46b0586e0289a0', 'start_job', '2026-10-26 18:14:34', NULL, '2026-10-26 18:11:34'),
(124, 1, '1f40596418a6eab5488f7fd1cf3361aca0369d9975c4c2dcf067f72859c2a5a9', 'start_job', '2026-10-26 18:31:41', NULL, '2026-10-26 18:28:41'),
(125, 1, 'aecd8f69692a1edd9d579bef18bde141185c4f7c9bfd2bf5ce508572ff9e16fd', 'start_job', '2026-10-26 18:32:34', NULL, '2026-10-26 18:29:34'),
(126, 1, 'dea21b54fb4e014b98f577d614b56268a5f11fe1e78d649137f27903e06ba3c3', 'start_job', '2026-10-26 18:51:27', '2026-10-26 18:49:22', '2026-10-26 18:48:27'),
(127, 1, '3865ccb141e02b7e2134d230cdd3265494b07229529cb265849acc5a0c2ccd02', 'start_job', '2026-10-26 19:06:15', '2026-10-26 19:03:45', '2026-10-26 19:03:15'),
(128, 1, '0b07fcc9d6831c028f1cf57db159dd022fea2c7494f91dcf6f9f3af5c11328c5', 'start_job', '2026-10-26 20:11:16', NULL, '2026-10-26 20:08:16'),
(129, 1, '9f8da50c8492f244d8371a011a493cf3377c24fdb7baf2bd6112f77faa2a22f5', 'start_job', '2026-10-26 20:11:55', NULL, '2026-10-26 20:08:55'),
(130, 1, '4568375841c7781ece8ac11df06629decde312fc990ec8e78f7117dcdffbc94a', 'start_job', '2026-10-26 20:11:57', NULL, '2026-10-26 20:08:57'),
(131, 1, 'fef56284e903566c356de5d67057b12fbb5cfe8e6d86d41f094b44fd4a89ce02', 'start_job', '2026-10-26 20:12:46', NULL, '2026-10-26 20:09:46'),
(132, 1, 'b61c0eaf9dbc7d930662b29925f2c469c0945b9aac51aa23597f48ac21ebac91', 'start_job', '2026-10-26 20:46:19', NULL, '2026-10-26 20:43:19'),
(133, 1, 'd2d4b92d4e290009b1f8cd5c0582a5339800d2d892865b05a9777011bf675ec8', 'start_job', '2026-10-26 20:46:36', NULL, '2026-10-26 20:43:36'),
(134, 1, '6fbc4336c6cb3378f672ef5bbe0734b00d71f0aa58b671b1a145017588041f70', 'start_job', '2026-10-26 20:46:52', NULL, '2026-10-26 20:43:52'),
(135, 1, '689113294485b20e2c249201e6cec8fa5283b4645bb0aa7b4c7cd72234571656', 'start_job', '2026-10-26 20:48:21', '2026-10-26 20:45:42', '2026-10-26 20:45:21'),
(136, 1, 'a1b09a38fac2c4b1e05149d222c2798d622eb06945270667bf1c78ccecf15bcf', 'start_job', '2026-10-26 20:52:07', '2026-10-26 20:49:28', '2026-10-26 20:49:07'),
(137, 1, 'add64cdb5d8c539812c33ce71974b824e2024017cdf0e6984952fb0e584920e7', 'start_job', '2026-10-26 20:56:40', '2026-10-26 20:53:58', '2026-10-26 20:53:40'),
(138, 1, '97801df80a6c5ac9529327d3a59e7cb7fa8fa06f58afd1bce570e74543ac9877', 'start_job', '2026-10-26 21:01:27', NULL, '2026-10-26 20:58:27'),
(139, 1, '9757dfd8bc27a11b01c8dbc7b2a59120e560fa43ea968c690d62193191176a8c', 'start_job', '2026-10-26 21:08:33', NULL, '2026-10-26 21:05:33'),
(140, 1, '1418983ae654ba9333a0cfedf266bea3c42a99e15eb51514bb2a24c8772e5e4f', 'start_job', '2026-10-26 21:08:54', NULL, '2026-10-26 21:05:54'),
(141, 1, 'ae8ee679803fcf05943543fdaa8f27ee6843a71e90c318c1f8980ff1f88c571a', 'start_job', '2026-10-26 21:09:06', NULL, '2026-10-26 21:06:06'),
(142, 1, 'aa35ff2074ebb149846decd372a256ce0438f72776169cb47420d98a15e269e9', 'start_job', '2026-10-26 21:17:55', NULL, '2026-10-26 21:14:55'),
(143, 1, '1c722fb02d3e7ccf42e0c1a7ab13db5f0569968a231d7f9aa292684eac228392', 'start_job', '2026-10-26 21:18:14', NULL, '2026-10-26 21:15:14'),
(144, 1, 'df51f03633576a219b5d869eaf1b78738e4a6486617af54092ee77a2e1ff9db5', 'start_job', '2026-10-26 21:21:25', NULL, '2026-10-26 21:18:25'),
(145, 1, '9939eacb0ed04c214cc656602e03efd765d1f8dbe460a29767168d17985b95bf', 'start_job', '2026-10-26 21:21:57', NULL, '2026-10-26 21:18:57'),
(146, 1, 'd7ae6838457bf513bf45c743c2d52540cd3380df7cd40da8654cb52203ebadc8', 'start_job', '2026-10-26 21:39:34', NULL, '2026-10-26 21:36:34'),
(147, 1, '900698218defc08c3601494c6efe8790092888f1e413f38e6667acdb73d053d2', 'start_job', '2026-10-26 21:40:02', NULL, '2026-10-26 21:37:02'),
(148, 1, '0e413fd5993367e95bace77c1dbc6b2c425b3bb9ab468c0e0ad213c910db0b06', 'start_job', '2026-10-26 21:43:59', NULL, '2026-10-26 21:40:59'),
(149, 1, '6969f50e75b198de7d49103fb24d52b583b71ac86a2c5a63252d81348d2a07df', 'start_job', '2026-10-26 21:44:23', NULL, '2026-10-26 21:41:23'),
(150, 1, 'dec42abe959370ccb5ea44e303a07a5ab8cb5d7074c5be5893e4c0b32e4b6505', 'start_job', '2026-10-26 22:08:30', NULL, '2026-10-26 22:05:30'),
(151, 1, '6ab1203844aa6055aa719040cbebe5c4e147b289c90fbbaff5898d3deba2129e', 'start_job', '2026-10-26 22:08:53', NULL, '2026-10-26 22:05:53'),
(152, 1, '054d6e6385f7946cdda843bab7b21bc9424771515e211fbb52dd1dca713f9db2', 'start_job', '2026-10-26 22:11:05', NULL, '2026-10-26 22:08:05'),
(153, 1, '628ad70bc86d22a992ff5cfa03ccefc24cf69171a33e016c73e7ae4336569613', 'start_job', '2026-10-26 22:19:23', NULL, '2026-10-26 22:16:23'),
(154, 1, '5766279f2b9b639e361c15f352a4d3d608c2b30d7cc67d29b881201e4737b073', 'start_job', '2026-10-26 22:19:39', NULL, '2026-10-26 22:16:39'),
(155, 1, 'd459981c3f4175ce148b07b7204e5a92929c0b7f38f0d468b566ec931102c53e', 'start_job', '2026-10-26 22:27:18', '2026-10-26 22:24:39', '2026-10-26 22:24:18'),
(156, 1, '36016b4291bd3ab8e69a50ec0e828357ae78135651dd92f0f0e853c21f5bf9c2', 'start_job', '2026-10-26 22:29:59', '2026-10-26 22:27:18', '2026-10-26 22:26:59'),
(157, 1, '6ba474247f7c4357ba1f9c225eee361dba67b66c454228415b905da39670d702', 'start_job', '2026-10-26 22:34:53', '2026-10-26 22:32:14', '2026-10-26 22:31:53'),
(158, 1, '0101ac7cf33c67d4c3e37703c3ec30357a7067210f1d36c9bdac735f0cfe0de7', 'start_job', '2026-10-26 22:37:01', '2026-10-26 22:34:18', '2026-10-26 22:34:01'),
(159, 1, 'c2d45a84db3bfea9644267b8328eb7ed1cc7ca7509b1902aa9123c6e907a760b', 'start_job', '2026-10-26 22:40:05', '2026-10-26 22:37:23', '2026-10-26 22:37:05'),
(160, 1, '52e41da71967cc6f9b219da0279fe1af91dc3f8cf4cb7dcfbec6b9b58f30b396', 'start_job', '2026-10-26 22:42:29', '2026-10-26 22:40:03', '2026-10-26 22:39:29'),
(161, 1, 'c893fc173662d0bf26434be0d6ed405a7fa8793a723e365e0995c43f14dc824c', 'start_job', '2026-10-26 22:45:33', '2026-10-26 22:42:59', '2026-10-26 22:42:33'),
(162, 1, '65d4738a904d7be1ceeb1bf495c1f9afd69988af8dd0a61d56ad7ba753196601', 'start_job', '2026-10-26 22:54:58', '2026-10-26 22:52:20', '2026-10-26 22:51:58'),
(163, 1, '746d73618c212473a6cb2d3af6bc7e274f1e1187a672cfde6b5e584fe7ecb751', 'start_job', '2026-10-26 23:13:50', '2026-10-26 23:11:15', '2026-10-26 23:10:50'),
(164, 1, 'ede8cee532bc00d80cbdab25be6d9b38cc7ece80097804b5b4f46eeee18e7c13', 'start_job', '2026-10-26 23:16:43', '2026-10-26 23:14:38', '2026-10-26 23:13:43'),
(165, 1, 'd1f068d8379cf2f84198fc796aaf4bce81e92a2117225b2bcc686ed77231a75c', 'start_job', '2026-10-26 23:20:19', '2026-10-26 23:17:51', '2026-10-26 23:17:19'),
(166, 1, '58e236aea1584bf29c41d37aa1e4c9515909b3ea296d86944ac6bf6d687b98f7', 'start_job', '2026-10-26 23:22:31', '2026-10-26 23:19:59', '2026-10-26 23:19:31'),
(167, 1, '139bc4353594b551edc87668f6884193100033bc991bcf6d4c84d760a5b30e55', 'start_job', '2026-10-26 23:26:12', '2026-10-26 23:23:51', '2026-10-26 23:23:12'),
(168, 1, '2668d5978c78291cf4a80d891ae190b1861c64ae22a0d66cc3c34c926a6ccedd', 'start_job', '2026-10-26 23:28:58', '2026-10-26 23:26:15', '2026-10-26 23:25:58'),
(169, 1, '031463ca129c177ccf88062bee776445c9aaf54b6aec8a7293bb1a00f3fe377c', 'start_job', '2026-10-26 23:31:06', '2026-10-26 23:28:28', '2026-10-26 23:28:06'),
(170, 1, '5b2a7c1a467c3df14f3d72083f263d99b43c314f87249e6023d2530ed3dce96c', 'start_job', '2026-10-26 23:33:09', '2026-10-26 23:30:35', '2026-10-26 23:30:09'),
(171, 1, 'ccae2abee461e8e9caf450e6e8e7549404bb6146e36615772dcfedd62218943f', 'start_job', '2026-10-26 23:36:45', '2026-10-26 23:34:20', '2026-10-26 23:33:45'),
(172, 1, 'a6ae02c43e0ef22e6b814b748988cdeb6c646c23823b38a00f5fec3fa07e7265', 'start_job', '2026-10-26 23:40:13', '2026-10-26 23:37:47', '2026-10-26 23:37:13'),
(173, 1, '53932f7a80eb1fe79e56a5689e2f0f3b73b05f66abd187d61ca4412024c6871c', 'start_job', '2026-10-26 23:44:19', NULL, '2026-10-26 23:41:19'),
(174, 1, 'd42dda5b2beefa341d532d607604a705b06529e030e3e50767a7f3a42e8044fd', 'start_job', '2026-10-26 23:44:30', '2026-10-26 23:42:23', '2026-10-26 23:41:30'),
(175, 1, '700def9c3edc44fe3075581a90a7dd21fb68ee38df6e5638922e583ae5df6c5b', 'start_job', '2026-10-30 11:57:19', NULL, '2026-10-30 11:54:19'),
(176, 1, '5e7e6979261bb349f6c4537f58dd862c1a053ac17fd85934eed2b62d244bef21', 'start_job', '2026-10-30 11:58:10', '2026-10-30 11:55:37', '2026-10-30 11:55:10'),
(177, 1, '9f487bbd4aa597578dde7c35e81c15e790574d6b1fe38b2e620f7a94e009013a', 'start_job', '2026-11-01 16:01:38', NULL, '2026-11-01 15:58:38'),
(178, 1, '5dc5bb7c371c5dc7c06f016267ae5fc16527240ef44dce9dc1581abe74c068b6', 'start_job', '2026-11-01 16:04:44', NULL, '2026-11-01 16:01:44'),
(179, 1, '56787388b0080d374229f7a6fbdeeef731402dda75bb174c979167d50ed740b1', 'start_job', '2026-11-01 16:13:12', NULL, '2026-11-01 16:10:12'),
(180, 1, 'cd9f5493ab559b63d888168bc1fce98875140fd1139a5ae50a2fd856b0212077', 'start_job', '2026-11-01 16:16:46', NULL, '2026-11-01 16:13:46'),
(181, 1, '4291fea298ad05304423afb71a253a87ef447f8ed46729877b74b9322cadab6c', 'start_job', '2026-11-01 17:21:07', NULL, '2026-11-01 17:18:07'),
(182, 1, 'cebe8ef69dcee5df544f96deb4803b956888eb320f110e7e2a21f65367bccb2d', 'start_job', '2026-11-01 17:21:49', NULL, '2026-11-01 17:18:49'),
(183, 1, '95ea178d604002a0bc952008ed7bc3d30e20265eb1ccacef969cbf8f11d00a61', 'start_job', '2026-11-01 17:23:57', '2026-11-01 17:21:18', '2026-11-01 17:20:57'),
(184, 1, 'c629eccb3f676a129efc7d86ae8ec1c2a07b21ff32e412fdbc4410727298e6d9', 'start_job', '2026-11-01 17:30:20', NULL, '2026-11-01 17:27:20'),
(185, 1, '3c3035bdce3eb19272957aff86b289736900f1b5cd8dbecaf74fd09fdd930d3d', 'start_job', '2026-11-01 17:30:21', NULL, '2026-11-01 17:27:21'),
(186, 1, '8ec077ed2eb380bc91d2fae0cc3b91c9d423e56f9ac9357be883eaa009468cc6', 'start_job', '2026-11-01 17:35:35', NULL, '2026-11-01 17:32:35'),
(187, 1, '05ccaf0698f9a26d78e2001352addb664a89438e0f9a6787a7f5732ecdd0f212', 'start_job', '2026-11-01 17:39:15', NULL, '2026-11-01 17:36:15'),
(188, 1, '43770a9daf1637a30d881761434193a01886c6907bcded36a225241a3cd99243', 'start_job', '2026-11-01 17:39:24', NULL, '2026-11-01 17:36:24'),
(189, 1, 'c76d6c3a6e332dd72eac1a43eea8be3a36202cafc028ed043ba8d2fddf8269e1', 'start_job', '2026-11-01 17:39:26', NULL, '2026-11-01 17:36:26'),
(190, 1, 'e711872585452e3424b4bba98793a60a229634f04e429b2c892b73b9398d2bb0', 'start_job', '2026-11-01 17:44:42', NULL, '2026-11-01 17:41:42'),
(191, 1, '3a646345a4f188a3dd9ee80b1429b03cd6250c39f4605207330fdec78875f08d', 'start_job', '2026-11-01 17:48:36', NULL, '2026-11-01 17:45:36'),
(192, 1, 'e63fc89107340cf9c3e4d094560d922e30aef6bdbb311acb60032cc373acfba3', 'start_job', '2026-11-01 17:55:04', NULL, '2026-11-01 17:52:04'),
(193, 1, '578f93980284a0dd358c67f20318a5ae80f70e2a0eb4ff73da1697b317f2ffe2', 'start_job', '2026-11-01 17:55:07', '2026-11-01 17:52:19', '2026-11-01 17:52:07'),
(194, 1, '654bcde7755226122bdffaf69bacdd30cbd68e3afac256adaaf4a2544df65835', 'start_job', '2026-11-01 17:59:54', '2026-11-01 17:59:26', '2026-11-01 17:56:54'),
(195, 1, 'f4374db2022af32377ff47c25c849c9dd0bbc97d53c4c70ff1e9f88c593b515f', 'start_job', '2026-11-01 18:02:55', '2026-11-01 18:01:28', '2026-11-01 17:59:55'),
(196, 1, '19ba95d48742c83b15c7664cc1b6e570cd6b976b5be4437da1359fd6b988744b', 'start_job', '2026-11-01 18:05:55', '2026-11-01 18:03:16', '2026-11-01 18:02:55'),
(197, 1, 'db79c202ba3eaa603b3a732705872673fe958acc17bf92e3c9293f25d3b6a19d', 'start_job', '2026-11-01 18:08:56', '2026-11-01 18:06:18', '2026-11-01 18:05:56'),
(198, 1, 'df4e4d884221e5d418e5e825933bd5d306a8925e3e58170e11e8ca3c93b1422d', 'start_job', '2026-11-01 18:10:37', NULL, '2026-11-01 18:07:37'),
(199, 1, '6eb5b6303b7e09c7e020a035eacecc89cfc547382536ad5a483da37ae0ba4035', 'start_job', '2026-11-01 18:10:39', NULL, '2026-11-01 18:07:39'),
(200, 1, 'b40415cb2291848cec9b39351d0428065787aeb58ae70735ee08085a5126e481', 'start_job', '2026-11-01 18:10:41', NULL, '2026-11-01 18:07:41'),
(201, 1, '265b73c26678aa2f6d6f5dab2202553ffaa0f58b30734f4207855319a8b9aec9', 'start_job', '2026-11-01 18:10:41', '2026-11-01 18:07:51', '2026-11-01 18:07:41'),
(202, 1, 'f3935271f2e31fe33e1da55c3aa33948d1fe29a55b8dc8f5b050c05b4cb7ee89', 'start_job', '2026-11-01 22:29:09', NULL, '2026-11-01 22:26:09'),
(203, 1, '6b430446eb97566e66b967bbdcb3a35a1b888e9c201d46256881442f9b2f1280', 'start_job', '2026-11-01 22:30:30', NULL, '2026-11-01 22:27:30'),
(204, 1, 'da5977edb59667d1287741c3ddbc59498969af1c23bdf767c03ceec76576fbcc', 'start_job', '2026-11-01 22:30:32', NULL, '2026-11-01 22:27:32'),
(205, 1, 'a266cd25937d30dfd3a2c4e0843abf5f06901f5fb5aacd2b8f43b0bc5de4fd1c', 'start_job', '2026-11-01 22:39:08', '2026-11-01 22:36:28', '2026-11-01 22:36:08'),
(206, 1, '57632fa007d679b86ea615c5f0d055ad60c37e25f73e49772e6fa3d39a4a4a15', 'start_job', '2026-11-01 22:40:02', '2026-11-01 22:37:16', '2026-11-01 22:37:02'),
(207, 1, 'd7429dc1b8478fcdfc911c094d33749907b3a7c0c55a1077c5926300227852e0', 'start_job', '2026-11-01 22:41:00', NULL, '2026-11-01 22:38:00'),
(208, 1, '3684c3532fdd189d6e9f3212326f8a8503be5e4623506256e44362fec7bd8112', 'start_job', '2026-11-01 22:41:08', NULL, '2026-11-01 22:38:08'),
(209, 1, '6edf7542edc1d83b8304935ddeb9d4e7342746646e6e32150c7e75522b3a139d', 'start_job', '2026-11-01 22:41:20', NULL, '2026-11-01 22:38:20'),
(210, 1, '90187f50222a7dfb8a55ae335797cb726bd517f2e77b2f5277635ab329e198ae', 'start_job', '2026-11-01 22:41:23', NULL, '2026-11-01 22:38:23'),
(211, 1, 'ee3019d733c7652ce128f3772d9c7f4192803ff81e64f3d44376f62bc6b24b5e', 'start_job', '2026-11-01 22:52:50', '2026-11-01 22:50:13', '2026-11-01 22:49:50'),
(212, 1, '5400fa2282bc1fd2028ce741da7eb9cee99214190ac62e42747db7d3d4a7c6aa', 'start_job', '2026-11-01 22:53:37', '2026-11-01 22:51:03', '2026-11-01 22:50:37'),
(213, 1, 'a9722525f876aa445fcc81c1d90f74e8ded89ef20e8c7e530bcdcb569b233881', 'start_job', '2026-11-01 22:54:20', NULL, '2026-11-01 22:51:20'),
(214, 1, 'dabab2cdf4c1782a0680a9d36546c6fc0e229d512be918ae81e36f0f37efc2dc', 'start_job', '2026-11-01 22:54:21', NULL, '2026-11-01 22:51:21'),
(215, 1, '172cf2b06bad9f551014ca0096ac4aa563507bb085c27e7951d3df76cba6f80d', 'start_job', '2026-11-01 22:54:23', NULL, '2026-11-01 22:51:23'),
(216, 1, 'b9e821b64ec1c66f45e7a17bbf05be560d18b90221088c8f66fb03bfc18bdb3e', 'start_job', '2026-11-01 22:57:05', '2026-11-01 22:54:29', '2026-11-01 22:54:05'),
(217, 1, '8bfd9329fd813b8b83d0b3be0811197a50749cb46f313c7a9494053c99794555', 'start_job', '2026-11-01 23:00:21', '2026-11-01 22:58:32', '2026-11-01 22:57:21'),
(218, 1, '600e385379e952c658db7969f0d5526a57025e1a6c43ce7a917d17cc0c9718c6', 'start_job', '2026-11-01 23:15:41', '2026-11-01 23:13:02', '2026-11-01 23:12:41'),
(219, 1, '3bb2aee0e291d6f22e503f655f88090704973a91877ae497bd1d80726a4e9fad', 'start_job', '2026-11-01 23:19:24', '2026-11-01 23:16:40', '2026-11-01 23:16:24'),
(220, 1, '9add78450b2f5b04d13b26e4a009ed85d2bf7988019636cba7b7c2e6f13044a4', 'start_job', '2026-11-01 23:24:15', '2026-11-01 23:21:33', '2026-11-01 23:21:15'),
(221, 1, '805e5f61dae3c291ba5e155ea83721a2c5323b79eae345d63a3840bb0d70e8f5', 'start_job', '2026-11-01 23:29:52', '2026-11-01 23:27:06', '2026-11-01 23:26:52'),
(222, 1, '0160b8f66b2ea2593dd744c8f618c919cf7820a56800ae2aa0b179e034a8ce17', 'start_job', '2026-11-01 23:32:17', '2026-11-01 23:29:40', '2026-11-01 23:29:17'),
(223, 1, '929932b146fba554cba487207a2be217b7c0b78dc0a52c742fcc7dc4cc3527b5', 'start_job', '2026-11-01 23:51:20', NULL, '2026-11-01 23:48:20'),
(224, 1, '1f9d4249f6ff8938f23e379e3225c265c2fd128224f026eb5e1953e43a1b4ff0', 'start_job', '2026-11-01 23:51:24', NULL, '2026-11-01 23:48:24'),
(225, 1, 'cd15a8f1a29c491a7e6a66458440ee9491f2413101d5eca740c3a5812bc161d4', 'start_job', '2026-11-07 09:09:32', NULL, '2026-11-07 09:06:32'),
(226, 1, 'a570d203c72e54d8de7390a755faa93fd48d15d144172d319555eae70ec70944', 'start_job', '2026-11-07 09:17:30', NULL, '2026-11-07 09:14:30'),
(227, 1, 'b0e034b17878df0b4f932408fe9ac490850673f6c9a73db63c2b2716ea8a150c', 'start_job', '2026-11-07 09:17:33', NULL, '2026-11-07 09:14:33'),
(228, 1, '1c869a9dcaf4088d8592d6b0dd8addfb12e785ef815a5664b33897668f12f440', 'start_job', '2026-11-07 09:17:59', NULL, '2026-11-07 09:14:59'),
(229, 1, '72de14da018f47a1a0c50ed9b74366e113eddf32d0cc4279322993c9aaf6715e', 'start_job', '2026-11-07 09:35:37', '2026-11-07 09:32:57', '2026-11-07 09:32:37'),
(230, 1, '77b36067f9b522c2e85cce11c7d8bcae64c288ff99f7732f258a92fde8064de4', 'start_job', '2026-11-07 09:37:19', NULL, '2026-11-07 09:34:19'),
(231, 1, '8a7d0360d7bee2905d53b8795b9342313b27f7847af9f190fb916c208f1c5b21', 'start_job', '2026-11-07 09:37:28', NULL, '2026-11-07 09:34:28'),
(232, 1, 'd63818e271fcbf51a8e24caa4093fa59b74b3b5a6c21ac4e692471793e5b5b05', 'start_job', '2026-11-07 09:44:09', NULL, '2026-11-07 09:41:09'),
(233, 1, 'f959862b16413665cb4956b790f5d531115cb3a89b47e30cea069c0e8b56c0ee', 'start_job', '2026-11-07 10:34:19', NULL, '2026-11-07 10:31:19'),
(234, 1, '99d413b2e9ed380d8fa6332d91bc027a1c8976d6ffb469cd04476b70f8f978bf', 'start_job', '2026-11-07 10:34:27', NULL, '2026-11-07 10:31:27'),
(235, 1, 'eb4e721cb092049fce38266a3cc43a2f86627615f1d1f0b0d2381b2f4ebf3b07', 'start_job', '2026-11-07 10:41:28', '2026-11-07 10:39:12', '2026-11-07 10:38:28'),
(236, 1, '0c259194c225a58e2e376a5f6dbddc66bb2194e020a66238a27ca639aabac144', 'start_job', '2026-11-07 10:41:47', NULL, '2026-11-07 10:38:47'),
(237, 1, '5feaac4a34cb6a0ca39f0f085a0f13fcc7937aaae7cd2b8d3dfada7d069875f2', 'start_job', '2026-11-07 10:49:53', '2026-11-07 10:48:19', '2026-11-07 10:46:53'),
(238, 1, 'f09829599b907b9118a692272a03f06a74d33bd4ed00904eb9d603023245c46e', 'start_job', '2026-11-07 11:23:16', '2026-11-07 11:20:32', '2026-11-07 11:20:16'),
(239, 1, 'a1c070c2cef8d096a6ea7fbe3dad9f5d6e570955863c2ea5882832de7f58c4b7', 'start_job', '2026-11-07 11:47:01', NULL, '2026-11-07 11:44:01'),
(240, 1, 'bbd8e176c5508d2d1b122f654ed2afafd880f2b0224f25e49ceb408b6bf950fa', 'start_job', '2026-11-07 11:47:50', '2026-11-07 11:45:19', '2026-11-07 11:44:50'),
(241, 1, '59b39c524b7d63eaaff7d8a165425c586c1d72f18313b894ba7ff78879a5a8ba', 'start_job', '2026-11-07 11:48:08', NULL, '2026-11-07 11:45:08'),
(242, 1, '1312c441e3871bebd9538cb5539e9ed64a7a2603e15f5a465e50dec4b00fc03a', 'start_job', '2026-11-07 11:52:49', NULL, '2026-11-07 11:49:49'),
(243, 1, '0a8d6d0778506570af3984c03972e96241990218c8e66abb9f551bb1fe78f640', 'start_job', '2026-11-07 12:03:29', '2026-11-07 12:00:55', '2026-11-07 12:00:29'),
(244, 1, 'fad2f8778482a5925bba55fe6a53638bb83d977b5300e133016a0611949a5bc4', 'start_job', '2026-11-07 12:04:01', '2026-11-07 12:01:20', '2026-11-07 12:01:01'),
(245, 1, 'efa8826ac3314262eb6f51e18ada1165d1b4dbe44180b68f882152f58f9fc0a4', 'start_job', '2026-11-07 13:22:39', '2026-11-07 13:20:58', '2026-11-07 13:19:39'),
(246, 1, 'a61ef33d09a2dee29c74f520777fc9bf0763c0f3ee6adcf2468386b96aa7b984', 'start_job', '2026-11-07 13:23:48', NULL, '2026-11-07 13:20:48'),
(247, 1, '40164b72d01643e36e1d856e6653fe2ded1dc440891474d97449b541452fabf9', 'start_job', '2026-11-07 13:30:37', '2026-11-07 13:27:49', '2026-11-07 13:27:37'),
(248, 1, '82fe94c7c1965d14e308e0bbe1fc5d447595329000ee3cc3a0714384e2e917db', 'start_job', '2026-11-07 13:41:31', '2026-11-07 13:39:05', '2026-11-07 13:38:31'),
(249, 1, '14a2777086e41934198f1dfc7e9e58365197b8b26235bcb1910bf9b8fbb40f28', 'start_job', '2026-11-07 13:44:54', '2026-11-07 13:42:08', '2026-11-07 13:41:54'),
(250, 1, '443162b72fa1f58276f4d2df5bbf44d27eab12a435b443b1826e24bcbf41314f', 'start_job', '2026-11-07 13:53:56', NULL, '2026-11-07 13:50:56'),
(251, 1, 'f95a2c34752811b53566712499719647dedf6b2654ccf6657dc57a47e5fa0260', 'start_job', '2026-11-07 14:01:27', '2026-11-07 13:59:14', '2026-11-07 13:58:27'),
(252, 1, '50c20e363111974e6b095a5e5198c88da99653489de97b189e44a3112e11ec06', 'start_job', '2026-11-07 14:18:19', NULL, '2026-11-07 14:15:19'),
(253, 1, '5af1382a3cedee9d235ea3408e35047fd22ab9790426409c9ddf83dec9898730', 'start_job', '2026-11-07 22:34:39', NULL, '2026-11-07 22:31:39'),
(254, 1, 'bacda62819d92fd108bd6b3dd731b084a350c77bf5ec789ab071d7afeb42dbec', 'start_job', '2026-11-08 23:05:17', NULL, '2026-11-08 23:02:17'),
(255, 1, '8b8d20deaedeb1b32f2cd09d3f720df6ddc01c5fa7e0b6f5a626dbd7f2433de5', 'start_job', '2026-11-08 23:06:00', NULL, '2026-11-08 23:03:00'),
(256, 1, 'cfde5b90cff0b680355351e33986fba9dccd7915776d6d662b98aa2dc3025234', 'start_job', '2026-11-08 23:10:19', NULL, '2026-11-08 23:07:19'),
(257, 1, '83684b705a15723ec3a49d99b147d65d89fc152390b63820b60f960b07894f18', 'start_job', '2026-11-08 23:30:15', NULL, '2026-11-08 23:27:15'),
(258, 1, 'bef1d8cf3adbe462fb8186005cf0f2060237a33695331f1fc450adc8bcd757a2', 'start_job', '2026-11-08 23:33:51', NULL, '2026-11-08 23:30:51'),
(259, 1, 'd52dbd823b71526b898d85e34976a5da091b334c123ae162ad96fb841c7a32d1', 'start_job', '2026-11-08 23:34:57', NULL, '2026-11-08 23:31:57'),
(260, 1, 'f8c16e097953d26edc02948c75e4ca0afc60d45857bc0459c0d9348667bc75cf', 'start_job', '2026-11-08 23:35:19', NULL, '2026-11-08 23:32:19'),
(261, 1, '9eaf6ec075e088d0ab20ac12d60ea1c7024593563dc6e14e5ae65619d7935be2', 'start_job', '2026-11-08 23:38:51', NULL, '2026-11-08 23:35:51'),
(262, 1, '46c38bed320b420f8c4614d6c922e7e82131e96029bac668924a6f825f350bd6', 'start_job', '2026-11-08 23:50:02', NULL, '2026-11-08 23:47:02'),
(263, 1, '4f36ed8bcdeb0695bb0aa7d75dc1c7880e1ab4013f2d2eba0dd4a3054dd8d8cf', 'start_job', '2026-11-08 23:50:49', NULL, '2026-11-08 23:47:49'),
(264, 1, 'b036e32a9e9f0fc127089c612bc10f64dbad3c5033f02b1ecd74cce85a3931a1', 'start_job', '2026-11-08 23:56:59', NULL, '2026-11-08 23:53:59'),
(265, 1, 'd607bdf9e1926237219c8c0c3482a97c6657a8618c2bfaf6b0c0b6e9b6863369', 'start_job', '2026-11-08 23:58:14', NULL, '2026-11-08 23:55:14'),
(266, 1, 'b60e6b39a1bedffe51b94439e4d3c5931a105e95f6b9adc2f89bba29b1898802', 'start_job', '2026-11-09 00:01:49', NULL, '2026-11-08 23:58:49'),
(267, 1, '2d7c503df7c3cf010028f8ad44a214b6ca0236d27f0a1baa794556a5dad6d18e', 'start_job', '2026-11-09 00:08:59', NULL, '2026-11-09 00:05:59'),
(268, 1, '77ba78b22e5331982d324dbb51cdb7dd58c2c3dd3408954602bbc06b26201007', 'start_job', '2026-11-09 00:24:15', NULL, '2026-11-09 00:21:15'),
(269, 1, '807423cc5c0e53b35c443adea8277af9ee4dd8e38c03aa41d9e5cee5f46e346a', 'start_job', '2026-11-09 00:29:43', NULL, '2026-11-09 00:26:43'),
(270, 1, '16a60054f28ff10fb1b8cfd35a1041ee838b862dbb0bc54d470fa396724825a4', 'start_job', '2026-11-09 00:31:07', NULL, '2026-11-09 00:28:07'),
(271, 1, 'd27db615ce188d75467bb019cd699936c0753e05054463017c54ab2980e842e5', 'start_job', '2026-11-09 00:31:35', NULL, '2026-11-09 00:28:35'),
(272, 1, '33152cd7b823fdb1b175ad475cd3fef316b3060a50f8e95c0a6e3d36566319a6', 'start_job', '2026-11-09 00:32:08', NULL, '2026-11-09 00:29:08'),
(273, 1, '035e01449f429ed693749bb3a8d672832e5fd98c963810682c99283a63f57736', 'start_job', '2026-11-09 00:46:25', NULL, '2026-11-09 00:43:25'),
(274, 1, '33ce41f7bd89676baa53349c116ca9e9a9bae9a57e8a662af47bf4895da0d542', 'start_job', '2026-11-09 00:51:40', NULL, '2026-11-09 00:48:40'),
(275, 1, '3a669a0079fd27139566bd56c080c05dab7aa729086f29422d13458bde841a71', 'start_job', '2026-11-09 00:51:48', NULL, '2026-11-09 00:48:48'),
(276, 1, '5795ced6e9f66ef4aa4278905258c2b3d3dd6ea466f321a7db564c72df094665', 'start_job', '2026-11-09 00:51:51', NULL, '2026-11-09 00:48:51'),
(277, 1, 'def67a352a2f87464773096f3792dc5951859546f4398b25c33766d014544079', 'start_job', '2026-11-09 01:32:06', NULL, '2026-11-09 01:29:06'),
(278, 1, 'e3dfb3e0b2e428c4b33953e8f0dca3dae57bdda4eb5cbcffd52f72e06b4357d4', 'start_job', '2026-11-09 01:35:20', NULL, '2026-11-09 01:32:20'),
(279, 1, 'f29bde4501aa74e48a0e313d90b6bbf11cd96c2a4db56006899e47888aadc66d', 'start_job', '2026-11-09 01:35:23', '2026-11-09 01:33:20', '2026-11-09 01:32:23'),
(280, 1, '52743b922c9a0138c3d374af98c6375b8ba916965575cd2ff29c966ee5bc75ea', 'start_job', '2026-11-09 01:36:50', NULL, '2026-11-09 01:33:50'),
(281, 1, 'd513181bba6b9fbe60976cb1957592e2b56db068ab7d6e1c051a66fc0fd83e66', 'start_job', '2026-11-09 09:09:13', NULL, '2026-11-09 09:06:13'),
(282, 1, 'fa0053ee97dd3a15f7c9a34c654613938dc51200fe1169d48844f7c428e9e50a', 'start_job', '2026-11-09 09:09:32', NULL, '2026-11-09 09:06:32'),
(283, 1, 'cef8adadb248b6041ab71235303077e225e426a834b15379dbd9a48772ced83d', 'start_job', '2026-11-09 09:11:08', NULL, '2026-11-09 09:08:08'),
(284, 1, '52992f94c0feb8a03d63c1c6cfda34307f0c94b2f8c2a1272db00c3282bf721a', 'start_job', '2026-11-09 09:11:30', NULL, '2026-11-09 09:08:30'),
(285, 1, 'e18e7ada0965a74c3bee64cc2a3ecdfa00ec968b3caa4607a7e15671d4392a15', 'start_job', '2026-11-09 09:11:56', NULL, '2026-11-09 09:08:56'),
(286, 1, 'cdfcb50812deb93e6b0b3a62f3de000f7a23157f469a5733b10e3c2a11237d6e', 'start_job', '2026-11-09 09:17:41', NULL, '2026-11-09 09:14:41'),
(287, 1, '4fb59db54e39fbe1335f4e540a9a155a30e21bbbefb70837ad1884217e254daf', 'start_job', '2026-11-09 09:18:18', NULL, '2026-11-09 09:15:18'),
(288, 1, '1eeb3978156fa1b3084ee39e633e2dd67f8ee8a407a8865d742550bf48c2fa8a', 'start_job', '2026-11-09 09:21:44', NULL, '2026-11-09 09:18:44'),
(289, 1, '3238238bf1ff635df273c15e5d0166cf7933f489993f8183ae14b8e77b500f10', 'start_job', '2026-11-09 09:21:47', NULL, '2026-11-09 09:18:47'),
(290, 1, '35a3f720ff06e459c14cc1b2c98cab93c1412069cd7ca8d4fd7ca0d88b10be07', 'start_job', '2026-11-09 09:21:59', NULL, '2026-11-09 09:18:59'),
(291, 1, 'ff92010cefd4b3e102453f6c15146b10e1373d71725722080de794bfe2547bfd', 'start_job', '2026-11-09 09:30:37', '2026-11-09 09:28:11', '2026-11-09 09:27:37'),
(292, 1, '87ef93f25523e33ccd56f4534de6b982cc65e8a96f0a2e9e79db644da638578f', 'start_job', '2026-11-09 09:36:50', '2026-11-09 09:34:29', '2026-11-09 09:33:50'),
(293, 1, 'c6c736f4f4a01218841477f64b6091b3f6cc7e86e5f2fab64f90a33ebaf0f2e5', 'start_job', '2026-11-09 10:19:34', NULL, '2026-11-09 10:16:34'),
(294, 1, 'e27c4b975c55ce7b45a26d7fd2a628b473363c24b98b9db501dd5a573a4c154f', 'start_job', '2026-11-09 10:19:37', NULL, '2026-11-09 10:16:37'),
(295, 1, 'ddf17797206a72514a9ca8ba6661b9320bf70166a69f8e099e18a4505fbf7d8d', 'start_job', '2026-11-09 10:19:58', NULL, '2026-11-09 10:16:58'),
(296, 1, '9611b33898dd5e4ec409b0a8c9ef427a38c3661eaa8d1d9ff4ceea2a31bd16e9', 'start_job', '2026-11-09 10:29:20', '2026-11-09 10:27:20', '2026-11-09 10:26:20'),
(297, 1, '720622b95735bd9244768d3a5fbebb66362aa35a9423f3516c6f6c7778d3989d', 'start_job', '2026-11-09 10:30:54', NULL, '2026-11-09 10:27:54'),
(298, 1, 'e00c67ab34da089498b8b2763f50df0784f4388123f4d3bdaa93bf789ef7e725', 'start_job', '2026-11-09 10:34:29', NULL, '2026-11-09 10:31:29'),
(299, 1, '1e39972c971faf1ce6f1f7bd2bac22bf3d75cab76bc1320572ee38b204930767', 'start_job', '2026-11-09 19:31:54', NULL, '2026-11-09 19:28:54'),
(300, 1, 'a2a10e9f305c21478e76e3d9a60962baf1e32bc626b533fac830d71bcb0c8381', 'start_job', '2026-11-09 19:32:09', NULL, '2026-11-09 19:29:09'),
(301, 1, '49c3319a013007df6d0e47f2fad2b4dd1ecc0c37a8945517bf44b9e14517a596', 'start_job', '2026-11-09 19:32:47', NULL, '2026-11-09 19:29:47'),
(302, 1, '797175697cc978c37f8f4cba50a0e73cf03c4e3621d9327a2e24033cd1518258', 'start_job', '2026-11-09 19:33:04', NULL, '2026-11-09 19:30:04'),
(303, 1, '5a23931c3328942060116afc5faeac49741193e4bc3b58c7aabc41bf37582da5', 'start_job', '2026-11-09 19:38:04', NULL, '2026-11-09 19:35:04'),
(304, 1, 'f7e1e8ee20abd016656d0428635d36b7dfe62a89833d0951ccca85e0d391fcc7', 'start_job', '2026-11-09 19:38:18', NULL, '2026-11-09 19:35:18'),
(305, 1, '8153f70ea3cfa31ebe9e8c3c8f2a3d14fc9a5b7433a38dad2af2356f8d1a6880', 'start_job', '2026-11-09 19:38:27', NULL, '2026-11-09 19:35:27'),
(306, 1, 'c2f6455a06dcbeb4c55c11d71c0e5fc5d97b107696ff2c209cc37836c44c42d9', 'start_job', '2026-11-09 19:43:18', NULL, '2026-11-09 19:40:18'),
(307, 1, '29bf26c2422573f8e12a68925e3bff0de5f8d19c0b07d73c7c40bbf89a37a422', 'start_job', '2026-11-11 20:13:01', NULL, '2026-11-11 20:10:01'),
(308, 1, 'c056637da48902dc668237a14f6c364e6e3b88295981198e5f61554c8e31864b', 'start_job', '2026-11-11 20:24:24', NULL, '2026-11-11 20:21:24'),
(309, 1, '02599c83c6d3e65be9a106a11b6845a23ac4da75dae2365ae6d635acc2527e9d', 'start_job', '2026-11-11 20:38:37', NULL, '2026-11-11 20:35:37'),
(310, 1, '72d6be5f995719eee15b75b16fa9ba77d624db85ce1da25410314e7505c78263', 'start_job', '2026-11-11 20:39:17', NULL, '2026-11-11 20:36:17'),
(311, 1, '794d7ecb3f87298880494aec7fce1816b10615417328f90e728452487e347d09', 'start_job', '2026-11-11 20:44:04', NULL, '2026-11-11 20:41:04'),
(312, 1, 'c2ac50283224aaf1923e3e6c2a5737fbe2ac840f15dac562a3fdd0f6eba49094', 'start_job', '2026-11-11 20:44:29', NULL, '2026-11-11 20:41:29'),
(313, 1, '14aac88bf473ac4a11e6ed916ebf877d468a295c733922b06fc6bdffc4fbcc75', 'start_job', '2026-11-11 20:44:46', NULL, '2026-11-11 20:41:46'),
(314, 1, '2789b53129b97368b5241d9e1d2b5db19f75bb45a30f394696caae5f044576e1', 'start_job', '2026-11-11 21:23:25', NULL, '2026-11-11 21:20:25'),
(315, 1, '6c65b18d8d42ee7eb1b9e09e33454b92dee9d2328f2ca105f6e6ab3f81878e71', 'start_job', '2026-11-11 21:29:40', NULL, '2026-11-11 21:26:40'),
(316, 1, '843d64b81bbb19f7cda5587cc6bb2d0c962e02af46ad9de7834f7ac9e840dd9e', 'start_job', '2026-11-11 22:01:27', NULL, '2026-11-11 21:58:27'),
(317, 1, '6c8952fe9e99cacb0c5c0e2433b8adc7bd4c101fc72971cac8b522e8ba00db0b', 'start_job', '2026-11-11 22:02:19', NULL, '2026-11-11 21:59:19'),
(318, 1, 'e5dd56a52ea6c7ff4fecaa95f2ddeeb17af270b0d2853e9f4b79a50733775dd4', 'start_job', '2026-11-11 22:02:49', NULL, '2026-11-11 21:59:49'),
(319, 1, 'e70e84cff087f7af60103c236a4ce3b06ed253c9077d5962ef496531d822fae3', 'start_job', '2026-11-17 17:35:19', NULL, '2026-11-17 17:32:19'),
(320, 1, 'b6b366e39ac9fcc5665bfa668992692068f215d74db6394e305dd342e2647bad', 'start_job', '2026-11-17 17:36:36', NULL, '2026-11-17 17:33:36'),
(321, 1, '71c1b44adc5dc80f0758536e595fd3c47deb85ef0d25b67eac3a87584bf53af8', 'start_job', '2026-11-19 09:59:02', NULL, '2026-11-19 09:56:02'),
(322, 1, '68faf221ebd7abc5f3c25cc9088b6ddfbdab0e4f8a0988811600a328250b129b', 'start_job', '2026-11-19 09:59:19', NULL, '2026-11-19 09:56:19'),
(323, 1, '63b30b5ced8e7426f4cbfef3011edbd012417a9e9f995629329bb157d6c9dfc9', 'start_job', '2026-11-19 10:00:31', NULL, '2026-11-19 09:57:31'),
(324, 1, 'b3bc1544c9c46559d76a6040d4e8c1e9d55527d2e473d05e4455a8ce2fa9cc99', 'start_job', '2026-11-19 10:00:48', NULL, '2026-11-19 09:57:48'),
(325, 1, '60a2192c8c4386d8dbb76906ec5a272a00144233b5a27b7a4b218573f2a60d17', 'start_job', '2026-11-27 11:31:35', NULL, '2026-11-27 11:28:35'),
(326, 1, '1bfdb93ff11458839511c74700b2b8e4891944d8b25f76496bd360b0c79ca4a5', 'start_job', '2026-11-27 11:33:29', NULL, '2026-11-27 11:30:29'),
(327, 1, '63a3009f50f367b2c764c1f161f70c074bbc5872c8fbb7fabec9b53f371c0fdf', 'start_job', '2026-11-27 11:33:58', '2026-11-27 11:31:52', '2026-11-27 11:30:58'),
(328, 1, 'f3f0c182564dd0d47898e1840f91dcdfcf305e7101c6e439b703837530b1d573', 'start_job', '2026-11-27 11:37:50', NULL, '2026-11-27 11:34:50');

-- --------------------------------------------------------

--
-- Table structure for table `system_settings`
--

CREATE TABLE `system_settings` (
  `setting_key` varchar(50) NOT NULL,
  `setting_value` varchar(255) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `system_settings`
--

INSERT INTO `system_settings` (`setting_key`, `setting_value`, `description`, `updated_at`) VALUES
('document_retention_hours', '1', 'Hours to keep the document file after print/expiry', '2026-10-22 15:27:55'),
('dynamic_qr_time_hours', '24', 'Max hours a dynamic QR can be valid', '2026-10-22 15:27:55'),
('notify_before_mins', '5', 'Minutes before expiry to show warning notification', '2026-10-22 15:27:55'),
('queue_expiry_mins', '15', 'Minutes before a paid job expires in queue', '2026-10-22 15:27:55'),
('storage_charge_per_hour', '10', 'Storage charge per hour for dynamic QR', '2026-10-22 15:27:55');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin_users`
--
ALTER TABLE `admin_users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_admin_username` (`username`);

--
-- Indexes for table `ads`
--
ALTER TABLE `ads`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_ads_machine` (`machine_id`),
  ADD KEY `fk_ads_admin` (`admin_id`);

--
-- Indexes for table `alerts`
--
ALTER TABLE `alerts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_alert_open` (`resolved_at`,`created_at`),
  ADD KEY `fk_alert_machine` (`machine_id`);

--
-- Indexes for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_audit_actor` (`actor_type`,`actor_id`,`created_at`),
  ADD KEY `idx_audit_action` (`action`,`created_at`);

--
-- Indexes for table `community_posts`
--
ALTER TABLE `community_posts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_post_status` (`status`,`created_at`),
  ADD KEY `fk_post_customer` (`customer_id`);

--
-- Indexes for table `customers`
--
ALTER TABLE `customers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_customers_phone` (`phone`);

--
-- Indexes for table `documents`
--
ALTER TABLE `documents`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_doc_customer` (`customer_id`),
  ADD KEY `idx_doc_delete_after` (`delete_after`,`deleted_at`);

--
-- Indexes for table `feedback`
--
ALTER TABLE `feedback`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_fb_job` (`job_id`),
  ADD KEY `fk_fb_customer` (`customer_id`);

--
-- Indexes for table `machines`
--
ALTER TABLE `machines`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_machines_code` (`machine_code`);

--
-- Indexes for table `machine_admins`
--
ALTER TABLE `machine_admins`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_machine_admin_username` (`username`),
  ADD KEY `fk_machine_admin` (`machine_id`);

--
-- Indexes for table `moderation_reports`
--
ALTER TABLE `moderation_reports`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_rep_post` (`post_id`),
  ADD KEY `fk_rep_customer` (`reporter_id`);

--
-- Indexes for table `otp_sessions`
--
ALTER TABLE `otp_sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_otp_phone` (`phone`,`created_at`),
  ADD KEY `idx_otp_expires` (`expires_at`),
  ADD KEY `fk_otp_customer` (`customer_id`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_pay_job` (`job_id`),
  ADD KEY `idx_pay_provider_ref` (`provider`,`provider_ref`);

--
-- Indexes for table `pricing_versions`
--
ALTER TABLE `pricing_versions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_pricing_label` (`version_label`);

--
-- Indexes for table `print_jobs`
--
ALTER TABLE `print_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_job_code` (`job_code`),
  ADD KEY `idx_job_machine_state` (`machine_id`,`state`),
  ADD KEY `idx_job_customer` (`customer_id`,`created_at`),
  ADD KEY `fk_job_document` (`document_id`),
  ADD KEY `fk_job_pricing` (`pricing_id`);

--
-- Indexes for table `print_job_events`
--
ALTER TABLE `print_job_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_evt_job` (`job_id`,`created_at`);

--
-- Indexes for table `qr_sessions`
--
ALTER TABLE `qr_sessions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_qr_token` (`token_hash`),
  ADD KEY `idx_qr_machine` (`machine_id`,`created_at`);

--
-- Indexes for table `system_settings`
--
ALTER TABLE `system_settings`
  ADD PRIMARY KEY (`setting_key`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin_users`
--
ALTER TABLE `admin_users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `ads`
--
ALTER TABLE `ads`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `alerts`
--
ALTER TABLE `alerts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT for table `community_posts`
--
ALTER TABLE `community_posts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `customers`
--
ALTER TABLE `customers`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `documents`
--
ALTER TABLE `documents`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=92;

--
-- AUTO_INCREMENT for table `feedback`
--
ALTER TABLE `feedback`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `machines`
--
ALTER TABLE `machines`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `machine_admins`
--
ALTER TABLE `machine_admins`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `moderation_reports`
--
ALTER TABLE `moderation_reports`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `otp_sessions`
--
ALTER TABLE `otp_sessions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=128;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=60;

--
-- AUTO_INCREMENT for table `pricing_versions`
--
ALTER TABLE `pricing_versions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `print_jobs`
--
ALTER TABLE `print_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=60;

--
-- AUTO_INCREMENT for table `print_job_events`
--
ALTER TABLE `print_job_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `qr_sessions`
--
ALTER TABLE `qr_sessions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=329;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `ads`
--
ALTER TABLE `ads`
  ADD CONSTRAINT `fk_ads_admin` FOREIGN KEY (`admin_id`) REFERENCES `admin_users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_ads_machine` FOREIGN KEY (`machine_id`) REFERENCES `machines` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `alerts`
--
ALTER TABLE `alerts`
  ADD CONSTRAINT `fk_alert_machine` FOREIGN KEY (`machine_id`) REFERENCES `machines` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `community_posts`
--
ALTER TABLE `community_posts`
  ADD CONSTRAINT `fk_post_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `documents`
--
ALTER TABLE `documents`
  ADD CONSTRAINT `fk_doc_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `feedback`
--
ALTER TABLE `feedback`
  ADD CONSTRAINT `fk_fb_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_fb_job` FOREIGN KEY (`job_id`) REFERENCES `print_jobs` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `machine_admins`
--
ALTER TABLE `machine_admins`
  ADD CONSTRAINT `fk_machine_admin` FOREIGN KEY (`machine_id`) REFERENCES `machines` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `moderation_reports`
--
ALTER TABLE `moderation_reports`
  ADD CONSTRAINT `fk_rep_customer` FOREIGN KEY (`reporter_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_rep_post` FOREIGN KEY (`post_id`) REFERENCES `community_posts` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `otp_sessions`
--
ALTER TABLE `otp_sessions`
  ADD CONSTRAINT `fk_otp_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `fk_pay_job` FOREIGN KEY (`job_id`) REFERENCES `print_jobs` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `print_jobs`
--
ALTER TABLE `print_jobs`
  ADD CONSTRAINT `fk_job_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_job_document` FOREIGN KEY (`document_id`) REFERENCES `documents` (`id`),
  ADD CONSTRAINT `fk_job_machine` FOREIGN KEY (`machine_id`) REFERENCES `machines` (`id`),
  ADD CONSTRAINT `fk_job_pricing` FOREIGN KEY (`pricing_id`) REFERENCES `pricing_versions` (`id`);

--
-- Constraints for table `print_job_events`
--
ALTER TABLE `print_job_events`
  ADD CONSTRAINT `fk_evt_job` FOREIGN KEY (`job_id`) REFERENCES `print_jobs` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `qr_sessions`
--
ALTER TABLE `qr_sessions`
  ADD CONSTRAINT `fk_qr_machine` FOREIGN KEY (`machine_id`) REFERENCES `machines` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
