-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 18, 2025 at 04:06 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `warehouse_system3`
--

-- --------------------------------------------------------

--
-- Table structure for table `deliveries`
--

CREATE TABLE `deliveries` (
  `id` int(11) NOT NULL,
  `supplier_id` int(11) NOT NULL,
  `item_id` int(11) NOT NULL,
  `message_id` int(11) DEFAULT NULL,
  `quantity` int(11) NOT NULL,
  `status` varchar(50) NOT NULL,
  `eta` date NOT NULL,
  `received_date` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `warehouse_hidden` tinyint(1) DEFAULT 0,
  `supplier_status` varchar(50) DEFAULT 'Ordered Preparing',
  `supplier_status_updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `deliveries`
--

INSERT INTO `deliveries` (`id`, `supplier_id`, `item_id`, `message_id`, `quantity`, `status`, `eta`, `received_date`, `created_at`, `updated_at`, `warehouse_hidden`, `supplier_status`, `supplier_status_updated_at`) VALUES
(99, 2, 4, NULL, 5, 'received', '2025-10-17', '2025-10-19 19:39:55', '2025-10-14 15:05:04', '2025-10-19 11:39:55', 0, 'Ordered Preparing', NULL),
(100, 2, 4, NULL, 20, 'received', '2025-10-22', '2025-10-19 21:11:44', '2025-10-19 13:06:15', '2025-10-19 13:11:44', 0, 'Ordered Preparing', NULL),
(101, 2, 7, NULL, 6, 'received', '2025-10-22', '2025-10-19 21:14:04', '2025-10-19 13:09:36', '2025-10-19 13:14:04', 0, 'Ordered Preparing', NULL),
(102, 2, 4, NULL, 10, 'received', '2025-10-22', '2025-10-19 21:38:26', '2025-10-19 13:36:36', '2025-10-19 13:38:26', 0, 'Ordered Preparing', NULL),
(103, 2, 4, NULL, 5, 'received', '2025-10-23', '2025-10-21 18:36:37', '2025-10-20 00:47:29', '2025-10-21 10:36:37', 0, 'Ordered Preparing', NULL),
(104, 2, 6, NULL, 30, 'received', '2025-10-25', '2025-10-22 13:42:35', '2025-10-22 05:40:53', '2025-10-22 05:42:35', 0, 'Ordered Preparing', NULL),
(105, 2, 6, NULL, 30, 'received', '2025-10-31', '2025-10-29 01:54:21', '2025-10-27 18:05:31', '2025-10-28 17:54:21', 0, 'Ordered Preparing', NULL),
(106, 2, 6, NULL, 30, 'received', '2025-10-31', '2025-11-06 20:55:11', '2025-10-27 18:05:38', '2025-11-06 12:55:11', 0, 'Ordered Preparing', NULL),
(107, 2, 6, NULL, 10, 'received', '2025-11-01', '2025-11-12 11:07:54', '2025-10-29 05:03:55', '2025-11-12 03:07:54', 0, 'Ordered Preparing', NULL),
(108, 2, 6, NULL, 50, 'received', '2025-11-09', '2025-11-12 16:28:20', '2025-11-06 12:48:25', '2025-11-12 08:28:20', 0, 'Ordered Preparing', NULL),
(109, 2, 6, NULL, 50, 'ongoing', '2025-11-15', NULL, '2025-11-12 08:46:31', '2025-11-12 08:46:31', 0, 'Ordered Preparing', NULL);

--
-- Triggers `deliveries`
--
DELIMITER $$
CREATE TRIGGER `after_delivery_insert` AFTER INSERT ON `deliveries` FOR EACH ROW BEGIN
    INSERT INTO order_reports (delivery_id, supplier_id, item_id, quantity, status)
    VALUES (NEW.id, NEW.supplier_id, NEW.item_id, NEW.quantity, 'ordered');
    
    -- Update monthly summary
    INSERT INTO monthly_order_summary (item_id, supplier_id, month, year, total_quantity, order_count)
    VALUES (
        NEW.item_id, 
        NEW.supplier_id, 
        MONTH(NEW.created_at), 
        YEAR(NEW.created_at), 
        NEW.quantity, 
        1
    )
    ON DUPLICATE KEY UPDATE 
        total_quantity = total_quantity + VALUES(total_quantity),
        order_count = order_count + 1;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `after_delivery_update` AFTER UPDATE ON `deliveries` FOR EACH ROW BEGIN
    IF NEW.status = 'received' AND OLD.status = 'ongoing' THEN
        UPDATE order_reports 
        SET status = 'received', received_date = NEW.received_date
        WHERE delivery_id = NEW.id;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `inventory`
--

CREATE TABLE `inventory` (
  `id` int(11) NOT NULL,
  `name` varchar(200) NOT NULL,
  `brand` varchar(100) NOT NULL,
  `category` varchar(50) NOT NULL,
  `sku` varchar(50) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `price` decimal(10,2) DEFAULT 0.00,
  `location` varchar(100) NOT NULL,
  `photo` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `inventory`
--

INSERT INTO `inventory` (`id`, `name`, `brand`, `category`, `sku`, `quantity`, `price`, `location`, `photo`, `description`, `created_at`, `updated_at`) VALUES
(1, 'Brake Pads', 'FGGF', 'Brakes', 'BP-001', 54, 340.00, 'Aisle 3, Shelf 12', 'uploads/item_0aef0b19333e2c25.jpg', NULL, '2025-04-26 12:38:59', '2025-11-16 10:56:02'),
(2, 'Chain Kit', '', 'Transmission', 'CK-002', 39, 0.00, 'Aisle 5, Shelf 8', NULL, NULL, '2025-04-26 12:38:59', '2025-09-12 19:04:55'),
(3, 'Oil Filter', '', 'Engine', 'OF-003', 20, 800.00, 'Aisle 1, Shelf 4', 'uploads/item_e0db84b776b4006b.jpg', NULL, '2025-04-26 12:38:59', '2025-11-16 11:59:42'),
(4, 'Piston Ring', 'Kamikazee', 'Engine', 'PR-004', 75, 300.00, 'Aisle 2, Shelf 5', 'uploads/item_411fe55f5156cdcc.jpg', NULL, '2025-04-26 12:38:59', '2025-11-16 12:00:54'),
(5, 'Front Fork', '', 'Suspension', 'FF-005', 30, 0.00, 'Aisle 6, Shelf 3', NULL, NULL, '2025-04-26 12:38:59', '2025-09-12 00:56:19'),
(6, 'Mc Battery Ytz5s', 'Yuasa', 'Electrical', 'BT-006', 120, 600.00, 'Aisle 4, Shelf 10', 'uploads/item_462400c223c16b88.jpg', NULL, '2025-04-26 12:38:59', '2025-11-16 11:09:59'),
(7, 'Brake Disc', 'Honda', 'Brakes', 'BD-007', 5, 550.00, 'Aisle 3, Shelf 14', 'uploads/item_780956eadd05328c.png', NULL, '2025-04-26 12:38:59', '2025-11-16 10:20:09'),
(10, 'Rear Shock', 'Suzuki', 'Suspension', 'RS-010', 0, 0.00, 'Aisle 6, Shelf 4', NULL, NULL, '2025-04-26 12:38:59', '2025-11-16 10:12:22'),
(12, 'Mask Head', '', 'Helmet', 'BT-121', 22, 0.00, 'Aisle 4, Shelf 11', NULL, NULL, '2025-04-27 08:18:57', '2025-05-05 06:06:02'),
(13, 'Full Mask', '', 'Helmet', 'CT-0011', 28, 0.00, 'Aisle 4, Shelf 11', NULL, NULL, '2025-04-30 06:51:41', '2025-09-13 19:09:12'),
(15, 'Evo', 'Honda', 'Helmet', 'BTT-05', 20, 540.00, 'Aisle 5, Shelf 8', 'uploads/item_03f1cf3f54d5800d.jpg', '', '2025-05-20 01:39:22', '2025-11-17 14:24:21'),
(19, 'Connecting Rod', 'Suzuki', 'Engine', 'ENG-004', 55, 2800.00, 'Aisle 1, Shelf 4', 'uploads/item_43d2c91a1f808b83.jpg', 'Connecting rod for engine assembly. Standard size for 4-stroke engines. Forged steel construction.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(20, 'Valve Set', 'Yamaha', 'Engine', 'ENG-005', 62, 3200.00, 'Aisle 1, Shelf 5', 'uploads/item_690202541e47bc7c.jpg', 'Complete valve set with intake and exhaust valves. Includes springs and retainers. Stainless steel.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(21, 'Gasket Kit', 'Honda', 'Engine', 'ENG-006', 78, 1500.00, 'Aisle 1, Shelf 6', 'uploads/item_f494c26bcf5bc567.jpg', 'Complete gasket kit for engine rebuild. Includes head, base, and valve cover gaskets. High-quality sealing material.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(22, 'Timing Chain', 'Kawasaki', 'Engine', 'ENG-007', 48, 2400.00, 'Aisle 1, Shelf 7', 'uploads/item_7caac55121aaf24d.png', 'Timing chain with O-ring sealed design. Standard pitch and length. Includes master link.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(23, 'Water Pump', 'Suzuki', 'Engine', 'ENG-008', 35, 3800.00, 'Aisle 1, Shelf 8', 'uploads/item_0218a7c941cd6ae9.jpg', 'Water pump assembly for cooling system. Includes impeller and seals. For liquid-cooled engines.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(24, 'Radiator', 'Yamaha', 'Engine', 'ENG-009', 42, 4500.00, 'Aisle 1, Shelf 9', 'uploads/item_2554ce298b751f0e.jpg', 'Radiator for engine cooling. Aluminum construction. Standard dimensions with mounting brackets.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(25, 'Thermostat', 'Honda', 'Engine', 'ENG-010', 68, 850.00, 'Aisle 1, Shelf 10', 'uploads/item_d4f37c08da131127.jpg', 'Thermostat for cooling system. 82°C opening temperature. Regulates coolant flow.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(26, 'Spark Plug Set', 'NGK', 'Engine', 'ENG-011', 95, 1200.00, 'Aisle 1, Shelf 11', 'uploads/item_971503ff536311e3.jpg', 'Spark plug set (4 pieces). Iridium tip. Standard thread M14x1.25. For 4-stroke engines.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(27, 'Ignition Coil', 'Denso', 'Engine', 'ENG-012', 52, 2800.00, 'Aisle 1, Shelf 12', 'uploads/item_d8f8ff92acd8ee5f.jpg', 'Ignition coil for spark generation. 12V operation. Compatible with CDI systems.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(28, 'Fuel Pump', 'Yamaha', 'Engine', 'ENG-013', 33, 5200.00, 'Aisle 1, Shelf 13', 'uploads/item_60f3e205eb9fcb1f.jpg', 'Electric fuel pump. 12V DC, 30-50 LPH flow rate. For carbureted and EFI systems.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(29, 'Carburetor', 'Honda', 'Engine', 'ENG-014', 28, 4800.00, 'Aisle 1, Shelf 14', 'uploads/item_00a724acc02b69fd.jpg', 'Carburetor assembly with jets and float. Adjustable for optimal performance. Standard venturi.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(30, 'Throttle Body', 'Kawasaki', 'Engine', 'ENG-015', 31, 5500.00, 'Aisle 1, Shelf 15', 'uploads/item_ad5d51facf613614.jpg', 'Throttle body for fuel injection. Includes TPS sensor. Electronic throttle control compatible.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(31, 'Air Filter', 'K&amp;N', 'Engine', 'ENG-016', 88, 1800.00, 'Aisle 1, Shelf 16', 'uploads/item_9b41b43053add0b3.jpg', 'High-performance air filter. Reusable and washable. Increases airflow. Includes cleaning kit.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(32, 'Exhaust Manifold', 'Suzuki', 'Engine', 'ENG-017', 25, 4200.00, 'Aisle 1, Shelf 17', 'uploads/item_82415464d6ab736d.jpg', 'Exhaust manifold. Stainless steel construction. Improves exhaust flow and performance.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(33, 'Turbocharger', 'Yamaha', 'Engine', 'ENG-018', 15, 8500.00, 'Aisle 1, Shelf 18', 'uploads/item_dbfd445ab61b9e62.jpg', 'Turbocharger assembly with wastegate. Significantly increases engine power. Performance application.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(34, 'Intercooler', 'Honda', 'Engine', 'ENG-019', 18, 7200.00, 'Aisle 1, Shelf 19', 'uploads/item_8c7e107caf8e50c7.jpg', 'Intercooler for turbocharged engines. Air-to-air design. Reduces intake air temperature.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(35, 'Ecu Module', 'Kawasaki', 'Engine', 'ENG-020', 22, 6500.00, 'Aisle 1, Shelf 20', 'uploads/item_c84f3e90d8398ce4.jpg', 'ECU module for engine control. Programmable for custom tuning. OBD-II compatible.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(36, 'Engine Mount', 'Suzuki', 'Engine', 'ENG-021', 58, 2200.00, 'Aisle 1, Shelf 21', 'uploads/item_77f25d27af94148a.jpg', 'Engine mount with rubber bushing. Reduces engine vibration. Includes mounting hardware.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(37, 'Oil Pump', 'Yamaha', 'Engine', 'ENG-022', 41, 3800.00, 'Aisle 1, Shelf 22', 'uploads/item_e875c11476194349.jpg', 'Oil pump for engine lubrication. Gear type design. Ensures proper oil circulation.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(38, 'Coolant Reservoir', 'Honda', 'Engine', 'ENG-023', 67, 950.00, 'Aisle 1, Shelf 23', 'uploads/item_ecae6e84cc43e721.jpg', 'Coolant reservoir tank. 1-2 liter capacity. Translucent design for level monitoring.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(39, 'Valve Cover', 'Kawasaki', 'Engine', 'ENG-024', 54, 1800.00, 'Aisle 1, Shelf 24', 'uploads/item_b7bafed73d2c9086.jpg', 'Valve cover with gasket. Aluminum construction. Easy access for valve adjustment.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(40, 'Engine Block', 'Suzuki', 'Engine', 'ENG-025', 12, 12000.00, 'Aisle 1, Shelf 25', 'uploads/item_bbe696b15f5b1f22.jpg', 'Engine block assembly. Complete block with cylinder liners. Core component for engine rebuild.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(41, 'Brake Caliper', 'Brembo', 'Brakes', 'BRK-001', 32, 4800.00, 'Aisle 3, Shelf 1', 'uploads/item_60ac39c7021046c2.jpg', 'Front brake caliper. 2 or 4-piston design. Includes brake pads. High-performance stopping power.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(42, 'Brake Master Cylinder', 'Honda', 'Brakes', 'BRK-002', 28, 3500.00, 'Aisle 3, Shelf 2', 'uploads/item_13af3a46acde9fd1.png', 'Brake master cylinder. 14-16mm bore. Converts lever pressure to hydraulic pressure.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(43, 'Brake Line', 'Yamaha', 'Brakes', 'BRK-003', 65, 1200.00, 'Aisle 3, Shelf 3', 'uploads/item_738dfca72c01fdb3.png', 'Brake line with banjo fittings. Stainless steel braided. Resistant to expansion under pressure.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(44, 'Brake Fluid Reservoir', 'Kawasaki', 'Brakes', 'BRK-004', 48, 850.00, 'Aisle 3, Shelf 4', 'uploads/item_2649671546b2097a.jpg', 'Brake fluid reservoir. 100-150ml capacity. Translucent design for fluid monitoring.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(45, 'Brake Rotor', 'Suzuki', 'Brakes', 'BRK-005', 38, 4200.00, 'Aisle 3, Shelf 5', 'uploads/item_f483d71592fba391.jpg', 'Brake rotor. 300-320mm diameter. Drilled and slotted design for improved cooling.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(46, 'Brake Shoe', 'Honda', 'Brakes', 'BRK-006', 72, 1800.00, 'Aisle 3, Shelf 6', 'uploads/item_eb117141b763b8fa.jpg', 'Brake shoe for drum brakes. Includes friction material and springs. For rear drum systems.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(47, 'Brake Drum', 'Yamaha', 'Brakes', 'BRK-007', 25, 3800.00, 'Aisle 3, Shelf 7', 'uploads/item_712cf2fce31641de.jpg', 'Brake drum for rear wheels. Cast iron construction. Includes mounting hardware.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(48, 'Abs Sensor', 'Kawasaki', 'Brakes', 'BRK-008', 55, 3200.00, 'Aisle 3, Shelf 8', 'uploads/item_7abbd144d17c91e9.jpg', 'ABS sensor for anti-lock brake system. Monitors wheel speed. Includes wiring harness.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(49, 'Brake Lever', 'Suzuki', 'Brakes', 'BRK-009', 68, 1500.00, 'Aisle 3, Shelf 9', 'uploads/item_c458e30212d06380.jpg', 'Brake lever with adjustable reach. Ergonomic design. Includes pivot bolt and spring.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(50, 'Brake Pedal', 'Honda', 'Brakes', 'BRK-010', 42, 2200.00, 'Aisle 3, Shelf 10', 'uploads/item_b248c384e75bf00b.png', 'Brake pedal with adjustable height. Includes pivot bolt and return spring.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(51, 'Brake Pad Set Front', 'Brembo', 'Brakes', 'BRK-011', 88, 2800.00, 'Aisle 3, Shelf 11', 'uploads/item_5b76db89f99b846b.jpg', 'Front brake pad set (2 pads). Ceramic composite. Low noise and reduced brake dust.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(52, 'Brake Pad Set Rear', 'Yamaha', 'Brakes', 'BRK-012', 85, 2500.00, 'Aisle 3, Shelf 12', 'uploads/item_a166797c44630b1b.jpg', 'Rear brake pad set (2 pads). Ceramic composite. Includes wear indicators.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(53, 'Brake Disc Front', 'Kawasaki', 'Brakes', 'BRK-013', 35, 4500.00, 'Aisle 3, Shelf 13', 'uploads/item_283ece087864947e.jpg', 'Front brake disc. 320mm diameter, 5mm thickness. Drilled and slotted design.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(54, 'Brake Disc Rear', 'Suzuki', 'Brakes', 'BRK-014', 33, 4200.00, 'Aisle 3, Shelf 14', 'uploads/item_e0162ca40b17fbfb.jpg', 'Rear brake disc. 240-260mm diameter. Drilled design for weight reduction.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(55, 'Brake Booster', 'Honda', 'Brakes', 'BRK-015', 16, 5800.00, 'Aisle 3, Shelf 15', 'uploads/item_68ca8dd88e455bfc.jpg', 'Brake booster for power assistance. Vacuum-assisted design. Increases braking force.', '2025-11-11 18:50:00', '2025-11-17 14:20:25'),
(56, 'Brake Proportioning Valve', 'Yamaha', 'Brakes', 'BRK-016', 28, 3200.00, 'Aisle 3, Shelf 16', 'uploads/item_a469a9683280f0f8.jpg', 'Brake proportioning valve. Adjusts front-to-rear brake pressure. Improves stability.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(57, 'Parking Brake Cable', 'Kawasaki', 'Brakes', 'BRK-017', 58, 1800.00, 'Aisle 3, Shelf 17', 'uploads/item_8ab99b51bde73a15.jpg', 'Parking brake cable. Stainless steel. Includes adjustment mechanism.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(58, 'Brake Light Switch', 'Suzuki', 'Brakes', 'BRK-018', 75, 650.00, 'Aisle 3, Shelf 18', 'uploads/item_7fa966e4b8b0bebc.png', 'Brake light switch. 12V operation. Pressure or lever-activated design.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(59, 'Brake Fluid Dot 4', 'Honda', 'Brakes', 'BRK-019', 92, 850.00, 'Aisle 3, Shelf 19', 'uploads/item_975f9112b928d98e.png', 'Brake fluid DOT 4 (1L). High boiling point. Prevents brake fade. Replace every 2 years.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(60, 'Brake Bleeder Valve', 'Yamaha', 'Brakes', 'BRK-020', 68, 550.00, 'Aisle 3, Shelf 20', 'uploads/item_587a4e309111104d.jpg', 'Brake bleeder valve. Standard thread M10x1.0. For brake system maintenance.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(61, 'Brake Pad Wear Sensor', 'Kawasaki', 'Brakes', 'BRK-021', 48, 2200.00, 'Aisle 3, Shelf 21', 'uploads/item_0decb0e19b7db84b.jpg', 'Brake pad wear sensor. Warns when pads need replacement. Includes wiring.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(62, 'Brake Caliper Bracket', 'Suzuki', 'Brakes', 'BRK-022', 38, 2800.00, 'Aisle 3, Shelf 22', 'uploads/item_f7354056ede41900.jpg', 'Brake caliper bracket. Provides secure caliper attachment. Includes mounting bolts.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(63, 'Brake Piston', 'Honda', 'Brakes', 'BRK-023', 55, 1800.00, 'Aisle 3, Shelf 23', 'uploads/item_158eaef2a80d2e1a.jpg', 'Brake piston with seal and dust boot. Stainless steel. For caliper rebuild.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(64, 'Brake Dust Shield', 'Yamaha', 'Brakes', 'BRK-024', 72, 950.00, 'Aisle 3, Shelf 24', 'uploads/item_0a6533d9b8b77e30.jpg', 'Brake dust shield. Prevents debris from affecting brakes. Includes mounting hardware.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(65, 'Brake System Kit', 'Brembo', 'Brakes', 'BRK-025', 15, 8500.00, 'Aisle 3, Shelf 25', 'uploads/item_c969f262d0f7ba17.jpg', 'Complete brake system kit. Includes calipers, pads, rotors, and lines. High-performance upgrade.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(66, 'Clutch Plate', 'Honda', 'Transmission', 'TRN-001', 52, 3200.00, 'Aisle 5, Shelf 1', NULL, 'Clutch plate with friction material. Includes springs. Standard diameter.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(67, 'Clutch Disc', 'Yamaha', 'Transmission', 'TRN-002', 48, 3800.00, 'Aisle 5, Shelf 2', NULL, 'Clutch disc with splined hub. Provides smooth power transfer. Standard diameter.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(68, 'Clutch Cover', 'Kawasaki', 'Transmission', 'TRN-003', 35, 4200.00, 'Aisle 5, Shelf 3', NULL, 'Clutch cover with gasket. Protects clutch components. Easy access for maintenance.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(69, 'Transmission Gear Set', 'Suzuki', 'Transmission', 'TRN-004', 22, 6500.00, 'Aisle 5, Shelf 4', NULL, 'Complete transmission gear set. All gears for rebuild. High-quality steel construction.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(70, 'Gear Shifter', 'Honda', 'Transmission', 'TRN-005', 68, 1800.00, 'Aisle 5, Shelf 5', NULL, 'Gear shifter lever. Adjustable position. Includes pivot bolt and return spring.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(71, 'Shift Fork', 'Yamaha', 'Transmission', 'TRN-006', 45, 2800.00, 'Aisle 5, Shelf 6', NULL, 'Shift fork for gear engagement. High-strength steel. Essential for smooth shifting.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(72, 'Transmission Shaft', 'Kawasaki', 'Transmission', 'TRN-007', 28, 5800.00, 'Aisle 5, Shelf 7', NULL, 'Transmission shaft with splines. Hardened steel. Core component of transmission.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(73, 'Clutch Cable', 'Suzuki', 'Transmission', 'TRN-008', 78, 1200.00, 'Aisle 5, Shelf 8', NULL, 'Clutch cable with end fittings. Stainless steel inner cable. Includes adjustment.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(74, 'Clutch Lever', 'Honda', 'Transmission', 'TRN-009', 62, 1500.00, 'Aisle 5, Shelf 9', NULL, 'Clutch lever with adjustable reach. Ergonomic design. Includes cable attachment.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(75, 'Transmission Oil', 'Yamaha', 'Transmission', 'TRN-010', 87, 950.00, 'Aisle 5, Shelf 10', NULL, 'Transmission oil (1L). 75W-90 or 80W-90 viscosity. Protects gears and bearings.', '2025-11-11 18:50:00', '2025-11-17 14:35:49'),
(76, 'Clutch Bearing', 'Kawasaki', 'Transmission', 'TRN-011', 55, 2200.00, 'Aisle 5, Shelf 11', NULL, 'Clutch bearing. Ball bearing design. Reduces friction. Includes seals.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(77, 'Gear Selector', 'Suzuki', 'Transmission', 'TRN-012', 42, 3200.00, 'Aisle 5, Shelf 12', NULL, 'Gear selector with springs. Ensures precise gear engagement. Standard design.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(78, 'Transmission Case', 'Honda', 'Transmission', 'TRN-013', 18, 7200.00, 'Aisle 5, Shelf 13', NULL, 'Transmission case. Aluminum construction. Includes mounting points and oil passages.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(79, 'Clutch Spring', 'Yamaha', 'Transmission', 'TRN-014', 72, 850.00, 'Aisle 5, Shelf 14', NULL, 'Clutch spring set. Provides proper engagement pressure. Standard spring rate.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(80, 'Sprocket Front', 'Kawasaki', 'Transmission', 'TRN-015', 58, 2800.00, 'Aisle 5, Shelf 15', NULL, 'Front sprocket. 14-16 teeth. Hardened steel. Affects acceleration and top speed.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(81, 'Sprocket Rear', 'Suzuki', 'Transmission', 'TRN-016', 55, 3200.00, 'Aisle 5, Shelf 16', NULL, 'Rear sprocket. 38-45 teeth. Hardened steel. Works with front sprocket for ratio.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(82, 'Drive Chain', 'Honda', 'Transmission', 'TRN-017', 48, 3800.00, 'Aisle 5, Shelf 17', NULL, 'Drive chain. 520 or 525 pitch. O-ring sealed. Includes master link.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(83, 'Chain Guide', 'Yamaha', 'Transmission', 'TRN-018', 65, 1200.00, 'Aisle 5, Shelf 18', NULL, 'Chain guide for swingarm. Prevents chain derailing. Includes mounting hardware.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(84, 'Chain Tensioner', 'Kawasaki', 'Transmission', 'TRN-019', 38, 2800.00, 'Aisle 5, Shelf 19', NULL, 'Chain tensioner. Automatic adjustment. Maintains proper chain tension.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(85, 'Transmission Mount', 'Suzuki', 'Transmission', 'TRN-020', 52, 2200.00, 'Aisle 5, Shelf 20', NULL, 'Transmission mount. Rubber bushing design. Reduces vibration.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(86, 'Clutch Hub', 'Honda', 'Transmission', 'TRN-021', 28, 4500.00, 'Aisle 5, Shelf 21', NULL, 'Clutch hub with splines. High-strength steel. Connects clutch to transmission.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(87, 'Gear Synchronizer', 'Yamaha', 'Transmission', 'TRN-022', 35, 3800.00, 'Aisle 5, Shelf 22', NULL, 'Gear synchronizer. Ensures smooth gear engagement. Reduces gear grinding.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(88, 'Transmission Filter', 'Kawasaki', 'Transmission', 'TRN-023', 68, 1800.00, 'Aisle 5, Shelf 23', NULL, 'Transmission filter. Spin-on design. Removes contaminants. Includes gasket.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(89, 'Clutch Release Bearing', 'Suzuki', 'Transmission', 'TRN-024', 45, 3200.00, 'Aisle 5, Shelf 24', NULL, 'Clutch release bearing. Ball bearing design. Allows smooth disengagement.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(90, 'Transmission Rebuild Kit', 'Honda', 'Transmission', 'TRN-025', 12, 12000.00, 'Aisle 5, Shelf 25', NULL, 'Complete transmission rebuild kit. All gears, bearings, seals, and gaskets.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(91, 'Front Fork Tube', 'Yamaha', 'Suspension', 'SUS-001', 32, 4800.00, 'Aisle 6, Shelf 1', NULL, 'Front fork tube. 41mm or 43mm diameter. Provides suspension travel and damping.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(92, 'Rear Shock Absorber', 'Honda', 'Suspension', 'SUS-002', 28, 5500.00, 'Aisle 6, Shelf 2', NULL, 'Rear shock absorber. Adjustable preload and damping. Gas-charged design.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(93, 'Fork Spring', 'Kawasaki', 'Suspension', 'SUS-003', 58, 2800.00, 'Aisle 6, Shelf 3', NULL, 'Fork spring pair. Standard spring rate. Adjustable preload available.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(94, 'Shock Spring', 'Suzuki', 'Suspension', 'SUS-004', 55, 3200.00, 'Aisle 6, Shelf 4', NULL, 'Shock spring. Standard spring rate. Adjustable preload for different loads.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(95, 'Fork Seal', 'Yamaha', 'Suspension', 'SUS-005', 72, 1200.00, 'Aisle 6, Shelf 5', NULL, 'Fork seal with dust seal. Prevents oil leakage. Standard diameter.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(96, 'Fork Oil', 'Honda', 'Suspension', 'SUS-006', 88, 850.00, 'Aisle 6, Shelf 6', NULL, 'Fork oil (1L). 5W, 10W, or 15W viscosity. Provides damping in fork tubes.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(97, 'Fork Cap', 'Kawasaki', 'Suspension', 'SUS-007', 65, 1800.00, 'Aisle 6, Shelf 7', NULL, 'Fork cap with O-ring. Seals top of fork tube. Allows air pressure adjustment.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(98, 'Fork Lower', 'Suzuki', 'Suspension', 'SUS-008', 38, 4200.00, 'Aisle 6, Shelf 8', NULL, 'Fork lower. Houses fork internals. Includes brake and fender mounting points.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(99, 'Fork Upper', 'Yamaha', 'Suspension', 'SUS-009', 35, 4500.00, 'Aisle 6, Shelf 9', NULL, 'Fork upper. Connects fork to steering head. Includes mounting hardware.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(100, 'Shock Mount', 'Honda', 'Suspension', 'SUS-010', 52, 2200.00, 'Aisle 6, Shelf 10', NULL, 'Shock mount with bushings. Connects shock to frame and swingarm.', '2025-11-11 18:50:00', '2025-11-17 04:24:23'),
(101, 'Swingarm', 'Kawasaki', 'Suspension', 'SUS-011', 25, 6500.00, 'Aisle 6, Shelf 11', NULL, 'Swingarm. Aluminum construction. Includes pivot bearings. Core suspension component.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(102, 'Swingarm Bearing', 'Suzuki', 'Suspension', 'SUS-012', 48, 2800.00, 'Aisle 6, Shelf 12', NULL, 'Swingarm bearing. Needle or ball bearing. Allows smooth pivot movement.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(103, 'Fork Brace', 'Yamaha', 'Suspension', 'SUS-013', 42, 3200.00, 'Aisle 6, Shelf 13', NULL, 'Fork brace. Reduces fork flex during braking. Improves handling and stability.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(104, 'Shock Linkage', 'Honda', 'Suspension', 'SUS-014', 38, 3800.00, 'Aisle 6, Shelf 14', NULL, 'Shock linkage. Connects shock to swingarm. Affects suspension travel and leverage.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(105, 'Fork Damper', 'Kawasaki', 'Suspension', 'SUS-015', 28, 5200.00, 'Aisle 6, Shelf 15', NULL, 'Fork damper. Controls compression and rebound damping. Adjustable design available.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(106, 'Shock Reservoir', 'Suzuki', 'Suspension', 'SUS-016', 22, 4500.00, 'Aisle 6, Shelf 16', NULL, 'Shock reservoir. Provides additional damping capacity. Reduces heat buildup.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(107, 'Fork Bush', 'Yamaha', 'Suspension', 'SUS-017', 68, 1500.00, 'Aisle 6, Shelf 17', NULL, 'Fork bush with seals. Reduces friction in fork movement. Standard diameter.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(108, 'Shock Bushing', 'Honda', 'Suspension', 'SUS-018', 62, 1800.00, 'Aisle 6, Shelf 18', NULL, 'Shock bushing. Reduces vibration and wear. Includes seals.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(109, 'Fork Protector', 'Kawasaki', 'Suspension', 'SUS-019', 75, 950.00, 'Aisle 6, Shelf 19', NULL, 'Fork protector. Prevents damage from debris. Includes mounting hardware.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(110, 'Shock Preload Adjuster', 'Suzuki', 'Suspension', 'SUS-020', 45, 2800.00, 'Aisle 6, Shelf 20', NULL, 'Shock preload adjuster. Allows spring tension adjustment. Includes adjustment tool.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(111, 'Fork Compression Adjuster', 'Yamaha', 'Suspension', 'SUS-021', 35, 3200.00, 'Aisle 6, Shelf 21', NULL, 'Fork compression adjuster. Allows compression damping adjustment. Click adjustment.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(112, 'Shock Rebound Adjuster', 'Honda', 'Suspension', 'SUS-022', 32, 3500.00, 'Aisle 6, Shelf 22', NULL, 'Shock rebound adjuster. Allows rebound damping adjustment. Click adjustment.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(113, 'Fork Rebuild Kit', 'Kawasaki', 'Suspension', 'SUS-023', 28, 4800.00, 'Aisle 6, Shelf 23', NULL, 'Complete fork rebuild kit. Includes seals, bushings, oil, and all components.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(114, 'Shock Rebuild Kit', 'Suzuki', 'Suspension', 'SUS-024', 25, 5500.00, 'Aisle 6, Shelf 24', NULL, 'Complete shock rebuild kit. Includes seals, bushings, oil, and all components.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(115, 'Complete Suspension System', 'Yamaha', 'Suspension', 'SUS-025', 15, 15000.00, 'Aisle 6, Shelf 25', NULL, 'Complete suspension system. Front forks, rear shock, springs, and all components.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(116, 'Starter Motor', 'Honda', 'Electrical', 'ELC-001', 28, 5800.00, 'Aisle 4, Shelf 1', 'uploads/item_c266b4f1b28be71b.jpg', 'Starter motor. 12V DC, high torque. Includes mounting bracket and wiring.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(117, 'Alternator', 'Yamaha', 'Electrical', 'ELC-002', 22, 7200.00, 'Aisle 4, Shelf 2', 'uploads/item_8232f5413e170c28.jpg', 'Alternator. 200-400W output. Charges battery and powers electrical systems.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(118, 'Voltage Regulator', 'Kawasaki', 'Electrical', 'ELC-003', 48, 3200.00, 'Aisle 4, Shelf 3', 'uploads/item_6a12a004e8ec4535.jpg', 'Voltage regulator. 12V regulation. Prevents overcharging. Includes mounting bracket.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(119, 'Battery Charger', 'Suzuki', 'Electrical', 'ELC-004', 35, 2800.00, 'Aisle 4, Shelf 4', 'uploads/item_2a9ad336d92f5b91.png', 'Battery charger. 12V automatic charger. Float mode for maintenance.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(120, 'Headlight Bulb', 'Honda', 'Electrical', 'ELC-005', 88, 850.00, 'Aisle 4, Shelf 5', 'uploads/item_c373cf0174c81da9.jpg', 'Headlight bulb. H4 or H7 halogen. 55W/60W output. Standard base connector.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(123, 'Horn', 'Suzuki', 'Electrical', 'ELC-008', 58, 950.00, 'Aisle 4, Shelf 8', 'uploads/item_3be88d2c5fb09256.jpg', 'Horn. 12V electric. High decibel output. Includes mounting bracket and wiring.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(124, 'Fuse Box', 'Honda', 'Electrical', 'ELC-009', 42, 2200.00, 'Aisle 4, Shelf 9', 'uploads/item_de40507a4f0633fe.jpg', 'Fuse box. 6-12 fuse capacity. Protects electrical circuits from overload.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(125, 'Wiring Harness', 'Yamaha', 'Electrical', 'ELC-010', 25, 6500.00, 'Aisle 4, Shelf 10', 'uploads/item_a5eea4b4c4478ca7.jpg', 'Wiring harness. Complete harness with connectors. Color-coded for easy installation.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(126, 'Starter Relay', 'Kawasaki', 'Electrical', 'ELC-011', 55, 1800.00, 'Aisle 4, Shelf 11', 'uploads/item_f4c8acdfc4caa098.jpg', 'Starter relay. 12V high current capacity. Includes mounting bracket and wiring.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(127, 'Ignition Switch', 'Suzuki', 'Electrical', 'ELC-012', 38, 3200.00, 'Aisle 4, Shelf 12', 'uploads/item_5dbcfbb2d065443f.jpg', 'Ignition switch. Key-operated. Controls ignition and accessory circuits.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(128, 'Cdi Unit', 'Honda', 'Electrical', 'ELC-013', 32, 4200.00, 'Aisle 4, Shelf 13', 'uploads/item_4ac45d819823b91a.jpg', 'CDI unit. Electronic ignition module. Controls spark timing and advance.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(129, 'Rectifier', 'Yamaha', 'Electrical', 'ELC-014', 45, 2800.00, 'Aisle 4, Shelf 14', 'uploads/item_5c17250e76aebf2f.jpg', 'Rectifier. Converts AC to DC. 12V rectification. Includes heat sink.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(130, 'Spark Plug Wire', 'Kawasaki', 'Electrical', 'ELC-015', 68, 1500.00, 'Aisle 4, Shelf 15', 'uploads/item_d25c1a850b943608.jpg', 'Spark plug wire set (4 wires). High-quality silicone insulation. Low resistance.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(131, 'Battery Terminal', 'Suzuki', 'Electrical', 'ELC-016', 75, 650.00, 'Aisle 4, Shelf 16', 'uploads/item_550bc490f0c14df5.png', 'Battery terminal. Post or screw type. Corrosion-resistant material.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(132, 'Led Headlight', 'Honda', 'Electrical', 'ELC-017', 52, 4800.00, 'Aisle 4, Shelf 17', 'uploads/item_6f7a9080802b53f6.png', 'LED headlight. High brightness, low power. Includes mounting hardware and wiring.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(133, 'Led Tail Light', 'Yamaha', 'Electrical', 'ELC-018', 48, 3500.00, 'Aisle 4, Shelf 18', 'uploads/item_79a2317b17ee64c5.jpg', 'LED tail light. High brightness LED array. Improves visibility and safety.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(134, 'Led Turn Signal', 'Kawasaki', 'Electrical', 'ELC-019', 62, 2200.00, 'Aisle 4, Shelf 19', 'uploads/item_6606fbcf9cffef8f.jpg', 'LED turn signal. High brightness design. Reduces power consumption.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(135, 'Dashboard Cluster', 'Suzuki', 'Electrical', 'ELC-020', 28, 5800.00, 'Aisle 4, Shelf 20', 'uploads/item_8aa28c09d5c825c3.png', 'Dashboard cluster. Includes speedometer, tachometer, and warning lights. Digital or analog.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(136, 'Speedometer', 'Honda', 'Electrical', 'ELC-021', 35, 4200.00, 'Aisle 4, Shelf 21', 'uploads/item_27b2dbed3ce034c6.jpg', 'Speedometer. Mechanical or electronic. Displays speed in km/h or mph.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(137, 'Tachometer', 'Yamaha', 'Electrical', 'ELC-022', 32, 3800.00, 'Aisle 4, Shelf 22', 'uploads/item_1fe7b9b4c3d31c57.jpg', 'Tachometer. Mechanical or electronic. Displays engine RPM.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(138, 'Fuel Gauge', 'Kawasaki', 'Electrical', 'ELC-023', 42, 2800.00, 'Aisle 4, Shelf 23', 'uploads/item_b00a04757b601cff.png', 'Fuel gauge. Electronic sensor design. Displays remaining fuel level.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(139, 'Temperature Sensor', 'Suzuki', 'Electrical', 'ELC-024', 55, 2200.00, 'Aisle 4, Shelf 24', 'uploads/item_d73dcfe4282bf548.png', 'Temperature sensor. Monitors coolant or oil temperature. Includes wiring.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(141, 'Full Face Helmet', 'LS2', 'Helmet', 'HLM-001', 45, 3500.00, 'Aisle 7, Shelf 1', NULL, 'Full face helmet. Sizes: S, M, L, XL. Anti-fog visor, ventilation. DOT and ECE certified.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(142, 'Modular Helmet', 'HJC', 'Helmet', 'HLM-002', 38, 4200.00, 'Aisle 7, Shelf 2', NULL, 'Modular helmet. Flip-up chin bar. Integrated sun visor. DOT and ECE certified.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(143, 'Open Face Helmet', 'Bell', 'Helmet', 'HLM-003', 52, 2800.00, 'Aisle 7, Shelf 3', NULL, 'Open face helmet. Three-quarter coverage. Lightweight design. DOT approved.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(144, 'Half Helmet', 'Shoei', 'Helmet', 'HLM-004', 48, 3200.00, 'Aisle 7, Shelf 4', NULL, 'Half helmet. Minimal coverage. Lightweight and compact. DOT approved.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(145, 'Dual Sport Helmet', 'Arai', 'Helmet', 'HLM-005', 35, 5500.00, 'Aisle 7, Shelf 5', NULL, 'Dual sport helmet. Peak visor and extended chin guard. Excellent ventilation.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(146, 'Helmet Visor', 'LS2', 'Helmet', 'HLM-006', 88, 850.00, 'Aisle 7, Shelf 6', NULL, 'Helmet visor. Tinted or clear. Reduces wind and sun exposure.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(147, 'Helmet Shield', 'HJC', 'Helmet', 'HLM-007', 72, 1200.00, 'Aisle 7, Shelf 7', NULL, 'Helmet shield. Tinted, clear, or mirrored. Anti-fog coating available.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(148, 'Helmet Liner', 'Bell', 'Helmet', 'HLM-008', 95, 650.00, 'Aisle 7, Shelf 8', NULL, 'Helmet liner. Removable and washable. Moisture-wicking material.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(149, 'Helmet Padding', 'Shoei', 'Helmet', 'HLM-009', 85, 950.00, 'Aisle 7, Shelf 9', NULL, 'Helmet padding. Removable and washable. Adjustable thickness for fit.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(150, 'Helmet Chin Strap', 'Arai', 'Helmet', 'HLM-010', 78, 550.00, 'Aisle 7, Shelf 10', NULL, 'Helmet chin strap. Quick-release buckle. Adjustable for secure fit.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(151, 'Helmet Communication System', 'LS2', 'Helmet', 'HLM-011', 28, 5800.00, 'Aisle 7, Shelf 11', NULL, 'Helmet communication system. Bluetooth connectivity. Speakers and microphone. Water-resistant.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(152, 'Helmet Bluetooth', 'HJC', 'Helmet', 'HLM-012', 32, 4800.00, 'Aisle 7, Shelf 12', NULL, 'Helmet Bluetooth headset. Bluetooth 5.0. Compact design. Long battery life.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(153, 'Helmet Camera Mount', 'Bell', 'Helmet', 'HLM-013', 45, 1800.00, 'Aisle 7, Shelf 13', NULL, 'Helmet camera mount. Universal mount for GoPro. Adhesive or clamp mounting.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(155, 'Helmet Lock', 'Arai', 'Helmet', 'HLM-015', 58, 850.00, 'Aisle 7, Shelf 15', NULL, 'Helmet lock. Cable or chain design. Key or combination lock. Prevents theft.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(156, 'Carbon Fiber Helmet', 'LS2', 'Helmet', 'HLM-016', 22, 8500.00, 'Aisle 7, Shelf 16', NULL, 'Carbon fiber helmet. Lightweight construction. Advanced aerodynamics. DOT and ECE certified.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(157, 'Racing Helmet', 'HJC', 'Helmet', 'HLM-017', 18, 12000.00, 'Aisle 7, Shelf 17', NULL, 'Racing helmet. Snell certified. Advanced aerodynamics. Professional-grade protection.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(158, 'Adventure Helmet', 'Bell', 'Helmet', 'HLM-018', 25, 7200.00, 'Aisle 7, Shelf 18', NULL, 'Adventure helmet. Extended coverage. Peak visor. DOT and ECE certified.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(159, 'Touring Helmet', 'Shoei', 'Helmet', 'HLM-019', 28, 6500.00, 'Aisle 7, Shelf 19', NULL, 'Touring helmet. Excellent ventilation. Integrated sun visor. DOT and ECE certified.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(160, 'Cruiser Helmet', 'Arai', 'Helmet', 'HLM-020', 32, 5500.00, 'Aisle 7, Shelf 20', NULL, 'Cruiser helmet. Classic design. Open face or half helmet style. DOT approved.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(161, 'Helmet Sun Visor', 'LS2', 'Helmet', 'HLM-021', 75, 1500.00, 'Aisle 7, Shelf 21', NULL, 'Helmet sun visor. Integrated or external. Reduces sun glare and eye strain.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(162, 'Helmet Pinlock', 'HJC', 'Helmet', 'HLM-022', 82, 1200.00, 'Aisle 7, Shelf 22', NULL, 'Helmet Pinlock insert. Prevents fogging. Easy installation. Improves visibility.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(163, 'Helmet Reflective Sticker', 'Bell', 'Helmet', 'HLM-023', 95, 450.00, 'Aisle 7, Shelf 23', NULL, 'Helmet reflective sticker. High-visibility design. Improves night visibility.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(164, 'Helmet Wind Deflector', 'Shoei', 'Helmet', 'HLM-024', 58, 2200.00, 'Aisle 7, Shelf 24', NULL, 'Helmet wind deflector. Reduces wind noise and buffeting. Improves comfort at speed.', '2025-11-11 18:50:00', '2025-11-17 04:24:24'),
(165, 'Premium Helmet Package', 'Arai', 'Helmet', 'HLM-025', 15, 15000.00, 'Aisle 7, Shelf 25', NULL, 'Premium helmet package. Includes helmet, communication system, camera mount, and accessories.', '2025-11-11 18:50:00', '2025-11-17 04:24:24');

--
-- Triggers `inventory`
--
DELIMITER $$
CREATE TRIGGER `after_inventory_update` AFTER UPDATE ON `inventory` FOR EACH ROW BEGIN
    -- Check for low stock
    IF NEW.quantity <= 10 AND NEW.quantity > 0 AND (OLD.quantity > 10 OR OLD.quantity = 0) THEN
        INSERT INTO stock_alerts (item_id, alert_type, is_resolved)
        VALUES (NEW.id, 'low_stock', 0);
        
        -- Add notification for all managers
        INSERT INTO notification_logs (user_id, notification_type, message, is_read)
        SELECT id, 'stock', CONCAT('Low stock alert: ', NEW.name, ' (', NEW.quantity, ' remaining)'), 0
        FROM users WHERE role = 'manager';
    END IF;
    
    -- Check for out of stock
    IF NEW.quantity = 0 AND OLD.quantity > 0 THEN
        INSERT INTO stock_alerts (item_id, alert_type, is_resolved)
        VALUES (NEW.id, 'out_of_stock', 0);
        
        -- Add notification for all managers
        INSERT INTO notification_logs (user_id, notification_type, message, is_read)
        SELECT id, 'stock', CONCAT('Out of stock alert: ', NEW.name), 0
        FROM users WHERE role = 'manager';
    END IF;
    
    -- Resolve alerts if stock is replenished
    IF NEW.quantity > 10 AND OLD.quantity <= 10 THEN
        UPDATE stock_alerts 
        SET is_resolved = 1, resolved_at = NOW()
        WHERE item_id = NEW.id AND is_resolved = 0;
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `after_inventory_update_report` AFTER UPDATE ON `inventory` FOR EACH ROW BEGIN
    DECLARE change_qty INT;
    DECLARE change_type VARCHAR(10);
    
    -- Calculate the change in quantity
    SET change_qty = ABS(NEW.quantity - OLD.quantity);
    
    -- Determine if it's a reduction or addition
    IF NEW.quantity < OLD.quantity THEN
        SET change_type = 'reduction';
    ELSE
        SET change_type = 'addition';
    END IF;
    
    -- Only record if there was a change in quantity
    IF OLD.quantity != NEW.quantity THEN
        -- Get the user ID from the most recent system access log
        INSERT INTO inventory_reports (item_id, previous_quantity, new_quantity, change_quantity, change_type, user_id)
        SELECT 
            NEW.id, 
            OLD.quantity, 
            NEW.quantity, 
            change_qty, 
            change_type,
            (SELECT user_id FROM system_access_logs ORDER BY access_time DESC LIMIT 1)
        ;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `inventory_categories`
--

CREATE TABLE `inventory_categories` (
  `id` int(11) NOT NULL,
  `name` varchar(50) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `inventory_categories`
--

INSERT INTO `inventory_categories` (`id`, `name`, `created_at`, `updated_at`) VALUES
(1, 'Engine', '2025-04-26 12:38:59', '2025-04-26 12:38:59'),
(2, 'Brakes', '2025-04-26 12:38:59', '2025-04-26 12:38:59'),
(3, 'Transmission', '2025-04-26 12:38:59', '2025-04-26 12:38:59'),
(4, 'Suspension', '2025-04-26 12:38:59', '2025-04-26 12:38:59'),
(5, 'Electrical', '2025-04-26 12:38:59', '2025-04-26 12:38:59'),
(7, 'Helmet', '2025-04-26 13:40:12', '2025-04-26 13:40:12');

-- --------------------------------------------------------

--
-- Stand-in structure for view `inventory_reduction_report`
-- (See below for the actual view)
--
CREATE TABLE `inventory_reduction_report` (
`id` int(11)
,`item_name` varchar(200)
,`sku` varchar(50)
,`category` varchar(50)
,`previous_quantity` int(11)
,`new_quantity` int(11)
,`change_quantity` int(11)
,`user` varchar(50)
,`action_type` enum('reduction','addition')
,`reason` varchar(19)
,`created_at` timestamp
);

-- --------------------------------------------------------

--
-- Table structure for table `inventory_reports`
--

CREATE TABLE `inventory_reports` (
  `id` int(11) NOT NULL,
  `item_id` int(11) NOT NULL,
  `previous_quantity` int(11) NOT NULL,
  `new_quantity` int(11) NOT NULL,
  `change_quantity` int(11) NOT NULL,
  `change_type` enum('reduction','addition') NOT NULL,
  `user_id` int(11) NOT NULL,
  `report_date` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `inventory_reports`
--

INSERT INTO `inventory_reports` (`id`, `item_id`, `previous_quantity`, `new_quantity`, `change_quantity`, `change_type`, `user_id`, `report_date`) VALUES
(1, 6, 35, 28, 7, 'reduction', 4, '2025-05-05 12:01:36'),
(34, 6, 97, 127, 30, 'addition', 8, '2025-09-04 10:15:19'),
(35, 15, 0, 30, 30, 'addition', 8, '2025-09-04 10:22:03'),
(36, 6, 127, 50, 77, 'reduction', 8, '2025-09-07 13:13:36'),
(37, 6, 50, 20, 30, 'reduction', 8, '2025-09-07 13:30:25'),
(40, 5, 0, 30, 30, 'addition', 8, '2025-09-12 00:56:19'),
(41, 4, 80, 10, 70, 'reduction', 8, '2025-09-12 17:56:40'),
(42, 3, 35, 20, 15, 'reduction', 8, '2025-09-12 17:57:19'),
(43, 2, 50, 10, 40, 'reduction', 8, '2025-09-12 17:58:15'),
(44, 1, 40, 9, 31, 'reduction', 8, '2025-09-12 17:58:54'),
(45, 2, 10, 40, 30, 'addition', 8, '2025-09-12 18:01:21'),
(46, 7, 10, 8, 2, 'reduction', 8, '2025-09-12 18:43:00'),
(47, 6, 20, 15, 5, 'reduction', 8, '2025-09-12 18:43:53'),
(48, 7, 8, 0, 8, 'reduction', 8, '2025-09-12 18:54:53'),
(49, 2, 40, 39, 1, 'reduction', 8, '2025-09-12 19:04:55'),
(50, 7, 0, 30, 30, 'addition', 8, '2025-09-12 19:25:28'),
(51, 6, 15, 9, 6, 'reduction', 8, '2025-09-13 17:40:10'),
(52, 6, 9, 8, 1, 'reduction', 8, '2025-09-13 18:00:37'),
(53, 1, 9, 29, 20, 'addition', 8, '2025-09-13 18:57:13'),
(54, 1, 29, 9, 20, 'reduction', 8, '2025-09-13 18:58:47'),
(55, 13, 29, 28, 1, 'reduction', 8, '2025-09-13 19:09:12'),
(56, 7, 30, 25, 5, 'reduction', 8, '2025-09-19 12:33:51'),
(57, 7, 25, 30, 5, 'addition', 8, '2025-09-19 17:14:37'),
(58, 1, 9, 44, 35, 'addition', 8, '2025-09-19 17:21:24'),
(59, 4, 10, 35, 25, 'addition', 8, '2025-09-19 17:30:28'),
(60, 6, 8, 43, 35, 'addition', 8, '2025-09-20 12:51:09'),
(61, 7, 30, 35, 5, 'addition', 8, '2025-09-20 12:56:08'),
(62, 7, 35, 40, 5, 'addition', 8, '2025-09-20 13:00:45'),
(63, 7, 40, 45, 5, 'addition', 8, '2025-09-20 13:01:58'),
(64, 7, 45, 50, 5, 'addition', 8, '2025-09-20 13:02:00'),
(65, 7, 50, 55, 5, 'addition', 8, '2025-09-20 13:02:16'),
(66, 7, 55, 60, 5, 'addition', 8, '2025-09-20 13:02:58'),
(67, 4, 35, 41, 6, 'addition', 8, '2025-09-20 13:06:32'),
(68, 4, 41, 47, 6, 'addition', 8, '2025-09-20 13:08:59'),
(69, 4, 47, 53, 6, 'addition', 8, '2025-09-20 13:09:00'),
(70, 4, 53, 59, 6, 'addition', 8, '2025-09-20 13:09:04'),
(71, 4, 59, 65, 6, 'addition', 8, '2025-09-20 13:09:04'),
(72, 4, 65, 71, 6, 'addition', 8, '2025-09-20 13:09:28'),
(73, 4, 71, 77, 6, 'addition', 8, '2025-09-20 13:09:39'),
(74, 4, 77, 82, 5, 'addition', 8, '2025-10-09 06:45:04'),
(75, 7, 60, 65, 5, 'addition', 8, '2025-10-13 14:09:37'),
(76, 6, 43, 48, 5, 'addition', 8, '2025-10-13 14:22:19'),
(77, 6, 48, 53, 5, 'addition', 4, '2025-10-13 14:34:56'),
(78, 4, 82, 87, 5, 'addition', 8, '2025-10-13 14:35:59'),
(79, 4, 87, 92, 5, 'addition', 4, '2025-10-14 13:16:42'),
(80, 4, 92, 97, 5, 'addition', 4, '2025-10-14 13:38:58'),
(81, 7, 65, 70, 5, 'addition', 4, '2025-10-14 13:45:17'),
(82, 4, 97, 102, 5, 'addition', 4, '2025-10-14 13:56:30'),
(83, 4, 102, 107, 5, 'addition', 4, '2025-10-14 14:03:07'),
(84, 4, 107, 112, 5, 'addition', 4, '2025-10-14 14:03:42'),
(85, 4, 112, 117, 5, 'addition', 4, '2025-10-14 14:03:47'),
(86, 4, 117, 122, 5, 'addition', 8, '2025-10-14 14:03:48'),
(87, 4, 122, 127, 5, 'addition', 8, '2025-10-14 14:03:48'),
(88, 4, 127, 132, 5, 'addition', 4, '2025-10-14 14:05:20'),
(89, 4, 132, 137, 5, 'addition', 4, '2025-10-14 14:08:21'),
(90, 4, 137, 142, 5, 'addition', 8, '2025-10-14 14:08:30'),
(91, 4, 142, 147, 5, 'addition', 8, '2025-10-14 14:08:30'),
(92, 4, 147, 152, 5, 'addition', 8, '2025-10-14 14:08:36'),
(93, 4, 152, 157, 5, 'addition', 8, '2025-10-14 14:08:39'),
(94, 7, 70, 75, 5, 'addition', 4, '2025-10-14 14:13:01'),
(95, 7, 75, 80, 5, 'addition', 8, '2025-10-14 14:17:58'),
(96, 7, 80, 85, 5, 'addition', 8, '2025-10-14 14:20:36'),
(97, 7, 85, 90, 5, 'addition', 8, '2025-10-14 14:20:37'),
(98, 7, 90, 95, 5, 'addition', 4, '2025-10-14 14:22:20'),
(99, 7, 95, 100, 5, 'addition', 4, '2025-10-14 14:24:42'),
(100, 7, 100, 105, 5, 'addition', 4, '2025-10-14 14:25:08'),
(101, 7, 105, 110, 5, 'addition', 4, '2025-10-14 14:39:22'),
(102, 7, 110, 115, 5, 'addition', 8, '2025-10-14 14:39:23'),
(103, 7, 115, 119, 4, 'addition', 4, '2025-10-14 14:40:05'),
(104, 1, 44, 49, 5, 'addition', 4, '2025-10-14 14:46:59'),
(105, 4, 157, 162, 5, 'addition', 4, '2025-10-14 14:47:41'),
(106, 7, 119, 124, 5, 'addition', 8, '2025-10-14 14:47:42'),
(107, 1, 49, 54, 5, 'addition', 4, '2025-10-14 15:00:17'),
(108, 4, 162, 166, 4, 'addition', 4, '2025-10-14 15:03:18'),
(109, 7, 124, 84, 40, 'reduction', 8, '2025-10-14 15:09:21'),
(110, 4, 166, 171, 5, 'addition', 4, '2025-10-19 11:39:55'),
(111, 4, 171, 5, 166, 'reduction', 8, '2025-10-19 11:51:36'),
(112, 10, 0, 1, 1, 'addition', 8, '2025-10-19 11:51:52'),
(113, 4, 5, 10, 5, 'addition', 8, '2025-10-19 11:52:26'),
(114, 4, 10, 0, 10, 'reduction', 8, '2025-10-19 11:52:44'),
(115, 4, 0, 20, 20, 'addition', 4, '2025-10-19 13:11:38'),
(116, 4, 20, 40, 20, 'addition', 8, '2025-10-19 13:11:43'),
(117, 4, 40, 60, 20, 'addition', 8, '2025-10-19 13:11:44'),
(118, 7, 84, 90, 6, 'addition', 4, '2025-10-19 13:14:04'),
(119, 4, 60, 70, 10, 'addition', 4, '2025-10-19 13:38:26'),
(120, 3, 20, 0, 20, 'reduction', 8, '2025-10-21 06:07:02'),
(121, 6, 53, 3, 50, 'reduction', 4, '2025-10-21 10:14:08'),
(122, 4, 70, 75, 5, 'addition', 4, '2025-10-21 10:36:37'),
(123, 6, 3, 33, 30, 'addition', 4, '2025-10-22 05:42:35'),
(124, 3, 0, 20, 20, 'addition', 8, '2025-10-22 05:43:16'),
(125, 6, 33, 0, 33, 'reduction', 8, '2025-10-22 05:43:24'),
(126, 15, 30, 10, 20, 'reduction', 8, '2025-10-22 05:53:23'),
(127, 7, 90, 91, 1, 'addition', 8, '2025-10-28 03:55:39'),
(128, 7, 91, 90, 1, 'reduction', 8, '2025-10-28 03:58:39'),
(129, 6, 0, 30, 30, 'addition', 4, '2025-10-28 17:54:21'),
(130, 15, 10, 8, 2, 'reduction', 8, '2025-10-28 18:03:53'),
(131, 10, 1, 0, 1, 'reduction', 8, '2025-10-28 18:05:52'),
(132, 7, 90, 0, 90, 'reduction', 8, '2025-10-28 18:06:15'),
(133, 6, 30, 60, 30, 'addition', 4, '2025-11-06 12:55:11'),
(134, 7, 0, 5, 5, 'addition', 8, '2025-11-06 13:03:30'),
(135, 7, 5, 0, 5, 'reduction', 8, '2025-11-06 13:35:04'),
(136, 7, 0, 5, 5, 'addition', 8, '2025-11-07 04:43:03'),
(137, 6, 60, 70, 10, 'addition', 4, '2025-11-12 03:07:54'),
(138, 6, 70, 120, 50, 'addition', 4, '2025-11-12 08:28:20'),
(139, 55, 18, 17, 1, 'reduction', 8, '2025-11-17 14:19:16'),
(140, 55, 17, 16, 1, 'reduction', 8, '2025-11-17 14:20:25'),
(141, 15, 8, 20, 12, 'addition', 8, '2025-11-17 14:24:21'),
(142, 75, 88, 87, 1, 'reduction', 8, '2025-11-17 14:35:49');

-- --------------------------------------------------------

--
-- Table structure for table `messages`
--

CREATE TABLE `messages` (
  `id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `receiver_id` int(11) NOT NULL,
  `message` text NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `sender_deleted` tinyint(1) DEFAULT 0,
  `receiver_deleted` tinyint(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `messages`
--

INSERT INTO `messages` (`id`, `sender_id`, `receiver_id`, `message`, `is_read`, `created_at`, `sender_deleted`, `receiver_deleted`) VALUES
(425, 8, 4, 'Delivery #89 accepted. Expected delivery in 3 days.', 1, '2025-10-14 14:12:20', 0, 0),
(426, 4, 8, 'Items: Brake Disc\nBrand: Honda\nSKU: BD-007\nQuantity: 5\nUnit Price: ₱350.00\nTotal Price: ₱1,750.00\nDelivery Date: 2025-10-18\nShipped: Oct 14, 2025\nETA: Oct 17, 2025', 1, '2025-10-14 14:12:30', 0, 0),
(427, 8, 4, 'Delivery #90 accepted. Expected delivery in 3 days.', 1, '2025-10-14 14:12:36', 0, 0),
(428, 8, 4, 'Delivery received. 5 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:13:01', 0, 0),
(429, 8, 4, 'Delivery received. 5 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:17:58', 0, 0),
(430, 8, 4, 'Delivery received. 5 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:20:36', 0, 0),
(431, 8, 4, 'Delivery received. 5 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:20:37', 0, 0),
(432, 8, 4, 'Delivery received. 5 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:22:20', 0, 0),
(433, 8, 4, 'Delivery received. 5 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:24:42', 0, 0),
(434, 8, 4, 'Delivery received. 5 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:25:08', 0, 0),
(435, 4, 8, 'Items: Brake Disc\nBrand: Honda\nSKU: BD-007\nQuantity: 5\nUnit Price: ₱350.00\nTotal Price: ₱1,750.00\nDelivery Date: 2025-10-18\nShipped: Oct 14, 2025\nETA: Oct 17, 2025', 1, '2025-10-14 14:26:03', 0, 0),
(436, 8, 4, 'Delivery #91 accepted. Expected delivery in 3 days.', 1, '2025-10-14 14:26:27', 0, 0),
(437, 4, 8, 'Items: Piston Ring\nBrand: Kamikazee\nSKU: PR-004\nQuantity: 5\nUnit Price: ₱275.00\nTotal Price: ₱1,375.00\nDelivery Date: 2025-10-18\nShipped: Oct 14, 2025\nETA: Oct 17, 2025', 1, '2025-10-14 14:29:14', 0, 0),
(438, 8, 4, 'Delivery #92 accepted. Expected delivery in 3 days.', 1, '2025-10-14 14:29:18', 0, 0),
(439, 4, 8, 'Items: Brake Pads\nBrand: FGGF\nSKU: BP-001\nQuantity: 5\nUnit Price: ₱290.00\nTotal Price: ₱1,450.00\nDelivery Date: 2025-10-17\nShipped: Oct 14, 2025\nETA: Oct 17, 2025', 1, '2025-10-14 14:36:17', 0, 0),
(440, 8, 4, 'Delivery #93 accepted. Expected delivery in 3 days.', 1, '2025-10-14 14:36:23', 0, 0),
(441, 4, 8, 'Items: Brake Disc\nBrand: Honda\nSKU: BD-007\nQuantity: 4\nUnit Price: ₱350.00\nTotal Price: ₱1,400.00\nDelivery Date: 2025-10-18\nShipped: Oct 14, 2025\nETA: Oct 17, 2025', 1, '2025-10-14 14:38:43', 0, 0),
(442, 8, 4, 'Delivery #94 accepted. Expected delivery in 3 days.', 1, '2025-10-14 14:38:48', 0, 0),
(443, 8, 4, 'Delivery received. 5 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:39:22', 0, 0),
(444, 8, 4, 'Delivery received. 5 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:39:23', 0, 0),
(445, 8, 4, 'Delivery received. 4 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:40:05', 0, 0),
(446, 8, 4, 'Delivery received. 5 Brake Pads (SKU: BP-001) added to inventory.', 1, '2025-10-14 14:46:59', 0, 0),
(447, 8, 4, 'Delivery received. 5 Piston Ring (SKU: PR-004) added to inventory.', 1, '2025-10-14 14:47:41', 0, 0),
(448, 8, 4, 'Delivery received. 5 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-14 14:47:42', 0, 0),
(449, 4, 8, 'Items: Brake Pads\nBrand: FGGF\nSKU: BP-001\nQuantity: 5\nUnit Price: ₱290.00\nTotal Price: ₱1,450.00\nDelivery Date: 2025-10-17\nShipped: Oct 14, 2025\nETA: Oct 17, 2025', 1, '2025-10-14 14:49:31', 0, 0),
(450, 8, 4, 'Delivery #95 accepted. Expected delivery in 3 days.', 1, '2025-10-14 14:49:38', 0, 0),
(451, 4, 8, 'Items: Piston Ring\nBrand: Kamikazee\nSKU: PR-004\nQuantity: 4\nUnit Price: ₱275.00\nTotal Price: ₱1,100.00\nDelivery Date: 2025-10-18\nShipped: Oct 14, 2025\nETA: Oct 17, 2025', 1, '2025-10-14 14:51:15', 0, 0),
(452, 8, 4, 'Delivery #96 accepted. Expected delivery in 3 days.', 1, '2025-10-14 14:51:23', 0, 0),
(453, 4, 8, 'Items: Brake Pads\nBrand: FGGF\nSKU: BP-001\nQuantity: 5\nUnit Price: ₱290.00\nTotal Price: ₱1,450.00\nDelivery Date: 2025-10-17\nShipped: Oct 14, 2025\nETA: Oct 17, 2025', 1, '2025-10-14 14:55:19', 0, 0),
(454, 8, 4, 'Delivery #97 accepted. Expected delivery in 3 days.', 1, '2025-10-14 14:55:24', 0, 0),
(455, 8, 4, 'Delivery received. 5 Brake Pads (SKU: BP-001) added to inventory.', 1, '2025-10-14 15:00:17', 0, 0),
(456, 4, 8, 'Items: Brake Pads\nBrand: FGGF\nSKU: BP-001\nQuantity: 5\nUnit Price: ₱290.00\nTotal Price: ₱1,450.00\nDelivery Date: 2025-10-17\nShipped: Oct 14, 2025\nETA: Oct 17, 2025', 1, '2025-10-14 15:00:39', 0, 0),
(457, 8, 4, 'Delivery #98 accepted. Expected delivery in 3 days.', 1, '2025-10-14 15:00:50', 0, 0),
(458, 8, 4, 'Delivery received. 4 Piston Ring (SKU: PR-004) added to inventory.', 1, '2025-10-14 15:03:18', 0, 0),
(459, 4, 8, 'Items: Piston Ring\nBrand: Kamikazee\nSKU: PR-004\nQuantity: 5\nUnit Price: ₱275.00\nTotal Price: ₱1,375.00\nDelivery Date: 2025-10-18\nShipped: Oct 14, 2025\nETA: Oct 17, 2025', 1, '2025-10-14 15:05:00', 0, 0),
(460, 8, 4, 'Delivery #99 accepted. Expected delivery in 3 days.', 1, '2025-10-14 15:05:04', 0, 0),
(461, 8, 4, 'Delivery received. 5 Piston Ring (SKU: PR-004) added to inventory.', 1, '2025-10-19 11:39:55', 0, 0),
(462, 4, 8, 'Items: Piston Ring\nBrand: Kamikazee\nSKU: PR-004\nQuantity: 20\nUnit Price: ₱275.00\nTotal Price: ₱5,500.00\nDelivery Date: 2025-10-23\nShipped: Oct 19, 2025\nETA: Oct 22, 2025', 1, '2025-10-19 13:05:53', 0, 0),
(463, 8, 4, 'Delivery #100 accepted. Expected delivery in 3 days.', 1, '2025-10-19 13:06:15', 0, 0),
(464, 4, 8, 'Items: Brake Disc\nBrand: Honda\nSKU: BD-007\nQuantity: 6\nUnit Price: ₱350.00\nTotal Price: ₱2,100.00\nDelivery Date: 2025-10-23\nShipped: Oct 19, 2025\nETA: Oct 22, 2025', 1, '2025-10-19 13:09:32', 0, 0),
(465, 8, 4, 'Delivery Accepted.', 1, '2025-10-19 13:09:36', 0, 0),
(466, 8, 4, 'Delivery received. 20 Piston Ring (SKU: PR-004) added to inventory.', 1, '2025-10-19 13:11:38', 0, 0),
(467, 8, 4, 'Delivery received. 20 Piston Ring (SKU: PR-004) added to inventory.', 1, '2025-10-19 13:11:43', 0, 0),
(468, 8, 4, 'Delivery received. 20 Piston Ring (SKU: PR-004) added to inventory.', 1, '2025-10-19 13:11:44', 0, 0),
(469, 8, 4, 'Delivery received. 6 Brake Disc (SKU: BD-007) added to inventory.', 1, '2025-10-19 13:14:04', 0, 0),
(470, 8, 4, 'HI', 1, '2025-10-19 13:14:45', 0, 0),
(471, 4, 8, 'hELLO', 1, '2025-10-19 13:15:00', 0, 0),
(472, 4, 8, 'Items: Piston Ring\nBrand: Kamikazee\nSKU: PR-004\nQuantity: 10\nUnit Price: ₱275.00\nTotal Price: ₱2,750.00\nDelivery Date: 2025-10-23\nShipped: Oct 19, 2025\nETA: Oct 22, 2025', 1, '2025-10-19 13:36:21', 0, 0),
(473, 8, 4, 'Delivery Accepted.', 1, '2025-10-19 13:36:36', 0, 0),
(474, 8, 4, 'Delivery received. 10 Piston Ring (SKU: PR-004) added to inventory.', 1, '2025-10-19 13:38:26', 0, 0),
(475, 4, 8, 'Items: Piston Ring\nBrand: Kamikazee\nSKU: PR-004\nQuantity: 5\nUnit Price: ₱275.00\nTotal Price: ₱1,375.00\nDelivery Date: 2025-10-24\nShipped: Oct 20, 2025\nETA: Oct 23, 2025', 1, '2025-10-20 00:47:22', 0, 0),
(476, 8, 4, 'Delivery Accepted.', 1, '2025-10-20 00:47:29', 0, 0),
(477, 8, 4, 'Hello Merq,\r\n\r\nI would like to request the following items:\r\n\r\nItem: Battery\r\nBrand: Heavy\r\nSKU: BT-006\r\nQuantity: 100\r\n\r\nPlease let me know if you can fulfill this request.\r\n\r\nThank you.', 1, '2025-10-21 10:23:52', 0, 0),
(478, 4, 8, 'I have only 50 pieces the other 50 on follow', 1, '2025-10-21 10:26:10', 0, 0),
(479, 8, 4, 'okay tol', 1, '2025-10-21 10:27:51', 0, 0),
(480, 8, 4, 'okay tol', 1, '2025-10-21 10:27:55', 0, 0),
(481, 8, 4, 'Delivery received. 5 Piston Ring (SKU: PR-004) added to inventory.', 1, '2025-10-21 10:36:37', 0, 0),
(482, 8, 4, 'Hello Merq,\r\n\r\nI would like to request the following items:\r\n\r\nItem: Battery\r\nBrand: Heavy\r\nSKU: BT-006\r\nQuantity: 30\r\n\r\nPlease let me know if you can fulfill this request.\r\n\r\nThank you.', 1, '2025-10-22 05:39:52', 0, 0),
(483, 4, 8, 'Items: Battery\nBrand: Heavy\nSKU: BT-006\nQuantity: 30\nUnit Price: ₱580.00\nTotal Price: ₱17,400.00\nDelivery Date: 2025-10-27\nShipped: Oct 22, 2025\nETA: Oct 25, 2025', 1, '2025-10-22 05:40:45', 0, 0),
(484, 8, 4, 'Hello Merq,\r\n\r\nI would like to request the following items:\r\n\r\nItem: Battery\r\nBrand: Heavy\r\nSKU: BT-006\r\nQuantity: 30\r\n\r\nPlease let me know if you can fulfill this request.\r\n\r\nThank you.', 1, '2025-10-22 05:40:48', 0, 0),
(485, 8, 4, 'Delivery Accepted.', 1, '2025-10-22 05:40:53', 0, 0),
(486, 4, 8, 'hi', 1, '2025-10-22 05:41:33', 0, 0),
(487, 8, 4, 'Delivery received. 30 Battery (SKU: BT-006) added to inventory.', 1, '2025-10-22 05:42:35', 0, 0),
(488, 4, 8, 'hi', 1, '2025-10-27 16:40:41', 0, 0),
(489, 4, 8, 'Items: Battery\nBrand: Heavy\nSKU: BT-006\nQuantity: 30\nUnit Price: ₱580.00\nTotal Price: ₱17,400.00\nDelivery Date: 2025-10-31\nShipped: Oct 27, 2025\nETA: Oct 30, 2025', 1, '2025-10-27 18:04:37', 0, 0),
(490, 4, 8, 'Items: Battery\nBrand: Heavy\nSKU: BT-006\nQuantity: 30\nUnit Price: ₱580.00\nTotal Price: ₱17,400.00\nDelivery Date: 2025-10-31\nShipped: Oct 27, 2025\nETA: Oct 30, 2025', 1, '2025-10-27 18:04:54', 0, 0),
(491, 8, 4, 'Delivery Accepted.', 1, '2025-10-27 18:05:31', 0, 0),
(492, 8, 4, 'Delivery Accepted.', 1, '2025-10-27 18:05:38', 0, 0),
(493, 4, 8, 'hi', 1, '2025-10-28 04:38:03', 0, 0),
(494, 8, 4, 'Delivery received. 30 Battery (SKU: BT-006) added to inventory.', 1, '2025-10-28 17:54:21', 0, 0),
(495, 8, 4, 'GWAPO', 1, '2025-10-28 18:08:36', 0, 0),
(496, 4, 8, 'AKO?', 1, '2025-10-28 18:08:51', 0, 0),
(497, 10, 8, 't?', 1, '2025-10-28 18:10:06', 0, 0),
(498, 8, 4, 'sdsdsd', 1, '2025-10-28 18:51:49', 0, 0),
(499, 4, 8, 'gwapo', 1, '2025-10-29 02:58:09', 0, 0),
(500, 8, 4, 'Thank you', 1, '2025-10-29 02:58:32', 0, 0),
(501, 4, 8, 'gwapo ka', 1, '2025-10-29 04:24:10', 0, 0),
(502, 8, 4, 'qpal', 1, '2025-10-29 04:30:04', 0, 0),
(503, 4, 8, 'hi', 1, '2025-10-29 04:30:28', 0, 0),
(504, 4, 8, 'Items: Battery\nBrand: Heavy\nSKU: BT-006\nQuantity: 10\nUnit Price: ₱580.00\nTotal Price: ₱5,800.00\nDelivery Date: 2025-10-31\nShipped: Oct 29, 2025\nETA: Nov 01, 2025', 1, '2025-10-29 05:03:34', 0, 0),
(505, 8, 4, 'Delivery Accepted.', 1, '2025-10-29 05:03:55', 0, 0),
(506, 8, 4, 'hi', 1, '2025-10-29 05:09:11', 0, 0),
(507, 4, 8, 'Items: Battery\nBrand: Heavy\nSKU: BT-006\nQuantity: 50\nUnit Price: ₱580.00\nTotal Price: ₱29,000.00\nDelivery Date: 2025-11-01\nShipped: Oct 29, 2025\nETA: Nov 01, 2025', 1, '2025-10-29 06:57:54', 0, 0),
(508, 8, 4, 'Delivery rejected. Reason: Sorry misunderstanding', 1, '2025-10-29 06:58:28', 0, 0),
(509, 8, 4, 'Delivery rejected. Reason: Sorry misunderstanding', 1, '2025-10-29 06:59:35', 0, 0),
(510, 8, 4, 'HI', 1, '2025-10-29 08:15:18', 0, 0),
(511, 8, 4, 'hi', 1, '2025-11-03 06:32:13', 0, 0),
(512, 4, 8, 'gwapo ko', 1, '2025-11-03 06:32:44', 0, 0),
(513, 4, 8, 'gwapo ko', 1, '2025-11-03 07:12:52', 0, 0),
(514, 4, 8, 'sddsdsd', 1, '2025-11-03 07:31:25', 0, 0),
(515, 8, 4, 'hisads', 1, '2025-11-03 07:34:22', 0, 0),
(516, 8, 4, 'hi', 1, '2025-11-03 07:46:55', 0, 0),
(517, 4, 8, 'HI', 1, '2025-11-06 04:38:28', 0, 0),
(518, 8, 4, 'hi', 1, '2025-11-06 04:41:50', 0, 0),
(519, 4, 8, 'hi', 1, '2025-11-06 05:14:08', 0, 0),
(520, 8, 4, 'gwapo', 1, '2025-11-06 05:14:39', 0, 0),
(521, 8, 4, 'SDSD', 1, '2025-11-06 10:32:44', 1, 1),
(522, 4, 8, 'Hi', 1, '2025-11-06 11:46:44', 0, 0),
(523, 4, 8, 'hi', 1, '2025-11-06 12:36:12', 0, 0),
(524, 8, 4, 'sd', 1, '2025-11-06 12:46:16', 0, 0),
(525, 8, 4, 'Hello Merq,\r\n\r\nI would like to request the following items:\r\n\r\nItem: Battery\r\nBrand: Heavy\r\nSKU: BT-006\r\nQuantity: 50\r\n\r\nPlease let me know if you can fulfill this request.\r\n\r\nThank you.', 1, '2025-11-06 12:47:36', 0, 0),
(526, 4, 8, 'Items: Battery\nBrand: Heavy\nSKU: BT-006\nQuantity: 50\nUnit Price: ₱580.00\nTotal Price: ₱29,000.00\nDelivery Date: 2025-11-10\nShipped: Nov 06, 2025\nETA: Nov 09, 2025', 1, '2025-11-06 12:48:05', 0, 0),
(527, 8, 4, 'Delivery Accepted.', 1, '2025-11-06 12:48:25', 0, 0),
(528, 8, 4, 'Delivery received. 30 Battery (SKU: BT-006) added to inventory.', 1, '2025-11-06 12:55:11', 0, 0),
(529, 4, 8, 'hi', 1, '2025-11-07 04:43:33', 0, 0),
(530, 8, 4, 'helo', 1, '2025-11-07 04:45:15', 0, 0),
(531, 8, 4, 'hiiiii', 1, '2025-11-07 04:47:26', 0, 0),
(532, 4, 8, 'heellooo', 1, '2025-11-07 04:47:44', 0, 0),
(533, 4, 8, 'HI', 1, '2025-11-07 05:24:59', 0, 0),
(534, 8, 4, 'HI', 1, '2025-11-07 05:25:27', 0, 0),
(535, 4, 8, 'HI', 1, '2025-11-12 02:44:13', 0, 0),
(536, 8, 4, 'Delivery received. 10 Battery (SKU: BT-006) added to inventory.', 1, '2025-11-12 03:07:54', 0, 0),
(537, 4, 8, 'sAS', 1, '2025-11-12 06:19:53', 0, 0),
(538, 8, 4, 'Delivery received. 50 Battery (SKU: BT-006) added to inventory.', 1, '2025-11-12 08:28:20', 0, 0),
(539, 8, 4, 'hi pa order', 1, '2025-11-12 08:41:17', 0, 0),
(540, 4, 8, 'Ano?', 1, '2025-11-12 08:41:42', 0, 0),
(541, 8, 4, 'Hello SZUKI,\r\n\r\nI would like to request the following items:\r\n\r\nItem: Battery\r\nBrand: Heavy\r\nSKU: BT-006\r\nQuantity: 50\r\n\r\nPlease let me know if you can fulfill this request.\r\n\r\nThank you.', 1, '2025-11-12 08:44:49', 0, 0),
(542, 4, 8, 'Items: Battery\nBrand: Heavy\nSKU: BT-006\nQuantity: 50\nUnit Price: ₱580.00\nTotal Price: ₱29,000.00\nDelivery Date: 2025-11-15\nShipped: Nov 12, 2025\nETA: Nov 15, 2025', 1, '2025-11-12 08:46:20', 0, 0),
(543, 8, 4, 'Delivery Accepted.', 0, '2025-11-12 08:46:31', 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `monthly_order_summary`
--

CREATE TABLE `monthly_order_summary` (
  `id` int(11) NOT NULL,
  `item_id` int(11) NOT NULL,
  `supplier_id` int(11) NOT NULL,
  `month` int(11) NOT NULL,
  `year` int(11) NOT NULL,
  `total_quantity` int(11) NOT NULL DEFAULT 0,
  `order_count` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `monthly_order_summary`
--

INSERT INTO `monthly_order_summary` (`id`, `item_id`, `supplier_id`, `month`, `year`, `total_quantity`, `order_count`) VALUES
(1, 1, 2, 4, 2025, 63, 6),
(2, 2, 2, 4, 2025, 30, 1),
(3, 3, 2, 4, 2025, 170, 15),
(4, 5, 2, 4, 2025, 75, 4),
(5, 6, 2, 4, 2025, 25, 1),
(6, 7, 2, 4, 2025, 60, 3),
(7, 12, 2, 5, 2025, 15, 1),
(8, 13, 2, 4, 2025, 20, 1),
(20, 2, 2, 5, 2025, 250, 4),
(23, 13, 2, 5, 2025, 30, 1),
(24, 6, 2, 5, 2025, 60, 2),
(27, 15, 2, 9, 2025, 30, 1),
(28, 5, 2, 9, 2025, 30, 1),
(29, 2, 2, 9, 2025, 30, 1),
(30, 7, 2, 9, 2025, 40, 3),
(31, 1, 2, 9, 2025, 55, 2),
(34, 4, 2, 9, 2025, 31, 2),
(35, 6, 2, 9, 2025, 35, 1),
(38, 4, 2, 10, 2025, 109, 17),
(45, 7, 2, 10, 2025, 45, 9),
(47, 6, 2, 10, 2025, 110, 6),
(59, 1, 2, 10, 2025, 20, 4),
(74, 6, 2, 11, 2025, 100, 2);

-- --------------------------------------------------------

--
-- Table structure for table `notification_logs`
--

CREATE TABLE `notification_logs` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `notification_type` enum('message','delivery','stock','system') NOT NULL,
  `message` varchar(255) NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `notification_logs`
--

INSERT INTO `notification_logs` (`id`, `user_id`, `notification_type`, `message`, `is_read`, `created_at`) VALUES
(205, 4, 'message', 'New message from admin', 1, '2025-05-05 06:03:02'),
(207, 4, 'delivery', 'Delivery #47 accepted', 1, '2025-05-05 06:05:40'),
(208, 4, 'delivery', 'Delivery #47 has been received', 1, '2025-05-05 06:06:02'),
(231, 4, 'message', 'New message from admin', 1, '2025-05-07 06:24:03'),
(233, 4, 'message', 'New message from admin', 1, '2025-05-07 06:25:16'),
(234, 4, 'delivery', 'Delivery #54 accepted', 1, '2025-05-07 06:25:43'),
(236, 4, 'delivery', 'Delivery #54 has been received', 1, '2025-05-07 06:26:27'),
(237, 4, 'delivery', 'Delivery #55 accepted', 1, '2025-05-07 06:27:05'),
(238, 4, 'delivery', 'Delivery #55 has been received', 1, '2025-05-07 06:31:56'),
(257, 4, 'message', 'New message from admin', 1, '2025-05-09 10:15:09'),
(259, 4, 'message', 'New message from admin', 1, '2025-05-09 10:17:34'),
(260, 4, 'delivery', 'Delivery #56 accepted', 1, '2025-05-09 10:17:45'),
(261, 4, 'delivery', 'Delivery #56 has been received', 1, '2025-05-09 10:19:07'),
(263, 4, 'message', 'New message from admin', 1, '2025-05-14 17:17:30'),
(265, 4, 'message', 'New message from admin', 1, '2025-05-14 17:18:05'),
(267, 4, 'message', 'New message from admin', 1, '2025-05-14 17:18:52'),
(268, 4, 'delivery', 'Delivery #57 accepted', 1, '2025-05-14 17:18:57'),
(269, 4, 'delivery', 'Delivery #57 has been received', 1, '2025-05-14 17:19:06'),
(276, 4, 'message', 'New message from admin', 1, '2025-05-19 17:53:46'),
(278, 4, 'message', 'New message from admin', 1, '2025-05-19 17:54:49'),
(279, 4, 'message', 'New message from admin', 1, '2025-05-19 17:55:49'),
(280, 4, 'message', 'New message from admin', 1, '2025-05-19 17:56:26'),
(281, 4, 'delivery', 'Delivery #58 accepted', 1, '2025-05-19 17:56:40'),
(283, 4, 'delivery', 'Delivery #59 accepted', 1, '2025-05-19 17:58:25'),
(284, 4, 'delivery', 'Delivery rejected: Wrong Quantity', 1, '2025-05-19 18:01:08'),
(285, 4, 'delivery', 'Delivery #58 has been received', 1, '2025-05-19 18:01:51'),
(286, 4, 'message', 'New message from admin', 1, '2025-05-20 01:40:57'),
(288, 4, 'message', 'New message from admin', 1, '2025-05-20 02:51:35'),
(290, 4, 'message', 'New message from admin', 1, '2025-05-20 02:53:34'),
(291, 4, 'delivery', 'Delivery #60 accepted', 1, '2025-05-20 02:54:21'),
(292, 4, 'delivery', 'Delivery #60 has been received', 1, '2025-05-20 02:54:40'),
(300, 4, 'delivery', 'Delivery #59 has been received', 1, '2025-09-04 10:15:19'),
(301, 4, 'message', 'New message from supplier', 1, '2025-09-04 10:18:25'),
(302, 4, 'message', 'New message from supplier', 1, '2025-09-04 10:18:39'),
(304, 4, 'delivery', 'Delivery #61 accepted', 1, '2025-09-04 10:21:40'),
(305, 4, 'delivery', 'Delivery #61 has been received', 1, '2025-09-04 10:22:03'),
(306, 4, 'message', 'New message from Nazreen', 1, '2025-09-07 15:18:10'),
(308, 4, 'message', 'New message from Nazreen', 1, '2025-09-07 15:19:53'),
(310, 4, 'message', 'New message from Nazreen', 1, '2025-09-07 15:56:22'),
(311, 4, 'message', 'New message from Nazreen', 1, '2025-09-07 15:56:52'),
(312, 4, 'message', 'New message from Nazreen', 1, '2025-09-07 16:00:32'),
(313, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 00:54:01'),
(315, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 00:55:22'),
(316, 4, 'delivery', 'Delivery #62 accepted', 1, '2025-09-12 00:55:46'),
(317, 4, 'delivery', 'Delivery #62 has been received', 1, '2025-09-12 00:56:19'),
(324, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:33:32'),
(326, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:34:03'),
(327, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:34:34'),
(328, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:38:31'),
(329, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:38:43'),
(330, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:38:45'),
(331, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:40:44'),
(332, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:40:59'),
(334, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:41:56'),
(335, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:42:09'),
(337, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:42:30'),
(340, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:47:21'),
(341, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:47:53'),
(343, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:48:39'),
(345, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 17:49:02'),
(355, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 18:00:05'),
(357, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 18:01:04'),
(358, 4, 'delivery', 'Delivery #63 accepted', 1, '2025-09-12 18:01:15'),
(359, 4, 'delivery', 'Delivery #63 has been received', 1, '2025-09-12 18:01:21'),
(363, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 19:24:15'),
(365, 4, 'message', 'New message from Nazreen', 1, '2025-09-12 19:25:14'),
(366, 4, 'delivery', 'Delivery #64 accepted', 1, '2025-09-12 19:25:26'),
(367, 4, 'delivery', 'Delivery #64 has been received', 1, '2025-09-12 19:25:28'),
(368, 4, 'message', 'New message from Nazreen', 1, '2025-09-13 10:32:33'),
(370, 4, 'message', 'New message from Nazreen', 1, '2025-09-13 15:53:48'),
(372, 4, 'delivery', 'Delivery #65 accepted', 1, '2025-09-13 15:55:03'),
(376, 4, 'delivery', 'Delivery #65 has been received', 1, '2025-09-13 18:57:13'),
(381, 4, 'message', 'New message from Nazreen', 1, '2025-09-19 16:48:33'),
(384, 4, 'delivery', 'Delivery #66 accepted', 1, '2025-09-19 17:14:29'),
(385, 4, 'delivery', 'Delivery #66 has been received', 1, '2025-09-19 17:14:37'),
(387, 4, 'delivery', 'Delivery #67 accepted', 1, '2025-09-19 17:21:07'),
(388, 4, 'delivery', 'Delivery #67 has been received', 1, '2025-09-19 17:21:24'),
(390, 4, 'delivery', 'Delivery #68 accepted', 1, '2025-09-19 17:29:28'),
(391, 4, 'delivery', 'Delivery #68 has been received', 1, '2025-09-19 17:30:28'),
(393, 4, 'delivery', 'Delivery rejected: all done', 1, '2025-09-19 17:31:22'),
(395, 4, 'delivery', 'Delivery rejected: all done', 1, '2025-09-19 17:31:45'),
(396, 4, 'delivery', 'Delivery rejected: not accepted', 1, '2025-09-19 17:31:53'),
(397, 4, 'delivery', 'Delivery rejected: not accepted', 1, '2025-09-19 17:32:10'),
(398, 4, 'message', 'New message from Nazreen', 1, '2025-09-20 12:46:35'),
(400, 4, 'message', 'New message from Nazreen', 1, '2025-09-20 12:47:50'),
(401, 4, 'delivery', 'Delivery #69 accepted', 1, '2025-09-20 12:48:15'),
(402, 4, 'delivery', 'Delivery #69 has been received', 1, '2025-09-20 12:51:09'),
(404, 4, 'delivery', 'Delivery #70 accepted', 1, '2025-09-20 12:55:59'),
(405, 4, 'delivery', 'Delivery #70 has been received', 1, '2025-09-20 12:56:08'),
(406, 4, 'delivery', 'Delivery #70 has been received', 1, '2025-09-20 13:00:45'),
(407, 4, 'delivery', 'Delivery #70 has been received', 1, '2025-09-20 13:01:58'),
(408, 4, 'delivery', 'Delivery #70 has been received', 1, '2025-09-20 13:02:00'),
(409, 4, 'delivery', 'Delivery #70 has been received', 1, '2025-09-20 13:02:16'),
(410, 4, 'delivery', 'Delivery #70 has been received', 1, '2025-09-20 13:02:58'),
(412, 4, 'delivery', 'Delivery #71 accepted', 1, '2025-09-20 13:06:28'),
(413, 4, 'delivery', 'Delivery #71 has been received', 1, '2025-09-20 13:06:32'),
(414, 4, 'delivery', 'Delivery #71 has been received', 1, '2025-09-20 13:08:59'),
(415, 4, 'delivery', 'Delivery #71 has been received', 1, '2025-09-20 13:09:00'),
(416, 4, 'delivery', 'Delivery #71 has been received', 1, '2025-09-20 13:09:04'),
(417, 4, 'delivery', 'Delivery #71 has been received', 1, '2025-09-20 13:09:04'),
(418, 4, 'delivery', 'Delivery #71 has been received', 1, '2025-09-20 13:09:28'),
(419, 4, 'delivery', 'Delivery #71 has been received', 1, '2025-09-20 13:09:39'),
(421, 4, 'delivery', 'Delivery #72 accepted', 1, '2025-10-09 06:44:20'),
(422, 4, 'delivery', 'Delivery #72 has been received', 1, '2025-10-09 06:45:04'),
(424, 4, 'delivery', 'Delivery #73 accepted', 1, '2025-10-13 05:44:18'),
(426, 4, 'delivery', 'Delivery #74 accepted', 1, '2025-10-13 06:46:07'),
(428, 4, 'delivery', 'Delivery #75 accepted', 1, '2025-10-13 07:21:26'),
(430, 4, 'delivery', 'Delivery #76 accepted', 1, '2025-10-13 07:45:30'),
(432, 4, 'delivery', 'Delivery #77 accepted', 1, '2025-10-13 12:45:42'),
(435, 4, 'delivery', 'Delivery #78 accepted', 1, '2025-10-13 13:16:50'),
(436, 4, 'delivery', 'Delivery #79 accepted', 1, '2025-10-13 13:16:53'),
(438, 4, 'delivery', 'Delivery #80 accepted', 1, '2025-10-13 14:05:29'),
(439, 4, 'delivery', 'Delivery #80 has been received', 1, '2025-10-13 14:09:37'),
(441, 4, 'delivery', 'Delivery #81 accepted', 1, '2025-10-13 14:19:39'),
(443, 4, 'delivery', 'Delivery #82 accepted', 1, '2025-10-13 14:22:15'),
(444, 4, 'delivery', 'Delivery #82 has been received', 1, '2025-10-13 14:22:19'),
(445, 4, 'delivery', 'Delivery #82 has been received', 1, '2025-10-13 14:34:56'),
(446, 4, 'delivery', 'Delivery #78 has been received', 1, '2025-10-13 14:35:59'),
(448, 4, 'delivery', 'Delivery #83 accepted', 1, '2025-10-13 14:36:46'),
(450, 4, 'delivery', 'Delivery #84 accepted', 1, '2025-10-14 12:45:04'),
(452, 4, 'delivery', 'Delivery #85 accepted', 1, '2025-10-14 13:05:05'),
(453, 4, 'delivery', 'Delivery #85 has been received', 1, '2025-10-14 13:16:42'),
(454, 4, 'delivery', 'Delivery #84 has been received', 1, '2025-10-14 13:38:58'),
(455, 4, 'delivery', 'Delivery #83 has been received', 1, '2025-10-14 13:45:17'),
(457, 4, 'delivery', 'Delivery #86 accepted', 1, '2025-10-14 13:47:27'),
(461, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 13:56:30'),
(465, 4, 'delivery', 'Delivery #87 accepted', 1, '2025-10-14 14:02:08'),
(469, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:03:07'),
(472, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:03:42'),
(474, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:03:47'),
(475, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:03:48'),
(476, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:03:48'),
(478, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:05:20'),
(482, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:08:21'),
(483, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:08:30'),
(484, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:08:30'),
(485, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:08:36'),
(486, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:08:39'),
(489, 4, 'delivery', 'Delivery #88 accepted', 1, '2025-10-14 14:12:04'),
(490, 4, 'delivery', 'Delivery #89 accepted', 1, '2025-10-14 14:12:20'),
(492, 4, 'delivery', 'Delivery #90 accepted', 1, '2025-10-14 14:12:36'),
(494, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:13:01'),
(495, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:17:58'),
(496, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:20:36'),
(497, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:20:37'),
(499, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:22:20'),
(501, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:24:42'),
(503, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:25:08'),
(505, 4, 'delivery', 'Delivery #91 accepted', 1, '2025-10-14 14:26:27'),
(507, 4, 'delivery', 'Delivery #92 accepted', 1, '2025-10-14 14:29:18'),
(511, 4, 'delivery', 'Delivery #93 accepted', 1, '2025-10-14 14:36:23'),
(513, 4, 'delivery', 'Delivery #94 accepted', 1, '2025-10-14 14:38:48'),
(516, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:39:22'),
(517, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:39:23'),
(521, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:40:05'),
(523, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:46:59'),
(526, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:47:41'),
(527, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 14:47:42'),
(529, 4, 'delivery', 'Delivery #95 accepted', 1, '2025-10-14 14:49:38'),
(531, 4, 'delivery', 'Delivery #96 accepted', 1, '2025-10-14 14:51:23'),
(533, 4, 'delivery', 'Delivery #97 accepted', 1, '2025-10-14 14:55:24'),
(537, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 15:00:17'),
(539, 4, 'delivery', 'Delivery #98 accepted', 1, '2025-10-14 15:00:50'),
(541, 4, 'delivery', 'A delivery has been received', 1, '2025-10-14 15:03:18'),
(543, 4, 'delivery', 'Delivery #99 accepted', 1, '2025-10-14 15:05:04'),
(560, 4, 'delivery', 'A delivery has been received', 1, '2025-10-19 11:39:55'),
(565, 4, 'delivery', 'Delivery #100 accepted', 1, '2025-10-19 13:06:15'),
(567, 4, 'delivery', 'Delivery Accepted.', 1, '2025-10-19 13:09:36'),
(570, 4, 'delivery', 'A delivery has been received', 1, '2025-10-19 13:11:38'),
(571, 4, 'delivery', 'A delivery has been received', 1, '2025-10-19 13:11:43'),
(572, 4, 'delivery', 'A delivery has been received', 1, '2025-10-19 13:11:44'),
(575, 4, 'delivery', 'A delivery has been received', 1, '2025-10-19 13:14:04'),
(576, 4, 'message', 'New message from Nazreen', 1, '2025-10-19 13:14:45'),
(579, 4, 'delivery', 'Delivery Accepted.', 1, '2025-10-19 13:36:36'),
(582, 4, 'delivery', 'A delivery has been received', 1, '2025-10-19 13:38:26'),
(584, 4, 'delivery', 'Delivery Accepted.', 1, '2025-10-20 00:47:29'),
(602, 4, 'message', 'New message from Nazreen', 1, '2025-10-21 10:23:52'),
(604, 4, 'message', 'New message from Nazreen', 1, '2025-10-21 10:27:51'),
(605, 4, 'message', 'New message from Nazreen', 1, '2025-10-21 10:27:55'),
(612, 4, 'delivery', 'A delivery has been received', 1, '2025-10-21 10:36:37'),
(613, 4, 'message', 'New message from Nazreen', 1, '2025-10-22 05:39:52'),
(615, 4, 'message', 'New message from Nazreen', 1, '2025-10-22 05:40:48'),
(616, 4, 'delivery', 'Delivery Accepted.', 1, '2025-10-22 05:40:53'),
(620, 4, 'delivery', 'A delivery has been received', 1, '2025-10-22 05:42:35'),
(629, 4, 'delivery', 'Delivery Accepted.', 0, '2025-10-27 18:05:31'),
(630, 4, 'delivery', 'Delivery Accepted.', 0, '2025-10-27 18:05:38'),
(641, 8, 'delivery', 'Merq updated a delivery status to Order Placed', 1, '2025-10-28 17:48:52'),
(642, 8, 'delivery', 'Merq updated a delivery status to Out for Delivery', 1, '2025-10-28 17:48:58'),
(643, 8, 'delivery', 'Merq updated a delivery status to Preparing', 1, '2025-10-28 17:49:15'),
(644, 8, 'delivery', 'Merq updated a delivery status to Delivered', 1, '2025-10-28 17:54:09'),
(645, 4, 'delivery', 'A delivery has been received', 0, '2025-10-28 17:54:21'),
(646, 8, 'stock', 'Out of stock alert: Rear Shock', 1, '2025-10-28 18:05:52'),
(647, 8, 'stock', 'Out of stock alert: Brake Disc', 1, '2025-10-28 18:06:15'),
(648, 4, 'message', 'New message from Nazreen', 0, '2025-10-28 18:08:36'),
(649, 8, 'message', 'New message from supplier', 1, '2025-10-28 18:08:51'),
(650, 8, 'message', 'New message from Alde', 1, '2025-10-28 18:10:06'),
(651, 4, 'message', 'New message from Nazreen', 0, '2025-10-28 18:51:49'),
(652, 8, 'delivery', 'Merq updated a delivery status to Out for Delivery', 1, '2025-10-28 19:23:39'),
(653, 8, 'delivery', 'Merq updated a delivery status to Delivered', 1, '2025-10-28 19:24:09'),
(654, 8, 'delivery', 'Merq updated a delivery status to Order Placed', 1, '2025-10-28 19:24:24'),
(655, 8, 'delivery', 'Merq updated a delivery status to Order Placed', 1, '2025-10-28 19:24:48'),
(656, 8, 'message', 'New message from supplier', 1, '2025-10-29 02:58:09'),
(657, 4, 'message', 'New message from Nazreen', 0, '2025-10-29 02:58:32'),
(658, 8, 'message', 'New message from supplier', 1, '2025-10-29 04:24:10'),
(659, 4, 'message', 'New message from Nazreen', 0, '2025-10-29 04:30:04'),
(660, 8, 'message', 'New message from supplier', 1, '2025-10-29 04:30:28'),
(661, 8, 'delivery', 'Merq updated a delivery status to Preparing', 1, '2025-10-29 04:42:02'),
(662, 8, 'delivery', 'Merq updated a delivery status to Preparing', 1, '2025-10-29 04:42:26'),
(663, 8, 'delivery', 'Merq updated a delivery status to Preparing', 1, '2025-10-29 04:42:50'),
(664, 8, 'delivery', 'Merq updated a delivery status to Preparing', 1, '2025-10-29 04:45:03'),
(665, 8, 'delivery', 'Merq updated a delivery status to Preparing', 1, '2025-10-29 04:47:26'),
(666, 8, 'delivery', 'New delivery notification: 10 Battery - ₱5,800.00', 1, '2025-10-29 05:03:34'),
(667, 4, 'delivery', 'Delivery Accepted.', 0, '2025-10-29 05:03:55'),
(668, 8, 'delivery', 'Merq updated a delivery status to Preparing', 1, '2025-10-29 05:04:28'),
(669, 4, 'message', 'New message from Nazreen', 0, '2025-10-29 05:09:11'),
(670, 8, 'delivery', 'New delivery notification: 50 Battery - ₱29,000.00', 1, '2025-10-29 06:57:54'),
(671, 4, 'delivery', 'Delivery rejected: Sorry misunderstanding', 0, '2025-10-29 06:58:28'),
(672, 4, 'delivery', 'Delivery rejected: Sorry misunderstanding', 0, '2025-10-29 06:59:35'),
(673, 4, 'message', 'New message from Nazreen', 0, '2025-10-29 08:15:18'),
(674, 4, 'message', 'New message from Nazreen', 0, '2025-11-03 06:32:13'),
(675, 8, 'message', 'New message from supplier', 1, '2025-11-03 06:32:44'),
(676, 8, 'message', 'New message from supplier', 1, '2025-11-03 07:12:52'),
(677, 8, 'delivery', 'Merq updated a delivery status to Out for Delivery', 1, '2025-11-03 07:16:11'),
(678, 8, 'delivery', 'Merq updated a delivery status to Out for Delivery', 1, '2025-11-03 07:31:14'),
(679, 8, 'message', 'New message from supplier', 1, '2025-11-03 07:31:25'),
(680, 4, 'message', 'New message from Nazreen', 0, '2025-11-03 07:34:22'),
(681, 4, 'message', 'New message from Nazreen', 0, '2025-11-03 07:46:55'),
(682, 8, 'message', 'New message from supplier', 1, '2025-11-06 04:38:28'),
(683, 4, 'message', 'New message from Nazreen', 0, '2025-11-06 04:41:50'),
(684, 8, 'message', 'New message from supplier', 1, '2025-11-06 05:14:08'),
(685, 4, 'message', 'New message from Nazreen', 0, '2025-11-06 05:14:39'),
(686, 8, 'delivery', 'Merq updated a delivery status to Preparing', 1, '2025-11-06 05:15:04'),
(687, 8, 'delivery', 'Merq updated a delivery status to Preparing', 1, '2025-11-06 05:16:38'),
(688, 4, 'message', 'New message from Nazreen', 0, '2025-11-06 10:32:44'),
(689, 8, 'message', 'New message from supplier', 1, '2025-11-06 11:46:44'),
(690, 8, 'message', 'New message from supplier', 1, '2025-11-06 12:36:12'),
(691, 4, 'message', 'New message from Nazreen', 0, '2025-11-06 12:46:16'),
(692, 4, 'message', 'New message from Nazreen', 0, '2025-11-06 12:47:36'),
(693, 8, 'delivery', 'New delivery notification: 50 Battery - ₱29,000.00', 1, '2025-11-06 12:48:05'),
(694, 4, 'delivery', 'Delivery Accepted.', 0, '2025-11-06 12:48:25'),
(695, 8, 'delivery', 'Merq updated a delivery status to Preparing', 1, '2025-11-06 12:48:51'),
(696, 8, 'delivery', 'Merq updated a delivery status to Delivered', 1, '2025-11-06 12:54:49'),
(697, 4, 'delivery', 'A delivery has been received', 0, '2025-11-06 12:55:11'),
(698, 8, 'stock', 'Low stock alert: Brake Disc (5 remaining)', 1, '2025-11-06 13:03:30'),
(699, 8, 'stock', 'Out of stock alert: Brake Disc', 1, '2025-11-06 13:35:04'),
(700, 8, 'stock', 'Low stock alert: Brake Disc (5 remaining)', 1, '2025-11-07 04:43:03'),
(701, 8, 'message', 'New message from supplier', 1, '2025-11-07 04:43:33'),
(702, 4, 'message', 'New message from Nazreen', 0, '2025-11-07 04:45:15'),
(703, 4, 'message', 'New message from Nazreen', 0, '2025-11-07 04:47:26'),
(704, 8, 'message', 'New message from supplier', 1, '2025-11-07 04:47:44'),
(705, 8, 'message', 'New message from supplier', 1, '2025-11-07 05:24:59'),
(706, 4, 'message', 'New message from Nazreen', 0, '2025-11-07 05:25:27'),
(707, 8, 'message', 'New message from Admin', 1, '2025-11-12 02:44:13'),
(708, 8, 'delivery', 'SZUKI updated a delivery status to Out for Delivery', 1, '2025-11-12 02:55:05'),
(709, 8, 'delivery', 'SZUKI updated a delivery status to Out for Delivery', 1, '2025-11-12 02:59:37'),
(710, 8, 'delivery', 'SZUKI updated a delivery status to Out for Delivery', 1, '2025-11-12 03:00:58'),
(711, 8, 'delivery', 'SZUKI updated a delivery status to Transport Delivery Received', 1, '2025-11-12 03:01:13'),
(712, 8, 'delivery', 'SZUKI updated a delivery status to Shipped / In Transit', 1, '2025-11-12 03:06:24'),
(713, 8, 'delivery', 'SZUKI updated a delivery status to Shipped / In Transit', 1, '2025-11-12 03:06:48'),
(714, 8, 'delivery', 'SZUKI updated a delivery status to Out for Delivery', 1, '2025-11-12 03:07:08'),
(715, 8, 'delivery', 'SZUKI updated a delivery status to Delivered', 1, '2025-11-12 03:07:31'),
(716, 4, 'delivery', 'A delivery has been received', 0, '2025-11-12 03:07:54'),
(717, 8, 'delivery', 'SZUKI updated a delivery status to Shipped / In Transit', 1, '2025-11-12 03:08:26'),
(718, 8, 'delivery', 'SZUKI updated a delivery status to Shipped / In Transit', 1, '2025-11-12 03:09:36'),
(719, 8, 'delivery', 'SZUKI updated a delivery status to Shipped / In Transit', 1, '2025-11-12 03:10:05'),
(720, 8, 'delivery', 'SZUKI updated a delivery status to Preparing for Shipment', 1, '2025-11-12 03:10:18'),
(721, 8, 'delivery', 'SZUKI updated a delivery status to Preparing for Shipment', 1, '2025-11-12 03:12:02'),
(722, 8, 'delivery', 'SZUKI updated a delivery status to Shipped / In Transit', 1, '2025-11-12 03:12:08'),
(723, 8, 'delivery', 'SZUKI updated a delivery status to Shipped / In Transit', 1, '2025-11-12 03:13:27'),
(724, 8, 'delivery', 'SZUKI updated a delivery status to Shipped / In Transit', 1, '2025-11-12 03:13:32'),
(725, 8, 'delivery', 'SZUKI updated a delivery status to Out for Delivery', 1, '2025-11-12 03:13:37'),
(726, 8, 'delivery', 'SZUKI updated a delivery status to Shipped / In Transit', 1, '2025-11-12 03:13:53'),
(727, 8, 'delivery', 'SZUKI updated a delivery status to Shipped / In Transit', 1, '2025-11-12 03:14:37'),
(728, 8, 'message', 'New message from SZUKI', 1, '2025-11-12 06:19:53'),
(729, 8, 'delivery', 'SZUKI updated a delivery status to Delivered', 1, '2025-11-12 08:27:17'),
(730, 4, 'delivery', 'A delivery has been received', 0, '2025-11-12 08:28:20'),
(731, 4, 'message', 'New message from Nazreen', 0, '2025-11-12 08:41:17'),
(732, 8, 'message', 'New message from SZUKI', 1, '2025-11-12 08:41:42'),
(733, 4, 'message', 'New message from Nazreen', 0, '2025-11-12 08:44:49'),
(734, 8, 'delivery', 'New delivery notification: 50 Battery - ₱29,000.00', 1, '2025-11-12 08:46:20'),
(735, 4, 'delivery', 'Delivery Accepted.', 0, '2025-11-12 08:46:31');

-- --------------------------------------------------------

--
-- Table structure for table `order_reports`
--

CREATE TABLE `order_reports` (
  `id` int(11) NOT NULL,
  `delivery_id` int(11) NOT NULL,
  `supplier_id` int(11) NOT NULL,
  `item_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `order_date` timestamp NOT NULL DEFAULT current_timestamp(),
  `received_date` datetime DEFAULT NULL,
  `status` enum('ordered','received') NOT NULL DEFAULT 'ordered'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `order_reports`
--

INSERT INTO `order_reports` (`id`, `delivery_id`, `supplier_id`, `item_id`, `quantity`, `order_date`, `received_date`, `status`) VALUES
(113, 99, 2, 4, 5, '2025-10-14 15:05:04', '2025-10-19 19:39:55', 'received'),
(114, 100, 2, 4, 20, '2025-10-19 13:06:15', '2025-10-19 21:11:38', 'received'),
(115, 101, 2, 7, 6, '2025-10-19 13:09:36', '2025-10-19 21:14:04', 'received'),
(116, 102, 2, 4, 10, '2025-10-19 13:36:36', '2025-10-19 21:38:26', 'received'),
(117, 103, 2, 4, 5, '2025-10-20 00:47:29', '2025-10-21 18:36:37', 'received'),
(118, 104, 2, 6, 30, '2025-10-22 05:40:53', '2025-10-22 13:42:35', 'received'),
(119, 105, 2, 6, 30, '2025-10-27 18:05:31', '2025-11-12 16:28:20', 'received'),
(120, 106, 2, 6, 30, '2025-10-27 18:05:38', '2025-10-29 01:54:21', 'received'),
(121, 107, 2, 6, 10, '2025-10-29 05:03:55', '2025-11-12 11:07:54', 'received'),
(122, 108, 2, 6, 50, '2025-11-06 12:48:25', '2025-11-06 20:55:11', 'received'),
(123, 109, 2, 6, 50, '2025-11-12 08:46:31', NULL, 'ordered');

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `token` varchar(255) NOT NULL,
  `expires_at` datetime NOT NULL,
  `used` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `password_reset_tokens`
--

INSERT INTO `password_reset_tokens` (`id`, `user_id`, `token`, `expires_at`, `used`, `created_at`) VALUES
(9, 14, '24f986b5c5fe31ab6f50673ce5e748261e34b2c1def8eecc88e27ef91a104b12', '2025-11-12 09:14:00', 0, '2025-11-12 07:14:00'),
(13, 15, 'a159b03c05827f71b471084b78fad03e9366c4003695acaca7fb0127e4c18083', '2025-11-12 09:23:42', 0, '2025-11-12 07:23:42');

-- --------------------------------------------------------

--
-- Table structure for table `stock_alerts`
--

CREATE TABLE `stock_alerts` (
  `id` int(11) NOT NULL,
  `item_id` int(11) NOT NULL,
  `alert_type` enum('low_stock','out_of_stock') NOT NULL,
  `is_resolved` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `resolved_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `stock_alerts`
--

INSERT INTO `stock_alerts` (`id`, `item_id`, `alert_type`, `is_resolved`, `created_at`, `resolved_at`) VALUES
(1, 6, 'low_stock', 1, '2025-04-26 13:33:52', '2025-04-30 16:03:15'),
(2, 7, 'low_stock', 1, '2025-04-26 13:47:34', '2025-04-30 16:45:41'),
(3, 1, 'low_stock', 1, '2025-04-26 13:47:41', '2025-04-30 18:10:37'),
(4, 2, 'out_of_stock', 1, '2025-04-26 13:47:54', '2025-04-26 21:50:40'),
(5, 3, 'low_stock', 1, '2025-04-29 06:19:21', '2025-04-29 14:40:37'),
(6, 2, 'low_stock', 1, '2025-05-05 12:45:16', '2025-05-05 20:54:58'),
(7, 2, 'out_of_stock', 1, '2025-05-05 12:45:56', '2025-05-05 20:54:58'),
(8, 2, 'low_stock', 1, '2025-05-05 13:04:09', '2025-05-07 14:26:27'),
(9, 6, 'low_stock', 1, '2025-05-09 08:59:42', '2025-05-09 16:59:58'),
(10, 6, 'low_stock', 1, '2025-05-09 09:00:13', '2025-05-20 02:01:51'),
(11, 5, 'out_of_stock', 1, '2025-05-09 09:00:24', '2025-09-12 08:56:19'),
(12, 2, 'low_stock', 1, '2025-05-09 09:00:34', '2025-05-09 18:19:06'),
(13, 13, 'low_stock', 1, '2025-05-09 09:01:10', '2025-05-15 01:19:06'),
(14, 7, 'low_stock', 1, '2025-05-09 09:01:17', '2025-09-13 03:25:28'),
(15, 2, 'out_of_stock', 1, '2025-05-19 17:48:31', '2025-05-20 10:54:40'),
(16, 10, 'out_of_stock', 0, '2025-05-19 17:51:45', NULL),
(17, 4, 'low_stock', 1, '2025-09-12 17:56:40', '2025-09-20 01:30:28'),
(18, 2, 'low_stock', 1, '2025-09-12 17:58:15', '2025-09-13 02:01:21'),
(19, 1, 'low_stock', 1, '2025-09-12 17:58:54', '2025-09-14 02:57:13'),
(20, 7, 'out_of_stock', 1, '2025-09-12 18:54:53', '2025-09-13 03:25:28'),
(21, 6, 'low_stock', 1, '2025-09-13 17:40:10', '2025-09-20 20:51:09'),
(22, 1, 'low_stock', 1, '2025-09-13 18:58:47', '2025-09-20 01:21:24'),
(23, 4, 'low_stock', 1, '2025-10-19 11:51:36', '2025-10-19 21:11:38'),
(24, 10, 'low_stock', 0, '2025-10-19 11:51:52', NULL),
(25, 4, 'out_of_stock', 1, '2025-10-19 11:52:44', '2025-10-19 21:11:38'),
(26, 3, 'out_of_stock', 1, '2025-10-21 06:07:02', '2025-10-22 13:43:16'),
(27, 6, 'low_stock', 1, '2025-10-21 10:14:08', '2025-10-22 13:42:35'),
(28, 6, 'out_of_stock', 1, '2025-10-22 05:43:24', '2025-10-29 01:54:21'),
(29, 15, 'low_stock', 1, '2025-10-22 05:53:23', '2025-11-17 22:24:21'),
(30, 10, 'out_of_stock', 0, '2025-10-28 18:05:52', NULL),
(31, 7, 'out_of_stock', 0, '2025-10-28 18:06:15', NULL),
(32, 7, 'low_stock', 0, '2025-11-06 13:03:30', NULL),
(33, 7, 'out_of_stock', 0, '2025-11-06 13:35:04', NULL),
(34, 7, 'low_stock', 0, '2025-11-07 04:43:03', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `suppliers`
--

CREATE TABLE `suppliers` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `company_name` varchar(100) NOT NULL,
  `contact_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `logo` varchar(255) DEFAULT 'image/img.jpg',
  `portal_text` varchar(100) DEFAULT 'Supplier Portal'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `suppliers`
--

INSERT INTO `suppliers` (`id`, `user_id`, `company_name`, `contact_name`, `email`, `phone`, `created_at`, `updated_at`, `logo`, `portal_text`) VALUES
(2, 4, 'SZUKI', 'Alde', 'autoparts@gmail.com', '0999999998', '2025-04-26 12:42:04', '2025-11-12 02:11:18', 'uploads/logos/6901bb7a37d34_1_L2F18aPXoi4omUVL1oMtRQ.jpg', 'SZUKI'),
(4, 10, 'Motolite', 'Charlse Alde', 'alde@gmail.com', '0999999999', '2025-10-22 03:59:08', '2025-10-22 03:59:08', 'image/img.jpg', 'Supplier Portal'),
(10, 14, 'Motorkoto', 'Efraim', 'efraimantolo.chmsu@gmail.com', '0999999999', '2025-10-28 16:23:37', '2025-10-28 16:23:37', 'image/img.jpg', 'Supplier Portal'),
(11, 15, 'gwapa', 'Gwapa', 'alde.charles22@gmail.com', '0999999999', '2025-11-12 07:16:55', '2025-11-12 07:16:55', 'image/img.jpg', 'Supplier Portal');

-- --------------------------------------------------------

--
-- Table structure for table `supplier_inventory`
--

CREATE TABLE `supplier_inventory` (
  `id` int(11) NOT NULL,
  `item_name` varchar(255) NOT NULL,
  `brand` varchar(100) NOT NULL,
  `category` varchar(100) NOT NULL,
  `sku` varchar(100) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `supplier_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `supplier_inventory`
--

INSERT INTO `supplier_inventory` (`id`, `item_name`, `brand`, `category`, `sku`, `quantity`, `price`, `supplier_id`, `created_at`, `updated_at`) VALUES
(9, 'Battery', 'Heavy', 'Electrical', 'BT-006', 150, 580.00, 2, '2025-09-19 16:10:18', '2025-11-12 08:46:20'),
(10, 'Brake Disc', 'Honda', 'Brakes', 'BD-007', 150, 350.00, 2, '2025-09-19 16:13:32', '2025-10-19 13:09:32'),
(11, 'Brake Pads', 'FGGF', 'Brakes', 'BP-001', 95, 290.00, 2, '2025-09-19 17:20:39', '2025-10-14 15:00:39'),
(12, 'Piston Ring', 'Kamikazee', 'Engine', 'PR-004', 60, 275.00, 2, '2025-09-19 17:28:31', '2025-10-20 00:47:22'),
(24, 'Cylinder Head', 'Yamaha', 'Engine', 'ENG-001', 45, 3500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(25, 'Camshaft', 'Honda', 'Engine', 'ENG-002', 38, 4200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(26, 'Crankshaft', 'Kawasaki', 'Engine', 'ENG-003', 22, 5800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(27, 'Connecting Rod', 'Suzuki', 'Engine', 'ENG-004', 55, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(28, 'Valve Set', 'Yamaha', 'Engine', 'ENG-005', 62, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(29, 'Gasket Kit', 'Honda', 'Engine', 'ENG-006', 78, 1500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(30, 'Timing Chain', 'Kawasaki', 'Engine', 'ENG-007', 48, 2400.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(31, 'Water Pump', 'Suzuki', 'Engine', 'ENG-008', 35, 3800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(32, 'Radiator', 'Yamaha', 'Engine', 'ENG-009', 42, 4500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(33, 'Thermostat', 'Honda', 'Engine', 'ENG-010', 68, 850.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(34, 'Spark Plug Set', 'NGK', 'Engine', 'ENG-011', 95, 1200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(35, 'Ignition Coil', 'Denso', 'Engine', 'ENG-012', 52, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(36, 'Fuel Pump', 'Yamaha', 'Engine', 'ENG-013', 33, 5200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(37, 'Carburetor', 'Honda', 'Engine', 'ENG-014', 28, 4800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(38, 'Throttle Body', 'Kawasaki', 'Engine', 'ENG-015', 31, 5500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(39, 'Air Filter', 'K&N', 'Engine', 'ENG-016', 88, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(40, 'Exhaust Manifold', 'Suzuki', 'Engine', 'ENG-017', 25, 4200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(41, 'Turbocharger', 'Yamaha', 'Engine', 'ENG-018', 15, 8500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(42, 'Intercooler', 'Honda', 'Engine', 'ENG-019', 18, 7200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(43, 'ECU Module', 'Kawasaki', 'Engine', 'ENG-020', 22, 6500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(44, 'Engine Mount', 'Suzuki', 'Engine', 'ENG-021', 58, 2200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(45, 'Oil Pump', 'Yamaha', 'Engine', 'ENG-022', 41, 3800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(46, 'Coolant Reservoir', 'Honda', 'Engine', 'ENG-023', 67, 950.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(47, 'Valve Cover', 'Kawasaki', 'Engine', 'ENG-024', 54, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(48, 'Engine Block', 'Suzuki', 'Engine', 'ENG-025', 12, 12000.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(49, 'Brake Caliper', 'Brembo', 'Brakes', 'BRK-001', 32, 4800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(50, 'Brake Master Cylinder', 'Honda', 'Brakes', 'BRK-002', 28, 3500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(51, 'Brake Line', 'Yamaha', 'Brakes', 'BRK-003', 65, 1200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(52, 'Brake Fluid Reservoir', 'Kawasaki', 'Brakes', 'BRK-004', 48, 850.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(53, 'Brake Rotor', 'Suzuki', 'Brakes', 'BRK-005', 38, 4200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(54, 'Brake Shoe', 'Honda', 'Brakes', 'BRK-006', 72, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(55, 'Brake Drum', 'Yamaha', 'Brakes', 'BRK-007', 25, 3800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(56, 'ABS Sensor', 'Kawasaki', 'Brakes', 'BRK-008', 55, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(57, 'Brake Lever', 'Suzuki', 'Brakes', 'BRK-009', 68, 1500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(58, 'Brake Pedal', 'Honda', 'Brakes', 'BRK-010', 42, 2200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(59, 'Brake Pad Set Front', 'Brembo', 'Brakes', 'BRK-011', 88, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(60, 'Brake Pad Set Rear', 'Yamaha', 'Brakes', 'BRK-012', 85, 2500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(61, 'Brake Disc Front', 'Kawasaki', 'Brakes', 'BRK-013', 35, 4500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(62, 'Brake Disc Rear', 'Suzuki', 'Brakes', 'BRK-014', 33, 4200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(63, 'Brake Booster', 'Honda', 'Brakes', 'BRK-015', 150, 5800.00, 2, '2025-11-11 18:50:00', '2025-11-12 02:23:23'),
(64, 'Brake Proportioning Valve', 'Yamaha', 'Brakes', 'BRK-016', 28, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(65, 'Parking Brake Cable', 'Kawasaki', 'Brakes', 'BRK-017', 58, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(66, 'Brake Light Switch', 'Suzuki', 'Brakes', 'BRK-018', 75, 650.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(67, 'Brake Fluid DOT 4', 'Honda', 'Brakes', 'BRK-019', 92, 850.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(68, 'Brake Bleeder Valve', 'Yamaha', 'Brakes', 'BRK-020', 68, 550.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(69, 'Brake Pad Wear Sensor', 'Kawasaki', 'Brakes', 'BRK-021', 48, 2200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(70, 'Brake Caliper Bracket', 'Suzuki', 'Brakes', 'BRK-022', 38, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(71, 'Brake Piston', 'Honda', 'Brakes', 'BRK-023', 55, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(72, 'Brake Dust Shield', 'Yamaha', 'Brakes', 'BRK-024', 72, 950.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(73, 'Brake System Kit', 'Brembo', 'Brakes', 'BRK-025', 15, 8500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(74, 'Clutch Plate', 'Honda', 'Transmission', 'TRN-001', 52, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(75, 'Clutch Disc', 'Yamaha', 'Transmission', 'TRN-002', 48, 3800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(76, 'Clutch Cover', 'Kawasaki', 'Transmission', 'TRN-003', 35, 4200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(77, 'Transmission Gear Set', 'Suzuki', 'Transmission', 'TRN-004', 22, 6500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(78, 'Gear Shifter', 'Honda', 'Transmission', 'TRN-005', 68, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(79, 'Shift Fork', 'Yamaha', 'Transmission', 'TRN-006', 45, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(80, 'Transmission Shaft', 'Kawasaki', 'Transmission', 'TRN-007', 28, 5800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(81, 'Clutch Cable', 'Suzuki', 'Transmission', 'TRN-008', 78, 1200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(82, 'Clutch Lever', 'Honda', 'Transmission', 'TRN-009', 62, 1500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(83, 'Transmission Oil', 'Yamaha', 'Transmission', 'TRN-010', 88, 950.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(84, 'Clutch Bearing', 'Kawasaki', 'Transmission', 'TRN-011', 55, 2200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(85, 'Gear Selector', 'Suzuki', 'Transmission', 'TRN-012', 42, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(86, 'Transmission Case', 'Honda', 'Transmission', 'TRN-013', 18, 7200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(87, 'Clutch Spring', 'Yamaha', 'Transmission', 'TRN-014', 72, 850.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(88, 'Sprocket Front', 'Kawasaki', 'Transmission', 'TRN-015', 58, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(89, 'Sprocket Rear', 'Suzuki', 'Transmission', 'TRN-016', 55, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(90, 'Drive Chain', 'Honda', 'Transmission', 'TRN-017', 48, 3800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(91, 'Chain Guide', 'Yamaha', 'Transmission', 'TRN-018', 65, 1200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(92, 'Chain Tensioner', 'Kawasaki', 'Transmission', 'TRN-019', 38, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(93, 'Transmission Mount', 'Suzuki', 'Transmission', 'TRN-020', 52, 2200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(94, 'Clutch Hub', 'Honda', 'Transmission', 'TRN-021', 28, 4500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(95, 'Gear Synchronizer', 'Yamaha', 'Transmission', 'TRN-022', 35, 3800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(96, 'Transmission Filter', 'Kawasaki', 'Transmission', 'TRN-023', 68, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(97, 'Clutch Release Bearing', 'Suzuki', 'Transmission', 'TRN-024', 45, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(98, 'Transmission Rebuild Kit', 'Honda', 'Transmission', 'TRN-025', 12, 12000.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(99, 'Front Fork Tube', 'Yamaha', 'Suspension', 'SUS-001', 32, 4800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(100, 'Rear Shock Absorber', 'Honda', 'Suspension', 'SUS-002', 28, 5500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(101, 'Fork Spring', 'Kawasaki', 'Suspension', 'SUS-003', 58, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(102, 'Shock Spring', 'Suzuki', 'Suspension', 'SUS-004', 55, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(103, 'Fork Seal', 'Yamaha', 'Suspension', 'SUS-005', 72, 1200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(104, 'Fork Oil', 'Honda', 'Suspension', 'SUS-006', 88, 850.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(105, 'Fork Cap', 'Kawasaki', 'Suspension', 'SUS-007', 65, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(106, 'Fork Lower', 'Suzuki', 'Suspension', 'SUS-008', 38, 4200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(107, 'Fork Upper', 'Yamaha', 'Suspension', 'SUS-009', 35, 4500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(108, 'Shock Mount', 'Honda', 'Suspension', 'SUS-010', 52, 2200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(109, 'Swingarm', 'Kawasaki', 'Suspension', 'SUS-011', 25, 6500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(110, 'Swingarm Bearing', 'Suzuki', 'Suspension', 'SUS-012', 48, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(111, 'Fork Brace', 'Yamaha', 'Suspension', 'SUS-013', 42, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(112, 'Shock Linkage', 'Honda', 'Suspension', 'SUS-014', 38, 3800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(113, 'Fork Damper', 'Kawasaki', 'Suspension', 'SUS-015', 28, 5200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(114, 'Shock Reservoir', 'Suzuki', 'Suspension', 'SUS-016', 22, 4500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(115, 'Fork Bush', 'Yamaha', 'Suspension', 'SUS-017', 68, 1500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(116, 'Shock Bushing', 'Honda', 'Suspension', 'SUS-018', 62, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(117, 'Fork Protector', 'Kawasaki', 'Suspension', 'SUS-019', 75, 950.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(118, 'Shock Preload Adjuster', 'Suzuki', 'Suspension', 'SUS-020', 45, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(119, 'Fork Compression Adjuster', 'Yamaha', 'Suspension', 'SUS-021', 35, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(120, 'Shock Rebound Adjuster', 'Honda', 'Suspension', 'SUS-022', 32, 3500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(121, 'Fork Rebuild Kit', 'Kawasaki', 'Suspension', 'SUS-023', 28, 4800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(122, 'Shock Rebuild Kit', 'Suzuki', 'Suspension', 'SUS-024', 25, 5500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(123, 'Complete Suspension System', 'Yamaha', 'Suspension', 'SUS-025', 15, 15000.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(124, 'Starter Motor', 'Honda', 'Electrical', 'ELC-001', 28, 5800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(125, 'Alternator', 'Yamaha', 'Electrical', 'ELC-002', 22, 7200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(126, 'Voltage Regulator', 'Kawasaki', 'Electrical', 'ELC-003', 48, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(127, 'Battery Charger', 'Suzuki', 'Electrical', 'ELC-004', 35, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(128, 'Headlight Bulb', 'Honda', 'Electrical', 'ELC-005', 88, 850.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(129, 'Tail Light', 'Yamaha', 'Electrical', 'ELC-006', 65, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(130, 'Turn Signal', 'Kawasaki', 'Electrical', 'ELC-007', 72, 1200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(131, 'Horn', 'Suzuki', 'Electrical', 'ELC-008', 58, 950.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(132, 'Fuse Box', 'Honda', 'Electrical', 'ELC-009', 42, 2200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(133, 'Wiring Harness', 'Yamaha', 'Electrical', 'ELC-010', 25, 6500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(134, 'Starter Relay', 'Kawasaki', 'Electrical', 'ELC-011', 55, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(135, 'Ignition Switch', 'Suzuki', 'Electrical', 'ELC-012', 38, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(136, 'CDI Unit', 'Honda', 'Electrical', 'ELC-013', 32, 4200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(137, 'Rectifier', 'Yamaha', 'Electrical', 'ELC-014', 45, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(138, 'Spark Plug Wire', 'Kawasaki', 'Electrical', 'ELC-015', 68, 1500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(139, 'Battery Terminal', 'Suzuki', 'Electrical', 'ELC-016', 75, 650.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(140, 'LED Headlight', 'Honda', 'Electrical', 'ELC-017', 52, 4800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(141, 'LED Tail Light', 'Yamaha', 'Electrical', 'ELC-018', 48, 3500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(142, 'LED Turn Signal', 'Kawasaki', 'Electrical', 'ELC-019', 62, 2200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(143, 'Dashboard Cluster', 'Suzuki', 'Electrical', 'ELC-020', 28, 5800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(144, 'Speedometer', 'Honda', 'Electrical', 'ELC-021', 35, 4200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(145, 'Tachometer', 'Yamaha', 'Electrical', 'ELC-022', 32, 3800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(146, 'Fuel Gauge', 'Kawasaki', 'Electrical', 'ELC-023', 42, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(147, 'Temperature Sensor', 'Suzuki', 'Electrical', 'ELC-024', 55, 2200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(148, 'Complete Electrical System', 'Honda', 'Electrical', 'ELC-025', 12, 18000.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(149, 'Full Face Helmet', 'LS2', 'Helmet', 'HLM-001', 45, 3500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(150, 'Modular Helmet', 'HJC', 'Helmet', 'HLM-002', 38, 4200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(151, 'Open Face Helmet', 'Bell', 'Helmet', 'HLM-003', 52, 2800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(152, 'Half Helmet', 'Shoei', 'Helmet', 'HLM-004', 48, 3200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(153, 'Dual Sport Helmet', 'Arai', 'Helmet', 'HLM-005', 35, 5500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(154, 'Helmet Visor', 'LS2', 'Helmet', 'HLM-006', 88, 850.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(155, 'Helmet Shield', 'HJC', 'Helmet', 'HLM-007', 72, 1200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(156, 'Helmet Liner', 'Bell', 'Helmet', 'HLM-008', 95, 650.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(157, 'Helmet Padding', 'Shoei', 'Helmet', 'HLM-009', 85, 950.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(158, 'Helmet Chin Strap', 'Arai', 'Helmet', 'HLM-010', 78, 550.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(159, 'Helmet Communication System', 'LS2', 'Helmet', 'HLM-011', 28, 5800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(160, 'Helmet Bluetooth', 'HJC', 'Helmet', 'HLM-012', 32, 4800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(161, 'Helmet Camera Mount', 'Bell', 'Helmet', 'HLM-013', 45, 1800.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(162, 'Helmet Bag', 'Shoei', 'Helmet', 'HLM-014', 68, 1200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(163, 'Helmet Lock', 'Arai', 'Helmet', 'HLM-015', 58, 850.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(164, 'Carbon Fiber Helmet', 'LS2', 'Helmet', 'HLM-016', 22, 8500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(165, 'Racing Helmet', 'HJC', 'Helmet', 'HLM-017', 18, 12000.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(166, 'Adventure Helmet', 'Bell', 'Helmet', 'HLM-018', 130, 7200.00, 2, '2025-11-11 18:50:00', '2025-11-12 02:23:35'),
(167, 'Touring Helmet', 'Shoei', 'Helmet', 'HLM-019', 28, 6500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(168, 'Cruiser Helmet', 'Arai', 'Helmet', 'HLM-020', 32, 5500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(169, 'Helmet Sun Visor', 'LS2', 'Helmet', 'HLM-021', 75, 1500.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(170, 'Helmet Pinlock', 'HJC', 'Helmet', 'HLM-022', 82, 1200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(171, 'Helmet Reflective Sticker', 'Bell', 'Helmet', 'HLM-023', 95, 450.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(172, 'Helmet Wind Deflector', 'Shoei', 'Helmet', 'HLM-024', 58, 2200.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00'),
(173, 'Premium Helmet Package', 'Arai', 'Helmet', 'HLM-025', 15, 15000.00, 2, '2025-11-11 18:50:00', '2025-11-11 18:50:00');

-- --------------------------------------------------------

--
-- Table structure for table `system_access_logs`
--

CREATE TABLE `system_access_logs` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `activity` varchar(255) NOT NULL,
  `access_time` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `system_access_logs`
--

INSERT INTO `system_access_logs` (`id`, `user_id`, `activity`, `access_time`) VALUES
(29, 4, 'User logged out', '2025-04-27 07:02:42'),
(31, 4, 'User logged out', '2025-04-27 07:07:09'),
(33, 4, 'User logged out', '2025-04-27 07:11:26'),
(36, 4, 'Sent message to supplier ID: 2', '2025-04-27 07:13:21'),
(37, 4, 'User logged out', '2025-04-27 07:17:03'),
(39, 4, 'User logged out', '2025-04-27 07:22:29'),
(41, 4, 'User logged out', '2025-04-27 07:23:35'),
(121, 4, 'User logged out', '2025-04-30 08:12:20'),
(180, 4, 'User logged out', '2025-05-05 06:08:34'),
(222, 4, 'User logged out', '2025-05-14 06:46:54'),
(223, 4, 'User logged out', '2025-05-14 06:47:17'),
(231, 4, 'User logged out', '2025-05-14 17:24:13'),
(233, 4, 'User logged out', '2025-05-19 03:08:14'),
(234, 4, 'User logged out', '2025-05-19 03:11:54'),
(254, 4, 'User logged out', '2025-05-20 02:42:42'),
(264, 8, 'User logged out', '2025-08-28 05:38:36'),
(265, 8, 'Updated item: Battery (SKU: BT-006)', '2025-08-28 07:08:31'),
(266, 8, 'Updated item: Battery (SKU: BT-006)', '2025-08-28 07:12:18'),
(267, 8, 'Updated item: Battery (SKU: BT-006)', '2025-08-28 07:12:21'),
(268, 8, 'Updated item: Battery (SKU: BT-006)', '2025-08-28 07:12:46'),
(269, 8, 'Updated item: Battery (SKU: BT-006)', '2025-08-28 07:14:13'),
(270, 8, 'Updated item: Battery (SKU: BT-006)', '2025-08-28 07:20:47'),
(271, 8, 'Updated item: Battery (SKU: BT-006)', '2025-08-28 07:21:17'),
(272, 8, 'Updated item: Battery (SKU: BT-006)', '2025-08-28 07:21:19'),
(273, 8, 'Updated item: Brake Disc (SKU: BD-007)', '2025-08-28 07:21:34'),
(274, 8, 'Marked delivery #59 as received. 30 Battery added to inventory.', '2025-09-04 10:15:19'),
(275, 8, 'User logged out', '2025-09-04 10:16:19'),
(276, 4, 'Sent message to supplier ID: 2', '2025-09-04 10:18:25'),
(277, 4, 'Sent message to supplier ID: 2', '2025-09-04 10:18:39'),
(278, 4, 'User logged out', '2025-09-04 10:21:19'),
(279, 8, 'Accepted delivery #61 from supplier ID: 2', '2025-09-04 10:21:40'),
(280, 8, 'Marked delivery #61 as received. 30 Evo added to inventory.', '2025-09-04 10:22:03'),
(281, 8, 'User logged out', '2025-09-07 04:44:29'),
(282, 8, 'Updated item: Battery (SKU: BT-006)', '2025-09-07 13:13:36'),
(283, 8, 'Updated item: Battery (SKU: BT-006)', '2025-09-07 13:17:43'),
(284, 8, 'Updated item: Battery (SKU: BT-006)', '2025-09-07 13:22:13'),
(285, 8, 'Updated item: Battery (SKU: BT-006)', '2025-09-07 13:29:40'),
(286, 8, 'Updated item: Battery (SKU: BT-006)', '2025-09-07 13:29:43'),
(287, 8, 'Updated quantity for item ID 6 to 20', '2025-09-07 13:30:25'),
(288, 8, 'Updated quantity for item ID 6 to 9223372036854775807', '2025-09-07 13:39:24'),
(289, 8, 'Updated quantity for item ID 6 to 20', '2025-09-07 13:39:32'),
(290, 8, 'Sent message to supplier ID: 2', '2025-09-07 15:18:10'),
(291, 8, 'Sent message to supplier ID: 2', '2025-09-07 15:19:53'),
(292, 8, 'Sent message to supplier ID: 2', '2025-09-07 15:56:22'),
(293, 8, 'Sent message to supplier ID: 2', '2025-09-07 15:56:52'),
(294, 8, 'Sent message to supplier ID: 2', '2025-09-07 16:00:32'),
(295, 8, 'Sent message to supplier ID: 2', '2025-09-12 00:54:01'),
(296, 8, 'Sent message to supplier ID: 2', '2025-09-12 00:55:22'),
(297, 8, 'Accepted delivery #62 from supplier ID: 2', '2025-09-12 00:55:46'),
(298, 8, 'Marked delivery #62 as received. 30 Front Fork added to inventory.', '2025-09-12 00:56:19'),
(299, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:33:32'),
(300, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:34:03'),
(301, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:34:34'),
(302, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:38:31'),
(303, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:38:43'),
(304, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:38:45'),
(305, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:40:44'),
(306, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:40:59'),
(307, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:41:56'),
(308, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:42:09'),
(309, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:42:30'),
(310, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:47:21'),
(311, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:47:53'),
(312, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:48:39'),
(313, 8, 'Sent message to supplier ID: 2', '2025-09-12 17:49:02'),
(314, 8, 'Updated quantity for item ID 4 to 10', '2025-09-12 17:56:40'),
(315, 8, 'Updated quantity for item ID 3 to 20', '2025-09-12 17:57:19'),
(316, 8, 'Updated quantity for item ID 2 to 10', '2025-09-12 17:58:15'),
(317, 8, 'Updated quantity for item ID 1 to 9', '2025-09-12 17:58:54'),
(318, 8, 'Sent message to supplier ID: 2', '2025-09-12 18:00:05'),
(319, 8, 'Sent message to supplier ID: 2', '2025-09-12 18:01:04'),
(320, 8, 'Accepted delivery #63 from supplier ID: 2', '2025-09-12 18:01:15'),
(321, 8, 'Marked delivery #63 as received. 30 Chain Kit added to inventory.', '2025-09-12 18:01:21'),
(322, 8, 'Reduced quantity for Brake Disc by 2 (new quantity: 8)', '2025-09-12 18:43:00'),
(323, 8, 'Reduced quantity for Battery by 5 (new quantity: 15)', '2025-09-12 18:43:53'),
(324, 8, 'Marked item as sold: Brake Disc', '2025-09-12 18:54:53'),
(325, 8, 'Reduced quantity for Chain Kit by 1 (new quantity: 39)', '2025-09-12 19:04:55'),
(326, 8, 'Sent message to supplier ID: 2', '2025-09-12 19:24:15'),
(327, 8, 'Sent message to supplier ID: 2', '2025-09-12 19:25:14'),
(328, 8, 'Accepted delivery #64 from supplier ID: 2', '2025-09-12 19:25:26'),
(329, 8, 'Marked delivery #64 as received. 30 Brake Disc added to inventory.', '2025-09-12 19:25:28'),
(330, 8, 'Sent message to supplier ID: 2', '2025-09-13 10:32:33'),
(331, 8, 'Sent message to supplier ID: 2', '2025-09-13 15:53:48'),
(332, 8, 'User logged out', '2025-09-13 15:53:56'),
(333, 4, 'User logged out', '2025-09-13 15:54:54'),
(334, 8, 'Accepted delivery #65 from supplier ID: 2', '2025-09-13 15:55:03'),
(335, 8, 'Updated item: Battery (SKU: BT-006)', '2025-09-13 16:09:41'),
(336, 8, 'User logged out', '2025-09-13 16:31:06'),
(337, 8, 'Updated quantity for item ID 6 to 9', '2025-09-13 17:40:10'),
(338, 8, 'User logged out', '2025-09-13 17:46:13'),
(339, 8, 'User logged out', '2025-09-13 17:52:01'),
(340, 8, 'Updated item: Battery (SKU: BT-006)', '2025-09-13 18:00:37'),
(341, 8, 'User logged out', '2025-09-13 18:23:36'),
(342, 8, 'Marked delivery #65 as received. 20 Brake Pads added to inventory.', '2025-09-13 18:57:13'),
(343, 8, 'Updated quantity for item ID 1 to 9', '2025-09-13 18:58:47'),
(344, 8, 'Reduced quantity for Full Mask by 1 (new quantity: 28)', '2025-09-13 19:09:12'),
(345, 8, 'User logged out', '2025-09-13 19:13:20'),
(346, 8, 'User logged out', '2025-09-13 19:14:11'),
(347, 8, 'User logged out', '2025-09-15 02:57:18'),
(348, 8, 'Updated quantity for item ID 7 to 25', '2025-09-19 12:33:51'),
(349, 8, 'Updated item: Battery (SKU: BT-006)', '2025-09-19 13:40:57'),
(350, 8, 'Updated item: Brake Pads (SKU: BP-001)', '2025-09-19 14:13:48'),
(351, 4, 'Added new item to supplier inventory: Battery (SKU: BT-006)', '2025-09-19 16:10:18'),
(352, 4, 'Added new item to supplier inventory: Brake Disc (SKU: BD-007)', '2025-09-19 16:13:32'),
(353, 8, 'Sent message to supplier ID: 2', '2025-09-19 16:48:33'),
(354, 8, 'Updated item: Brake Disc (SKU: BD-007)', '2025-09-19 17:13:15'),
(355, 8, 'Accepted delivery #66 from supplier ID: 2', '2025-09-19 17:14:29'),
(356, 8, 'Marked delivery #66 as received. 5 Brake Disc added to inventory.', '2025-09-19 17:14:37'),
(357, 8, 'Updated item: Brake Pads (SKU: BP-001)', '2025-09-19 17:17:59'),
(358, 4, 'Added new item to supplier inventory: Brake Pads (SKU: BP-001)', '2025-09-19 17:20:39'),
(359, 4, 'Sent delivery notification from inventory: 35 Brake Pads (FGGF) - Inventory reduced by 35 units', '2025-09-19 17:20:58'),
(360, 8, 'Accepted delivery #67 from supplier ID: 2', '2025-09-19 17:21:07'),
(361, 8, 'Marked delivery #67 as received. 35 Brake Pads added to inventory.', '2025-09-19 17:21:24'),
(362, 8, 'Updated item: Piston Ring (SKU: PR-004)', '2025-09-19 17:28:24'),
(363, 4, 'Added new item to supplier inventory: Piston Ring (SKU: PR-004)', '2025-09-19 17:28:31'),
(364, 4, 'Sent delivery notification from inventory: 25 Piston Ring (Kamikazee) - Inventory reduced by 25 units', '2025-09-19 17:29:19'),
(365, 8, 'Updated item: Piston Ring (SKU: PR-004)', '2025-09-19 17:29:22'),
(366, 8, 'Accepted delivery #68 from supplier ID: 2', '2025-09-19 17:29:28'),
(367, 8, 'Updated item: Piston Ring (SKU: PR-004)', '2025-09-19 17:29:54'),
(368, 8, 'Marked delivery #68 as received. 25 Piston Ring added to inventory.', '2025-09-19 17:30:28'),
(369, 4, 'Sent delivery notification from inventory: 25 Piston Ring (Kamikazee) - Inventory reduced by 25 units', '2025-09-19 17:31:05'),
(370, 8, 'Rejected delivery from supplier ID: 2. Reason: all done', '2025-09-19 17:31:22'),
(371, 4, 'Sent delivery notification from inventory: 25 Piston Ring (Kamikazee) - Inventory reduced by 25 units', '2025-09-19 17:31:25'),
(372, 8, 'Rejected delivery from supplier ID: 2. Reason: all done', '2025-09-19 17:31:45'),
(373, 8, 'Rejected delivery from supplier ID: 2. Reason: not accepted', '2025-09-19 17:31:53'),
(374, 8, 'Rejected delivery from supplier ID: 2. Reason: not accepted', '2025-09-19 17:32:10'),
(375, 8, 'User logged out', '2025-09-19 17:34:30'),
(376, 4, 'User logged out', '2025-09-19 17:35:45'),
(377, 8, 'User logged out', '2025-09-20 10:09:04'),
(378, 4, 'User logged out', '2025-09-20 10:11:12'),
(379, 8, 'Deleted all received deliveries (51 items)', '2025-09-20 12:22:27'),
(380, 8, 'Sent message to supplier ID: 2', '2025-09-20 12:46:35'),
(381, 4, 'Sent delivery notification: 35 Battery (Heavy) - Inventory reduced by 35 units', '2025-09-20 12:47:25'),
(382, 8, 'Sent message to supplier ID: 2', '2025-09-20 12:47:50'),
(383, 8, 'Accepted delivery #69 from supplier ID: 2', '2025-09-20 12:48:15'),
(384, 8, 'Marked delivery #69 as received. 35 Battery added to inventory.', '2025-09-20 12:51:09'),
(385, 8, 'Deleted all received deliveries (1 items)', '2025-09-20 12:55:08'),
(386, 4, 'Sent delivery notification: 5 Brake Disc (Honda) - Inventory reduced by 5 units', '2025-09-20 12:55:47'),
(387, 8, 'Accepted delivery #70 from supplier ID: 2', '2025-09-20 12:55:59'),
(388, 8, 'Marked delivery #70 as received. 5 Brake Disc added to inventory.', '2025-09-20 12:56:08'),
(389, 8, 'Marked delivery #70 as received. 5 Brake Disc added to inventory.', '2025-09-20 13:00:45'),
(390, 8, 'Marked delivery #70 as received. 5 Brake Disc added to inventory.', '2025-09-20 13:01:58'),
(391, 8, 'Marked delivery #70 as received. 5 Brake Disc added to inventory.', '2025-09-20 13:02:00'),
(392, 8, 'Marked delivery #70 as received. 5 Brake Disc added to inventory.', '2025-09-20 13:02:16'),
(393, 8, 'Marked delivery #70 as received. 5 Brake Disc added to inventory.', '2025-09-20 13:02:58'),
(394, 8, 'Hidden all received deliveries from warehouse system (1 items) - supplier records preserved', '2025-09-20 13:03:21'),
(395, 8, 'Hidden all received deliveries from warehouse system (1 items) - supplier records preserved', '2025-09-20 13:05:43'),
(396, 4, 'Sent delivery notification: 6 Piston Ring (Kamikazee) - Inventory reduced by 6 units', '2025-09-20 13:06:17'),
(397, 8, 'Hidden all received deliveries from warehouse system (1 items) - supplier records preserved', '2025-09-20 13:06:22'),
(398, 8, 'Accepted delivery #71 from supplier ID: 2', '2025-09-20 13:06:28'),
(399, 8, 'Marked delivery #71 as received. 6 Piston Ring added to inventory.', '2025-09-20 13:06:32'),
(400, 8, 'Marked delivery #71 as received. 6 Piston Ring added to inventory.', '2025-09-20 13:08:59'),
(401, 8, 'Marked delivery #71 as received. 6 Piston Ring added to inventory.', '2025-09-20 13:09:00'),
(402, 8, 'Marked delivery #71 as received. 6 Piston Ring added to inventory.', '2025-09-20 13:09:04'),
(403, 8, 'Marked delivery #71 as received. 6 Piston Ring added to inventory.', '2025-09-20 13:09:04'),
(404, 8, 'Marked delivery #71 as received. 6 Piston Ring added to inventory.', '2025-09-20 13:09:28'),
(405, 8, 'Marked delivery #71 as received. 6 Piston Ring added to inventory.', '2025-09-20 13:09:39'),
(406, 8, 'Hidden all received deliveries from warehouse system (2 items) - supplier records preserved', '2025-09-20 13:09:43'),
(407, 8, 'Hidden all received deliveries from warehouse system (2 items) - supplier records preserved', '2025-09-20 13:10:40'),
(408, 8, 'User logged out', '2025-09-20 13:36:18'),
(409, 8, 'User logged out', '2025-09-20 13:38:45'),
(410, 4, 'User logged out', '2025-09-20 13:39:32'),
(411, 8, 'User logged out', '2025-10-09 06:43:12'),
(412, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-09 06:44:00'),
(413, 4, 'User logged out', '2025-10-09 06:44:02'),
(414, 8, 'Accepted delivery #72 from supplier ID: 2', '2025-10-09 06:44:20'),
(415, 8, 'Marked delivery #72 as received. 5 Piston Ring added to inventory.', '2025-10-09 06:45:04'),
(416, 8, 'User logged out', '2025-10-13 05:43:31'),
(417, 4, 'Sent delivery notification: 10 Piston Ring (Kamikazee) - Inventory reduced by 10 units', '2025-10-13 05:44:05'),
(418, 8, 'Accepted delivery #73 from supplier ID: 2', '2025-10-13 05:44:18'),
(419, 8, 'User logged out', '2025-10-13 05:51:44'),
(420, 8, 'User logged out', '2025-10-13 05:52:04'),
(421, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-13 06:45:56'),
(422, 8, 'Accepted delivery #74 from supplier ID: 2', '2025-10-13 06:46:07'),
(423, 4, 'Sent delivery notification from inventory: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-13 07:21:14'),
(424, 8, 'Accepted delivery #75 from supplier ID: 2', '2025-10-13 07:21:26'),
(425, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-13 07:45:20'),
(426, 8, 'Accepted delivery #76 from supplier ID: 2', '2025-10-13 07:45:30'),
(427, 4, 'Sent delivery notification from inventory: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-13 12:45:04'),
(428, 8, 'Accepted delivery #77 from supplier ID: 2', '2025-10-13 12:45:42'),
(429, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-13 13:13:30'),
(430, 4, 'Sent delivery notification: 5 Brake Disc (Honda) - Inventory reduced by 5 units', '2025-10-13 13:15:29'),
(431, 8, 'Accepted delivery #78 from supplier ID: 2', '2025-10-13 13:16:50'),
(432, 8, 'Accepted delivery #79 from supplier ID: 2', '2025-10-13 13:16:53'),
(433, 8, 'User logged out', '2025-10-13 13:59:00'),
(434, 4, 'Sent delivery notification: 5 Brake Disc (Honda) - Inventory reduced by 5 units', '2025-10-13 14:05:23'),
(435, 8, 'Accepted delivery #80 from supplier ID: 2', '2025-10-13 14:05:29'),
(436, 8, 'Marked delivery #80 as received. 5 Brake Disc added to inventory.', '2025-10-13 14:09:37'),
(437, 4, 'Sent delivery notification: 5 Battery (Heavy) - Inventory reduced by 5 units', '2025-10-13 14:19:32'),
(438, 8, 'Accepted delivery #81 from supplier ID: 2', '2025-10-13 14:19:39'),
(439, 4, 'Sent delivery notification: 5 Battery (Heavy) - Inventory reduced by 5 units', '2025-10-13 14:22:04'),
(440, 8, 'Accepted delivery #82 from supplier ID: 2', '2025-10-13 14:22:15'),
(441, 8, 'Marked delivery #82 as received. 5 Battery added to inventory.', '2025-10-13 14:22:19'),
(442, 4, 'User logged out', '2025-10-13 14:30:30'),
(443, 8, 'Marked delivery #82 as received. 5 Battery added to inventory.', '2025-10-13 14:34:56'),
(444, 8, 'Marked delivery #78 as received. 5 Piston Ring added to inventory.', '2025-10-13 14:35:59'),
(445, 4, 'Sent delivery notification: 5 Brake Disc (Honda) - Inventory reduced by 5 units', '2025-10-13 14:36:40'),
(446, 8, 'Accepted delivery #83 from supplier ID: 2', '2025-10-13 14:36:46'),
(447, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-14 12:44:39'),
(448, 8, 'Accepted delivery #84 from supplier ID: 2', '2025-10-14 12:45:04'),
(449, 4, 'Supplier updated delivery #84 status to Preparing', '2025-10-14 12:53:18'),
(450, 4, 'Supplier updated delivery #84 status to Preparing', '2025-10-14 12:55:43'),
(451, 4, 'Supplier updated delivery #84 status to Received', '2025-10-14 12:55:55'),
(452, 4, 'Supplier updated delivery #83 status to Out for Delivery', '2025-10-14 12:59:18'),
(453, 4, 'Supplier updated delivery #83 status to Out for Delivery', '2025-10-14 13:00:48'),
(454, 4, 'Supplier updated delivery #83 status to Delivered', '2025-10-14 13:00:52'),
(455, 4, 'Supplier updated delivery #83 status to Preparing', '2025-10-14 13:01:13'),
(456, 4, 'Supplier updated delivery #83 status to Preparing', '2025-10-14 13:01:30'),
(457, 4, 'Supplier updated delivery #83 status to Preparing', '2025-10-14 13:04:45'),
(458, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-14 13:05:00'),
(459, 8, 'Accepted delivery #85 from supplier ID: 2', '2025-10-14 13:05:05'),
(460, 8, 'User logged out', '2025-10-14 13:08:20'),
(461, 4, 'Supplier updated delivery #85 status to Delivered', '2025-10-14 13:09:19'),
(462, 4, 'Supplier updated delivery #85 status to Order Placed', '2025-10-14 13:09:49'),
(463, 4, 'Supplier updated delivery #85 status to Preparing', '2025-10-14 13:11:45'),
(464, 4, 'Supplier updated delivery #85 status to Delivered', '2025-10-14 13:12:01'),
(465, 8, 'Marked delivery #85 as received. 5 Piston Ring added to inventory.', '2025-10-14 13:16:42'),
(466, 4, 'Supplier updated delivery #84 status to Order Placed', '2025-10-14 13:21:58'),
(467, 4, 'Supplier updated delivery #71 status to Delivered', '2025-10-14 13:22:11'),
(468, 4, 'Supplier updated delivery #84 status to Order Placed', '2025-10-14 13:24:20'),
(469, 4, 'Supplier updated delivery #84 status to Delivered', '2025-10-14 13:24:23'),
(470, 8, 'User logged out', '2025-10-14 13:26:06'),
(471, 4, 'Supplier updated delivery #83 status to Preparing', '2025-10-14 13:27:07'),
(472, 4, 'Supplier updated delivery #83 status to Out for Delivery', '2025-10-14 13:27:11'),
(473, 4, 'Supplier updated delivery #82 status to Order Placed', '2025-10-14 13:37:08'),
(474, 4, 'Supplier updated delivery #80 status to Order Placed', '2025-10-14 13:37:12'),
(475, 4, 'Supplier updated delivery #79 status to Order Placed', '2025-10-14 13:37:14'),
(476, 4, 'Supplier updated delivery #78 status to Order Placed', '2025-10-14 13:37:15'),
(477, 8, 'Marked delivery #84 as received. 5 Piston Ring added to inventory.', '2025-10-14 13:38:58'),
(478, 4, 'Supplier updated delivery #83 status to Delivered', '2025-10-14 13:45:08'),
(479, 8, 'Marked delivery #83 as received. 5 Brake Disc added to inventory.', '2025-10-14 13:45:17'),
(480, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-14 13:47:08'),
(481, 8, 'Accepted delivery #86 from supplier ID: 2', '2025-10-14 13:47:27'),
(482, 4, 'Supplier updated delivery #86 status to Preparing', '2025-10-14 13:47:54'),
(483, 4, 'Supplier updated delivery #86 status to Out for Delivery', '2025-10-14 13:48:04'),
(484, 4, 'Supplier updated delivery #86 status to Delivered', '2025-10-14 13:48:16'),
(485, 4, 'Supplier updated delivery #86 status to Preparing', '2025-10-14 13:48:28'),
(486, 4, 'Supplier updated delivery #86 status to Delivered', '2025-10-14 13:48:31'),
(487, 4, 'Supplier updated delivery #86 status to Order Placed', '2025-10-14 13:48:34'),
(488, 4, 'Supplier updated delivery #86 status to Preparing', '2025-10-14 13:51:10'),
(489, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-14 13:53:51'),
(490, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 13:54:12'),
(491, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 13:56:30'),
(492, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:01:05'),
(493, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:01:30'),
(494, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-14 14:01:48'),
(495, 8, 'Accepted delivery #87 from supplier ID: 2', '2025-10-14 14:02:08'),
(496, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:02:46'),
(497, 4, 'Supplier updated a delivery status to Preparing', '2025-10-14 14:03:00'),
(498, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:03:02'),
(499, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:03:07'),
(500, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:03:11'),
(501, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:03:37'),
(502, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:03:42'),
(503, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:03:45'),
(504, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:03:47'),
(505, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:03:48'),
(506, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:03:48'),
(507, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:04:03'),
(508, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:05:20'),
(509, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:05:26'),
(510, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:06:07'),
(511, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:08:15'),
(512, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:08:21'),
(513, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:08:30'),
(514, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:08:30'),
(515, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:08:36'),
(516, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:08:39'),
(517, 4, 'Sent delivery notification: 5 Brake Disc (Honda) - Inventory reduced by 5 units', '2025-10-14 14:11:28'),
(518, 4, 'Sent delivery notification: 5 Brake Disc (Honda) - Inventory reduced by 5 units', '2025-10-14 14:11:44'),
(519, 8, 'Accepted delivery #88 from supplier ID: 2', '2025-10-14 14:12:04'),
(520, 8, 'Accepted delivery #89 from supplier ID: 2', '2025-10-14 14:12:20'),
(521, 4, 'Sent delivery notification: 5 Brake Disc (Honda) - Inventory reduced by 5 units', '2025-10-14 14:12:30'),
(522, 8, 'Accepted delivery #90 from supplier ID: 2', '2025-10-14 14:12:36'),
(523, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:12:57'),
(524, 8, 'Marked a delivery as received. 5 Brake Disc added to inventory.', '2025-10-14 14:13:01'),
(525, 8, 'Marked a delivery as received. 5 Brake Disc added to inventory.', '2025-10-14 14:17:58'),
(526, 8, 'Marked a delivery as received. 5 Brake Disc added to inventory.', '2025-10-14 14:20:36'),
(527, 8, 'Marked a delivery as received. 5 Brake Disc added to inventory.', '2025-10-14 14:20:37'),
(528, 4, 'Supplier updated a delivery status to Preparing', '2025-10-14 14:22:17'),
(529, 8, 'Marked a delivery as received. 5 Brake Disc added to inventory.', '2025-10-14 14:22:20'),
(530, 4, 'Supplier updated a delivery status to Preparing', '2025-10-14 14:24:11'),
(531, 8, 'Marked a delivery as received. 5 Brake Disc added to inventory.', '2025-10-14 14:24:42'),
(532, 4, 'Supplier updated a delivery status to Preparing', '2025-10-14 14:25:07'),
(533, 8, 'Marked a delivery as received. 5 Brake Disc added to inventory.', '2025-10-14 14:25:08'),
(534, 4, 'Sent delivery notification: 5 Brake Disc (Honda) - Inventory reduced by 5 units', '2025-10-14 14:26:03'),
(535, 8, 'Accepted delivery #91 from supplier ID: 2', '2025-10-14 14:26:27'),
(536, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-14 14:29:14'),
(537, 8, 'Accepted delivery #92 from supplier ID: 2', '2025-10-14 14:29:18'),
(538, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-14 14:29:33'),
(539, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-14 14:29:36'),
(540, 4, 'Sent delivery notification: 5 Brake Pads (FGGF) - Inventory reduced by 5 units', '2025-10-14 14:36:17'),
(541, 8, 'Accepted delivery #93 from supplier ID: 2', '2025-10-14 14:36:23'),
(542, 4, 'Sent delivery notification: 4 Brake Disc (Honda) - Inventory reduced by 4 units', '2025-10-14 14:38:43'),
(543, 8, 'Accepted delivery #94 from supplier ID: 2', '2025-10-14 14:38:48'),
(544, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:39:06'),
(545, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:39:09'),
(546, 8, 'Marked a delivery as received. 5 Brake Disc added to inventory.', '2025-10-14 14:39:22'),
(547, 8, 'Marked a delivery as received. 5 Brake Disc added to inventory.', '2025-10-14 14:39:23'),
(548, 4, 'Supplier updated a delivery status to Preparing', '2025-10-14 14:39:39'),
(549, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-14 14:39:50'),
(550, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:40:01'),
(551, 8, 'Marked a delivery as received. 4 Brake Disc added to inventory.', '2025-10-14 14:40:05'),
(552, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:46:54'),
(553, 8, 'Marked a delivery as received. 5 Brake Pads added to inventory.', '2025-10-14 14:46:59'),
(554, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:47:24'),
(555, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 14:47:26'),
(556, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-14 14:47:41'),
(557, 8, 'Marked a delivery as received. 5 Brake Disc added to inventory.', '2025-10-14 14:47:42'),
(558, 4, 'Sent delivery notification: 5 Brake Pads (FGGF) - Inventory reduced by 5 units', '2025-10-14 14:49:31'),
(559, 8, 'Accepted delivery #95 from supplier ID: 2', '2025-10-14 14:49:38'),
(560, 4, 'Sent delivery notification: 4 Piston Ring (Kamikazee) - Inventory reduced by 4 units', '2025-10-14 14:51:15'),
(561, 8, 'Accepted delivery #96 from supplier ID: 2', '2025-10-14 14:51:23'),
(562, 4, 'Sent delivery notification: 5 Brake Pads (FGGF) - Inventory reduced by 5 units', '2025-10-14 14:55:19'),
(563, 8, 'Accepted delivery #97 from supplier ID: 2', '2025-10-14 14:55:24'),
(564, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-14 14:56:09'),
(565, 4, 'Supplier updated a delivery status to Preparing', '2025-10-14 14:56:25'),
(566, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 15:00:13'),
(567, 8, 'Marked a delivery as received. 5 Brake Pads added to inventory.', '2025-10-14 15:00:17'),
(568, 4, 'Sent delivery notification: 5 Brake Pads (FGGF) - Inventory reduced by 5 units', '2025-10-14 15:00:39'),
(569, 8, 'Accepted delivery #98 from supplier ID: 2', '2025-10-14 15:00:50'),
(570, 4, 'Supplier updated a delivery status to Delivered', '2025-10-14 15:03:11'),
(571, 8, 'Marked a delivery as received. 4 Piston Ring added to inventory.', '2025-10-14 15:03:18'),
(572, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-14 15:05:00'),
(573, 8, 'Accepted delivery #99 from supplier ID: 2', '2025-10-14 15:05:04'),
(574, 8, 'User logged out', '2025-10-14 15:07:22'),
(575, 8, 'Reduced quantity for Brake Disc by 40 (new quantity: 84)', '2025-10-14 15:09:21'),
(576, 4, 'Supplier updated a delivery status to Preparing', '2025-10-19 09:32:46'),
(577, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-19 09:34:13'),
(578, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-19 09:41:53'),
(579, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-19 09:41:59'),
(580, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-19 09:45:15'),
(581, 4, 'Supplier updated a delivery status to Preparing', '2025-10-19 09:45:29'),
(582, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-19 09:54:41'),
(583, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-19 09:56:15'),
(584, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-19 09:59:27'),
(585, 4, 'Supplier updated a delivery status to Preparing', '2025-10-19 09:59:58'),
(586, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-19 10:03:14'),
(587, 4, 'Supplier updated a delivery status to Delivered', '2025-10-19 10:04:20'),
(588, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-19 10:04:44'),
(589, 4, 'Supplier updated a delivery status to Preparing', '2025-10-19 11:35:50'),
(590, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-19 11:39:11'),
(591, 4, 'Supplier updated a delivery status to Delivered', '2025-10-19 11:39:42'),
(592, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-19 11:39:55'),
(593, 8, 'Updated item: Piston Ring (SKU: PR-004)', '2025-10-19 11:51:36'),
(594, 8, 'Updated quantity for item ID 10 to 1', '2025-10-19 11:51:52'),
(595, 8, 'Updated quantity for item ID 4 to 10', '2025-10-19 11:52:26'),
(596, 8, 'Updated quantity for item ID 4 to 10', '2025-10-19 11:52:35'),
(597, 8, 'Updated quantity for item ID 4 to 0', '2025-10-19 11:52:44'),
(598, 8, 'Updated quantity for item ID 6 to 53', '2025-10-19 11:53:12'),
(599, 4, 'Sent delivery notification: 20 Piston Ring (Kamikazee) - Inventory reduced by 20 units', '2025-10-19 13:05:53'),
(600, 8, 'Accepted delivery #100 from supplier ID: 2', '2025-10-19 13:06:15'),
(601, 4, 'Sent delivery notification: 6 Brake Disc (Honda) - Inventory reduced by 6 units', '2025-10-19 13:09:32'),
(602, 8, 'Accepted delivery #101 from supplier ID: 2', '2025-10-19 13:09:36'),
(603, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-19 13:11:07'),
(604, 4, 'Supplier updated a delivery status to Delivered', '2025-10-19 13:11:33'),
(605, 8, 'Marked a delivery as received. 20 Piston Ring added to inventory.', '2025-10-19 13:11:38'),
(606, 8, 'Marked a delivery as received. 20 Piston Ring added to inventory.', '2025-10-19 13:11:43'),
(607, 8, 'Marked a delivery as received. 20 Piston Ring added to inventory.', '2025-10-19 13:11:44'),
(608, 4, 'Supplier updated a delivery status to Delivered', '2025-10-19 13:13:36'),
(609, 4, 'Supplier updated a delivery status to Delivered', '2025-10-19 13:13:39'),
(610, 8, 'Marked a delivery as received. 6 Brake Disc added to inventory.', '2025-10-19 13:14:04'),
(611, 8, 'Sent message to supplier ID: 2', '2025-10-19 13:14:45'),
(612, 4, 'User logged out', '2025-10-19 13:32:21'),
(613, 8, 'User logged out', '2025-10-19 13:32:41'),
(614, 4, 'Sent delivery notification: 10 Piston Ring (Kamikazee) - Inventory reduced by 10 units', '2025-10-19 13:36:21'),
(615, 8, 'Accepted delivery #102 from supplier ID: 2', '2025-10-19 13:36:36'),
(616, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-19 13:37:10'),
(617, 4, 'Supplier updated a delivery status to Delivered', '2025-10-19 13:38:09'),
(618, 8, 'Marked a delivery as received. 10 Piston Ring added to inventory.', '2025-10-19 13:38:26'),
(619, 4, 'User logged out', '2025-10-19 13:40:58'),
(620, 4, 'Sent delivery notification: 5 Piston Ring (Kamikazee) - Inventory reduced by 5 units', '2025-10-20 00:47:22'),
(621, 8, 'Accepted delivery #103 from supplier ID: 2', '2025-10-20 00:47:29'),
(622, 4, 'Supplier updated a delivery status to Preparing', '2025-10-20 00:47:51'),
(623, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-20 00:48:52'),
(624, 8, 'User logged out', '2025-10-20 00:50:48'),
(625, 4, 'User logged out', '2025-10-20 00:51:00'),
(626, 4, 'User logged out', '2025-10-20 02:31:22'),
(627, 8, 'User logged out', '2025-10-20 03:08:06'),
(628, 8, 'User logged out', '2025-10-20 04:46:40'),
(629, 8, 'User logged out', '2025-10-20 06:29:31'),
(631, 4, 'User logged out', '2025-10-20 07:02:10'),
(632, 8, 'User logged out', '2025-10-20 07:03:09'),
(633, 4, 'User logged out', '2025-10-20 11:59:44'),
(634, 8, 'User logged out', '2025-10-20 13:58:25'),
(635, 8, 'User logged out', '2025-10-20 14:44:52'),
(636, 8, 'User logged out', '2025-10-20 14:58:01'),
(637, 8, 'User logged out', '2025-10-21 00:49:23'),
(638, 8, 'User logged out', '2025-10-21 01:06:19'),
(639, 4, 'Supplier updated a delivery status to Preparing', '2025-10-21 01:08:08'),
(640, 4, 'User logged out', '2025-10-21 01:08:13'),
(641, 8, 'User logged out', '2025-10-21 05:48:12'),
(642, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-21 05:49:48'),
(643, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-21 05:55:53'),
(644, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-21 05:56:07'),
(645, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-21 05:59:03'),
(646, 8, 'Updated item: Oil Filter (SKU: OF-003)', '2025-10-21 06:06:25'),
(647, 8, 'Updated item: Oil Filter (SKU: OF-003)', '2025-10-21 06:06:37'),
(648, 8, 'Reduced quantity for Oil Filter by 20 (new quantity: 0)', '2025-10-21 06:07:02'),
(649, 4, 'User logged out', '2025-10-21 08:06:04'),
(650, 4, 'User logged out', '2025-10-21 09:54:07'),
(651, 8, 'Reduced quantity for Battery by 50 (new quantity: 3)', '2025-10-21 10:14:08'),
(652, 8, 'Sent message to supplier ID: 2', '2025-10-21 10:23:52'),
(653, 8, 'Sent message to supplier ID: 2', '2025-10-21 10:27:51'),
(654, 8, 'Sent message to supplier ID: 2', '2025-10-21 10:27:55'),
(655, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-21 10:31:17'),
(656, 4, 'Supplier updated a delivery status to Preparing', '2025-10-21 10:31:46'),
(657, 4, 'Supplier updated a delivery status to Delivered', '2025-10-21 10:35:53'),
(658, 8, 'Marked a delivery as received. 5 Piston Ring added to inventory.', '2025-10-21 10:36:37'),
(659, 10, 'User logged out', '2025-10-22 05:39:12'),
(660, 8, 'Sent message to supplier ID: 2', '2025-10-22 05:39:52'),
(661, 4, 'Sent delivery notification from inventory: 30 Battery (Heavy) - Inventory reduced by 30 units', '2025-10-22 05:40:45'),
(662, 8, 'Sent message to supplier ID: 2', '2025-10-22 05:40:48'),
(663, 8, 'Accepted delivery #104 from supplier ID: 2', '2025-10-22 05:40:53'),
(664, 4, 'Supplier updated a delivery status to Delivered', '2025-10-22 05:42:25'),
(665, 8, 'Marked a delivery as received. 30 Battery added to inventory.', '2025-10-22 05:42:35'),
(666, 8, 'Updated quantity for item ID 3 to 20', '2025-10-22 05:43:16'),
(667, 8, 'Updated quantity for item ID 6 to 0', '2025-10-22 05:43:24'),
(668, 8, 'Updated quantity for item ID 15 to 10', '2025-10-22 05:53:23'),
(669, 8, 'User logged out', '2025-10-22 06:24:54'),
(670, 4, 'User logged out', '2025-10-22 06:27:25'),
(671, 4, 'User logged out', '2025-10-22 06:33:07'),
(672, 8, 'User logged out', '2025-10-27 16:16:41'),
(673, 4, 'User logged out', '2025-10-27 16:23:50'),
(674, 8, 'Manager logged out', '2025-10-27 16:43:40'),
(675, 4, 'Supplier logged out', '2025-10-27 16:44:26'),
(676, 4, 'Supplier logged out', '2025-10-27 16:45:24'),
(677, 8, 'Manager logged out', '2025-10-27 16:45:31'),
(678, 8, 'Manager logged out', '2025-10-27 17:00:39'),
(679, 8, 'Manager logged out', '2025-10-27 17:01:12'),
(680, 8, 'Manager logged out', '2025-10-27 17:03:41'),
(681, 4, 'Supplier logged out', '2025-10-27 17:03:51'),
(682, 8, 'Manager logged out', '2025-10-27 17:28:46'),
(683, 8, 'Manager logged out', '2025-10-27 17:30:39'),
(684, 8, 'Manager logged out', '2025-10-27 17:38:00'),
(685, 10, 'Supplier logged out', '2025-10-27 17:38:20'),
(686, 8, 'Manager logged out', '2025-10-27 17:39:01'),
(687, 8, 'Manager logged out', '2025-10-27 17:39:34'),
(688, 10, 'Supplier logged out', '2025-10-27 17:42:01'),
(689, 4, 'Supplier logged out', '2025-10-27 17:47:30'),
(690, 10, 'Supplier logged out', '2025-10-27 17:49:44'),
(691, 10, 'Supplier logged out', '2025-10-27 17:54:01'),
(692, 10, 'Supplier logged out', '2025-10-27 17:54:26'),
(693, 8, 'Manager logged out', '2025-10-27 17:58:00'),
(695, 4, 'Supplier logged out', '2025-10-27 18:02:33'),
(696, 4, 'Sent delivery notification from inventory: 30 Battery (Heavy) - Inventory reduced by 30 units', '2025-10-27 18:04:37'),
(697, 4, 'Sent delivery notification from inventory: 30 Battery (Heavy) - Inventory reduced by 30 units', '2025-10-27 18:04:54'),
(698, 4, 'Supplier logged out', '2025-10-27 18:05:17'),
(699, 8, 'Accepted delivery #105 from supplier ID: 2', '2025-10-27 18:05:31'),
(700, 8, 'Accepted delivery #106 from supplier ID: 2', '2025-10-27 18:05:38'),
(701, 4, 'Supplier updated a delivery status to Preparing', '2025-10-27 18:06:06'),
(702, 4, 'Supplier updated a delivery status to Preparing', '2025-10-27 18:06:37'),
(703, 4, 'Supplier logged out', '2025-10-27 18:10:30'),
(704, 4, 'Supplier logged out', '2025-10-27 18:34:35'),
(705, 4, 'Supplier logged out', '2025-10-27 18:55:11'),
(706, 8, 'Manager logged out', '2025-10-28 00:56:27'),
(707, 8, 'Manager logged out', '2025-10-28 02:33:29'),
(708, 8, 'Manager logged out', '2025-10-28 03:30:12'),
(709, 8, 'Manager logged out', '2025-10-28 03:44:33'),
(710, 8, 'Manager logged in', '2025-10-28 03:44:42'),
(711, 4, 'Supplier logged in', '2025-10-28 03:45:04'),
(712, 4, 'Manager logged out', '2025-10-28 03:45:24'),
(713, 8, 'Manager logged in', '2025-10-28 03:45:55'),
(714, 8, 'Updated quantity for item ID 7 to 91', '2025-10-28 03:55:39'),
(715, 8, 'Reduced quantity for Brake Disc by 1 (new quantity: 90)', '2025-10-28 03:58:39'),
(716, 4, 'Supplier logged in', '2025-10-28 04:14:09'),
(717, 8, 'Manager logged in', '2025-10-28 04:14:58'),
(718, 8, 'Manager logged out', '2025-10-28 04:15:09'),
(719, 8, 'Manager logged in', '2025-10-28 04:15:22'),
(720, 8, 'Manager logged out', '2025-10-28 04:29:33'),
(721, 4, 'Supplier logged in', '2025-10-28 04:29:41'),
(722, 4, 'Supplier logged out', '2025-10-28 04:29:44'),
(723, 8, 'Manager logged in', '2025-10-28 04:30:01'),
(724, 8, 'Manager logged out', '2025-10-28 04:33:59'),
(725, 4, 'Supplier logged in', '2025-10-28 04:37:25'),
(726, 8, 'Manager logged in', '2025-10-28 04:37:36'),
(727, 4, 'Supplier logged out', '2025-10-28 04:39:30'),
(728, 10, 'Supplier logged in', '2025-10-28 04:43:54'),
(729, 10, 'Supplier logged out', '2025-10-28 04:44:43'),
(730, 10, 'Supplier logged in', '2025-10-28 04:52:18'),
(731, 10, 'Supplier logged out', '2025-10-28 04:52:20'),
(732, 8, 'Manager logged in', '2025-10-28 16:12:56'),
(733, 8, 'Manager logged out', '2025-10-28 16:14:03'),
(734, 8, 'Manager logged in', '2025-10-28 16:21:13'),
(735, 8, 'Manager logged out', '2025-10-28 16:21:36'),
(736, 8, 'Manager logged in', '2025-10-28 16:22:59'),
(737, 4, 'Supplier logged in', '2025-10-28 17:42:33'),
(738, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-28 17:43:32'),
(739, 4, 'Supplier updated a delivery status to Delivered', '2025-10-28 17:43:55'),
(740, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-28 17:44:35'),
(741, 4, 'Supplier updated a delivery status to Preparing', '2025-10-28 17:44:47'),
(742, 4, 'Supplier updated a delivery status to Preparing', '2025-10-28 17:46:09'),
(743, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-28 17:46:30'),
(744, 4, 'Supplier updated a delivery status to Preparing', '2025-10-28 17:48:25'),
(745, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-28 17:48:52'),
(746, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-28 17:48:58'),
(747, 4, 'Supplier updated a delivery status to Preparing', '2025-10-28 17:49:15'),
(748, 4, 'Supplier logged out', '2025-10-28 17:53:33'),
(749, 4, 'Supplier logged in', '2025-10-28 17:54:01'),
(750, 4, 'Supplier updated a delivery status to Delivered', '2025-10-28 17:54:09'),
(751, 8, 'Marked a delivery as received. 30 Battery added to inventory.', '2025-10-28 17:54:21'),
(752, 8, 'Updated quantity for item ID 15 to 8', '2025-10-28 18:03:53'),
(753, 8, 'Updated quantity for item ID 15 to 8', '2025-10-28 18:05:45'),
(754, 8, 'Updated quantity for item ID 10 to 0', '2025-10-28 18:05:52'),
(755, 8, 'Updated quantity for item ID 7 to 0', '2025-10-28 18:06:15'),
(756, 8, 'Sent message to supplier ID: 2', '2025-10-28 18:08:36'),
(757, 4, 'Supplier logged out', '2025-10-28 18:09:31'),
(758, 10, 'Supplier logged in', '2025-10-28 18:09:58'),
(759, 8, 'Sent message to supplier ID: 2', '2025-10-28 18:51:49'),
(760, 10, 'Supplier logged out', '2025-10-28 18:52:51'),
(761, 4, 'Supplier logged in', '2025-10-28 18:53:01'),
(762, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-10-28 19:23:39'),
(763, 4, 'Supplier updated a delivery status to Delivered', '2025-10-28 19:24:09'),
(764, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-28 19:24:24'),
(765, 4, 'Supplier updated a delivery status to Order Placed', '2025-10-28 19:24:48'),
(766, 8, 'Manager logged in', '2025-10-29 00:54:54'),
(767, 4, 'Supplier logged in', '2025-10-29 00:55:57'),
(768, 4, 'Supplier logged out', '2025-10-29 00:59:13'),
(769, 4, 'Supplier logged in', '2025-10-29 01:16:41'),
(770, 8, 'Sent message to supplier ID: 2', '2025-10-29 02:58:32'),
(771, 8, 'Sent message to supplier ID: 2', '2025-10-29 04:30:04'),
(772, 4, 'Supplier updated a delivery status to Preparing', '2025-10-29 04:42:02'),
(773, 4, 'Supplier updated a delivery status to Preparing', '2025-10-29 04:42:26'),
(774, 4, 'Supplier updated a delivery status to Preparing', '2025-10-29 04:42:50'),
(775, 4, 'Supplier updated a delivery status to Preparing', '2025-10-29 04:45:03'),
(776, 4, 'Supplier updated a delivery status to Preparing', '2025-10-29 04:47:26'),
(777, 4, 'Sent delivery notification: 10 Battery (Heavy) - Inventory reduced by 10 units', '2025-10-29 05:03:34'),
(778, 8, 'Accepted delivery #107 from supplier ID: 2', '2025-10-29 05:03:55'),
(779, 4, 'Supplier updated a delivery status to Preparing', '2025-10-29 05:04:28'),
(780, 8, 'Sent message to supplier ID: 2', '2025-10-29 05:09:11'),
(781, 8, 'Manager logged in', '2025-10-29 06:08:11'),
(782, 4, 'Supplier logged out', '2025-10-29 06:32:57'),
(783, 10, 'Supplier logged in', '2025-10-29 06:33:42'),
(784, 10, 'Supplier logged out', '2025-10-29 06:33:52'),
(785, 4, 'Supplier logged in', '2025-10-29 06:34:11'),
(786, 4, 'Sent delivery notification: 50 Battery (Heavy) - Inventory reduced by 50 units', '2025-10-29 06:57:54'),
(787, 8, 'Rejected delivery from supplier ID: 2. Reason: Sorry misunderstanding', '2025-10-29 06:58:28'),
(788, 8, 'Rejected delivery from supplier ID: 2. Reason: Sorry misunderstanding', '2025-10-29 06:59:35'),
(789, 8, 'Sent message to supplier ID: 2', '2025-10-29 08:15:18'),
(790, 4, 'Supplier logged out', '2025-10-29 08:16:06'),
(791, 8, 'Manager logged in', '2025-11-03 05:42:29'),
(792, 8, 'Manager logged in', '2025-11-03 06:32:06'),
(793, 8, 'Sent message to supplier ID: 2', '2025-11-03 06:32:13'),
(794, 4, 'Supplier logged in', '2025-11-03 06:32:31'),
(795, 8, 'Manager logged in', '2025-11-03 07:15:20'),
(796, 8, 'Manager logged out', '2025-11-03 07:15:53'),
(797, 4, 'Supplier logged in', '2025-11-03 07:16:03'),
(798, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-11-03 07:16:11'),
(799, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-11-03 07:31:14'),
(800, 8, 'Sent message to supplier ID: 2', '2025-11-03 07:34:22'),
(801, 8, 'Manager logged in', '2025-11-03 07:46:13'),
(802, 8, 'Sent message to supplier ID: 2', '2025-11-03 07:46:55'),
(803, 8, 'Manager logged out', '2025-11-03 07:47:09'),
(804, 4, 'Supplier logged in', '2025-11-03 07:47:44'),
(805, 8, 'Manager logged out', '2025-11-06 03:29:50'),
(806, 4, 'Supplier logged in', '2025-11-06 03:29:59'),
(807, 8, 'Sent message to supplier ID: 2', '2025-11-06 04:41:50'),
(808, 4, 'Updated supplier inventory item: Battery (SKU: BT-006)', '2025-11-06 05:13:48'),
(809, 8, 'Sent message to supplier ID: 2', '2025-11-06 05:14:39'),
(810, 4, 'Supplier updated a delivery status to Preparing', '2025-11-06 05:15:04'),
(811, 4, 'Supplier updated a delivery status to Preparing', '2025-11-06 05:16:38'),
(812, 4, 'Supplier logged out', '2025-11-06 06:04:47'),
(813, 4, 'Supplier logged in', '2025-11-06 06:05:31'),
(814, 4, 'Supplier logged in', '2025-11-06 10:17:12'),
(815, 8, 'Sent message to supplier ID: 2', '2025-11-06 10:32:44'),
(816, 4, 'Supplier logged out', '2025-11-06 11:30:47'),
(817, 4, 'Supplier logged in', '2025-11-06 11:46:29'),
(818, 4, 'Supplier logged in', '2025-11-06 11:47:58'),
(819, 4, 'Supplier logged out', '2025-11-06 11:48:04'),
(820, 4, 'Supplier logged in', '2025-11-06 12:36:06'),
(821, 8, 'Manager logged in', '2025-11-06 12:36:27'),
(822, 8, 'Manager logged out', '2025-11-06 12:45:57'),
(823, 8, 'Manager logged in', '2025-11-06 12:46:04'),
(824, 8, 'Sent message to supplier ID: 2', '2025-11-06 12:46:16'),
(825, 8, 'Sent message to supplier ID: 2', '2025-11-06 12:47:36'),
(826, 4, 'Sent delivery notification: 50 Battery (Heavy) - Inventory reduced by 50 units', '2025-11-06 12:48:05'),
(827, 8, 'Accepted delivery #108 from supplier ID: 2', '2025-11-06 12:48:25'),
(828, 4, 'Supplier updated a delivery status to Preparing', '2025-11-06 12:48:51'),
(829, 4, 'Supplier updated a delivery status to Delivered', '2025-11-06 12:54:49'),
(830, 8, 'Marked a delivery as received. 30 Battery added to inventory.', '2025-11-06 12:55:11'),
(831, 8, 'Updated item: Brake Disc (SKU: BD-007)', '2025-11-06 13:03:30'),
(832, 8, 'Updated item: Evo (SKU: BTT-05)', '2025-11-06 13:04:23'),
(833, 8, 'Deleted item: Sprocket (SKU: SP-008)', '2025-11-06 13:04:49'),
(834, 8, 'Updated item: Evo (SKU: BTT-05)', '2025-11-06 13:05:20'),
(835, 8, 'Updated item: Brake Disc (SKU: BD-007)', '2025-11-06 13:35:04'),
(836, 8, 'Updated item: Brake Disc (SKU: BD-007)', '2025-11-07 04:43:03'),
(837, 4, 'Supplier logged in', '2025-11-07 04:43:26'),
(838, 8, 'Sent message to supplier ID: 2', '2025-11-07 04:45:15'),
(839, 8, 'Sent message to supplier ID: 2', '2025-11-07 04:47:26'),
(840, 4, 'Supplier logged in', '2025-11-07 05:20:37'),
(841, 8, 'Sent message to supplier ID: 2', '2025-11-07 05:25:27'),
(842, 4, 'Supplier logged in', '2025-11-12 02:10:26'),
(843, 4, 'Updated supplier inventory item: Brake Booster (SKU: BRK-015)', '2025-11-12 02:23:23'),
(844, 4, 'Updated supplier inventory item: Adventure Helmet (SKU: HLM-018)', '2025-11-12 02:23:35'),
(845, 4, 'Supplier logged in', '2025-11-12 02:45:44'),
(846, 8, 'Manager logged out', '2025-11-12 02:53:10'),
(847, 8, 'Manager logged in', '2025-11-12 02:53:16'),
(848, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-11-12 02:55:05'),
(849, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-11-12 02:59:37'),
(850, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-11-12 03:00:58'),
(851, 4, 'Supplier updated a delivery status to Transport Delivery Received', '2025-11-12 03:01:13'),
(852, 4, 'Supplier updated a delivery status to Shipped / In Transit', '2025-11-12 03:06:24'),
(853, 4, 'Supplier updated a delivery status to Shipped / In Transit', '2025-11-12 03:06:48'),
(854, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-11-12 03:07:08'),
(855, 4, 'Supplier updated a delivery status to Delivered', '2025-11-12 03:07:31'),
(856, 8, 'Marked a delivery as received. 10 Battery added to inventory.', '2025-11-12 03:07:54'),
(857, 4, 'Supplier updated a delivery status to Shipped / In Transit', '2025-11-12 03:08:26'),
(858, 4, 'Supplier updated a delivery status to Shipped / In Transit', '2025-11-12 03:09:36'),
(859, 4, 'Supplier updated a delivery status to Shipped / In Transit', '2025-11-12 03:10:05'),
(860, 4, 'Supplier updated a delivery status to Preparing for Shipment', '2025-11-12 03:10:18'),
(861, 4, 'Supplier updated a delivery status to Preparing for Shipment', '2025-11-12 03:12:02'),
(862, 4, 'Supplier updated a delivery status to Shipped / In Transit', '2025-11-12 03:12:08'),
(863, 4, 'Supplier updated a delivery status to Shipped / In Transit', '2025-11-12 03:13:27'),
(864, 4, 'Supplier updated a delivery status to Shipped / In Transit', '2025-11-12 03:13:32'),
(865, 4, 'Supplier updated a delivery status to Out for Delivery', '2025-11-12 03:13:37'),
(866, 4, 'Supplier updated a delivery status to Shipped / In Transit', '2025-11-12 03:13:53'),
(867, 4, 'Supplier updated a delivery status to Shipped / In Transit', '2025-11-12 03:14:37'),
(868, 4, 'Supplier logged out', '2025-11-12 03:14:54'),
(869, 4, 'Supplier logged in', '2025-11-12 06:16:38'),
(870, 4, 'Supplier logged out', '2025-11-12 06:31:50'),
(871, 4, 'Supplier logged in', '2025-11-12 07:24:34'),
(872, 4, 'Supplier updated a delivery status to Delivered', '2025-11-12 08:27:17'),
(873, 8, 'Marked a delivery as received. 50 Battery added to inventory.', '2025-11-12 08:28:20'),
(874, 8, 'Sent message to supplier ID: 2', '2025-11-12 08:41:17'),
(875, 8, 'Sent message to supplier ID: 2', '2025-11-12 08:44:49'),
(876, 4, 'Sent delivery notification: 50 Battery (Heavy) - Inventory reduced by 50 units', '2025-11-12 08:46:20'),
(877, 8, 'Accepted delivery #109 from supplier ID: 2', '2025-11-12 08:46:31'),
(878, 8, 'Updated item: Evo (SKU: BTT-05)', '2025-11-16 10:11:59'),
(879, 8, 'Updated item: Rear Shock (SKU: RS-010)', '2025-11-16 10:12:10'),
(880, 8, 'Updated item: Rear Shock (SKU: RS-010)', '2025-11-16 10:12:22'),
(881, 8, 'Manager logged in', '2025-11-16 10:13:26'),
(882, 8, 'Updated item: Abs Sensor (SKU: BRK-008)', '2025-11-16 10:19:53'),
(883, 8, 'Updated item: Abs Sensor (SKU: BRK-008)', '2025-11-16 10:19:59'),
(884, 8, 'Updated item: Brake Disc (SKU: BD-007)', '2025-11-16 10:20:09'),
(885, 8, 'Updated item: Abs Sensor (SKU: BRK-008)', '2025-11-16 10:22:59'),
(886, 8, 'Updated item: Brake Bleeder Valve (SKU: BRK-020)', '2025-11-16 10:29:11'),
(887, 8, 'Updated item: Brake Booster (SKU: BRK-015)', '2025-11-16 10:33:11'),
(888, 8, 'Updated item: Brake Caliper (SKU: BRK-001)', '2025-11-16 10:37:39'),
(889, 8, 'Updated item: Brake Caliper Bracket (SKU: BRK-022)', '2025-11-16 10:41:53'),
(890, 8, 'Updated item: Brake Disc Front (SKU: BRK-013)', '2025-11-16 10:42:38'),
(891, 8, 'Updated item: Brake Disc Rear (SKU: BRK-014)', '2025-11-16 10:43:07'),
(892, 8, 'Updated item: Brake Drum (SKU: BRK-007)', '2025-11-16 10:46:21'),
(893, 8, 'Updated item: Brake Dust Shield (SKU: BRK-024)', '2025-11-16 10:47:01'),
(894, 8, 'Updated item: Brake Fluid Dot 4 (SKU: BRK-019)', '2025-11-16 10:47:44'),
(895, 8, 'Updated item: Brake Fluid Reservoir (SKU: BRK-004)', '2025-11-16 10:48:22'),
(896, 8, 'Updated item: Brake Fluid Reservoir (SKU: BRK-004)', '2025-11-16 10:48:36'),
(897, 8, 'Updated item: Brake Lever (SKU: BRK-009)', '2025-11-16 10:49:13'),
(898, 8, 'Updated item: Brake Light Switch (SKU: BRK-018)', '2025-11-16 10:49:52'),
(899, 8, 'Updated item: Brake Line (SKU: BRK-003)', '2025-11-16 10:50:38'),
(900, 8, 'Updated item: Brake Master Cylinder (SKU: BRK-002)', '2025-11-16 10:52:37');
INSERT INTO `system_access_logs` (`id`, `user_id`, `activity`, `access_time`) VALUES
(901, 8, 'Updated item: Brake Pad Set Front (SKU: BRK-011)', '2025-11-16 10:53:08'),
(902, 8, 'Updated item: Brake Pad Set Rear (SKU: BRK-012)', '2025-11-16 10:54:59'),
(903, 8, 'Updated item: Brake Pad Wear Sensor (SKU: BRK-021)', '2025-11-16 10:55:25'),
(904, 8, 'Updated item: Brake Pads (SKU: BP-001)', '2025-11-16 10:56:02'),
(905, 8, 'Updated item: Brake Pedal (SKU: BRK-010)', '2025-11-16 10:56:55'),
(906, 8, 'Updated item: Brake Piston (SKU: BRK-023)', '2025-11-16 10:58:26'),
(907, 8, 'Updated item: Brake Proportioning Valve (SKU: BRK-016)', '2025-11-16 10:58:58'),
(908, 8, 'Updated item: Brake Rotor (SKU: BRK-005)', '2025-11-16 10:59:58'),
(909, 8, 'Updated item: Brake Shoe (SKU: BRK-006)', '2025-11-16 11:01:36'),
(910, 8, 'Updated item: Brake System Kit (SKU: BRK-025)', '2025-11-16 11:04:16'),
(911, 8, 'Updated item: Parking Brake Cable (SKU: BRK-017)', '2025-11-16 11:05:52'),
(912, 8, 'Updated item: Alternator (SKU: ELC-002)', '2025-11-16 11:07:17'),
(913, 8, 'Updated item: Mc Battery Ytz5s (SKU: BT-006)', '2025-11-16 11:09:34'),
(914, 8, 'Updated item: Mc Battery Ytz5s (SKU: BT-006)', '2025-11-16 11:09:59'),
(915, 8, 'Updated item: Battery Charger (SKU: ELC-004)', '2025-11-16 11:10:44'),
(916, 8, 'Updated item: Battery Terminal (SKU: ELC-016)', '2025-11-16 11:11:19'),
(917, 8, 'Updated item: Cdi Unit (SKU: ELC-013)', '2025-11-16 11:11:55'),
(918, 8, 'Deleted item: Complete Electrical System (SKU: ELC-025)', '2025-11-16 11:13:52'),
(919, 8, 'Updated item: Dashboard Cluster (SKU: ELC-020)', '2025-11-16 11:15:37'),
(920, 8, 'Updated item: Fuel Gauge (SKU: ELC-023)', '2025-11-16 11:16:26'),
(921, 8, 'Updated item: Fuse Box (SKU: ELC-009)', '2025-11-16 11:17:29'),
(922, 8, 'Updated item: Headlight Bulb (SKU: ELC-005)', '2025-11-16 11:20:31'),
(923, 8, 'Updated item: Horn (SKU: ELC-008)', '2025-11-16 11:21:04'),
(924, 8, 'Updated item: Ignition Switch (SKU: ELC-012)', '2025-11-16 11:21:54'),
(925, 8, 'Updated item: Led Headlight (SKU: ELC-017)', '2025-11-16 11:22:43'),
(926, 8, 'Updated item: Led Tail Light (SKU: ELC-018)', '2025-11-16 11:24:01'),
(927, 8, 'Updated item: Led Turn Signal (SKU: ELC-019)', '2025-11-16 11:25:20'),
(928, 8, 'Updated item: Rectifier (SKU: ELC-014)', '2025-11-16 11:26:12'),
(929, 8, 'Updated item: Spark Plug Wire (SKU: ELC-015)', '2025-11-16 11:27:31'),
(930, 8, 'Updated item: Speedometer (SKU: ELC-021)', '2025-11-16 11:28:22'),
(931, 8, 'Updated item: Starter Motor (SKU: ELC-001)', '2025-11-16 11:29:08'),
(932, 8, 'Updated item: Starter Relay (SKU: ELC-011)', '2025-11-16 11:29:50'),
(933, 8, 'Updated item: Tachometer (SKU: ELC-022)', '2025-11-16 11:30:52'),
(934, 8, 'Deleted item: Tail Light (SKU: ELC-006)', '2025-11-16 11:31:35'),
(935, 8, 'Updated item: Temperature Sensor (SKU: ELC-024)', '2025-11-16 11:33:39'),
(936, 8, 'Deleted item: Turn Signal (SKU: ELC-007)', '2025-11-16 11:33:45'),
(937, 8, 'Updated item: Voltage Regulator (SKU: ELC-003)', '2025-11-16 11:34:16'),
(938, 8, 'Updated item: Wiring Harness (SKU: ELC-010)', '2025-11-16 11:34:46'),
(939, 8, 'Updated item: Air Filter (SKU: ENG-016)', '2025-11-16 11:36:41'),
(940, 8, 'Updated item: Carburetor (SKU: ENG-014)', '2025-11-16 11:37:19'),
(941, 8, 'Updated item: Connecting Rod (SKU: ENG-004)', '2025-11-16 11:38:04'),
(942, 8, 'Updated item: Coolant Reservoir (SKU: ENG-023)', '2025-11-16 11:39:12'),
(943, 8, 'Updated item: Ecu Module (SKU: ENG-020)', '2025-11-16 11:39:54'),
(944, 8, 'Updated item: Engine Block (SKU: ENG-025)', '2025-11-16 11:40:59'),
(945, 8, 'Updated item: Engine Mount (SKU: ENG-021)', '2025-11-16 11:41:30'),
(946, 8, 'Updated item: Exhaust Manifold (SKU: ENG-017)', '2025-11-16 11:42:24'),
(947, 8, 'Updated item: Fuel Pump (SKU: ENG-013)', '2025-11-16 11:42:50'),
(948, 8, 'Updated item: Gasket Kit (SKU: ENG-006)', '2025-11-16 11:55:57'),
(949, 8, 'Updated item: Ignition Coil (SKU: ENG-012)', '2025-11-16 11:58:00'),
(950, 8, 'Updated item: Intercooler (SKU: ENG-019)', '2025-11-16 11:59:11'),
(951, 8, 'Updated item: Oil Filter (SKU: OF-003)', '2025-11-16 11:59:42'),
(952, 8, 'Updated item: Oil Pump (SKU: ENG-022)', '2025-11-16 12:00:15'),
(953, 8, 'Updated item: Piston Ring (SKU: PR-004)', '2025-11-16 12:00:54'),
(954, 8, 'Updated item: Radiator (SKU: ENG-009)', '2025-11-16 12:02:15'),
(955, 8, 'Updated item: Spark Plug Set (SKU: ENG-011)', '2025-11-16 12:02:59'),
(956, 8, 'Updated item: Thermostat (SKU: ENG-010)', '2025-11-16 12:03:52'),
(957, 8, 'Updated item: Throttle Body (SKU: ENG-015)', '2025-11-16 12:04:47'),
(958, 8, 'Updated item: Timing Chain (SKU: ENG-007)', '2025-11-16 12:06:54'),
(959, 8, 'Updated item: Turbocharger (SKU: ENG-018)', '2025-11-16 12:07:46'),
(960, 8, 'Updated item: Valve Cover (SKU: ENG-024)', '2025-11-16 12:08:34'),
(961, 8, 'Updated item: Valve Set (SKU: ENG-005)', '2025-11-16 12:09:05'),
(962, 8, 'Updated item: Water Pump (SKU: ENG-008)', '2025-11-16 12:10:10'),
(963, 8, 'Deleted item: Helmet Bag (SKU: HLM-014)', '2025-11-16 12:14:05'),
(964, 8, 'Reduced quantity for Brake Booster by 1 (new quantity: 17)', '2025-11-17 14:19:16'),
(965, 8, 'Reduced quantity for Brake Booster by 1 (new quantity: 16)', '2025-11-17 14:20:25'),
(966, 8, 'Updated item: Evo (SKU: BTT-05)', '2025-11-17 14:24:21'),
(967, 8, 'Reduced quantity for Transmission Oil by 1 (new quantity: 87)', '2025-11-17 14:35:49');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('manager','supplier') NOT NULL,
  `company_name` varchar(100) DEFAULT NULL,
  `contact_name` varchar(100) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `last_activity` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `email`, `password`, `role`, `company_name`, `contact_name`, `phone`, `created_at`, `updated_at`, `last_activity`) VALUES
(4, 'SZUKI', 'autoparts@gmail.com', '$2y$10$/tks.Ry7HLS9XTa4q/QC0.JQsMVsjNS2vcd.0mxyC8q7ulCD3o3WS', 'supplier', 'SZUKI', 'Alde', '0999999998', '2025-04-26 12:42:04', '2025-11-12 07:24:34', '2025-11-12 07:24:34'),
(8, 'Nazreen', 'nazreen@gmail.com', '$2y$10$wL9/folM9iCspRXGnOYeBOIy7cCHz/kYfEh98CmB0PF.JQBFw3eea', 'manager', 'SportsZ', 'Dalmacio', '0999999997', '2025-08-28 04:33:09', '2025-11-18 15:04:29', '2025-11-18 15:04:29'),
(10, 'Alde', 'alde@gmail.com', '$2y$10$jSBk5T6LyEQM5TB/4j/cJ.0G3gURpLMungUWJXFE70hyPP7FmQW0G', 'supplier', 'Motolite', 'Charlse Alde', '0999999999', '2025-10-22 03:59:08', '2025-10-29 06:38:03', '1999-12-31 16:00:00'),
(14, 'Efraim', 'efraimantolo.chmsu@gmail.com', '$2y$10$BIII34TaBz2rTMwFbSh0Su3.P5H0VRAQ/J6y1Ihd60fkFL1fPPW9e', 'supplier', 'Motorkoto', 'Efraim', '0999999999', '2025-10-28 16:23:37', '2025-10-28 17:29:00', NULL),
(15, 'gwapo', 'alde.charles22@gmail.com', '$2y$10$PiFPIOlNUy5yrTNVPKWbNeUEVxCK4ePrlh5zfRrrvyvvwoK9W0TC2', 'supplier', 'gwapa', 'Gwapa', '0999999999', '2025-11-12 07:16:55', '2025-11-12 07:16:55', NULL);

-- --------------------------------------------------------

--
-- Structure for view `inventory_reduction_report`
--
DROP TABLE IF EXISTS `inventory_reduction_report`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `inventory_reduction_report`  AS SELECT `ir`.`id` AS `id`, `i`.`name` AS `item_name`, `i`.`sku` AS `sku`, `i`.`category` AS `category`, `ir`.`previous_quantity` AS `previous_quantity`, `ir`.`new_quantity` AS `new_quantity`, `ir`.`change_quantity` AS `change_quantity`, `u`.`username` AS `user`, `ir`.`change_type` AS `action_type`, CASE WHEN `ir`.`change_type` = 'reduction' THEN 'Inventory reduction' ELSE 'Inventory addition' END AS `reason`, `ir`.`report_date` AS `created_at` FROM ((`inventory_reports` `ir` join `inventory` `i` on(`ir`.`item_id` = `i`.`id`)) join `users` `u` on(`ir`.`user_id` = `u`.`id`)) WHERE `ir`.`change_type` = 'reduction' ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `deliveries`
--
ALTER TABLE `deliveries`
  ADD PRIMARY KEY (`id`),
  ADD KEY `supplier_id` (`supplier_id`),
  ADD KEY `item_id` (`item_id`);

--
-- Indexes for table `inventory`
--
ALTER TABLE `inventory`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `sku` (`sku`);

--
-- Indexes for table `inventory_categories`
--
ALTER TABLE `inventory_categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `inventory_reports`
--
ALTER TABLE `inventory_reports`
  ADD PRIMARY KEY (`id`),
  ADD KEY `item_id` (`item_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `messages`
--
ALTER TABLE `messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sender_id` (`sender_id`),
  ADD KEY `receiver_id` (`receiver_id`);

--
-- Indexes for table `monthly_order_summary`
--
ALTER TABLE `monthly_order_summary`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `month_item_supplier` (`month`,`year`,`item_id`,`supplier_id`),
  ADD KEY `item_id` (`item_id`),
  ADD KEY `supplier_id` (`supplier_id`);

--
-- Indexes for table `notification_logs`
--
ALTER TABLE `notification_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `order_reports`
--
ALTER TABLE `order_reports`
  ADD PRIMARY KEY (`id`),
  ADD KEY `delivery_id` (`delivery_id`),
  ADD KEY `supplier_id` (`supplier_id`),
  ADD KEY `item_id` (`item_id`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `token` (`token`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `expires_at` (`expires_at`);

--
-- Indexes for table `stock_alerts`
--
ALTER TABLE `stock_alerts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `item_id` (`item_id`);

--
-- Indexes for table `suppliers`
--
ALTER TABLE `suppliers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `supplier_inventory`
--
ALTER TABLE `supplier_inventory`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `sku` (`sku`),
  ADD KEY `idx_supplier_id` (`supplier_id`),
  ADD KEY `idx_sku` (`sku`),
  ADD KEY `idx_category` (`category`),
  ADD KEY `idx_brand` (`brand`);

--
-- Indexes for table `system_access_logs`
--
ALTER TABLE `system_access_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `deliveries`
--
ALTER TABLE `deliveries`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=110;

--
-- AUTO_INCREMENT for table `inventory`
--
ALTER TABLE `inventory`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=166;

--
-- AUTO_INCREMENT for table `inventory_categories`
--
ALTER TABLE `inventory_categories`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `inventory_reports`
--
ALTER TABLE `inventory_reports`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=143;

--
-- AUTO_INCREMENT for table `messages`
--
ALTER TABLE `messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=544;

--
-- AUTO_INCREMENT for table `monthly_order_summary`
--
ALTER TABLE `monthly_order_summary`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=76;

--
-- AUTO_INCREMENT for table `notification_logs`
--
ALTER TABLE `notification_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=736;

--
-- AUTO_INCREMENT for table `order_reports`
--
ALTER TABLE `order_reports`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=124;

--
-- AUTO_INCREMENT for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `stock_alerts`
--
ALTER TABLE `stock_alerts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT for table `suppliers`
--
ALTER TABLE `suppliers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `supplier_inventory`
--
ALTER TABLE `supplier_inventory`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=174;

--
-- AUTO_INCREMENT for table `system_access_logs`
--
ALTER TABLE `system_access_logs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=968;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `deliveries`
--
ALTER TABLE `deliveries`
  ADD CONSTRAINT `deliveries_ibfk_1` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `deliveries_ibfk_2` FOREIGN KEY (`item_id`) REFERENCES `inventory` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `inventory_reports`
--
ALTER TABLE `inventory_reports`
  ADD CONSTRAINT `inventory_reports_ibfk_1` FOREIGN KEY (`item_id`) REFERENCES `inventory` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `inventory_reports_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `monthly_order_summary`
--
ALTER TABLE `monthly_order_summary`
  ADD CONSTRAINT `monthly_order_summary_ibfk_1` FOREIGN KEY (`item_id`) REFERENCES `inventory` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `monthly_order_summary_ibfk_2` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `notification_logs`
--
ALTER TABLE `notification_logs`
  ADD CONSTRAINT `notification_logs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `order_reports`
--
ALTER TABLE `order_reports`
  ADD CONSTRAINT `order_reports_ibfk_1` FOREIGN KEY (`delivery_id`) REFERENCES `deliveries` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_reports_ibfk_2` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_reports_ibfk_3` FOREIGN KEY (`item_id`) REFERENCES `inventory` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD CONSTRAINT `password_reset_tokens_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `stock_alerts`
--
ALTER TABLE `stock_alerts`
  ADD CONSTRAINT `stock_alerts_ibfk_1` FOREIGN KEY (`item_id`) REFERENCES `inventory` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `suppliers`
--
ALTER TABLE `suppliers`
  ADD CONSTRAINT `suppliers_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `system_access_logs`
--
ALTER TABLE `system_access_logs`
  ADD CONSTRAINT `system_access_logs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
