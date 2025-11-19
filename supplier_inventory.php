<?php
// Set session name BEFORE including config.php (which includes security.php)
session_name('supplier_session');
// Configure secure session settings before starting
require_once 'security.php';
configureSecureSession();
session_start();
require_once 'config.php';
requireLogin();
require_once 'includes/inventory_functions.php';
require_once 'includes/inventory_crud.php';
require_once 'includes/inventory_modals.php';
require_once 'includes/inventory_edit_modal.php';

// Check if user is a supplier
$stmt = $pdo->prepare("SELECT id FROM suppliers WHERE user_id = ?");
$stmt->execute([$_SESSION['user_id']]);
$supplier = $stmt->fetch();

if (!$supplier) {
    header('Location: supplier_dashboard.php');
    exit;
}

$supplier_id = $supplier['id'];

// Process form submissions
$message = '';
$messageType = '';

// Add new item
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_item'])) {
    // Verify CSRF token
    if (!isset($_POST['csrf_token']) || !verifyCSRFToken($_POST['csrf_token'])) {
        $message = "Security validation failed. Please try again.";
        $messageType = "danger";
    } else {
        $result = addInventoryItem($_POST, 'supplier', $supplier_id);
        $message = $result['message'];
        $messageType = $result['type'];
    }
}

// Update item
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_item'])) {
    // Verify CSRF token
    if (!isset($_POST['csrf_token']) || !verifyCSRFToken($_POST['csrf_token'])) {
        $message = "Security validation failed. Please try again.";
        $messageType = "danger";
    } else {
        $id = (int)$_POST['id'];
        $result = updateInventoryItem($id, $_POST, 'supplier', $supplier_id);
        $message = $result['message'];
        $messageType = $result['type'];
    }
}

// Delete item
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['delete_item'])) {
    // Verify CSRF token
    if (!isset($_POST['csrf_token']) || !verifyCSRFToken($_POST['csrf_token'])) {
        $message = "Security validation failed. Please try again.";
        $messageType = "danger";
    } else {
        $id = (int)$_POST['id'];
        $result = deleteInventoryItem($id, 'supplier', $supplier_id);
        $message = $result['message'];
        $messageType = $result['type'];
    }
}

// Get inventory categories
$stmt = $pdo->prepare("SELECT DISTINCT category FROM supplier_inventory WHERE supplier_id = ? ORDER BY category");
$stmt->execute([$supplier_id]);
$categories = $stmt->fetchAll();

// Filters
$category_filter = isset($_GET['category']) ? sanitizeInput($_GET['category']) : '';
$search = isset($_GET['search']) ? sanitizeInput($_GET['search']) : '';

// Get paginated inventory using shared function
$page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$perPage = 10;
$result = getPaginatedInventory('supplier', $supplier_id, $category_filter, $search, $page, $perPage);
$inventory = $result['items'];
$totalItems = $result['totalItems'];
$totalPages = $result['totalPages'];
$page = $result['page'];

// getStockStatus() function is already defined in config.php
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Supplier Inventory - Warehouse Management System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="css/supplier_inventory.css">
    <style>
        /* Midnight Express Theme for Supplier Inventory */
        body {
            background: #1a1a2e !important;
            color: #e8f4fd !important;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        
        .main-content {
            background: #1a1a2e;
            color: #e8f4fd;
            min-height: 100vh;
        }
        
        /* Remove all white backgrounds */
        .card,
        .card-body,
        .table-responsive,
        .table,
        .table tbody,
        .table tbody tr,
        .table tbody td {
            background-color: #16213e !important;
            background: #16213e !important;
        }
        
        .card-header {
            background-color: #2c3e50 !important;
            background: #2c3e50 !important;
        }
        
        .table thead,
        .table thead th {
            background-color: #1a1a2e !important;
            background: #1a1a2e !important;
        }
        
        /* Pagination container - remove white background */
        .pagination-wrap {
            background-color: transparent !important;
            background: transparent !important;
        }
        
        /* Ensure card-body area around pagination is dark */
        .card-body {
            background-color: #16213e !important;
            background: #16213e !important;
        }
        
        /* Remove white from any div containers in card-body */
        .card-body > div {
            background-color: transparent !important;
            background: transparent !important;
        }
        
        /* Remove white from nav and all pagination parent elements */
        nav[aria-label="Inventory pagination"],
        nav[aria-label="Inventory pagination"] *:not(.page-link) {
            background-color: transparent !important;
            background: transparent !important;
        }
        
        /* Force dark background on all Bootstrap card elements - override any white */
        .card.shadow {
            background-color: #16213e !important;
            background: #16213e !important;
        }
        
        
        /* Page Header */
        .page-header {
            background: #16213e;
            border: 1px solid #2c3e50;
            border-radius: 15px;
            padding: 2rem;
            margin-bottom: 2rem;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
            position: relative;
            overflow: hidden;
        }
        
        .page-header::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #17a2b8, #28a745);
            border-radius: 15px 15px 0 0;
        }
        
        .page-header h2 {
            color: #e8f4fd;
            font-weight: 700;
            font-size: 2.5rem;
            margin-bottom: 0.5rem;
            text-shadow: 0 2px 4px rgba(0, 0, 0, 0.3);
        }
        
        .page-header p {
            color: #b8c5d1;
            font-size: 1.1rem;
            margin-bottom: 0;
        }
        
        .page-title {
            color: #e8f4fd;
            font-weight: 700;
            font-size: 2rem;
            margin-bottom: 0;
            text-shadow: 0 2px 4px rgba(0, 0, 0, 0.3);
        }
        
        .page-title i {
            color: #17a2b8;
            margin-right: 0.5rem;
        }
        
        /* Card Styling */
        .card {
            background: #16213e !important;
            border: 1px solid #2c3e50 !important;
            border-radius: 15px !important;
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3) !important;
            transition: all 0.3s ease;
        }
        
        .card:hover {
            transform: translateY(-5px);
            box-shadow: 0 12px 40px rgba(0, 0, 0, 0.4);
        }
        
        .card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #17a2b8, #28a745);
            border-radius: 15px 15px 0 0;
        }
        
        .card-header {
            background: #2c3e50 !important;
            border-bottom: 1px solid #2c3e50 !important;
            border-radius: 15px 15px 0 0 !important;
            padding: 1.5rem !important;
        }
        
        .card-header h6 {
            color: #e8f4fd !important;
            font-weight: 600;
            font-size: 1.1rem;
            margin: 0;
        }
        
        .card-header i {
            color: #17a2b8;
            margin-right: 0.5rem;
        }
        
        .card-body {
            background: #16213e !important;
            color: #e8f4fd;
            padding: 1.5rem;
        }
        
        .table-responsive {
            background: transparent !important;
        }
        
        /* Override Bootstrap default white backgrounds */
        .card.shadow {
            background: #16213e !important;
        }
        
        .card-body .row {
            background: transparent !important;
        }
        
        .card-body form {
            background: transparent !important;
        }
        
        /* Table Styling */
        .table {
            background: #16213e;
            color: #e8f4fd;
            border-radius: 10px;
            overflow: hidden;
        }
        
        .table thead th {
            background: #1a1a2e !important;
            color: #e8f4fd !important;
            border: none !important;
            font-weight: 600;
            text-transform: uppercase;
            font-size: 0.85rem;
            letter-spacing: 0.5px;
            padding: 1rem 0.75rem;
        }
        
        .table thead th i {
            color: #17a2b8;
            margin-right: 0.25rem;
        }
        
        .table tbody td {
            background: #16213e;
            color: #e8f4fd;
            border-bottom: 1px solid #2c3e50;
            vertical-align: middle;
            padding: 1rem 0.75rem;
        }
        
        .table tbody tr:hover {
            background: #1a1a2e;
            color: #e8f4fd;
        }
        
        .table tbody tr:hover td {
            background: #1a1a2e;
        }
        
        /* Item Styling */
        .item-name strong {
            color: #e8f4fd;
            font-weight: 600;
        }
        
        .sku-code {
            background: #1a1a2e;
            color: #e8f4fd;
            padding: 0.25rem 0.5rem;
            border-radius: 6px;
            border: 1px solid #2c3e50;
            font-family: 'Courier New', monospace;
            font-size: 0.85rem;
        }
        
        .quantity-badge {
            background: linear-gradient(135deg, #17a2b8, #138496);
            color: #ffffff;
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-weight: 600;
            font-size: 0.9rem;
        }
        
        .price-display {
            color: #28a745;
            font-weight: 600;
            font-size: 1rem;
        }
        
        /* Badge Styling */
        .badge.bg-info {
            background: linear-gradient(135deg, #17a2b8, #138496) !important;
            color: #ffffff !important;
        }
        
        .badge.bg-success {
            background: linear-gradient(135deg, #28a745, #1e7e34) !important;
            color: #ffffff !important;
        }
        
        .badge.bg-warning {
            background: linear-gradient(135deg, #ffc107, #e0a800) !important;
            color: #000000 !important;
        }
        
        .badge.bg-danger {
            background: linear-gradient(135deg, #dc3545, #c82333) !important;
            color: #ffffff !important;
        }
        
        /* Action Buttons */
        .action-buttons {
            display: flex;
            gap: 0.5rem;
            align-items: center;
        }
        
        .btn-sm {
            padding: 0.5rem 0.75rem;
            font-size: 0.85rem;
            border-radius: 8px;
            transition: all 0.3s ease;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, #17a2b8, #138496);
            border: none;
            color: #ffffff;
        }
        
        .btn-primary:hover {
            background: linear-gradient(135deg, #138496, #0f6674);
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(23, 162, 184, 0.3);
        }
        
        .btn-success {
            background: linear-gradient(135deg, #28a745, #1e7e34);
            border: none;
            color: #ffffff;
        }
        
        .btn-success:hover {
            background: linear-gradient(135deg, #1e7e34, #155724);
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(40, 167, 69, 0.3);
        }
        
        .btn-danger {
            background: linear-gradient(135deg, #dc3545, #c82333);
            border: none;
            color: #ffffff;
        }
        
        .btn-danger:hover {
            background: linear-gradient(135deg, #c82333, #bd2130);
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(220, 53, 69, 0.3);
        }
        
        /* Header Buttons */
        .btn {
            border-radius: 10px;
            font-weight: 600;
            padding: 0.75rem 1.5rem;
            transition: all 0.3s ease;
            border: none;
        }
        
        .btn:hover {
            transform: translateY(-2px);
        }
        
        /* Form Controls */
        .form-control, .form-select {
            background: #1a1a2e;
            color: #e8f4fd;
            border: 1px solid #2c3e50;
            border-radius: 8px;
            padding: 0.75rem;
            transition: all 0.3s ease;
        }
        
        .form-control:focus, .form-select:focus {
            background: #1a1a2e;
            color: #e8f4fd;
            border-color: #17a2b8;
            box-shadow: 0 0 0 0.2rem rgba(23, 162, 184, 0.25);
        }
        
        .form-control::placeholder {
            color: #b8c5d1;
        }
        
        /* Filter Section */
        .row.mb-4 {
            background: #1a1a2e;
            border: 1px solid #2c3e50;
            border-radius: 10px;
            padding: 1.5rem;
            margin-bottom: 1.5rem;
        }
        
        .form-label {
            color: #e8f4fd;
            font-weight: 600;
            margin-bottom: 0.5rem;
            white-space: nowrap;
        }
        
        .form-label i {
            color: #17a2b8;
            margin-right: 0.25rem;
        }
        
        .btn-outline-primary {
            background: transparent;
            color: #17a2b8;
            border: 1px solid #17a2b8;
            border-radius: 8px;
            transition: all 0.3s ease;
        }
        
        .btn-outline-primary:hover {
            background: #17a2b8;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(23, 162, 184, 0.3);
        }
        
        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem 2rem;
            color: #b8c5d1;
        }
        
        .empty-icon {
            font-size: 4rem;
            color: #6c757d;
            margin-bottom: 1rem;
        }
        
        .empty-title {
            color: #e8f4fd;
            font-weight: 600;
            margin-bottom: 0.5rem;
        }
        
        .empty-message {
            color: #b8c5d1;
            margin-bottom: 0;
        }
        
        
        /* Pagination - Midnight Express Theme */
        .pagination-wrap {
            margin-top: 2rem;
        }
        
        .pagination {
            margin-bottom: 0;
            background: transparent !important;
        }
        
        .page-item {
            background: transparent !important;
        }
        
        .page-link {
            background: #16213e !important;
            background-color: #16213e !important;
            color: #e8f4fd;
            border: 1px solid #2c3e50;
            padding: 0.5rem 1rem;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        
        .page-link:hover {
            background: #17a2b8 !important;
            background-color: #17a2b8 !important;
            color: #ffffff;
            border-color: #17a2b8;
            transform: translateY(-2px);
        }
        
        .page-item.disabled .page-link {
            background: #2c3e50 !important;
            background-color: #2c3e50 !important;
            color: #6c757d;
            border-color: #2c3e50;
            cursor: not-allowed;
            opacity: 0.6;
        }
        
        .page-item.active .page-link {
            background: linear-gradient(135deg, #17a2b8, #138496) !important;
            background-color: transparent !important;
            color: #ffffff;
            border-color: #17a2b8;
            font-weight: 600;
        }
        
        /* Force remove any white backgrounds from pagination containers */
        .pagination,
        .pagination ul,
        .pagination li {
            background: transparent !important;
            background-color: transparent !important;
        }
        
        /* Modal Styling */
        .modal-content {
            background: #16213e;
            color: #e8f4fd;
            border: 1px solid #2c3e50;
            border-radius: 15px;
        }
        
        .modal-header {
            background: #2c3e50;
            color: #e8f4fd;
            border-bottom: 1px solid #2c3e50;
            border-radius: 15px 15px 0 0;
        }
        
        .modal-title {
            color: #e8f4fd;
            font-weight: 600;
        }
        
        .modal-title i {
            color: #17a2b8;
        }
        
        .modal-body {
            background: #16213e;
            color: #e8f4fd;
        }
        
        .modal-footer {
            background: #16213e;
            color: #e8f4fd;
            border-top: 1px solid #2c3e50;
            border-radius: 0 0 15px 15px;
        }
        
        .btn-secondary {
            background: linear-gradient(135deg, #6c757d, #495057);
            border: none;
            color: #ffffff;
        }
        
        .btn-secondary:hover {
            background: linear-gradient(135deg, #5a6268, #343a40);
            transform: translateY(-2px);
        }
        
        /* Alert Styling */
        .alert {
            border-radius: 10px;
            border: none;
            font-weight: 500;
        }
        
        .alert-success {
            background: linear-gradient(135deg, #d4edda, #c3e6cb);
            color: #155724;
        }
        
        .alert-danger {
            background: linear-gradient(135deg, #f8d7da, #f5c6cb);
            color: #721c24;
        }
        
        /* Animation */
        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .card {
            animation: fadeInUp 0.6s ease-out;
        }
        
        /* Textarea Styling */
        textarea.form-control {
            background: #1a1a2e !important;
            color: #e8f4fd !important;
            border: 1px solid #2c3e50 !important;
            border-radius: 8px !important;
            padding: 1rem 0.75rem !important;
            min-height: 120px !important;
            resize: vertical !important;
            transition: all 0.3s ease !important;
            font-family: inherit !important;
            line-height: 1.5 !important;
        }
        
        textarea.form-control:focus {
            background: #1a1a2e !important;
            color: #e8f4fd !important;
            border-color: #17a2b8 !important;
            box-shadow: 0 0 0 0.2rem rgba(23, 162, 184, 0.25) !important;
            outline: none !important;
        }
        
        textarea.form-control::placeholder {
            color: #6c757d !important;
            padding-bottom: 1rem !important;
        }
        
        /* Form-floating textarea specific styling */
        .form-floating > textarea.form-control {
            padding: 1rem 0.75rem 1rem 0.75rem !important;
            min-height: 120px !important;
        }
        
        .form-floating > textarea.form-control:focus {
            padding: 1rem 0.75rem 1rem 0.75rem !important;
        }
        
        .form-floating > textarea.form-control:focus ~ label {
            color: #17a2b8 !important;
            transform: none !important;
        }
        
        .form-floating > textarea.form-control:not(:placeholder-shown) ~ label {
            transform: none !important;
        }
        
        /* Textarea in modals */
        .modal textarea.form-control {
            background: #1a1a2e !important;
            color: #e8f4fd !important;
            border: 1px solid #2c3e50 !important;
            border-radius: 8px !important;
            padding: 1rem 0.75rem !important;
            min-height: 120px !important;
        }
        
        .modal textarea.form-control:focus {
            background: #1a1a2e !important;
            color: #e8f4fd !important;
            border-color: #17a2b8 !important;
            box-shadow: 0 0 0 0.2rem rgba(23, 162, 184, 0.25) !important;
        }
        
        .modal textarea.form-control::placeholder {
            color: #6c757d !important;
            padding-bottom: 1rem !important;
        }
        
        /* Character counter styling */
        .char-counter {
            color: #b8c5d1;
            font-size: 0.875rem;
            margin-top: 0.5rem;
            text-align: right;
        }
        
        .char-counter.warning {
            color: #ffc107;
        }
        
        .char-counter.danger {
            color: #dc3545;
        }
        
        /* Textarea container spacing */
        .textarea-container {
            margin-bottom: 1.5rem;
        }
        
        .textarea-container .form-label {
            margin-bottom: 0.75rem;
            color: #e8f4fd;
            font-weight: 600;
        }
        
        .textarea-container .form-label i {
            color: #17a2b8;
            margin-right: 0.25rem;
        }
    </style>
</head>
<body>
    <div class="wrapper">
        <!-- Sidebar -->
        <?php include 'includes/supplier_sidebar.php'; ?>
        
        <!-- Main Content -->
        <div class="main-content">
            <?php include 'includes/supplier_header.php'; ?>
            
            <div class="container-fluid px-4">
                <!-- Page Header -->
                <div class="page-header text-center mb-4">
                    <h2 class="page-title">
                        <i class="bi bi-box-seam-fill"></i>Inventory Management
                    </h2>
                    <p style="color: #e8f4fd;">Manage your inventory items and track stock levels</p>
                </div>
                
                <!-- Action Buttons -->
                <div class="row mb-4">
                    <div class="col-12">
                        <div class="d-flex justify-content-end gap-3">
                            <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addItemModal">
                                <i class="bi bi-plus-lg me-2"></i>Add New Item
                            </button>
                        </div>
                    </div>
                </div>
                
                <?php if (!empty($message)): ?>
                    <div class="alert alert-<?php echo $messageType; ?> alert-dismissible fade show mt-3" role="alert">
                        <i class="bi bi-info-circle me-2"></i><?php echo $message; ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                <?php endif; ?>
                
                <div class="card shadow mb-4 mt-3">
                    <div class="card-header py-3">
                        <h6 class="m-0 font-weight-bold text-primary">
                            <i class="bi bi-list-ul me-2"></i>Inventory Items
                        </h6>
                    </div>
                    <div class="card-body">
                        <!-- Filters Section -->
                        <div class="row mb-4">
                            <div class="col-md-6">
                                <!-- Category Filter -->
                                <form action="" method="GET" class="mb-3">
                                    <div class="d-flex align-items-center">
                                        <label class="form-label me-3 mb-0 fw-semibold">
                                            <i class="bi bi-funnel me-1"></i>Filter by Category:
                                        </label>
                                        <select name="category" class="form-select" onchange="this.form.submit()" style="max-width: 200px;">
                                            <option value="">All Categories</option>
                                            <?php foreach ($categories as $cat): ?>
                                                <option value="<?php echo htmlspecialchars($cat['category']); ?>" <?php echo $category_filter === $cat['category'] ? 'selected' : ''; ?>>
                                                    <?php echo htmlspecialchars($cat['category']); ?>
                                                </option>
                                            <?php endforeach; ?>
                                        </select>
                                    </div>
                                </form>
                            </div>
                            <div class="col-md-6">
                                <!-- Search Bar -->
                                <form action="" method="GET" class="mb-3">
                                    <div class="d-flex align-items-center">
                                        <label class="form-label me-3 mb-0 fw-semibold">
                                            <i class="bi bi-search me-1"></i>Search:
                                        </label>
                                        <input type="text" name="search" class="form-control me-2" placeholder="Search items..." value="<?php echo htmlspecialchars($search); ?>" style="max-width: 250px;">
                                        <button type="submit" class="btn btn-outline-primary">
                                            <i class="bi bi-search"></i>
                                        </button>
                                    </div>
                                </form>
                            </div>
                        </div>
                        <div class="table-responsive">
                            <table class="table table-bordered" width="100%" cellspacing="0">
                                <thead>
                                    <tr>
                                        <th><i class="bi bi-tag-fill me-1"></i>Item Name</th>
                                        <th><i class="bi bi-building me-1"></i>Brand</th>
                                        <th><i class="bi bi-grid-3x3-gap-fill me-1"></i>Category</th>
                                        <th><i class="bi bi-upc-scan me-1"></i>SKU</th>
                                        <th><i class="bi bi-123 me-1"></i>Quantity</th>
                                        <th><span style="font-weight: 600;">₱</span> Price</th>
                                        <th><i class="bi bi-info-circle-fill me-1"></i>Status</th>
                                        <th><i class="bi bi-gear-fill me-1"></i>Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <?php if (count($inventory) > 0): ?>
                                        <?php foreach ($inventory as $item): ?>
                                            <tr>
                                                <td>
                                                    <div class="item-name">
                                                        <strong><?php echo htmlspecialchars($item['item_name']); ?></strong>
                                                    </div>
                                                </td>
                                                <td><?php echo htmlspecialchars($item['brand']); ?></td>
                                                <td>
                                                    <span class="badge bg-info"><?php echo htmlspecialchars($item['category']); ?></span>
                                                </td>
                                                <td>
                                                    <code class="sku-code"><?php echo htmlspecialchars($item['sku']); ?></code>
                                                </td>
                                                <td>
                                                    <span class="quantity-badge"><?php echo (int)$item['quantity']; ?></span>
                                                </td>
                                                <td>
                                                    <span class="price-display">₱<?php echo number_format($item['price'], 2); ?></span>
                                                </td>
                                                <td>
                                                    <?php 
                                                    $status = getStockStatus($item['quantity']);
                                                    $statusClass = $status === 'In Stock' ? 'success' : ($status === 'Low Stock' ? 'warning' : 'danger');
                                                    ?>
                                                    <span class="badge bg-<?php echo $statusClass; ?>">
                                                        <i class="bi bi-circle-fill me-1"></i><?php echo $status; ?>
                                                    </span>
                                                </td>
                                                <td>
                                                    <div class="action-buttons">
                                                        <button type="button" class="btn btn-sm btn-primary edit-btn" 
                                                                data-id="<?php echo $item['id']; ?>"
                                                                data-item-name="<?php echo htmlspecialchars($item['item_name']); ?>"
                                                                data-brand="<?php echo htmlspecialchars($item['brand']); ?>"
                                                                data-category="<?php echo htmlspecialchars($item['category']); ?>"
                                                                data-sku="<?php echo htmlspecialchars($item['sku']); ?>"
                                                                data-quantity="<?php echo htmlspecialchars($item['quantity']); ?>"
                                                                data-price="<?php echo htmlspecialchars($item['price']); ?>">
                                                            <i class="bi bi-pencil-fill"></i>
                                                        </button>
                                                        <button type="button" class="btn btn-sm btn-danger delete-btn" 
                                                                data-id="<?php echo $item['id']; ?>"
                                                                data-item-name="<?php echo htmlspecialchars($item['item_name']); ?>">
                                                            <i class="bi bi-trash-fill"></i>
                                                        </button>
                                                    </div>
                                                </td>
                                            </tr>
                                        <?php endforeach; ?>
                                    <?php else: ?>
                                        <tr>
                                            <td colspan="8" class="text-center empty-state">
                                                <div class="empty-icon">
                                                    <i class="bi bi-box-seam"></i>
                                                </div>
                                                <h5 class="empty-title">No inventory items found</h5>
                                                <p class="empty-message">Start by adding your first inventory item.</p>
                                            </td>
                                        </tr>
                                    <?php endif; ?>
                                </tbody>
                            </table>
                        </div>

                        <!-- Border line separator -->
                        <div style="border-bottom: 2px solid #13508d; margin: 1rem 0;"></div>

                        <!-- Pagination (Previous / Next with centered page number) -->
                        <?php if ($totalPages > 1): ?>
                            <div class="d-flex justify-content-end mt-3 pagination-wrap align-items-center">
                                <?php
                                    $baseParams = [];
                                    if ($category_filter !== '') $baseParams['category'] = $category_filter;
                                    if ($search !== '') $baseParams['search'] = $search;
                                ?>
                                <nav aria-label="Inventory pagination">
                                    <ul class="pagination mb-0">
                                        <!-- Previous Button -->
                                        <?php if ($page > 1): ?>
                                            <?php $prevParams = array_merge($baseParams, ['page' => $page - 1]); ?>
                                            <li class="page-item">
                                                <a class="page-link" href="?<?php echo http_build_query($prevParams); ?>" aria-label="Previous">
                                                    &laquo; Previous
                                                </a>
                                            </li>
                                        <?php else: ?>
                                            <li class="page-item disabled">
                                                <span class="page-link">&laquo; Previous</span>
                                            </li>
                                        <?php endif; ?>

                                        <!-- Centered page indicator -->
                                        <li class="page-item active">
                                            <span class="page-link"><?php echo $page; ?></span>
                                        </li>

                                        <!-- Next Button -->
                                        <?php if ($page < $totalPages): ?>
                                            <?php $nextParams = array_merge($baseParams, ['page' => $page + 1]); ?>
                                            <li class="page-item">
                                                <a class="page-link" href="?<?php echo http_build_query($nextParams); ?>" aria-label="Next">
                                                    Next &raquo;
                                                </a>
                                            </li>
                                        <?php else: ?>
                                            <li class="page-item disabled">
                                                <span class="page-link">Next &raquo;</span>
                                            </li>
                                        <?php endif; ?>
                                    </ul>
                                </nav>
                            </div>
                        <?php endif; ?>
                     </div>
                 </div>
             </div>
         </div>
     </div>
    
    <?php 
    renderAddItemModal('supplier', []);
    renderEditItemModal('supplier', []);
    renderDeleteItemModal('supplier');
    ?>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/common.js"></script>
    <script src="js/supplier_inventory.js"></script>
</body>
</html>
