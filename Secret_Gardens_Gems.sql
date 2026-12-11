-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Dec 10, 2026 at 10:54 PM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `Secret_Gardens_Gems`
--

-- --------------------------------------------------------

--
-- Table structure for table `CUSTOMER`
--

CREATE TABLE `CUSTOMER` (
  `Customer_ID` int(11) NOT NULL,
  `F_Name` varchar(50) NOT NULL,
  `L_Name` varchar(50) NOT NULL,
  `Cust_Email` varchar(100) DEFAULT NULL,
  `Customer_Type` varchar(30) DEFAULT NULL,
  `Marketing_Opt_In` tinyint(1) NOT NULL DEFAULT 0,
  `Created_Date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `CUSTOMER`
--

INSERT INTO `CUSTOMER` (`Customer_ID`, `F_Name`, `L_Name`, `Cust_Email`, `Customer_Type`, `Marketing_Opt_In`, `Created_Date`) VALUES
(1, 'Emily', 'Tanaka', 'emily@example.com', 'Local', 1, '2026-09-01'),
(2, 'James', 'Wilson', 'james@example.com', 'Tourist', 1, '2026-09-05'),
(3, 'Sarah', 'Kim', 'sarah@example.com', 'Hotel Guest', 1, '2026-09-10'),
(4, 'Michael', 'Lee', 'michael@example.com', 'Local', 0, '2026-09-15'),
(5, 'Olivia', 'Brown', 'olivia@example.com', 'Hotel Guest', 1, '2026-10-01'),
(6, 'Daniel', 'Yamamoto', 'daniel@example.com', 'Tourist', 0, '2026-10-05'),
(7, 'Sophia', 'Garcia', 'sophia@example.com', 'Local', 1, '2026-10-10'),
(8, 'Ethan', 'Park', 'ethan@example.com', 'Hotel Guest', 1, '2026-10-15'),
(9, 'Isabella', 'Martin', 'isabella@example.com', 'Tourist', 1, '2026-11-01'),
(10, 'Noah', 'Sato', 'noah@example.com', 'Local', 0, '2026-11-05'),
(11, 'Mia', 'Anderson', 'mia@example.com', 'Hotel Guest', 1, '2026-11-10'),
(12, 'Lucas', 'Nakamura', 'lucas@example.com', 'Local', 1, '2026-11-15'),
(13, 'Kai', 'Kondo', 'kaikondo@hawaii.edu', 'Hotel Guest', 0, '2026-12-05');

-- --------------------------------------------------------

--
-- Table structure for table `CUSTOMER_PHONE`
--

CREATE TABLE `CUSTOMER_PHONE` (
  `Customer_ID` int(11) NOT NULL,
  `Cust_Phone` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `CUSTOMER_PHONE`
--

INSERT INTO `CUSTOMER_PHONE` (`Customer_ID`, `Cust_Phone`) VALUES
(1, '808-555-0101'),
(1, '808-555-0102'),
(2, '310-555-0103'),
(3, '206-555-0104'),
(4, '808-555-0105'),
(5, '212-555-0106'),
(6, '415-555-0107'),
(7, '808-555-0108'),
(8, '213-555-0109'),
(8, '213-555-0110'),
(9, '702-555-0111'),
(10, '808-555-0112'),
(11, '305-555-0113'),
(12, '808-555-0114'),
(13, '808 679 2845');

-- --------------------------------------------------------

--
-- Table structure for table `ORDER_ITEM`
--

CREATE TABLE `ORDER_ITEM` (
  `Order_ID` int(11) NOT NULL,
  `Product_ID` int(11) NOT NULL,
  `Quantity` int(11) NOT NULL,
  `Unit_Price` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `ORDER_ITEM`
--

INSERT INTO `ORDER_ITEM` (`Order_ID`, `Product_ID`, `Quantity`, `Unit_Price`) VALUES
(1, 14, 1, 55.00),
(2, 12, 1, 95.00),
(3, 11, 1, 85.00),
(4, 9, 1, 35.00),
(5, 13, 1, 125.00),
(6, 10, 2, 25.00),
(7, 17, 1, 85.00),
(8, 15, 1, 180.00),
(9, 17, 1, 95.00),
(10, 14, 1, 65.00),
(11, 12, 1, 85.00),
(12, 9, 2, 35.00),
(12, 10, 1, 25.00),
(13, 11, 1, 75.00),
(14, 13, 1, 110.00),
(15, 9, 1, 30.00),
(16, 11, 1, 85.00),
(17, 12, 1, 95.00),
(18, 1, 6, 6.00),
(19, 11, 1, 78.00),
(20, 14, 1, 65.00),
(21, 1, 1, 6.00),
(22, 1, 1, 6.00),
(23, 2, 1, 6.00),
(24, 1, 1, 6.00),
(25, 1, 1, 6.00),
(26, 1, 1, 6.00);

-- --------------------------------------------------------

--
-- Table structure for table `PRODUCT`
--

CREATE TABLE `PRODUCT` (
  `Product_ID` int(11) NOT NULL,
  `Product_Name` varchar(100) NOT NULL,
  `Category` varchar(50) DEFAULT NULL,
  `List_Price` decimal(10,2) NOT NULL,
  `Unit_Cost` decimal(10,2) NOT NULL,
  `Qty_On_Hand` int(11) NOT NULL DEFAULT 0,
  `Reorder_Point` int(11) NOT NULL DEFAULT 0,
  `Reorder_Qty` int(11) NOT NULL DEFAULT 0,
  `Shelf_Life_Days` int(11) DEFAULT NULL,
  `Last_Received_Date` date DEFAULT NULL,
  `Is_Arrangement` tinyint(1) NOT NULL DEFAULT 0,
  `Is_Active` tinyint(1) NOT NULL DEFAULT 1,
  `Image_File` varchar(255) DEFAULT NULL,
  `Gift_Description` varchar(150) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `PRODUCT`
--

INSERT INTO `PRODUCT` (`Product_ID`, `Product_Name`, `Category`, `List_Price`, `Unit_Cost`, `Qty_On_Hand`, `Reorder_Point`, `Reorder_Qty`, `Shelf_Life_Days`, `Last_Received_Date`, `Is_Arrangement`, `Is_Active`, `Image_File`, `Gift_Description`) VALUES
(1, 'Red Rose', 'Flower', 6.00, 2.00, 6, 20, 50, 7, '2026-12-08', 0, 1, 'red_rose.jpg', 'Perfect for dates'),
(2, 'White Rose', 'Flower', 6.00, 2.00, 35, 20, 50, 7, '2026-12-03', 0, 1, 'white_rose.jpg', NULL),
(3, 'Purple Orchid', 'Flower', 8.00, 3.00, 40, 15, 40, 10, '2026-12-02', 0, 1, 'purple_orchid.jpg', NULL),
(4, 'White Lily', 'Flower', 7.00, 2.50, 6, 15, 30, 7, '2026-11-29', 0, 1, 'white_lily.jpg', NULL),
(5, 'Anthurium', 'Flower', 9.00, 3.50, 29, 10, 25, 14, '2026-12-08', 0, 1, 'anthurium.jpg', NULL),
(6, 'Plumeria', 'Flower', 4.00, 1.25, 12, 20, 50, 5, '2026-12-01', 0, 1, 'plumeria.jpg', NULL),
(7, 'Bird of Paradise', 'Flower', 12.00, 5.00, 21, 10, 20, 14, '2026-12-08', 0, 1, 'bird_of_paradise.jpg', NULL),
(8, 'Pink Carnation', 'Flower', 4.00, 1.50, 44, 15, 40, 10, '2026-12-03', 0, 1, 'pink_carnation.jpg', NULL),
(9, 'Orchid Lei', 'Lei', 35.00, 15.00, 4, 10, 20, 5, '2026-12-02', 0, 1, 'orchid_lei.jpg', 'Ideal for graduations and special celebrations.'),
(10, 'Plumeria Lei', 'Lei', 25.00, 10.00, 18, 10, 20, 3, '2026-12-03', 0, 1, 'plumeria_lei.jpg', 'Perfect for birthdays'),
(11, 'Tropical Bouquet', 'Arrangement', 85.00, 35.00, 10, 3, 5, 7, '2026-12-05', 1, 1, 'tropical_bouquet.jpg', NULL),
(12, 'Romantic Rose Bouquet', 'Arrangement', 95.00, 40.00, 5, 3, 5, 7, '2026-12-05', 1, 1, 'rose_bouquet.jpg', 'Ideal for anniversaries'),
(13, 'Luxury Orchid Arrangement', 'Arrangement', 125.00, 55.00, 4, 2, 5, 7, '2026-12-05', 1, 1, 'orchid_arrangement.jpg', NULL),
(14, 'Birthday Bouquet', 'Arrangement', 65.00, 25.00, 7, 3, 5, 7, '2026-12-05', 1, 1, 'birthday_bouquet.jpg', NULL),
(15, 'Pearl Necklace', 'Jewelry', 180.00, 80.00, 10, 3, 5, NULL, NULL, 0, 1, 'pearl_necklace.jpg', NULL),
(16, 'Gold Plumeria Earrings', 'Jewelry', 150.00, 65.00, 8, 3, 5, NULL, NULL, 0, 1, 'gold_earrings.jpg', NULL),
(17, 'Silver Hawaiian Bracelet', 'Jewelry', 95.00, 40.00, 15, 5, 10, NULL, NULL, 0, 1, 'silver_bracelet.jpg', NULL),
(18, 'Glass Flower Vase', 'Accessory', 25.00, 8.00, 26, 10, 20, NULL, '2026-12-10', 0, 1, 'glass_vase.jpg', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `PRODUCT_COMPONENT`
--

CREATE TABLE `PRODUCT_COMPONENT` (
  `Arrangement_ID` int(11) NOT NULL,
  `Component_ID` int(11) NOT NULL,
  `Component_Qty` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `PRODUCT_COMPONENT`
--

INSERT INTO `PRODUCT_COMPONENT` (`Arrangement_ID`, `Component_ID`, `Component_Qty`) VALUES
(11, 3, 3),
(11, 5, 2),
(11, 7, 2),
(11, 18, 1),
(12, 1, 12),
(12, 18, 1),
(13, 3, 12),
(13, 18, 1),
(14, 2, 3),
(14, 4, 3),
(14, 8, 3);

-- --------------------------------------------------------

--
-- Table structure for table `PROMOTION`
--

CREATE TABLE `PROMOTION` (
  `Promo_ID` int(11) NOT NULL,
  `Promo_Name` varchar(100) NOT NULL,
  `Promo_Type` varchar(50) DEFAULT NULL,
  `Start_Date` date NOT NULL,
  `End_Date` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `PROMOTION`
--

INSERT INTO `PROMOTION` (`Promo_ID`, `Promo_Name`, `Promo_Type`, `Start_Date`, `End_Date`) VALUES
(1, 'Holiday Flower Special', 'Seasonal', '2026-11-30', '2026-12-20'),
(2, 'Royal Hawaiian Guest Special', 'Hotel Guest', '2026-12-05', '2027-01-04'),
(3, 'Fresh Flower Clearance', 'Markdown', '2026-12-05', '2026-12-07'),
(4, 'Local Customer Appreciation', 'Customer Appreciation', '2026-11-05', '2026-11-25'),
(5, 'special gift', 'Email', '2026-12-06', '2026-12-20'),
(6, 'special gift', 'Email', '2026-12-08', '2026-12-22'),
(7, 'special gift', 'Email', '2026-12-10', '2026-12-24');

-- --------------------------------------------------------

--
-- Table structure for table `PROMOTION_PRODUCT`
--

CREATE TABLE `PROMOTION_PRODUCT` (
  `Promo_ID` int(11) NOT NULL,
  `Product_ID` int(11) NOT NULL,
  `Promo_Price` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `PROMOTION_PRODUCT`
--

INSERT INTO `PROMOTION_PRODUCT` (`Promo_ID`, `Product_ID`, `Promo_Price`) VALUES
(1, 11, 75.00),
(1, 12, 85.00),
(1, 13, 110.00),
(2, 9, 30.00),
(2, 10, 20.00),
(2, 11, 78.00),
(3, 1, 4.00),
(3, 4, 4.50),
(3, 6, 2.50),
(4, 14, 55.00),
(4, 17, 85.00),
(5, 5, 8.00),
(6, 5, 1.00),
(7, 5, 1.00);

-- --------------------------------------------------------

--
-- Table structure for table `PROMOTION_SENT`
--

CREATE TABLE `PROMOTION_SENT` (
  `Promo_ID` int(11) NOT NULL,
  `Customer_ID` int(11) NOT NULL,
  `Sent_Date` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `PROMOTION_SENT`
--

INSERT INTO `PROMOTION_SENT` (`Promo_ID`, `Customer_ID`, `Sent_Date`) VALUES
(1, 1, '2026-11-30 00:00:00'),
(1, 2, '2026-11-30 00:00:00'),
(1, 3, '2026-11-30 00:00:00'),
(1, 7, '2026-11-30 00:00:00'),
(1, 12, '2026-11-30 00:00:00'),
(2, 3, '2026-12-05 00:00:00'),
(2, 5, '2026-12-05 00:00:00'),
(2, 8, '2026-12-05 00:00:00'),
(2, 11, '2026-12-05 00:00:00'),
(3, 1, '2026-12-05 00:00:00'),
(3, 7, '2026-12-05 00:00:00'),
(3, 12, '2026-12-05 00:00:00'),
(4, 1, '2026-11-05 00:00:00'),
(4, 7, '2026-11-05 00:00:00'),
(4, 12, '2026-11-05 00:00:00'),
(5, 5, '2026-12-06 00:00:00'),
(6, 1, '2026-12-08 00:00:00'),
(6, 3, '2026-12-08 00:00:00'),
(6, 5, '2026-12-08 00:00:00'),
(6, 7, '2026-12-08 00:00:00'),
(6, 9, '2026-12-08 00:00:00'),
(6, 11, '2026-12-08 00:00:00'),
(6, 12, '2026-12-08 00:00:00'),
(7, 1, '2026-12-10 00:00:00'),
(7, 2, '2026-12-10 00:00:00'),
(7, 3, '2026-12-10 00:00:00'),
(7, 5, '2026-12-10 00:00:00'),
(7, 7, '2026-12-10 00:00:00'),
(7, 8, '2026-12-10 00:00:00'),
(7, 9, '2026-12-10 00:00:00'),
(7, 11, '2026-12-10 00:00:00'),
(7, 12, '2026-12-10 00:00:00');

-- --------------------------------------------------------

--
-- Table structure for table `SALES_ORDER`
--

CREATE TABLE `SALES_ORDER` (
  `Order_ID` int(11) NOT NULL,
  `Customer_ID` int(11) NOT NULL,
  `Order_Date` datetime NOT NULL DEFAULT current_timestamp(),
  `Order_Channel` varchar(30) NOT NULL,
  `Fulfillment` varchar(30) NOT NULL,
  `Due_DateTime` datetime DEFAULT NULL,
  `Delivery_Address` varchar(255) DEFAULT NULL,
  `Order_Status` varchar(30) NOT NULL DEFAULT 'Pending',
  `Amount_Paid` decimal(10,2) NOT NULL DEFAULT 0.00,
  `Payment_Method` varchar(30) DEFAULT NULL,
  `Approval_Code` varchar(50) DEFAULT NULL,
  `Promo_ID` int(11) DEFAULT NULL,
  `Ready_DateTime` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `SALES_ORDER`
--

INSERT INTO `SALES_ORDER` (`Order_ID`, `Customer_ID`, `Order_Date`, `Order_Channel`, `Fulfillment`, `Due_DateTime`, `Delivery_Address`, `Order_Status`, `Amount_Paid`, `Payment_Method`, `Approval_Code`, `Promo_ID`, `Ready_DateTime`) VALUES
(1, 1, '2026-11-05 19:41:58', 'Walk-in', 'Pickup', '2026-11-05 19:41:58', NULL, 'Completed', 55.00, 'Credit Card', 'APP001', 4, '2026-11-05 19:41:58'),
(2, 2, '2026-11-10 19:41:58', 'Online', 'Pickup', '2026-11-11 19:41:58', NULL, 'Completed', 95.00, 'Credit Card', 'APP002', NULL, '2026-11-11 19:41:58'),
(3, 3, '2026-11-15 19:41:58', 'Concierge', 'Delivery', '2026-11-16 19:41:58', 'Hotel Room 301', 'Completed', 85.00, 'Credit Card', 'APP003', NULL, '2026-11-16 19:41:58'),
(4, 4, '2026-11-17 19:41:58', 'Walk-in', 'Pickup', '2026-11-17 19:41:58', NULL, 'Completed', 35.00, 'Cash', NULL, NULL, '2026-11-17 19:41:58'),
(5, 5, '2026-11-19 19:41:58', 'Concierge', 'Delivery', '2026-11-20 19:41:58', 'Hotel Room 502', 'Completed', 125.00, 'Credit Card', 'APP005', NULL, '2026-11-20 19:41:58'),
(6, 6, '2026-11-21 19:41:58', 'Walk-in', 'Pickup', '2026-11-21 19:41:58', NULL, 'Completed', 50.00, 'Cash', NULL, NULL, '2026-11-21 19:41:58'),
(7, 7, '2026-11-23 19:41:58', 'Online', 'Pickup', '2026-11-24 19:41:58', NULL, 'Completed', 85.00, 'Credit Card', 'APP007', 4, '2026-11-24 19:41:58'),
(8, 8, '2026-11-25 19:41:58', 'Concierge', 'Delivery', '2026-11-26 19:41:58', 'Hotel Room 710', 'Completed', 180.00, 'Credit Card', 'APP008', NULL, '2026-11-26 19:41:58'),
(9, 9, '2026-11-27 19:41:58', 'Walk-in', 'Pickup', '2026-11-27 19:41:58', NULL, 'Completed', 95.00, 'Credit Card', 'APP009', NULL, '2026-11-27 19:41:58'),
(10, 10, '2026-11-28 19:41:58', 'Online', 'Pickup', '2026-11-29 19:41:58', NULL, 'Completed', 65.00, 'Credit Card', 'APP010', NULL, '2026-11-29 19:41:58'),
(11, 1, '2026-12-01 19:41:58', 'Online', 'Pickup', '2026-12-02 19:41:58', NULL, 'Completed', 85.00, 'Credit Card', 'APP011', 1, '2026-12-02 19:41:58'),
(12, 11, '2026-12-02 19:41:58', 'Concierge', 'Delivery', '2026-12-03 19:41:58', 'Hotel Room 405', 'Completed', 95.00, 'Credit Card', 'APP012', NULL, '2026-12-03 19:41:58'),
(13, 12, '2026-12-03 19:41:58', 'Walk-in', 'Pickup', '2026-12-03 19:41:58', NULL, 'Completed', 75.00, 'Cash', NULL, 1, '2026-12-03 19:41:58'),
(14, 3, '2026-12-04 19:41:58', 'Concierge', 'Delivery', '2026-12-05 17:00:00', 'Hotel Room 301', 'Ready', 110.00, 'Credit Card', 'APP014', 1, '2026-12-05 19:41:58'),
(15, 5, '2026-12-05 19:41:58', 'Concierge', 'Delivery', '2026-12-05 19:00:00', 'Hotel Room 502', 'Pending', 30.00, 'Credit Card', 'APP015', 2, NULL),
(16, 7, '2026-12-05 19:41:58', 'Online', 'Pickup', '2026-12-05 20:00:00', NULL, 'Pending', 25.00, 'Credit Card', 'APP016', NULL, NULL),
(17, 2, '2026-12-05 19:41:58', 'Online', 'Pickup', '2026-12-06 00:00:00', NULL, 'Pending', 0.00, NULL, NULL, NULL, NULL),
(18, 4, '2026-12-05 19:41:58', 'Walk-in', 'Pickup', '2026-12-05 18:00:00', NULL, 'Completed', 36.00, 'Cash', NULL, NULL, '2026-12-05 19:41:58'),
(19, 8, '2026-12-05 19:41:58', 'Concierge', 'Delivery', '2026-12-06 00:00:00', 'Hotel Room 710', 'Pending', 78.00, 'Credit Card', 'APP019', 2, NULL),
(20, 12, '2026-12-05 19:41:58', 'Online', 'Pickup', '2026-12-07 00:00:00', NULL, 'Cancelled', 0.00, NULL, NULL, NULL, NULL),
(21, 13, '2026-12-05 23:51:04', 'Online', 'Pickup', '2026-12-15 23:50:00', NULL, 'Pending', 0.00, 'Card', NULL, NULL, NULL),
(22, 13, '2026-12-06 11:20:25', 'Online', 'Pickup', '2026-12-08 11:20:00', NULL, 'Pending', 0.00, 'Card', NULL, NULL, NULL),
(23, 13, '2026-12-07 12:53:01', 'Online', 'Delivery', '2026-12-10 13:52:00', '4329 Kaikoo Pl', 'Pending', 0.00, 'Card', NULL, NULL, NULL),
(24, 13, '2026-12-07 12:54:54', 'Online', 'Pickup', '2026-12-07 13:54:00', NULL, 'Pending', 0.00, 'Card', NULL, NULL, NULL),
(25, 13, '2026-12-07 13:24:43', 'Online', 'Pickup', '2026-12-02 13:24:00', NULL, 'Pending', 0.00, 'Card', NULL, NULL, NULL),
(26, 13, '2026-12-08 21:54:41', 'Online', 'Pickup', '2026-12-09 21:54:00', NULL, 'Pending', 0.00, 'Card', NULL, NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `STAFF`
--

CREATE TABLE `STAFF` (
  `Staff_ID` int(11) NOT NULL,
  `F_Name` varchar(50) NOT NULL,
  `L_Name` varchar(50) NOT NULL,
  `Username` varchar(50) NOT NULL,
  `Password_Hash` varchar(255) NOT NULL,
  `Role` enum('Employee','Manager') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `STAFF`
--

INSERT INTO `STAFF` (`Staff_ID`, `F_Name`, `L_Name`, `Username`, `Password_Hash`, `Role`) VALUES
(1, 'Demo', 'Employee', 'employee', 'scrypt:32768:8:1$7kFmDgGAkxkA2LX9$9b7f330b2ddd2a80eac279b7ffa9bc62815f9f46696ed2b41f12184805f44946cf971d26a6f2516ebe3069765be132bb300be90ae01d8160b948a27cb6fbb8f0', 'Employee'),
(2, 'James', 'Lieu', 'jameslieu', 'scrypt:32768:8:1$LpuJ9sCAUGin6fto$878987fefc8ed5367912690c136d183ac04962526076edacb5f72f4579740c5491dca3cb7af5c60bdc559ea3ba39226a0e18398856d56520868623b9b6dbd655', 'Manager');

-- --------------------------------------------------------

--
-- Table structure for table `SUPPLIER`
--

CREATE TABLE `SUPPLIER` (
  `Supplier_ID` int(11) NOT NULL,
  `Supplier_Name` varchar(100) NOT NULL,
  `Supplier_Phone` varchar(20) DEFAULT NULL,
  `Supplier_Email` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `SUPPLIER`
--

INSERT INTO `SUPPLIER` (`Supplier_ID`, `Supplier_Name`, `Supplier_Phone`, `Supplier_Email`) VALUES
(1, 'Island Bloom Wholesale', '808-555-0201', 'sales@islandbloom.example.com'),
(2, 'Oahu Tropical Growers', '808-555-0202', 'sales@oahutropical.example.com'),
(3, 'Pacific Floral Supply', '808-555-0203', 'orders@pacificfloral.example.com'),
(4, 'Hawaii Artisan Jewelry', '808-555-0204', 'sales@hawaiijewelry.example.com'),
(5, 'Aloha Gift Supplies', '808-555-0205', 'orders@alohagifts.example.com');

-- --------------------------------------------------------

--
-- Table structure for table `SUPPLIER_PRODUCT`
--

CREATE TABLE `SUPPLIER_PRODUCT` (
  `Supplier_ID` int(11) NOT NULL,
  `Product_ID` int(11) NOT NULL,
  `Supplier_Price` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `SUPPLIER_PRODUCT`
--

INSERT INTO `SUPPLIER_PRODUCT` (`Supplier_ID`, `Product_ID`, `Supplier_Price`) VALUES
(1, 1, 2.00),
(3, 1, 2.30),
(3, 2, 1.90),
(1, 2, 2.00),
(2, 3, 3.00),
(1, 3, 3.20),
(1, 4, 2.50),
(3, 4, 2.75),
(2, 5, 3.50),
(3, 5, 3.80),
(2, 6, 1.25),
(2, 7, 5.00),
(3, 7, 5.50),
(1, 8, 1.50),
(3, 8, 1.60),
(2, 9, 14.00),
(1, 9, 15.00),
(2, 10, 10.00),
(3, 10, 11.00),
(4, 15, 80.00),
(4, 16, 65.00),
(4, 17, 40.00),
(5, 17, 43.00),
(5, 18, 8.00);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_available`
-- (See below for the actual view)
--
CREATE TABLE `v_available` (
`Product_ID` int(11)
,`Product_Name` varchar(100)
,`Available_Qty` bigint(12)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_best_sellers_30`
-- (See below for the actual view)
--
CREATE TABLE `v_best_sellers_30` (
`Product_ID` int(11)
,`Product_Name` varchar(100)
,`Units_Sold` decimal(32,0)
,`Units_Wasted` decimal(32,0)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_daily_sales`
-- (See below for the actual view)
--
CREATE TABLE `v_daily_sales` (
`Sales_Date` date
,`Order_Channel` varchar(30)
,`Total_Orders` bigint(21)
,`Total_Sales` decimal(64,2)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_due_today`
-- (See below for the actual view)
--
CREATE TABLE `v_due_today` (
`Order_ID` int(11)
,`F_Name` varchar(50)
,`L_Name` varchar(50)
,`Order_Channel` varchar(30)
,`Fulfillment` varchar(30)
,`Due_DateTime` datetime
,`Delivery_Address` varchar(255)
,`Order_Status` varchar(30)
,`Items` mediumtext
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_expiring_stock`
-- (See below for the actual view)
--
CREATE TABLE `v_expiring_stock` (
`Product_ID` int(11)
,`Product_Name` varchar(100)
,`Qty_On_Hand` int(11)
,`Last_Received_Date` date
,`Shelf_Life_Days` int(11)
,`Sell_By_Date` date
,`Days_Left` int(7)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_order_total`
-- (See below for the actual view)
--
CREATE TABLE `v_order_total` (
`Order_ID` int(11)
,`Order_Total` decimal(42,2)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_payment_status`
-- (See below for the actual view)
--
CREATE TABLE `v_payment_status` (
`Order_ID` int(11)
,`Amount_Paid` decimal(10,2)
,`Order_Total` decimal(42,2)
,`Payment_Status` varchar(12)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_promo_results`
-- (See below for the actual view)
--
CREATE TABLE `v_promo_results` (
`Promo_ID` int(11)
,`Promo_Name` varchar(100)
,`Promo_Type` varchar(50)
,`Customers_Sent` bigint(21)
,`Total_Orders` bigint(21)
,`Total_Sales` decimal(64,2)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_reorder`
-- (See below for the actual view)
--
CREATE TABLE `v_reorder` (
`Product_ID` int(11)
,`Product_Name` varchar(100)
,`Qty_On_Hand` int(11)
,`Reorder_Point` int(11)
,`Reorder_Qty` int(11)
,`Supplier_ID` int(11)
,`Supplier_Name` varchar(100)
,`Supplier_Price` decimal(10,2)
,`Reorder_Cost` decimal(20,2)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_sell_by`
-- (See below for the actual view)
--
CREATE TABLE `v_sell_by` (
`Product_ID` int(11)
,`Product_Name` varchar(100)
,`Qty_On_Hand` int(11)
,`Last_Received_Date` date
,`Shelf_Life_Days` int(11)
,`Sell_By_Date` date
,`Days_Left` int(7)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_waste_cost`
-- (See below for the actual view)
--
CREATE TABLE `v_waste_cost` (
`Product_ID` int(11)
,`Waste_No` int(11)
,`Product_Name` varchar(100)
,`Waste_Date` date
,`Qty_Wasted` int(11)
,`Waste_Reason` varchar(100)
,`Waste_Cost` decimal(20,2)
);

-- --------------------------------------------------------

--
-- Table structure for table `WASTE`
--

CREATE TABLE `WASTE` (
  `Product_ID` int(11) NOT NULL,
  `Waste_No` int(11) NOT NULL,
  `Waste_Date` date NOT NULL,
  `Qty_Wasted` int(11) NOT NULL,
  `Waste_Reason` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `WASTE`
--

INSERT INTO `WASTE` (`Product_ID`, `Waste_No`, `Waste_Date`, `Qty_Wasted`, `Waste_Reason`) VALUES
(1, 1, '2026-11-10', 5, 'Expired'),
(1, 2, '2026-11-25', 3, 'Damaged'),
(1, 3, '2026-12-03', 4, 'Expired'),
(1, 4, '2026-12-10', 3, 'Expired'),
(2, 1, '2026-11-15', 2, 'Damaged'),
(3, 1, '2026-11-20', 3, 'Expired'),
(4, 1, '2026-11-23', 6, 'Expired'),
(4, 2, '2026-12-02', 4, 'Wilted'),
(5, 1, '2026-11-27', 2, 'Damaged'),
(5, 2, '2026-12-06', 1, 'Expired'),
(5, 3, '2026-12-07', 1, 'Expired'),
(6, 1, '2026-11-28', 8, 'Expired'),
(6, 2, '2026-12-04', 5, 'Wilted'),
(8, 1, '2026-11-30', 3, 'Damaged'),
(8, 2, '2026-12-06', 1, 'Expired'),
(9, 1, '2026-12-01', 2, 'Expired'),
(10, 1, '2026-12-03', 3, 'Expired'),
(11, 1, '2026-12-05', 1, 'Unsold'),
(12, 1, '2026-12-05', 1, 'Damaged'),
(14, 1, '2026-12-10', 1, 'Expired'),
(15, 1, '2026-12-06', 2, 'Damaged');

-- --------------------------------------------------------

--
-- Structure for view `v_available`
--
DROP TABLE IF EXISTS `v_available`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_available`  AS SELECT `secret_gardens_gems`.`product`.`Product_ID` AS `Product_ID`, `secret_gardens_gems`.`product`.`Product_Name` AS `Product_Name`, `secret_gardens_gems`.`product`.`Qty_On_Hand` AS `Available_Qty` FROM `secret_gardens_gems`.`product` WHERE `secret_gardens_gems`.`product`.`Is_Arrangement` = 0 AND `secret_gardens_gems`.`product`.`Is_Active` = 1unionselect `secret_gardens_gems`.`product`.`Product_ID` AS `Product_ID`,`secret_gardens_gems`.`product`.`Product_Name` AS `Product_Name`,min(floor(`P`.`Qty_On_Hand` / `secret_gardens_gems`.`product_component`.`Component_Qty`)) AS `Available_Qty` from ((`secret_gardens_gems`.`product` join `secret_gardens_gems`.`product_component` on(`secret_gardens_gems`.`product`.`Product_ID` = `secret_gardens_gems`.`product_component`.`Arrangement_ID`)) join `secret_gardens_gems`.`product` `P` on(`secret_gardens_gems`.`product_component`.`Component_ID` = `P`.`Product_ID`)) where `secret_gardens_gems`.`product`.`Is_Arrangement` = 1 and `secret_gardens_gems`.`product`.`Is_Active` = 1 and `secret_gardens_gems`.`product_component`.`Component_Qty` > 0 group by `secret_gardens_gems`.`product`.`Product_ID`,`secret_gardens_gems`.`product`.`Product_Name`  ;

-- --------------------------------------------------------

--
-- Structure for view `v_best_sellers_30`
--
DROP TABLE IF EXISTS `v_best_sellers_30`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_best_sellers_30`  AS SELECT `secret_gardens_gems`.`product`.`Product_ID` AS `Product_ID`, `secret_gardens_gems`.`product`.`Product_Name` AS `Product_Name`, coalesce(`s`.`Units_Sold`,0) AS `Units_Sold`, coalesce(`w`.`Units_Wasted`,0) AS `Units_Wasted` FROM ((`secret_gardens_gems`.`product` left join (select `secret_gardens_gems`.`order_item`.`Product_ID` AS `Product_ID`,sum(`secret_gardens_gems`.`order_item`.`Quantity`) AS `Units_Sold` from (`secret_gardens_gems`.`order_item` join `secret_gardens_gems`.`sales_order` on(`secret_gardens_gems`.`order_item`.`Order_ID` = `secret_gardens_gems`.`sales_order`.`Order_ID`)) where cast(`secret_gardens_gems`.`sales_order`.`Order_Date` as date) between curdate() - interval 29 day and curdate() and `secret_gardens_gems`.`sales_order`.`Order_Status` in ('Paid','Ready','Completed') group by `secret_gardens_gems`.`order_item`.`Product_ID`) `S` on(`secret_gardens_gems`.`product`.`Product_ID` = `s`.`Product_ID`)) left join (select `secret_gardens_gems`.`waste`.`Product_ID` AS `Product_ID`,sum(`secret_gardens_gems`.`waste`.`Qty_Wasted`) AS `Units_Wasted` from `secret_gardens_gems`.`waste` where cast(`secret_gardens_gems`.`waste`.`Waste_Date` as date) between curdate() - interval 29 day and curdate() group by `secret_gardens_gems`.`waste`.`Product_ID`) `W` on(`secret_gardens_gems`.`product`.`Product_ID` = `w`.`Product_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `v_daily_sales`
--
DROP TABLE IF EXISTS `v_daily_sales`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_daily_sales`  AS SELECT cast(`secret_gardens_gems`.`sales_order`.`Order_Date` as date) AS `Sales_Date`, `secret_gardens_gems`.`sales_order`.`Order_Channel` AS `Order_Channel`, count(`secret_gardens_gems`.`sales_order`.`Order_ID`) AS `Total_Orders`, sum(`v_order_total`.`Order_Total`) AS `Total_Sales` FROM (`secret_gardens_gems`.`sales_order` join `secret_gardens_gems`.`v_order_total` on(`secret_gardens_gems`.`sales_order`.`Order_ID` = `v_order_total`.`Order_ID`)) WHERE `secret_gardens_gems`.`sales_order`.`Order_Status` <> 'Cancelled' GROUP BY cast(`secret_gardens_gems`.`sales_order`.`Order_Date` as date), `secret_gardens_gems`.`sales_order`.`Order_Channel` ;

-- --------------------------------------------------------

--
-- Structure for view `v_due_today`
--
DROP TABLE IF EXISTS `v_due_today`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_due_today`  AS SELECT `secret_gardens_gems`.`sales_order`.`Order_ID` AS `Order_ID`, `secret_gardens_gems`.`customer`.`F_Name` AS `F_Name`, `secret_gardens_gems`.`customer`.`L_Name` AS `L_Name`, `secret_gardens_gems`.`sales_order`.`Order_Channel` AS `Order_Channel`, `secret_gardens_gems`.`sales_order`.`Fulfillment` AS `Fulfillment`, `secret_gardens_gems`.`sales_order`.`Due_DateTime` AS `Due_DateTime`, `secret_gardens_gems`.`sales_order`.`Delivery_Address` AS `Delivery_Address`, `secret_gardens_gems`.`sales_order`.`Order_Status` AS `Order_Status`, group_concat(concat(`secret_gardens_gems`.`order_item`.`Quantity`,' x ',`secret_gardens_gems`.`product`.`Product_Name`) separator ', ') AS `Items` FROM (((`secret_gardens_gems`.`sales_order` join `secret_gardens_gems`.`customer` on(`secret_gardens_gems`.`sales_order`.`Customer_ID` = `secret_gardens_gems`.`customer`.`Customer_ID`)) join `secret_gardens_gems`.`order_item` on(`secret_gardens_gems`.`sales_order`.`Order_ID` = `secret_gardens_gems`.`order_item`.`Order_ID`)) join `secret_gardens_gems`.`product` on(`secret_gardens_gems`.`order_item`.`Product_ID` = `secret_gardens_gems`.`product`.`Product_ID`)) WHERE cast(`secret_gardens_gems`.`sales_order`.`Due_DateTime` as date) = curdate() AND `secret_gardens_gems`.`sales_order`.`Order_Status` <> 'Cancelled' GROUP BY `secret_gardens_gems`.`sales_order`.`Order_ID`, `secret_gardens_gems`.`customer`.`F_Name`, `secret_gardens_gems`.`customer`.`L_Name`, `secret_gardens_gems`.`sales_order`.`Order_Channel`, `secret_gardens_gems`.`sales_order`.`Fulfillment`, `secret_gardens_gems`.`sales_order`.`Due_DateTime`, `secret_gardens_gems`.`sales_order`.`Delivery_Address`, `secret_gardens_gems`.`sales_order`.`Order_Status` ;

-- --------------------------------------------------------

--
-- Structure for view `v_expiring_stock`
--
DROP TABLE IF EXISTS `v_expiring_stock`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_expiring_stock`  AS SELECT `v_sell_by`.`Product_ID` AS `Product_ID`, `v_sell_by`.`Product_Name` AS `Product_Name`, `v_sell_by`.`Qty_On_Hand` AS `Qty_On_Hand`, `v_sell_by`.`Last_Received_Date` AS `Last_Received_Date`, `v_sell_by`.`Shelf_Life_Days` AS `Shelf_Life_Days`, `v_sell_by`.`Sell_By_Date` AS `Sell_By_Date`, `v_sell_by`.`Days_Left` AS `Days_Left` FROM `secret_gardens_gems`.`v_sell_by` WHERE `v_sell_by`.`Days_Left` between 0 and 2 AND `v_sell_by`.`Qty_On_Hand` > 0 ;

-- --------------------------------------------------------

--
-- Structure for view `v_order_total`
--
DROP TABLE IF EXISTS `v_order_total`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_order_total`  AS SELECT `secret_gardens_gems`.`order_item`.`Order_ID` AS `Order_ID`, sum(`secret_gardens_gems`.`order_item`.`Quantity` * `secret_gardens_gems`.`order_item`.`Unit_Price`) AS `Order_Total` FROM `secret_gardens_gems`.`order_item` GROUP BY `secret_gardens_gems`.`order_item`.`Order_ID` ;

-- --------------------------------------------------------

--
-- Structure for view `v_payment_status`
--
DROP TABLE IF EXISTS `v_payment_status`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_payment_status`  AS SELECT `secret_gardens_gems`.`sales_order`.`Order_ID` AS `Order_ID`, `secret_gardens_gems`.`sales_order`.`Amount_Paid` AS `Amount_Paid`, `v_order_total`.`Order_Total` AS `Order_Total`, CASE WHEN `secret_gardens_gems`.`sales_order`.`Amount_Paid` >= `v_order_total`.`Order_Total` THEN 'Paid in Full' ELSE 'Outstanding' END AS `Payment_Status` FROM (`secret_gardens_gems`.`sales_order` join `secret_gardens_gems`.`v_order_total` on(`secret_gardens_gems`.`sales_order`.`Order_ID` = `v_order_total`.`Order_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `v_promo_results`
--
DROP TABLE IF EXISTS `v_promo_results`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_promo_results`  AS SELECT `secret_gardens_gems`.`promotion`.`Promo_ID` AS `Promo_ID`, `secret_gardens_gems`.`promotion`.`Promo_Name` AS `Promo_Name`, `secret_gardens_gems`.`promotion`.`Promo_Type` AS `Promo_Type`, coalesce(`s`.`Customers_Sent`,0) AS `Customers_Sent`, coalesce(`o`.`Total_Orders`,0) AS `Total_Orders`, coalesce(`o`.`Total_Sales`,0) AS `Total_Sales` FROM ((`secret_gardens_gems`.`promotion` left join (select `secret_gardens_gems`.`promotion_sent`.`Promo_ID` AS `Promo_ID`,count(distinct `secret_gardens_gems`.`promotion_sent`.`Customer_ID`) AS `Customers_Sent` from `secret_gardens_gems`.`promotion_sent` group by `secret_gardens_gems`.`promotion_sent`.`Promo_ID`) `S` on(`secret_gardens_gems`.`promotion`.`Promo_ID` = `s`.`Promo_ID`)) left join (select `secret_gardens_gems`.`sales_order`.`Promo_ID` AS `Promo_ID`,count(`secret_gardens_gems`.`sales_order`.`Order_ID`) AS `Total_Orders`,sum(`v_order_total`.`Order_Total`) AS `Total_Sales` from (`secret_gardens_gems`.`sales_order` join `secret_gardens_gems`.`v_order_total` on(`secret_gardens_gems`.`sales_order`.`Order_ID` = `v_order_total`.`Order_ID`)) where `secret_gardens_gems`.`sales_order`.`Order_Status` <> 'Cancelled' group by `secret_gardens_gems`.`sales_order`.`Promo_ID`) `O` on(`secret_gardens_gems`.`promotion`.`Promo_ID` = `o`.`Promo_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `v_reorder`
--
DROP TABLE IF EXISTS `v_reorder`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_reorder`  AS SELECT `secret_gardens_gems`.`product`.`Product_ID` AS `Product_ID`, `secret_gardens_gems`.`product`.`Product_Name` AS `Product_Name`, `secret_gardens_gems`.`product`.`Qty_On_Hand` AS `Qty_On_Hand`, `secret_gardens_gems`.`product`.`Reorder_Point` AS `Reorder_Point`, `secret_gardens_gems`.`product`.`Reorder_Qty` AS `Reorder_Qty`, `secret_gardens_gems`.`supplier`.`Supplier_ID` AS `Supplier_ID`, `secret_gardens_gems`.`supplier`.`Supplier_Name` AS `Supplier_Name`, `secret_gardens_gems`.`supplier_product`.`Supplier_Price` AS `Supplier_Price`, `secret_gardens_gems`.`product`.`Reorder_Qty`* `secret_gardens_gems`.`supplier_product`.`Supplier_Price` AS `Reorder_Cost` FROM ((`secret_gardens_gems`.`product` join `secret_gardens_gems`.`supplier_product` on(`secret_gardens_gems`.`product`.`Product_ID` = `secret_gardens_gems`.`supplier_product`.`Product_ID`)) join `secret_gardens_gems`.`supplier` on(`secret_gardens_gems`.`supplier_product`.`Supplier_ID` = `secret_gardens_gems`.`supplier`.`Supplier_ID`)) WHERE `secret_gardens_gems`.`product`.`Qty_On_Hand` <= `secret_gardens_gems`.`product`.`Reorder_Point` AND `secret_gardens_gems`.`product`.`Is_Active` = 1 AND `secret_gardens_gems`.`supplier_product`.`Supplier_Price` = (select min(`secret_gardens_gems`.`supplier_product`.`Supplier_Price`) from `secret_gardens_gems`.`supplier_product` where `secret_gardens_gems`.`supplier_product`.`Product_ID` = `secret_gardens_gems`.`product`.`Product_ID`) ;

-- --------------------------------------------------------

--
-- Structure for view `v_sell_by`
--
DROP TABLE IF EXISTS `v_sell_by`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_sell_by`  AS SELECT `secret_gardens_gems`.`product`.`Product_ID` AS `Product_ID`, `secret_gardens_gems`.`product`.`Product_Name` AS `Product_Name`, `secret_gardens_gems`.`product`.`Qty_On_Hand` AS `Qty_On_Hand`, `secret_gardens_gems`.`product`.`Last_Received_Date` AS `Last_Received_Date`, `secret_gardens_gems`.`product`.`Shelf_Life_Days` AS `Shelf_Life_Days`, `secret_gardens_gems`.`product`.`Last_Received_Date`+ interval `secret_gardens_gems`.`product`.`Shelf_Life_Days` day AS `Sell_By_Date`, to_days(`secret_gardens_gems`.`product`.`Last_Received_Date` + interval `secret_gardens_gems`.`product`.`Shelf_Life_Days` day) - to_days(curdate()) AS `Days_Left` FROM `secret_gardens_gems`.`product` WHERE `secret_gardens_gems`.`product`.`Shelf_Life_Days` > 0 AND `secret_gardens_gems`.`product`.`Last_Received_Date` is not null AND `secret_gardens_gems`.`product`.`Is_Active` = 1 ;

-- --------------------------------------------------------

--
-- Structure for view `v_waste_cost`
--
DROP TABLE IF EXISTS `v_waste_cost`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `secret_gardens_gems`.`v_waste_cost`  AS SELECT `secret_gardens_gems`.`waste`.`Product_ID` AS `Product_ID`, `secret_gardens_gems`.`waste`.`Waste_No` AS `Waste_No`, `secret_gardens_gems`.`product`.`Product_Name` AS `Product_Name`, `secret_gardens_gems`.`waste`.`Waste_Date` AS `Waste_Date`, `secret_gardens_gems`.`waste`.`Qty_Wasted` AS `Qty_Wasted`, `secret_gardens_gems`.`waste`.`Waste_Reason` AS `Waste_Reason`, `secret_gardens_gems`.`waste`.`Qty_Wasted`* `secret_gardens_gems`.`product`.`Unit_Cost` AS `Waste_Cost` FROM (`secret_gardens_gems`.`waste` join `secret_gardens_gems`.`product` on(`secret_gardens_gems`.`waste`.`Product_ID` = `secret_gardens_gems`.`product`.`Product_ID`)) ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `CUSTOMER`
--
ALTER TABLE `CUSTOMER`
  ADD PRIMARY KEY (`Customer_ID`);

--
-- Indexes for table `CUSTOMER_PHONE`
--
ALTER TABLE `CUSTOMER_PHONE`
  ADD PRIMARY KEY (`Customer_ID`,`Cust_Phone`);

--
-- Indexes for table `ORDER_ITEM`
--
ALTER TABLE `ORDER_ITEM`
  ADD PRIMARY KEY (`Order_ID`,`Product_ID`),
  ADD KEY `Product_ID` (`Product_ID`);

--
-- Indexes for table `PRODUCT`
--
ALTER TABLE `PRODUCT`
  ADD PRIMARY KEY (`Product_ID`);

--
-- Indexes for table `PRODUCT_COMPONENT`
--
ALTER TABLE `PRODUCT_COMPONENT`
  ADD PRIMARY KEY (`Arrangement_ID`,`Component_ID`),
  ADD KEY `Component_ID` (`Component_ID`);

--
-- Indexes for table `PROMOTION`
--
ALTER TABLE `PROMOTION`
  ADD PRIMARY KEY (`Promo_ID`);

--
-- Indexes for table `PROMOTION_PRODUCT`
--
ALTER TABLE `PROMOTION_PRODUCT`
  ADD PRIMARY KEY (`Promo_ID`,`Product_ID`),
  ADD KEY `Product_ID` (`Product_ID`);

--
-- Indexes for table `PROMOTION_SENT`
--
ALTER TABLE `PROMOTION_SENT`
  ADD PRIMARY KEY (`Promo_ID`,`Customer_ID`),
  ADD KEY `Customer_ID` (`Customer_ID`);

--
-- Indexes for table `SALES_ORDER`
--
ALTER TABLE `SALES_ORDER`
  ADD PRIMARY KEY (`Order_ID`),
  ADD KEY `Customer_ID` (`Customer_ID`),
  ADD KEY `Promo_ID` (`Promo_ID`),
  ADD KEY `idx_due_date` (`Due_DateTime`),
  ADD KEY `idx_order_date` (`Order_Date`);

--
-- Indexes for table `STAFF`
--
ALTER TABLE `STAFF`
  ADD PRIMARY KEY (`Staff_ID`),
  ADD UNIQUE KEY `Username` (`Username`);

--
-- Indexes for table `SUPPLIER`
--
ALTER TABLE `SUPPLIER`
  ADD PRIMARY KEY (`Supplier_ID`);

--
-- Indexes for table `SUPPLIER_PRODUCT`
--
ALTER TABLE `SUPPLIER_PRODUCT`
  ADD PRIMARY KEY (`Supplier_ID`,`Product_ID`),
  ADD KEY `idx_product_supplier_price` (`Product_ID`,`Supplier_Price`);

--
-- Indexes for table `WASTE`
--
ALTER TABLE `WASTE`
  ADD PRIMARY KEY (`Product_ID`,`Waste_No`),
  ADD KEY `idx_waste_date` (`Waste_Date`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `CUSTOMER`
--
ALTER TABLE `CUSTOMER`
  MODIFY `Customer_ID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `PRODUCT`
--
ALTER TABLE `PRODUCT`
  MODIFY `Product_ID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `PROMOTION`
--
ALTER TABLE `PROMOTION`
  MODIFY `Promo_ID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `SALES_ORDER`
--
ALTER TABLE `SALES_ORDER`
  MODIFY `Order_ID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- AUTO_INCREMENT for table `STAFF`
--
ALTER TABLE `STAFF`
  MODIFY `Staff_ID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `SUPPLIER`
--
ALTER TABLE `SUPPLIER`
  MODIFY `Supplier_ID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `CUSTOMER_PHONE`
--
ALTER TABLE `CUSTOMER_PHONE`
  ADD CONSTRAINT `customer_phone_ibfk_1` FOREIGN KEY (`Customer_ID`) REFERENCES `CUSTOMER` (`Customer_ID`);

--
-- Constraints for table `ORDER_ITEM`
--
ALTER TABLE `ORDER_ITEM`
  ADD CONSTRAINT `order_item_ibfk_1` FOREIGN KEY (`Order_ID`) REFERENCES `SALES_ORDER` (`Order_ID`),
  ADD CONSTRAINT `order_item_ibfk_2` FOREIGN KEY (`Product_ID`) REFERENCES `PRODUCT` (`Product_ID`);

--
-- Constraints for table `PRODUCT_COMPONENT`
--
ALTER TABLE `PRODUCT_COMPONENT`
  ADD CONSTRAINT `product_component_ibfk_1` FOREIGN KEY (`Arrangement_ID`) REFERENCES `PRODUCT` (`Product_ID`),
  ADD CONSTRAINT `product_component_ibfk_2` FOREIGN KEY (`Component_ID`) REFERENCES `PRODUCT` (`Product_ID`);

--
-- Constraints for table `PROMOTION_PRODUCT`
--
ALTER TABLE `PROMOTION_PRODUCT`
  ADD CONSTRAINT `promotion_product_ibfk_1` FOREIGN KEY (`Promo_ID`) REFERENCES `PROMOTION` (`Promo_ID`),
  ADD CONSTRAINT `promotion_product_ibfk_2` FOREIGN KEY (`Product_ID`) REFERENCES `PRODUCT` (`Product_ID`);

--
-- Constraints for table `PROMOTION_SENT`
--
ALTER TABLE `PROMOTION_SENT`
  ADD CONSTRAINT `promotion_sent_ibfk_1` FOREIGN KEY (`Promo_ID`) REFERENCES `PROMOTION` (`Promo_ID`),
  ADD CONSTRAINT `promotion_sent_ibfk_2` FOREIGN KEY (`Customer_ID`) REFERENCES `CUSTOMER` (`Customer_ID`);

--
-- Constraints for table `SALES_ORDER`
--
ALTER TABLE `SALES_ORDER`
  ADD CONSTRAINT `sales_order_ibfk_1` FOREIGN KEY (`Customer_ID`) REFERENCES `CUSTOMER` (`Customer_ID`),
  ADD CONSTRAINT `sales_order_ibfk_2` FOREIGN KEY (`Promo_ID`) REFERENCES `PROMOTION` (`Promo_ID`);

--
-- Constraints for table `SUPPLIER_PRODUCT`
--
ALTER TABLE `SUPPLIER_PRODUCT`
  ADD CONSTRAINT `supplier_product_ibfk_1` FOREIGN KEY (`Supplier_ID`) REFERENCES `SUPPLIER` (`Supplier_ID`),
  ADD CONSTRAINT `supplier_product_ibfk_2` FOREIGN KEY (`Product_ID`) REFERENCES `PRODUCT` (`Product_ID`);

--
-- Constraints for table `WASTE`
--
ALTER TABLE `WASTE`
  ADD CONSTRAINT `waste_ibfk_1` FOREIGN KEY (`Product_ID`) REFERENCES `PRODUCT` (`Product_ID`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
