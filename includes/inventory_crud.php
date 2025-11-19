<?php
/**
 * Shared Inventory CRUD Operations
 * Eliminates duplication between inventory.php and supplier_inventory.php
 */

require_once __DIR__ . '/file_upload_handler.php';

/**
 * Add inventory item
 * @param array $data Item data
 * @param string $type 'manager' or 'supplier'
 * @param int|null $supplierId Supplier ID (for supplier type)
 * @return array ['success' => bool, 'message' => string, 'type' => string]
 */
function addInventoryItem($data, $type = 'manager', $supplierId = null) {
    global $pdo;
    
    // Validate item data
    $validation = validateInventoryItem($data, $type);
    if (!$validation['valid']) {
        return ['success' => false, 'message' => $validation['message'], 'type' => 'danger'];
    }
    
    $validated = $validation['data'];
    $sku = $validated['sku'];
    
    // Check if SKU exists
    if (skuExists($sku, null, $type, $supplierId)) {
        $message = $type === 'manager' ? "SKU already exists" : "SKU already exists in your inventory";
        return ['success' => false, 'message' => $message, 'type' => 'danger'];
    }
    
    try {
        if ($type === 'manager') {
            // Handle file upload for manager
            $uploadResult = handleInventoryFileUpload('photo');
            if (!$uploadResult['success']) {
                return ['success' => false, 'message' => $uploadResult['message'], 'type' => 'danger'];
            }
            $photo = $uploadResult['path'];
            
            // Insert manager inventory item
            $stmt = $pdo->prepare("INSERT INTO inventory (name, category, sku, quantity, price, location, brand, photo, description) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
            $stmt->execute([
                $validated['name'],
                $validated['category'],
                $sku,
                $validated['quantity'],
                $validated['price'],
                $validated['location'],
                $validated['brand'],
                $photo,
                $validated['description'] ?? null
            ]);
            
            // Add to inventory categories if needed
            $stmt = $pdo->prepare("SELECT COUNT(*) FROM inventory_categories WHERE name = ?");
            $stmt->execute([$validated['category']]);
            if ($stmt->fetchColumn() == 0) {
                $stmt = $pdo->prepare("INSERT INTO inventory_categories (name) VALUES (?)");
                $stmt->execute([$validated['category']]);
            }
            
            $logMessage = "Added new item: {$validated['name']} (SKU: $sku)";
        } else {
            // Insert supplier inventory item
            $stmt = $pdo->prepare("INSERT INTO supplier_inventory (item_name, brand, category, sku, quantity, price, supplier_id) VALUES (?, ?, ?, ?, ?, ?, ?)");
            $stmt->execute([
                $validated['name'],
                $validated['brand'],
                $validated['category'],
                $sku,
                $validated['quantity'],
                $validated['price'],
                $supplierId
            ]);
            
            $logMessage = "Added new item to supplier inventory: {$validated['name']} (SKU: $sku)";
        }
        
        // Log activity
        logSystemActivity($logMessage);
        
        return ['success' => true, 'message' => "Item added successfully", 'type' => 'success'];
    } catch (PDOException $e) {
        error_log("Inventory database error: " . $e->getMessage());
        return ['success' => false, 'message' => handleError($e->getMessage()), 'type' => 'danger'];
    }
}

/**
 * Update inventory item
 * @param int $id Item ID
 * @param array $data Item data
 * @param string $type 'manager' or 'supplier'
 * @param int|null $supplierId Supplier ID (for supplier type)
 * @return array ['success' => bool, 'message' => string, 'type' => string]
 */
function updateInventoryItem($id, $data, $type = 'manager', $supplierId = null) {
    global $pdo;
    
    // Validate item data
    $validation = validateInventoryItem($data, $type);
    if (!$validation['valid']) {
        return ['success' => false, 'message' => $validation['message'], 'type' => 'danger'];
    }
    
    $validated = $validation['data'];
    $sku = $validated['sku'];
    
    // Check if SKU exists for other items
    if (skuExists($sku, $id, $type, $supplierId)) {
        $message = $type === 'manager' 
            ? "SKU already exists for another item" 
            : "SKU already exists for another item in your inventory";
        return ['success' => false, 'message' => $message, 'type' => 'danger'];
    }
    
    try {
        if ($type === 'manager') {
            // Handle file upload for manager
            $uploadResult = handleInventoryFileUpload('photo');
            if (!$uploadResult['success']) {
                return ['success' => false, 'message' => $uploadResult['message'], 'type' => 'danger'];
            }
            
            // If no new file uploaded, get existing photo
            if ($uploadResult['path'] === null) {
                $stmt = $pdo->prepare("SELECT photo FROM inventory WHERE id = ?");
                $stmt->execute([$id]);
                $photo = $stmt->fetchColumn();
            } else {
                $photo = $uploadResult['path'];
            }
            
            // Update manager inventory item
            $stmt = $pdo->prepare("UPDATE inventory SET name = ?, category = ?, sku = ?, quantity = ?, price = ?, location = ?, brand = ?, photo = ?, description = ? WHERE id = ?");
            $stmt->execute([
                $validated['name'],
                $validated['category'],
                $sku,
                $validated['quantity'],
                $validated['price'],
                $validated['location'],
                $validated['brand'],
                $photo,
                $validated['description'] ?? null,
                $id
            ]);
            
            $logMessage = "Updated item: {$validated['name']} (SKU: $sku)";
        } else {
            // Update supplier inventory item
            $stmt = $pdo->prepare("UPDATE supplier_inventory SET item_name = ?, brand = ?, category = ?, sku = ?, quantity = ?, price = ? WHERE id = ? AND supplier_id = ?");
            $stmt->execute([
                $validated['name'],
                $validated['brand'],
                $validated['category'],
                $sku,
                $validated['quantity'],
                $validated['price'],
                $id,
                $supplierId
            ]);
            
            $logMessage = "Updated supplier inventory item: {$validated['name']} (SKU: $sku)";
        }
        
        // Log activity
        logSystemActivity($logMessage);
        
        return ['success' => true, 'message' => "Item updated successfully", 'type' => 'success'];
    } catch (PDOException $e) {
        error_log("Inventory database error: " . $e->getMessage());
        return ['success' => false, 'message' => handleError($e->getMessage()), 'type' => 'danger'];
    }
}

/**
 * Delete inventory item
 * @param int $id Item ID
 * @param string $type 'manager' or 'supplier'
 * @param int|null $supplierId Supplier ID (for supplier type)
 * @return array ['success' => bool, 'message' => string, 'type' => string]
 */
function deleteInventoryItem($id, $type = 'manager', $supplierId = null) {
    global $pdo;
    
    try {
        if ($type === 'manager') {
            // Get item details for logging
            $stmt = $pdo->prepare("SELECT name, sku FROM inventory WHERE id = ?");
            $stmt->execute([$id]);
            $item = $stmt->fetch();
            
            if (!$item) {
                return ['success' => false, 'message' => "Item not found", 'type' => 'danger'];
            }
            
            // Delete item
            $stmt = $pdo->prepare("DELETE FROM inventory WHERE id = ?");
            $stmt->execute([$id]);
            
            $logMessage = "Deleted item: {$item['name']} (SKU: {$item['sku']})";
        } else {
            // Get item details for logging
            $stmt = $pdo->prepare("SELECT item_name, sku FROM supplier_inventory WHERE id = ? AND supplier_id = ?");
            $stmt->execute([$id, $supplierId]);
            $item = $stmt->fetch();
            
            if (!$item) {
                return ['success' => false, 'message' => "Item not found", 'type' => 'danger'];
            }
            
            // Delete item
            $stmt = $pdo->prepare("DELETE FROM supplier_inventory WHERE id = ? AND supplier_id = ?");
            $stmt->execute([$id, $supplierId]);
            
            $logMessage = "Deleted supplier inventory item: {$item['item_name']} (SKU: {$item['sku']})";
        }
        
        // Log activity
        logSystemActivity($logMessage);
        
        return ['success' => true, 'message' => "Item deleted successfully", 'type' => 'success'];
    } catch (PDOException $e) {
        error_log("Inventory database error: " . $e->getMessage());
        return ['success' => false, 'message' => "Database error: " . handleError($e->getMessage()), 'type' => 'danger'];
    }
}
?>

