<?php
// Set session name BEFORE including config.php (which includes security.php)
session_name('manager_session');
// Configure secure session settings before starting
require_once 'security.php';
configureSecureSession();
session_start();

// Increase PHP upload limits for image uploads (10MB)
// Note: These may not work on all servers - check php.ini if uploads fail
@ini_set('upload_max_filesize', '10M');
@ini_set('post_max_size', '12M'); // Should be slightly larger than upload_max_filesize
@ini_set('max_execution_time', '300'); // Increase execution time for large uploads
@ini_set('memory_limit', '128M'); // Ensure sufficient memory

require_once 'config.php';
requireLogin();
require_once 'includes/inventory_functions.php';
require_once 'includes/inventory_crud.php';
require_once 'includes/inventory_modals.php';
require_once 'includes/inventory_edit_modal.php';
require_once 'includes/error_modal.php';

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
        $result = addInventoryItem($_POST, 'manager');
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
        $result = updateInventoryItem($id, $_POST, 'manager');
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
        $result = deleteInventoryItem($id, 'manager');
        $message = $result['message'];
        $messageType = $result['type'];
    }
}

// Add new category
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_category'])) {
    // Verify CSRF token
    if (!isset($_POST['csrf_token']) || !verifyCSRFToken($_POST['csrf_token'])) {
        $message = "Security validation failed. Please try again.";
        $messageType = "danger";
    } else {
        $categoryName = sanitizeInput($_POST['category_name']);

        // Validate input
        if (empty($categoryName)) {
            $message = "Category name cannot be empty";
            $messageType = "danger";
        } elseif (strlen($categoryName) > 100) {
            $message = "Category name cannot exceed 100 characters";
            $messageType = "danger";
        } else {
            try {
                // Check if category already exists
                $stmt = $pdo->prepare("SELECT COUNT(*) FROM inventory_categories WHERE name = ?");
                $stmt->execute([$categoryName]);
                $count = $stmt->fetchColumn();

                if ($count > 0) {
                    $message = "Category already exists";
                    $messageType = "danger";
                } else {
                    // Insert new category
                    $stmt = $pdo->prepare("INSERT INTO inventory_categories (name) VALUES (?)");
                    $stmt->execute([$categoryName]);

                    $message = "Category added successfully";
                    $messageType = "success";
                }
            } catch (PDOException $e) {
                $message = "Database error: " . $e->getMessage();
                $messageType = "danger";
            }
        }
    }
}

// Delete category
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['delete_category'])) {
    // Verify CSRF token
    if (!isset($_POST['csrf_token']) || !verifyCSRFToken($_POST['csrf_token'])) {
        $message = "Security validation failed. Please try again.";
        $messageType = "danger";
    } else {
        $categoryName = sanitizeInput($_POST['delete_category']);

        try {
            // Check if the category exists
            $stmt = $pdo->prepare("SELECT COUNT(*) FROM inventory_categories WHERE name = ?");
            $stmt->execute([$categoryName]);
            $count = $stmt->fetchColumn();

            if ($count > 0) {
                // Delete the category
                $stmt = $pdo->prepare("DELETE FROM inventory_categories WHERE name = ?");
                $stmt->execute([$categoryName]);

                $message = "Category deleted successfully";
                $messageType = "success";
            } else {
                $message = "Category not found";
                $messageType = "danger";
            }
        } catch (PDOException $e) {
            $message = "Database error: " . $e->getMessage();
            $messageType = "danger";
        }
    }
}

// Update quantity only (click quantity to open modal and submit)
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_quantity'])) {
    // Verify CSRF token
    if (!isset($_POST['csrf_token']) || !verifyCSRFToken($_POST['csrf_token'])) {
        $message = "Security validation failed. Please try again.";
        $messageType = "danger";
    } else {
        $id = isset($_POST['quantity_item_id']) ? (int)$_POST['quantity_item_id'] : 0;
        $quantity = isset($_POST['quantity_value']) ? max(0, (int)$_POST['quantity_value']) : 0;

        // enforce maximum 200
        if ($quantity > 200) {
            $quantity = 200; // clamp
            $message = "Quantity capped to maximum of 200.";
            $messageType = "warning";
        }

        try {
            $stmt = $pdo->prepare("UPDATE inventory SET quantity = ? WHERE id = ?");
            $stmt->execute([$quantity, $id]);

            // Log the activity
            logSystemActivity("Updated quantity for item ID {$id} to {$quantity}");

            if (empty($message)) {
                $message = "Quantity updated successfully";
                $messageType = "success";
            }
        } catch (PDOException $e) {
            $message = "Database error: " . $e->getMessage();
            $messageType = "danger";
        }
    }
}

// Get inventory categories
$stmt = $pdo->query("SELECT name FROM inventory_categories ORDER BY name");
$categories = $stmt->fetchAll();

// Filters
$category_filter = isset($_GET['category']) ? sanitizeInput($_GET['category']) : '';
$search = isset($_GET['search']) ? sanitizeInput($_GET['search']) : '';

// Get paginated inventory using shared function
$page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$perPage = 10;
$result = getPaginatedInventory('manager', null, $category_filter, $search, $page, $perPage);
$inventory = $result['items'];
$totalItems = $result['totalItems'];
$totalPages = $result['totalPages'];
$page = $result['page'];
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inventory - Warehouse Management System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link rel="stylesheet" href="css/inventory.css">
</head>
<body style="background: #1a1a2e;">
    <div class="wrapper">
        <!-- Sidebar -->
        <?php include 'includes/sidebar.php'; ?>
        
        <!-- Main Content -->
        <div class="main-content" style="background: #1a1a2e;">
            <?php include 'includes/header.php'; ?>
            
            <div class="container-fluid px-4" style="background: #1a1a2e;">
                <div class="row mt-4">
                    <div class="col-12">
                        <div class="d-flex align-items-center mb-4">
                            <div class="me-3">
                                <i class="bi bi-box-seam" style="font-size: 2.5rem; color: #e8f4fd;"></i>
                            </div>
                            <div class="flex-grow-1">
                                <h2 class="mb-1 fw-bold" style="color: #e8f4fd;">Inventory Management</h2>
                                <p class="mb-0" style="color: #b8c5d1;">Manage your warehouse inventory items</p>
                            </div>
                            <div>
                                <!-- Add Item Button -->
                                <button type="button" class="btn" data-bs-toggle="modal" data-bs-target="#addItemModal" 
                                        style="border-radius: 10px; background: #2c3e50; border: none; color: #e8f4fd;">
                                    <i class="bi bi-plus-lg me-2"></i> Add Item
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
                
                <?php if (!empty($message)): ?>
                    <div class="alert alert-<?php echo $messageType; ?> alert-dismissible fade show mt-3" role="alert">
                        <?php echo $message; ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                    </div>
                <?php endif; ?>
                
                <div class="card border-0 mb-4 mt-3" style="border-radius: 15px; background: #16213e; border: 1px solid #2c3e50;">
                    <div class="card-header py-4 d-flex justify-content-between align-items-center" style="background: #16213e; border-radius: 15px 15px 0 0; border-bottom: 1px solid #2c3e50;">
                        <h6 class="m-0 fw-bold fs-5" style="color: #e8f4fd;">
                            <i class="bi bi-box-seam me-2"></i>Inventory Items
                        </h6>
                        <div class="d-flex gap-2">
                            <!-- Add Category Button -->
                            <button type="button" class="btn btn-sm" data-bs-toggle="modal" data-bs-target="#addCategoryModal" style="border-radius: 8px; background: #2c3e50; color: #e8f4fd; border: none;">
                                <i class="bi bi-plus-circle me-1"></i> Add Category
                            </button>

                            <!-- Category Filter Dropdown -->
                            <form action="" method="GET" class="d-flex">
                                <select name="category" class="form-select me-2" onchange="this.form.submit()" style="border-radius: 8px; border: 1px solid #2c3e50; background: #1a1a2e; color: #e8f4fd;">
                                    <option value="">All Categories</option>
                                    <?php foreach ($categories as $cat): ?>
                                        <option value="<?php echo htmlspecialchars($cat['name']); ?>" <?php echo $category_filter === $cat['name'] ? 'selected' : ''; ?>>
                                            <?php echo htmlspecialchars($cat['name']); ?>
                                        </option>
                                    <?php endforeach; ?>
                                </select>
                            </form>

                            <!-- Search Bar -->
                            <form action="" method="GET" class="d-flex">
                                <div class="input-group">
                                    <input type="text" name="search" class="form-control" placeholder="Search items..." value="<?php echo htmlspecialchars($search); ?>" style="border-radius: 8px 0 0 8px; border: 1px solid #2c3e50; background: #1a1a2e; color: #e8f4fd;">
                                    <button type="submit" class="btn" style="border-radius: 0 8px 8px 0; background: #2c3e50; color: #e8f4fd; border: none;">
                                        <i class="bi bi-search"></i>
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                    <div class="card-body p-2" style="background: #16213e;">
                        <div class="table-responsive" style="max-width: 100%; overflow-x: auto;">
                            <table class="table table-hover" width="100%" cellspacing="0" style="border-radius: 10px; overflow: hidden; color: #e8f4fd;">
                                <thead style="background: #1a1a2e;">
                                    <tr>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 90px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <i class="bi bi-image me-1"></i>Photo
                                        </th>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 130px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <i class="bi bi-tag me-1"></i>Part Name
                                        </th>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 90px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <i class="bi bi-award me-1"></i>Brand
                                        </th>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 90px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <i class="bi bi-grid me-1"></i>Category
                                        </th>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 90px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <i class="bi bi-upc me-1"></i>SKU
                                        </th>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 70px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <i class="bi bi-box me-1"></i>Qty
                                        </th>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 110px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <span style="font-weight: 600;">₱</span> Price / Total
                                        </th>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 100px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <i class="bi bi-geo-alt me-1"></i>Location
                                        </th>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 180px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <i class="bi bi-card-text me-1"></i>Description
                                        </th>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 90px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <i class="bi bi-circle-fill me-1"></i>Status
                                        </th>
                                        <th class="border-0 py-2 px-1 text-center" style="font-weight: 600; color: #e8f4fd; white-space: nowrap; width: 100px; border-color: #2c3e50; font-size: 0.85rem;">
                                            <i class="bi bi-gear me-1"></i>Actions
                                        </th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <?php if (count($inventory) > 0): ?>
                                        <?php foreach ($inventory as $item): ?>
                                            <tr class="align-middle" style="border-bottom: 1px solid #2c3e50;">
                                                <td class="py-2 px-1 text-center" style="width: 90px;">
                                                    <?php if (!empty($item['photo'])): ?>
                                                        <div style="width:60px;height:60px;overflow:hidden;border-radius:6px;border:2px solid #2c3e50;display:flex;align-items:center;justify-content:center;background: #1a1a2e; margin: 0 auto;">
                                                            <img src="<?php echo htmlspecialchars($item['photo']); ?>" alt="Photo"
                                                                 style="width:100%;height:100%;object-fit:cover;object-position:center;">
                                                        </div>
                                                    <?php else: ?>
                                                        <div style="width:60px;height:60px;border-radius:6px;border:2px dashed #2c3e50;display:flex;align-items:center;justify-content:center;background: #1a1a2e; margin: 0 auto;">
                                                            <span class="fw-medium" style="font-size: 0.65rem; color: #b8c5d1;">
                                                                <i class="bi bi-image d-block mb-1" style="font-size: 0.9rem;"></i>
                                                                No photo
                                                            </span>
                                                        </div>
                                                    <?php endif; ?>
                                                </td>
                                                <td class="py-2 px-1 text-left" style="width: 130px;">
                                                    <div class="fw-semibold" style="font-size: 0.8rem; color: #e8f4fd; line-height: 1.3; word-wrap: break-word;">
                                                        <?php echo htmlspecialchars($item['name']); ?>
                                                    </div>
                                                </td>
                                                <td class="py-2 px-1 text-center" style="width: 90px;">
                                                    <span class="badge" style="font-size: 0.7rem; padding: 0.25rem 0.4rem; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 85px; display: inline-block; background: #2c3e50; color: #e8f4fd;">
                                                        <?php echo htmlspecialchars($item['brand']); ?>
                                                    </span>
                                                </td>
                                                <td class="py-2 px-1 text-center" style="width: 90px;">
                                                    <span class="badge" style="font-size: 0.7rem; padding: 0.25rem 0.4rem; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 85px; display: inline-block; background: #17a2b8; color: #ffffff;">
                                                        <?php echo htmlspecialchars($item['category']); ?>
                                                    </span>
                                                </td>
                                                <td class="py-2 px-1 text-center" style="width: 90px;">
                                                    <code style="font-size: 0.7rem; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 85px; display: inline-block; background: #1a1a2e; color: #e8f4fd; border: 1px solid #2c3e50; padding: 0.2rem 0.4rem; border-radius: 4px;">
                                                        <?php echo htmlspecialchars($item['sku']); ?>
                                                    </code>
                                                </td>
                                                <td class="py-2 px-1 text-center" style="width: 70px;">
                                                    <!-- clickable quantity opens offcanvas to edit quantity only -->
                                                    <button type="button" class="btn btn-sm edit-quantity-btn fw-semibold"
                                                            data-id="<?php echo $item['id']; ?>"
                                                            data-quantity="<?php echo (int)$item['quantity']; ?>"
                                                            style="border-radius: 6px; min-width: 45px; font-size: 0.75rem; padding: 0.2rem 0.4rem; background: #2c3e50; color: #e8f4fd; border: none;">
                                                        <i class="bi bi-box me-1"></i><?php echo (int)$item['quantity']; ?>
                                                    </button>
                                                </td>
                                                <td class="py-2 px-1 text-center" style="width: 110px;">
                                                    <?php
                                                        $itemPrice = isset($item['price']) ? (float)$item['price'] : 0;
                                                        $itemQuantity = isset($item['quantity']) ? (int)$item['quantity'] : 0;
                                                        $itemTotal = $itemPrice * $itemQuantity;
                                                    ?>
                                                    <div class="d-flex flex-column gap-1 align-items-center">
                                                        <span class="fw-bold" style="font-size: 0.85rem; white-space: nowrap; color: #28a745; background: linear-gradient(135deg, rgba(40, 167, 69, 0.15) 0%, rgba(40, 167, 69, 0.1) 100%); padding: 0.25rem 0.5rem; border-radius: 6px; border: 1px solid rgba(40, 167, 69, 0.3); display: inline-block;">
                                                            ₱<?php echo number_format($itemPrice, 2); ?>
                                                        </span>
                                                        <small class="fw-semibold" style="font-size: 0.7rem; color: #e8f4fd; background: rgba(23, 162, 184, 0.2); border: 1px solid rgba(23, 162, 184, 0.4); border-radius: 4px; padding: 0.15rem 0.4rem;">
                                                            Total: ₱<?php echo number_format($itemTotal, 2); ?>
                                                        </small>
                                                    </div>
                                                </td>
                                                <td class="py-2 px-1 text-center" style="width: 100px;">
                                                    <div class="d-flex align-items-center justify-content-center">
                                                        <i class="bi bi-geo-alt-fill me-1" style="font-size: 0.75rem; color: #b8c5d1;"></i>
                                                        <span style="white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 85px; display: inline-block; font-size: 0.75rem; color: #b8c5d1;"><?php echo htmlspecialchars($item['location']); ?></span>
                                                    </div>
                                                </td>
                                                <td class="py-2 px-1 text-left" style="width: 180px; max-width: 180px;">
                                                    <?php if (!empty($item['description'])): ?>
                                                        <div style="max-width: 175px;">
                                                            <span style="font-size: 0.75rem; color: #b8c5d1; display: -webkit-box; -webkit-line-clamp: 3; -webkit-box-orient: vertical; overflow: hidden; text-overflow: ellipsis; line-height: 1.4; word-wrap: break-word; word-break: break-word;" 
                                                                  title="<?php echo htmlspecialchars($item['description']); ?>"
                                                                  data-bs-toggle="tooltip" 
                                                                  data-bs-placement="top"
                                                                  data-bs-html="true">
                                                                <?php echo htmlspecialchars($item['description']); ?>
                                                            </span>
                                                        </div>
                                                    <?php else: ?>
                                                        <span style="font-size: 0.75rem; color: #6c757d; font-style: italic;">No description</span>
                                                    <?php endif; ?>
                                                </td>
                                                <td class="py-2 px-1 text-center" style="width: 90px;">
                                                    <?php 
                                                    $status = getStockStatus($item['quantity']);
                                                    $statusClass = $status === 'In Stock' ? 'success' : ($status === 'Low Stock' ? 'warning' : 'danger');
                                                    $statusIcon = $status === 'In Stock' ? 'check-circle' : ($status === 'Low Stock' ? 'exclamation-triangle' : 'x-circle');
                                                    $statusColor = $status === 'In Stock' ? '#28a745' : ($status === 'Low Stock' ? '#ffc107' : '#dc3545');
                                                    $textColor = $status === 'Low Stock' ? '#000000' : '#ffffff';
                                                    ?>
                                                    <span class="badge d-flex align-items-center justify-content-center" style="font-size: 0.7rem; padding: 0.25rem 0.4rem; border-radius: 6px; white-space: nowrap; background: <?php echo $statusColor; ?>; color: <?php echo $textColor; ?>;">
                                                        <i class="bi bi-<?php echo $statusIcon; ?> me-1"></i><?php echo $status; ?>
                                                    </span>
                                                </td>
                                                <td class="py-2 px-1 text-center" style="width: 100px;">
                                                    <div class="btn-group d-flex justify-content-center" role="group">
                                                        <button type="button" class="btn btn-sm edit-btn" 
                                                                data-id="<?php echo $item['id']; ?>"
                                                                data-name="<?php echo htmlspecialchars($item['name']); ?>"
                                                                data-brand="<?php echo htmlspecialchars($item['brand']); ?>"
                                                                data-category="<?php echo htmlspecialchars($item['category']); ?>"
                                                                data-sku="<?php echo htmlspecialchars($item['sku']); ?>"
                                                                data-quantity="<?php echo htmlspecialchars($item['quantity']); ?>"
                                                                data-price="<?php echo htmlspecialchars($item['price']); ?>"
                                                                data-location="<?php echo htmlspecialchars($item['location']); ?>"
                                                                data-photo="<?php echo htmlspecialchars($item['photo'] ?? ''); ?>"
                                                                data-description="<?php echo htmlspecialchars($item['description'] ?? ''); ?>"
                                                                style="border-radius: 6px 0 0 6px; font-size: 0.75rem; padding: 0.2rem 0.35rem; background: #17a2b8; color: #ffffff; border: none;">
                                                            <i class="bi bi-pencil-square"></i>
                                                        </button>
                                                        <button type="button" class="btn btn-sm delete-btn" 
                                                                data-id="<?php echo $item['id']; ?>"
                                                                data-name="<?php echo htmlspecialchars($item['name']); ?>"
                                                                style="border-radius: 0 6px 6px 0; font-size: 0.75rem; padding: 0.2rem 0.35rem; background: #dc3545; color: #ffffff; border: none;">
                                                            <i class="bi bi-trash"></i>
                                                        </button>
                                                    </div>
                                                </td>
                                            </tr>
                                        <?php endforeach; ?>
                                    <?php else: ?>
                                        <tr>
                                            <td colspan="11" class="text-center py-5">
                                                <div class="d-flex flex-column align-items-center">
                                                    <i class="bi bi-inbox" style="font-size: 3rem; color: #b8c5d1;"></i>
                                                    <h5 class="mt-3" style="color: #e8f4fd;">No inventory items found</h5>
                                                    <p style="color: #b8c5d1;">Start by adding your first item to the inventory.</p>
                                                </div>
                                            </td>
                                        </tr>
                                    <?php endif; ?>
                                </tbody>
                            </table>
                        </div>
                        
                        <!-- Border line separator -->
                        <div style="border-bottom: 2px solid #13508d; margin: 1rem 0;"></div>

                        <!-- Pagination (Previous / Page Numbers / Next) -->
                        <?php if ($totalPages > 1): ?>
                            <div class="d-flex justify-content-center mt-3 pagination-wrap align-items-center">
                                <?php
                                    $baseParams = [];
                                    if ($category_filter !== '') $baseParams['category'] = $category_filter;
                                    if ($search !== '') $baseParams['search'] = $search;
                                    
                                    // Calculate page range to display
                                    $range = 2; // Number of pages to show on each side of current page
                                    $startPage = max(1, $page - $range);
                                    $endPage = min($totalPages, $page + $range);
                                    
                                    // Adjust range if we're near the start or end
                                    if ($page <= $range) {
                                        $endPage = min($totalPages, 1 + ($range * 2));
                                    }
                                    if ($page >= $totalPages - $range) {
                                        $startPage = max(1, $totalPages - ($range * 2));
                                    }
                                ?>
                                <nav aria-label="Inventory pagination">
                                    <ul class="pagination mb-0">
                                        <!-- Previous Button -->
                                        <?php if ($page > 1): ?>
                                            <?php $prevParams = array_merge($baseParams, ['page' => $page - 1]); ?>
                                            <li class="page-item">
                                                <a class="page-link" href="?<?php echo http_build_query($prevParams); ?>" aria-label="Previous" style="border-radius: 8px 0 0 8px; margin: 0 2px; background: #1a1a2e; color: #e8f4fd; border: 1px solid #2c3e50;">
                                                    &laquo; Previous
                                                </a>
                                            </li>
                                        <?php else: ?>
                                            <li class="page-item disabled">
                                                <span class="page-link" style="border-radius: 8px 0 0 8px; margin: 0 2px; background: #1a1a2e; color: #6c757d; border: 1px solid #2c3e50;">&laquo; Previous</span>
                                            </li>
                                        <?php endif; ?>

                                        <!-- First page -->
                                        <?php if ($startPage > 1): ?>
                                            <?php $firstParams = array_merge($baseParams, ['page' => 1]); ?>
                                            <li class="page-item">
                                                <a class="page-link" href="?<?php echo http_build_query($firstParams); ?>" style="margin: 0 2px; background: #1a1a2e; color: #e8f4fd; border: 1px solid #2c3e50;">1</a>
                                            </li>
                                            <?php if ($startPage > 2): ?>
                                                <li class="page-item disabled">
                                                    <span class="page-link" style="margin: 0 2px; background: #1a1a2e; color: #6c757d; border: 1px solid #2c3e50;">...</span>
                                                </li>
                                            <?php endif; ?>
                                        <?php endif; ?>

                                        <!-- Page Numbers -->
                                        <?php for ($i = $startPage; $i <= $endPage; $i++): ?>
                                            <?php if ($i == $page): ?>
                                                <li class="page-item active">
                                                    <span class="page-link" style="margin: 0 2px; background: #2c3e50; color: #e8f4fd; border: 1px solid #2c3e50; font-weight: 600;"><?php echo $i; ?></span>
                                                </li>
                                            <?php else: ?>
                                                <?php $pageParams = array_merge($baseParams, ['page' => $i]); ?>
                                                <li class="page-item">
                                                    <a class="page-link" href="?<?php echo http_build_query($pageParams); ?>" style="margin: 0 2px; background: #1a1a2e; color: #e8f4fd; border: 1px solid #2c3e50;"><?php echo $i; ?></a>
                                                </li>
                                            <?php endif; ?>
                                        <?php endfor; ?>

                                        <!-- Last page -->
                                        <?php if ($endPage < $totalPages): ?>
                                            <?php if ($endPage < $totalPages - 1): ?>
                                                <li class="page-item disabled">
                                                    <span class="page-link" style="margin: 0 2px; background: #1a1a2e; color: #6c757d; border: 1px solid #2c3e50;">...</span>
                                                </li>
                                            <?php endif; ?>
                                            <?php $lastParams = array_merge($baseParams, ['page' => $totalPages]); ?>
                                            <li class="page-item">
                                                <a class="page-link" href="?<?php echo http_build_query($lastParams); ?>" style="margin: 0 2px; background: #1a1a2e; color: #e8f4fd; border: 1px solid #2c3e50;"><?php echo $totalPages; ?></a>
                                            </li>
                                        <?php endif; ?>

                                        <!-- Next Button -->
                                        <?php if ($page < $totalPages): ?>
                                            <?php $nextParams = array_merge($baseParams, ['page' => $page + 1]); ?>
                                            <li class="page-item">
                                                <a class="page-link" href="?<?php echo http_build_query($nextParams); ?>" aria-label="Next" style="border-radius: 0 8px 8px 0; margin: 0 2px; background: #1a1a2e; color: #e8f4fd; border: 1px solid #2c3e50;">
                                                    Next &raquo;
                                                </a>
                                            </li>
                                        <?php else: ?>
                                            <li class="page-item disabled">
                                                <span class="page-link" style="border-radius: 0 8px 8px 0; margin: 0 2px; background: #1a1a2e; color: #6c757d; border: 1px solid #2c3e50;">Next &raquo;</span>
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
    renderAddItemModal('manager', $categories);
    renderEditItemModal('manager', $categories);
    renderDeleteItemModal('manager');
    ?>

    <!-- Add Category Modal -->
    <div class="modal fade" id="addCategoryModal" tabindex="-1" aria-labelledby="addCategoryModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content" style="border-radius: 15px; border: none; box-shadow: 0 10px 30px rgba(0,0,0,0.2);">
                <div class="modal-header" style="background: #1a1a2e; border-radius: 15px 15px 0 0; border: none;">
                    <h5 class="modal-title text-white fw-bold" id="addCategoryModalLabel">
                        <i class="bi bi-grid-3x3-gap me-2"></i>Manage Categories
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="" method="POST">
                    <?php echo getCSRFTokenInput(); ?>
                    <div class="modal-body p-4">
                        <!-- Add New Category -->
                        <div class="mb-4">
                            <label for="category_name" class="form-label fw-semibold">
                                <i class="bi bi-plus-circle me-1"></i>Add New Category
                            </label>
                            <input type="text" class="form-control" id="category_name" name="category_name" maxlength="100" required 
                                   style="border-radius: 8px; border: 1px solid #e0e6ed;" placeholder="Enter category name">
                        </div>
                        <button type="submit" name="add_category" class="btn btn-primary mb-4" style="border-radius: 8px; background: #1a1a2e; border: none;">
                            <i class="bi bi-plus-circle me-1"></i>Add Category
                        </button>

                        <!-- Toggle button for Existing Categories -->
                        <div class="mb-3">
                            <button type="button"
                                    id="toggleExistingCategoriesBtn"
                                    class="btn btn-outline-secondary btn-sm"
                                    data-bs-toggle="collapse"
                                    data-bs-target="#existingCategoriesList"
                                    aria-expanded="false"
                                    aria-controls="existingCategoriesList"
                                    style="border-radius: 8px;">
                                <i class="bi bi-list-ul me-1"></i>Show Existing Categories
                            </button>
                        </div>

                        <!-- List of Categories (collapsible) -->
                        <div class="collapse" id="existingCategoriesList">
                            <h6 class="mt-3 mb-3 fw-semibold text-dark">
                                <i class="bi bi-grid me-1"></i>Existing Categories
                            </h6>
                            <div class="list-group" style="border-radius: 8px; overflow: hidden;">
                                <?php foreach ($categories as $cat): ?>
                                    <div class="list-group-item d-flex justify-content-between align-items-center" 
                                         style="border: 1px solid #e0e6ed; background: #f8f9fa;">
                                        <span class="fw-medium"><?php echo htmlspecialchars($cat['name']); ?></span>
                                        <button type="button" class="btn btn-sm btn-outline-danger delete-category-btn" 
                                                data-category-name="<?php echo htmlspecialchars($cat['name']); ?>"
                                                style="border-radius: 6px;">
                                            <i class="bi bi-trash"></i>
                                        </button>
                                    </div>
                                <?php endforeach; ?>
                            </div>
                        </div>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Delete Category Confirmation Modal -->
    <div class="modal fade" id="deleteCategoryModal" tabindex="-1" aria-labelledby="deleteCategoryModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content" style="border-radius: 15px; border: none; box-shadow: 0 10px 30px rgba(0,0,0,0.2);">
                <div class="modal-header" style="background: #1a1a2e; border-radius: 15px 15px 0 0; border: none;">
                    <h5 class="modal-title text-white fw-bold" id="deleteCategoryModalLabel">
                        <i class="bi bi-exclamation-triangle me-2"></i>Delete Category
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="" method="POST">
                    <?php echo getCSRFTokenInput(); ?>
                    <input type="hidden" id="delete_category_name" name="delete_category">
                    <div class="modal-body p-4 text-center">
                        <div class="mb-4">
                            <i class="bi bi-exclamation-triangle text-danger" style="font-size: 4rem;"></i>
                        </div>
                        <h6 class="fw-semibold mb-3">Are you sure you want to delete this category?</h6>
                        <p class="text-muted mb-3">
                            <strong id="delete_category_label"></strong>
                        </p>
                        <div class="alert alert-danger border-0" style="background: #f8d7da; border-radius: 8px;">
                            <i class="bi bi-info-circle me-1"></i>
                            <strong>Warning:</strong> This action cannot be undone.
                        </div>
                    </div>
                    <div class="modal-footer" style="border-top: 1px solid #f1f3f4; background: #f8f9fa;">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">
                            <i class="bi bi-x-circle me-1"></i>Cancel
                        </button>
                        <button type="submit" class="btn btn-danger" style="border-radius: 8px; background: #1a1a2e; border: none;">
                            <i class="bi bi-trash me-1"></i>Delete Category
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Quantity Modal (centered, small) -->
<div class="modal fade" id="quantityModal" tabindex="-1" aria-labelledby="quantityModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered" role="document">
        <div class="modal-content modal-small" style="border-radius: 15px; border: none; box-shadow: 0 10px 30px rgba(0,0,0,0.2);">
            <div class="modal-header border-0" style="background: #1a1a2e; border-radius: 15px 15px 0 0;">
                <h5 class="modal-title text-white fw-bold" id="quantityModalLabel">
                    <i class="bi bi-box me-2"></i>Update Quantity
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-4">
                <form id="quantityForm" method="POST" action="">
                    <?php echo getCSRFTokenInput(); ?>
                    <input type="hidden" name="quantity_item_id" id="quantity_item_id" value="">
                    <div class="mb-3">
                        <label for="quantity_value" class="form-label fw-semibold text-center d-block">
                            <i class="bi bi-box me-1"></i>Quantity
                        </label>
                        <input type="number" min="0" class="form-control text-center fw-bold" id="quantity_value" name="quantity_value" max="200" required 
                               style="border-radius: 8px; border: 1px solid #e0e6ed; font-size: 1.2rem;">
                        <div class="form-text text-muted text-center">
                            <i class="bi bi-info-circle me-1"></i>Maximum: 200
                        </div>
                    </div>
                    <div class="d-flex justify-content-center gap-3">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">
                            <i class="bi bi-x-circle me-1"></i>Cancel
                        </button>
                        <button type="submit" name="update_quantity" class="btn btn-info" style="border-radius: 8px; background: #1a1a2e; border: none; color: #fff;">
                            <i class="bi bi-check-circle me-1"></i>Save
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- Small modal width style (place near head or existing CSS) -->
<style>
/* small centered modal */
.modal-small {
    max-width: 360px;
    margin: 0 auto;
}
.modal-small .modal-body {
    padding-top: 0.75rem;
    padding-bottom: 0.75rem;
}
</style>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    
    <!-- Initialize Bootstrap tooltips for descriptions -->
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Initialize tooltips for description fields
            var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
            var tooltipList = tooltipTriggerList.map(function (tooltipTriggerEl) {
                return new bootstrap.Tooltip(tooltipTriggerEl);
            });
        });
    </script>
    
    <style>
        .table tbody tr:hover {
            background-color: #1a1a2e !important;
        }
        
        .card {
            transition: transform 0.2s ease;
        }
        
        .card:hover {
            transform: translateY(-2px);
        }
        
        .btn:hover {
            transform: translateY(-1px);
            transition: all 0.2s ease;
        }
        
        /* Placeholder text styling */
        .form-control::placeholder {
            color: #b8c5d1 !important;
            opacity: 1;
        }
        
        .form-select option {
            background: #1a1a2e;
            color: #e8f4fd;
        }
        
        /* Improved table responsiveness */
        .table-responsive {
            overflow-x: auto;
            -webkit-overflow-scrolling: touch;
        }
        
        .table {
            width: 100%;
            margin-bottom: 0;
            border-collapse: separate;
            border-spacing: 0;
        }
        
        /* Better description display */
        .table td {
            word-wrap: break-word;
            overflow-wrap: break-word;
        }
        
        /* Description column specific styling */
        .table td[style*="width: 180px"] {
            max-width: 180px;
        }
        
        .table td[style*="width: 180px"] > div {
            max-width: 100%;
        }
        
        .table td[style*="width: 180px"] span {
            word-break: break-word;
            hyphens: auto;
            display: block;
            text-align: left;
        }
        
        /* Compact table cells */
        .table th, .table td {
            padding: 0.5rem 0.25rem !important;
            vertical-align: middle;
        }
        
        /* Ensure proper text wrapping for all cells */
        .table td {
            white-space: normal;
        }
        
        /* Part Name column - allow wrapping */
        .table td[style*="width: 130px"] {
            white-space: normal;
            word-wrap: break-word;
        }
        
        /* Tooltip styling for descriptions */
        [data-bs-toggle="tooltip"] {
            cursor: help;
        }
        
        /* Responsive adjustments for smaller screens */
        @media (max-width: 1600px) {
            .table {
                font-size: 0.85rem;
            }
            
            .table th, .table td {
                padding: 0.4rem 0.2rem !important;
            }
        }
        
        @media (max-width: 1400px) {
            .table th, .table td {
                font-size: 0.8rem;
                padding: 0.35rem 0.15rem !important;
            }
        }
    </style>
    
    <!-- Live Clock Script -->
    <script>
        document.addEventListener("DOMContentLoaded", function() {
            // Live Clock Functionality
            function updateLiveClock() {
                try {
                    const now = new Date();
                    
                    // Format time (HH:MM:SS)
                    const timeString = now.toLocaleTimeString('en-US', {
                        hour12: false,
                        hour: '2-digit',
                        minute: '2-digit',
                        second: '2-digit'
                    });
                    
                    // Format date (Day, Month DD, YYYY)
                    const dateString = now.toLocaleDateString('en-US', {
                        weekday: 'short',
                        month: 'short',
                        day: 'numeric',
                        year: 'numeric'
                    });
                    
                    // Update the clock elements
                    const timeElement = document.getElementById('liveTime');
                    const dateElement = document.getElementById('liveDate');
                    
                    if (timeElement) {
                        timeElement.textContent = timeString;
                    }
                    
                    if (dateElement) {
                        dateElement.textContent = dateString;
                    }
                } catch (error) {
                    console.error('Clock update error:', error);
                }
            }
            
            // Wait a bit for DOM to be fully ready, then update clock
            setTimeout(() => {
                updateLiveClock();
                setInterval(updateLiveClock, 1000);
            }, 100);
        });
    </script>
    <script>
        // Wait for both DOM and Bootstrap to be ready
        (function() {
            function initInventoryButtons() {
                // Check if Bootstrap is loaded
                if (typeof bootstrap === 'undefined') {
                    setTimeout(initInventoryButtons, 100);
                    return;
                }

                const editButtons = document.querySelectorAll('.edit-btn');
                const deleteButtons = document.querySelectorAll('.delete-btn');
                const deleteCategoryButtons = document.querySelectorAll('.delete-category-btn');
                
                // Get modal elements
                const editIdInput = document.getElementById('edit_id');
                const editNameInput = document.getElementById('edit_name');
                const editBrandInput = document.getElementById('edit_brand');
                const editCategoryInput = document.getElementById('edit_category');
                const editSkuInput = document.getElementById('edit_sku');
                const editQuantityInput = document.getElementById('edit_quantity');
                const editPriceInput = document.getElementById('edit_price');
                const editLocationInput = document.getElementById('edit_location');
                const editDescriptionInput = document.getElementById('edit_description');
                const deleteIdInput = document.getElementById('delete_id');
                const deleteItemNameSpan = document.getElementById('delete_item_name');
                const deleteCategoryNameInput = document.getElementById('delete_category_name');
                const deleteCategoryLabelSpan = document.getElementById('delete_category_label');

                // Handle edit button click
                editButtons.forEach(button => {
                    // Remove any existing listeners
                    const newButton = button.cloneNode(true);
                    button.parentNode.replaceChild(newButton, button);
                    
                    newButton.addEventListener('click', function (e) {
                        e.preventDefault();
                        e.stopPropagation();
                        
                        const itemId = this.getAttribute('data-id');
                        const itemName = this.getAttribute('data-name');
                        const itemBrand = this.getAttribute('data-brand');
                        const itemCategory = this.getAttribute('data-category');
                        const itemSku = this.getAttribute('data-sku');
                        const itemQuantity = this.getAttribute('data-quantity');
                        const itemPrice = this.getAttribute('data-price');
                        const itemLocation = this.getAttribute('data-location');
                        const itemPhoto = this.getAttribute('data-photo');
                        const itemDescription = this.getAttribute('data-description');

                        // Set the values in the edit modal
                        if (editIdInput) editIdInput.value = itemId || '';
                        if (editNameInput) editNameInput.value = itemName || '';
                        if (editBrandInput) editBrandInput.value = itemBrand || '';
                        if (editCategoryInput) editCategoryInput.value = itemCategory || '';
                        if (editSkuInput) editSkuInput.value = itemSku || '';
                        if (editQuantityInput) editQuantityInput.value = Math.max(0, parseInt(itemQuantity) || 0);
                        if (editPriceInput) editPriceInput.value = itemPrice || '0.00';
                        if (editLocationInput) editLocationInput.value = itemLocation || '';
                        if (editDescriptionInput) editDescriptionInput.value = itemDescription || '';

                        // Show current photo (if any)
                        const currentPhoto = document.getElementById('currentPhoto');
                        if (currentPhoto) {
                            if (itemPhoto && itemPhoto.trim() !== '') {
                                currentPhoto.innerHTML = '<div style="width:80px;height:80px;overflow:hidden;border-radius:6px;border:2px solid #dee2e6;display:flex;align-items:center;justify-content:center;background-color:#f8f9fa;"><img src="'+itemPhoto+'" alt="Current Photo" style="width:100%;height:100%;object-fit:cover;object-position:center;"></div>';
                            } else {
                                currentPhoto.innerHTML = '<div style="width:80px;height:80px;border-radius:6px;border:2px dashed #dee2e6;display:flex;align-items:center;justify-content:center;background-color:#f8f9fa;"><span class="text-muted">No photo</span></div>';
                            }
                        }

                        // Show the edit modal
                        const editModalElement = document.getElementById('editItemModal');
                        if (editModalElement) {
                            const editItemModal = bootstrap.Modal.getOrCreateInstance(editModalElement);
                            editItemModal.show();
                        } else {
                            console.error('Edit modal element not found');
                        }
                    });
                });

                // Handle delete button click
                deleteButtons.forEach(button => {
                    // Remove any existing listeners
                    const newButton = button.cloneNode(true);
                    button.parentNode.replaceChild(newButton, button);
                    
                    newButton.addEventListener('click', function (e) {
                        e.preventDefault();
                        e.stopPropagation();
                        
                        const itemId = this.getAttribute('data-id');
                        const itemName = this.getAttribute('data-name');

                        // Set the values in the delete modal
                        if (deleteIdInput) deleteIdInput.value = itemId || '';
                        if (deleteItemNameSpan) deleteItemNameSpan.textContent = itemName || '';

                        // Show the delete modal
                        const deleteModalElement = document.getElementById('deleteItemModal');
                        if (deleteModalElement) {
                            const deleteItemModal = bootstrap.Modal.getOrCreateInstance(deleteModalElement);
                            deleteItemModal.show();
                        } else {
                            console.error('Delete modal element not found');
                        }
                    });
                });

                // Handle delete category button click
                deleteCategoryButtons.forEach(button => {
                    button.addEventListener('click', function (e) {
                        e.preventDefault();
                        e.stopPropagation();
                        
                        const categoryName = this.getAttribute('data-category-name');

                        // Set the values in the delete category modal
                        if (deleteCategoryNameInput) deleteCategoryNameInput.value = categoryName || '';
                        if (deleteCategoryLabelSpan) deleteCategoryLabelSpan.textContent = categoryName || '';

                        // Show the delete category modal
                        const deleteCategoryModalElement = document.getElementById('deleteCategoryModal');
                        if (deleteCategoryModalElement) {
                            const deleteCategoryModal = bootstrap.Modal.getOrCreateInstance(deleteCategoryModalElement);
                            deleteCategoryModal.show();
                        }
                    });
                });

                // Prevent negative numbers in the quantity field
                if (editQuantityInput) {
                    editQuantityInput.addEventListener('input', function () {
                        if (this.value < 0) {
                            this.value = 0;
                        }
                    });
                }
            }

            // Initialize when DOM is ready
            if (document.readyState === 'loading') {
                document.addEventListener('DOMContentLoaded', initInventoryButtons);
            } else {
                initInventoryButtons();
            }
        })();
    </script>
<script>
// place after Bootstrap JS is loaded (this file has bootstrap.bundle included)
document.addEventListener('DOMContentLoaded', function () {
    // open offcanvas and populate when quantity button clicked
    document.querySelectorAll('.edit-quantity-btn').forEach(function(btn) {
        btn.addEventListener('click', function () {
            const id = this.getAttribute('data-id');
            const qty = this.getAttribute('data-quantity');

            document.getElementById('quantity_item_id').value = id;
            document.getElementById('quantity_value').value = qty !== null ? qty : 0;

            const quantityModal = new bootstrap.Modal(document.getElementById('quantityModal'));
            quantityModal.show();
        });
    });
});
</script>
<script>
document.addEventListener('DOMContentLoaded', function () {
    // clamp quantity inputs client-side and show brief alert
    function clampAndWarn(input) {
        input.addEventListener('input', function () {
            const max = 200;
            if (this.value !== '' && Number(this.value) > max) {
                this.value = max;
                // show small temporary alert when clamped
                const alertDiv = document.createElement('div');
                alertDiv.className = 'alert alert-warning py-1 px-2 mt-2';
                alertDiv.style.fontSize = '0.85rem';
                alertDiv.textContent = 'Quantity cannot exceed 200. Value set to 200.';
                this.parentElement.appendChild(alertDiv);
                setTimeout(() => alertDiv.remove(), 2500);
            }
        });
    }

    const qtyInputs = [document.getElementById('quantity'), document.getElementById('edit_quantity'), document.getElementById('quantity_value')];
    qtyInputs.forEach(i => { if (i) clampAndWarn(i); });
});
</script>
<script>
document.addEventListener('DOMContentLoaded', function () {
    // Toggle button text for existing categories collapse
    var existingCollapseEl = document.getElementById('existingCategoriesList');
    var toggleBtn = document.getElementById('toggleExistingCategoriesBtn');
    if (existingCollapseEl && toggleBtn) {
        existingCollapseEl.addEventListener('shown.bs.collapse', function () {
            toggleBtn.textContent = 'Hide Existing Categories';
        });
        existingCollapseEl.addEventListener('hidden.bs.collapse', function () {
            toggleBtn.textContent = 'Show Existing Categories';
        });
    }
});
</script>
</body>
</html>
</html>