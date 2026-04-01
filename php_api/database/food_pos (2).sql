-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Apr 01, 2026 at 06:42 AM
-- Server version: 10.4.27-MariaDB
-- PHP Version: 7.4.33

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `food_pos`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin`
--

CREATE TABLE `admin` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin`
--

INSERT INTO `admin` (`id`, `username`, `password`) VALUES
(1, 'admin', '1234'),
(2, 'aass', '1234');

-- --------------------------------------------------------

--
-- Table structure for table `categorys`
--

CREATE TABLE `categorys` (
  `category_id` int(11) NOT NULL,
  `category_name` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `categorys`
--

INSERT INTO `categorys` (`category_id`, `category_name`) VALUES
(1, 'อาหาร'),
(2, 'ของหวาน'),
(3, 'เครื่องดื่ม');

-- --------------------------------------------------------

--
-- Table structure for table `employees`
--

CREATE TABLE `employees` (
  `emp_id` int(11) NOT NULL,
  `firstname` varchar(100) NOT NULL,
  `lastname` varchar(100) NOT NULL,
  `telephone` varchar(20) DEFAULT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `id` int(10) UNSIGNED NOT NULL,
  `table_no` varchar(10) NOT NULL,
  `total_price` decimal(10,2) NOT NULL,
  `order_date` datetime NOT NULL,
  `status` varchar(20) DEFAULT 'รอดำเนินการ'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `table_no`, `total_price`, `order_date`, `status`) VALUES
(2, '4', '120.00', '2026-03-15 10:39:34', 'เสร็จแล้ว'),
(4, '8', '129.00', '2026-03-15 10:45:29', 'เสร็จแล้ว'),
(5, '2', '189.00', '2026-03-15 17:04:13', 'เสร็จแล้ว'),
(6, '1', '238.00', '2026-03-17 14:55:11', 'เสร็จแล้ว'),
(7, '3', '199.00', '2026-03-17 14:57:56', 'เสร็จแล้ว'),
(8, '1', '208.00', '2026-03-31 12:31:22', 'เสร็จแล้ว'),
(9, '5', '795.00', '2026-03-31 13:13:54', 'เสร็จแล้ว'),
(10, '1', '367.00', '2026-03-31 13:36:34', 'เสร็จแล้ว'),
(11, '5', '913.00', '2026-03-31 14:01:25', 'เสร็จแล้ว');

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `id` int(10) UNSIGNED NOT NULL,
  `order_id` int(10) UNSIGNED NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'รอดำเนินการ' COMMENT 'status'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `quantity`, `price`, `subtotal`, `status`) VALUES
(20, 6, 25, 1, '99.00', '99.00', 'เสร็จแล้ว'),
(21, 8, 25, 1, '99.00', '99.00', 'เสร็จแล้ว'),
(22, 8, 24, 1, '99.00', '99.00', 'เสร็จแล้ว'),
(23, 8, 26, 1, '10.00', '10.00', 'เสร็จแล้ว'),
(24, 9, 26, 1, '10.00', '10.00', 'เสร็จแล้ว'),
(25, 9, 25, 1, '99.00', '99.00', 'เสร็จแล้ว'),
(26, 9, 23, 1, '169.00', '169.00', 'เสร็จแล้ว'),
(27, 9, 20, 1, '249.00', '249.00', 'เสร็จแล้ว'),
(28, 9, 21, 1, '129.00', '129.00', 'เสร็จแล้ว'),
(29, 9, 22, 1, '139.00', '139.00', 'เสร็จแล้ว'),
(30, 10, 23, 1, '169.00', '169.00', 'เสร็จแล้ว'),
(31, 10, 24, 1, '99.00', '99.00', 'เสร็จแล้ว'),
(32, 10, 25, 1, '99.00', '99.00', 'เสร็จแล้ว'),
(33, 11, 25, 2, '99.00', '198.00', 'เสร็จแล้ว'),
(34, 11, 24, 2, '99.00', '198.00', 'เสร็จแล้ว'),
(35, 11, 23, 2, '169.00', '338.00', 'เสร็จแล้ว'),
(36, 11, 26, 1, '10.00', '10.00', 'เสร็จแล้ว'),
(37, 11, 19, 1, '169.00', '169.00', 'เสร็จแล้ว');

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `product_id` int(11) NOT NULL,
  `product_name` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `image` text DEFAULT NULL,
  `stock` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`product_id`, `product_name`, `description`, `price`, `image`, `stock`, `category_id`, `created_at`) VALUES
(6, 'Coffee', '', '90.00', '1774687562_616827780_122185749812523199_1143323024812777394_n.jpg', 1, 3, '2026-03-28 08:09:59'),
(7, 'Four Seasons Panna Cotta [四季 パンナ・コッタ]', '', '159.00', '1774685727_615828535_122185489424523199_6495071313128523891_n.jpg', 1, 3, '2026-03-28 08:15:27'),
(8, 'Caramel Macchiato', '', '99.00', '1774688954_66.jpg', 1, 3, '2026-03-28 08:19:33'),
(9, 'Kuro 黒 - Yuzu [ゆず]', '', '79.00', '1774689317_100.jpg', 1, 3, '2026-03-28 08:20:54'),
(10, 'Fruity tea', '', '60.00', '1774686198_610612574_122183835356523199_1218014821627646850_n.jpg', 1, 3, '2026-03-28 08:23:18'),
(11, 'Carrot Cake', '', '159.00', '1774687680_1111.jpg', 1, 2, '2026-03-28 08:27:00'),
(12, 'Bacon Strip Carbonara', '', '299.00', '1774687488_586845553_122178488882523199_4279168917915206277_n.jpg', 1, 1, '2026-03-28 08:44:48'),
(13, 'สปาเก็ตตี้ ปลาแซลมอน', '', '399.00', '1774687972_222.jpg', 1, 1, '2026-03-28 08:52:52'),
(14, 'Tiramisu Toast', '', '199.00', '1774688186_333.jpg', 1, 2, '2026-03-28 08:56:26'),
(15, 'Cookie Skillet', '', '149.00', '1774688390_44.jpg', 1, 2, '2026-03-28 08:59:50'),
(16, 'French fries', '', '69.00', '1774688464_497586975_122152835762523199_6360514138387470816_n.jpg', 1, 1, '2026-03-28 09:01:04'),
(17, 'Lemon Tart', '', '159.00', '1774688673_55.jpg', 1, 2, '2026-03-28 09:04:11'),
(18, 'Chocolate layer cake', '', '89.00', '1774689000_623252899_122186752598523199_5293023826400285279_n.jpg', 1, 2, '2026-03-28 09:06:14'),
(19, 'Korean Fried Chicken และ Truffle Parmesan Fries', '', '169.00', '1774688889_77.jpg', 2, 1, '2026-03-28 09:08:09'),
(20, 'Truffle Egg & Maple Bacon Toast', '', '249.00', '1774689060_888.jpg', 1, 1, '2026-03-28 09:11:00'),
(21, 'classic almond croissant', '', '129.00', '1774689204_99.jpg', 1, 2, '2026-03-28 09:12:41'),
(22, 'Rhubarb Cake', '', '139.00', '1774689295_616830310_122185982894523199_3387051451815886684_n.jpg', 1, 2, '2026-03-28 09:14:55'),
(23, 'Haru Brunch Platter', '', '169.00', '1774689514_486397075_122144119214523199_6046242560470734485_n.jpg', 1, 1, '2026-03-28 09:18:08'),
(24, 'Burnt Butter Sugar Toast ', '', '99.00', '1774689630_492001721_122148681938523199_3278811345563327606_n.jpg', 1, 2, '2026-03-28 09:20:02'),
(25, 'Wrap', '', '99.00', '1774689793_499400813_122153801546523199_6550481386779211528_n.jpg', 1, 1, '2026-03-28 09:22:04'),
(26, 'น้ำเปล่า', '', '10.00', '1774934854_S2b8f00ce81c3419085d7d1ec997337f73.jpg', 100, 3, '2026-03-31 05:26:27');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin`
--
ALTER TABLE `admin`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indexes for table `categorys`
--
ALTER TABLE `categorys`
  ADD PRIMARY KEY (`category_id`);

--
-- Indexes for table `employees`
--
ALTER TABLE `employees`
  ADD PRIMARY KEY (`emp_id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`product_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin`
--
ALTER TABLE `admin`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `categorys`
--
ALTER TABLE `categorys`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `employees`
--
ALTER TABLE `employees`
  MODIFY `emp_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=38;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `product_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
