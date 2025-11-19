<?php
/**
 * Shared Inventory Modal Components
 * Eliminates duplication between inventory.php and supplier_inventory.php
 */

/**
 * Render Add Item Modal
 * @param string $type 'manager' or 'supplier'
 * @param array $categories Categories array
 */
function renderAddItemModal($type = 'manager', $categories = []) {
    $isManager = $type === 'manager';
    $modalSize = $isManager ? 'modal-lg' : '';
    $modalStyle = $isManager ? 'style="border-radius: 15px; border: 1px solid #2c3e50; background: #16213e;"' : '';
    $headerStyle = $isManager ? 'style="background: #16213e; border-radius: 15px 15px 0 0; border-bottom: 1px solid #2c3e50;"' : '';
    $bodyStyle = $isManager ? 'style="background: #16213e;"' : '';
    $titleStyle = $isManager ? 'style="color: #e8f4fd;"' : '';
    $inputStyle = $isManager ? 'style="border-radius: 8px; border: 1px solid #2c3e50; background: #1a1a2e; color: #e8f4fd;"' : '';
    $closeStyle = $isManager ? 'style="filter: invert(1);"' : '';
    ?>
    <!-- Add Item Modal -->
    <div class="modal fade" id="addItemModal" tabindex="-1" aria-labelledby="addItemModalLabel" aria-hidden="true">
        <div class="modal-dialog <?php echo $modalSize; ?>">
            <div class="modal-content" <?php echo $modalStyle; ?>>
                <div class="modal-header" <?php echo $headerStyle; ?>>
                    <h5 class="modal-title fw-bold" id="addItemModalLabel" <?php echo $titleStyle; ?>>
                        <i class="bi bi-plus-circle me-2"></i>Add New Item
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" <?php echo $closeStyle; ?>></button>
                </div>
                <form action="" method="POST" <?php echo $isManager ? 'enctype="multipart/form-data"' : ''; ?>>
                    <?php echo getCSRFTokenInput(); ?>
                    <div class="modal-body p-4" <?php echo $bodyStyle; ?>>
                        <div class="row g-3">
                            <?php if ($isManager): ?>
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label for="name" class="form-label fw-semibold" style="color: #e8f4fd;">
                                            <i class="bi bi-tag me-1"></i>Part Name
                                        </label>
                                        <input type="text" class="form-control" id="name" name="name" maxlength="200" required <?php echo $inputStyle; ?> placeholder="Enter part name">
                                    </div>
                                    <div class="mb-3">
                                        <label for="category" class="form-label fw-semibold" style="color: #e8f4fd;">
                                            <i class="bi bi-grid me-1"></i>Category
                                        </label>
                                        <select class="form-select" id="category" name="category" required <?php echo $inputStyle; ?>>
                                            <?php foreach ($categories as $cat): ?>
                                                <option value="<?php echo htmlspecialchars($cat['name']); ?>">
                                                    <?php echo htmlspecialchars($cat['name']); ?>
                                                </option>
                                            <?php endforeach; ?>
                                        </select>
                                    </div>
                                    <div class="mb-3">
                                        <label for="sku" class="form-label fw-semibold" style="color: #e8f4fd;">
                                            <i class="bi bi-upc me-1"></i>SKU
                                        </label>
                                        <input type="text" class="form-control" id="sku" name="sku" required <?php echo $inputStyle; ?> placeholder="Enter SKU">
                                    </div>
                                    <div class="mb-3">
                                        <label for="quantity" class="form-label fw-semibold" style="color: #e8f4fd;">
                                            <i class="bi bi-box me-1"></i>Quantity
                                        </label>
                                        <input type="number" class="form-control" id="quantity" name="quantity" min="0" max="200" value="0" required <?php echo $inputStyle; ?>>
                                        <div class="form-text" style="color: #b8c5d1;">
                                            <i class="bi bi-info-circle me-1"></i>Maximum quantity allowed: 200
                                        </div>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="mb-3">
                                        <label for="price" class="form-label fw-semibold" style="color: #e8f4fd;">
                                            <span style="font-weight: 600;">₱</span> Price (₱)
                                        </label>
                                        <input type="number" class="form-control" id="price" name="price" min="0" step="0.01" value="0.00" required <?php echo $inputStyle; ?>>
                                    </div>
                                    <div class="mb-3">
                                        <label for="location" class="form-label fw-semibold" style="color: #e8f4fd;">
                                            <i class="bi bi-geo-alt me-1"></i>Item Location
                                        </label>
                                        <input type="text" class="form-control" id="location" name="location" required <?php echo $inputStyle; ?> placeholder="Enter location">
                                    </div>
                                    <div class="mb-3">
                                        <label for="brand" class="form-label fw-semibold" style="color: #e8f4fd;">
                                            <i class="bi bi-award me-1"></i>Brand Name
                                        </label>
                                        <input type="text" class="form-control" id="brand" name="brand" maxlength="100" required <?php echo $inputStyle; ?> placeholder="Enter brand name">
                                    </div>
                                    <div class="mb-3">
                                        <label for="photo" class="form-label fw-semibold" style="color: #e8f4fd;">
                                            <i class="bi bi-image me-1"></i>Photo
                                        </label>
                                        <input type="file" class="form-control" id="photo" name="photo" accept="image/*" <?php echo $inputStyle; ?>>
                                        <div class="form-text" style="color: #b8c5d1;">
                                            <i class="bi bi-info-circle me-1"></i>JPG, PNG, or GIF (max 10MB)
                                        </div>
                                    </div>
                                </div>
                                <div class="col-12">
                                    <div class="mb-3">
                                        <label for="description" class="form-label fw-semibold" style="color: #e8f4fd;">
                                            <i class="bi bi-card-text me-1"></i>Description
                                        </label>
                                        <textarea class="form-control" id="description" name="description" rows="3" maxlength="1000" <?php echo $inputStyle; ?> placeholder="Enter item description (e.g., size, specifications, usage, etc.)"></textarea>
                                        <div class="form-text" style="color: #b8c5d1;">
                                            <i class="bi bi-info-circle me-1"></i>Optional: Describe the item, its size, specifications, or usage (max 1000 characters)
                                        </div>
                                    </div>
                                </div>
                            <?php else: ?>
                                <div class="mb-3">
                                    <label for="item_name" class="form-label">
                                        <i class="bi bi-tag me-1"></i>Item Name
                                    </label>
                                    <input type="text" class="form-control" id="item_name" name="item_name" maxlength="255" required>
                                </div>
                                <div class="mb-3">
                                    <label for="brand" class="form-label">
                                        <i class="bi bi-building me-1"></i>Brand
                                    </label>
                                    <input type="text" class="form-control" id="brand" name="brand" maxlength="100" required>
                                </div>
                                <div class="mb-3">
                                    <label for="category" class="form-label">
                                        <i class="bi bi-grid-3x3-gap me-1"></i>Category
                                    </label>
                                    <input type="text" class="form-control" id="category" name="category" maxlength="100" required>
                                </div>
                                <div class="mb-3">
                                    <label for="sku" class="form-label">
                                        <i class="bi bi-upc-scan me-1"></i>SKU
                                    </label>
                                    <input type="text" class="form-control" id="sku" name="sku" maxlength="100" required>
                                </div>
                                <div class="mb-3">
                                    <label for="quantity" class="form-label">
                                        <i class="bi bi-123 me-1"></i>Quantity
                                    </label>
                                    <input type="number" class="form-control" id="quantity" name="quantity" min="0" max="300" value="0" required>
                                </div>
                                <div class="mb-3">
                                    <label for="price" class="form-label">
                                        <span style="font-weight: 600;">₱</span> Price (₱)
                                    </label>
                                    <input type="number" class="form-control" id="price" name="price" min="0" step="0.01" value="0.00" required>
                                </div>
                            <?php endif; ?>
                        </div>
                    </div>
                    <div class="modal-footer" style="<?php echo $isManager ? 'border-top: 1px solid #f1f3f4; background: #f8f9fa;' : ''; ?>">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">
                            <i class="bi bi-x-circle me-1"></i>Cancel
                        </button>
                        <button type="submit" name="add_item" class="btn btn-primary" style="border-radius: 8px; <?php echo $isManager ? 'background: #1a1a2e; border: none;' : ''; ?>">
                            <i class="bi bi-plus-circle me-1"></i>Add Item
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    <?php
}

/**
 * Render Delete Item Modal
 * @param string $type 'manager' or 'supplier'
 */
function renderDeleteItemModal($type = 'manager') {
    $isManager = $type === 'manager';
    $modalStyle = $isManager ? 'style="border-radius: 15px; border: none; box-shadow: 0 10px 30px rgba(0,0,0,0.2);"' : '';
    $headerStyle = $isManager ? 'style="background: #1a1a2e; border-radius: 15px 15px 0 0; border: none;"' : '';
    $footerStyle = $isManager ? 'style="border-top: 1px solid #f1f3f4; background: #f8f9fa;"' : '';
    $deleteBtnStyle = $isManager ? 'style="border-radius: 8px; background: #1a1a2e; border: none;"' : '';
    ?>
    <!-- Delete Item Modal -->
    <div class="modal fade" id="deleteItemModal" tabindex="-1" aria-labelledby="deleteItemModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content" <?php echo $modalStyle; ?>>
                <div class="modal-header" <?php echo $headerStyle; ?>>
                    <h5 class="modal-title <?php echo $isManager ? 'text-white' : ''; ?> fw-bold" id="deleteItemModalLabel">
                        <i class="bi bi-exclamation-triangle me-2"></i>Delete Item
                    </h5>
                    <button type="button" class="btn-close <?php echo $isManager ? 'btn-close-white' : ''; ?>" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="" method="POST">
                    <?php echo getCSRFTokenInput(); ?>
                    <input type="hidden" id="delete_id" name="id">
                    <div class="modal-body p-4 text-center">
                        <div class="mb-4">
                            <i class="bi bi-exclamation-triangle text-danger" style="font-size: 4rem;"></i>
                        </div>
                        <h6 class="fw-semibold mb-3">Are you sure you want to delete this item?</h6>
                        <p class="text-muted mb-3">
                            <strong id="delete_item_name"></strong>
                        </p>
                        <div class="alert alert-danger border-0" style="background: #f8d7da; border-radius: 8px;">
                            <i class="bi bi-info-circle me-1"></i>
                            <strong>Warning:</strong> This action cannot be undone.
                        </div>
                    </div>
                    <div class="modal-footer" <?php echo $footerStyle; ?>>
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">
                            <i class="bi bi-x-circle me-1"></i>Cancel
                        </button>
                        <button type="submit" name="delete_item" class="btn btn-danger" style="border-radius: 8px; <?php echo $deleteBtnStyle; ?>">
                            <i class="bi bi-trash me-1"></i>Delete Item
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    <?php
}
?>

