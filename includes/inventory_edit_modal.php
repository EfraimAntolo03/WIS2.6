<?php
/**
 * Shared Edit Item Modal
 * Eliminates duplication between inventory.php and supplier_inventory.php
 */

/**
 * Render Edit Item Modal
 * @param string $type 'manager' or 'supplier'
 * @param array $categories Categories array (for manager only)
 */
function renderEditItemModal($type = 'manager', $categories = []) {
    $isManager = $type === 'manager';
    $modalSize = $isManager ? 'modal-lg' : '';
    $modalStyle = $isManager ? 'style="border-radius: 15px; border: 1px solid #2c3e50; background: #16213e;"' : '';
    $headerStyle = $isManager ? 'style="background: #16213e; border-radius: 15px 15px 0 0; border-bottom: 1px solid #2c3e50;"' : '';
    $bodyStyle = $isManager ? 'style="background: #16213e;"' : '';
    $titleStyle = $isManager ? 'style="color: #e8f4fd;"' : '';
    $inputStyle = $isManager ? 'style="border-radius: 8px; border: 1px solid #2c3e50; background: #1a1a2e; color: #e8f4fd;"' : '';
    $closeStyle = $isManager ? 'style="filter: invert(1);"' : '';
    $footerStyle = $isManager ? 'style="border-top: 1px solid #2c3e50; background: #16213e;"' : '';
    ?>
    <!-- Edit Item Modal -->
    <div class="modal fade" id="editItemModal" tabindex="-1" aria-labelledby="editItemModalLabel" aria-hidden="true">
        <div class="modal-dialog <?php echo $modalSize; ?>">
            <div class="modal-content" <?php echo $modalStyle; ?>>
                <form id="editItemForm" action="" method="POST" <?php echo $isManager ? 'enctype="multipart/form-data"' : ''; ?>>
                    <?php echo getCSRFTokenInput(); ?>
                    <input type="hidden" id="edit_id" name="id">
                    <div class="modal-header" <?php echo $headerStyle; ?>>
                        <h5 class="modal-title fw-bold" id="editItemModalLabel" <?php echo $titleStyle; ?>>
                            <i class="bi bi-pencil-square me-2"></i>Edit Item
                        </h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" <?php echo $closeStyle; ?>></button>
                    </div>
                    <div class="modal-body p-4" <?php echo $bodyStyle; ?>>
                        <?php if ($isManager): ?>
                            <div class="container-fluid">
                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <div class="mb-3">
                                            <label for="edit_name" class="form-label fw-semibold" style="color: #e8f4fd;">
                                                <i class="bi bi-tag me-1"></i>Part Name
                                            </label>
                                            <input type="text" class="form-control" id="edit_name" name="name" required maxlength="200" <?php echo $inputStyle; ?> placeholder="Enter part name">
                                        </div>
                                        <div class="mb-3">
                                            <label for="edit_brand" class="form-label fw-semibold" style="color: #e8f4fd;">
                                                <i class="bi bi-award me-1"></i>Brand Name
                                            </label>
                                            <input type="text" class="form-control" id="edit_brand" name="brand" maxlength="100" <?php echo $inputStyle; ?> placeholder="Enter brand name">
                                        </div>
                                        <div class="mb-3">
                                            <label for="edit_category" class="form-label fw-semibold" style="color: #e8f4fd;">
                                                <i class="bi bi-grid me-1"></i>Category
                                            </label>
                                            <input type="text" class="form-control" id="edit_category" name="category" <?php echo $inputStyle; ?> placeholder="Enter category">
                                        </div>
                                        <div class="mb-3">
                                            <label for="edit_sku" class="form-label fw-semibold" style="color: #e8f4fd;">
                                                <i class="bi bi-upc me-1"></i>SKU
                                            </label>
                                            <input type="text" class="form-control" id="edit_sku" name="sku" <?php echo $inputStyle; ?> placeholder="Enter SKU">
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="mb-3">
                                            <label for="edit_quantity" class="form-label fw-semibold" style="color: #e8f4fd;">
                                                <i class="bi bi-box me-1"></i>Quantity
                                            </label>
                                            <input type="number" min="0" class="form-control" id="edit_quantity" name="quantity" max="200" required <?php echo $inputStyle; ?>>
                                            <div class="form-text" style="color: #b8c5d1;">
                                                <i class="bi bi-info-circle me-1"></i>Maximum quantity allowed: 200
                                            </div>
                                        </div>
                                        <div class="mb-3">
                                            <label for="edit_price" class="form-label fw-semibold" style="color: #e8f4fd;">
                                                <span style="font-weight: 600;">₱</span> Price (₱)
                                            </label>
                                            <input type="number" min="0" step="0.01" class="form-control" id="edit_price" name="price" required <?php echo $inputStyle; ?>>
                                        </div>
                                        <div class="mb-3">
                                            <label for="edit_location" class="form-label fw-semibold" style="color: #e8f4fd;">
                                                <i class="bi bi-geo-alt me-1"></i>Item Location
                                            </label>
                                            <input type="text" class="form-control" id="edit_location" name="location" <?php echo $inputStyle; ?> placeholder="Enter location">
                                        </div>
                                        <div class="mb-3">
                                            <label for="edit_photo" class="form-label fw-semibold" style="color: #e8f4fd;">
                                                <i class="bi bi-image me-1"></i>Photo
                                            </label>
                                            <input type="file" class="form-control" id="edit_photo" name="photo" accept="image/*" <?php echo $inputStyle; ?>>
                                            <div id="currentPhoto" class="mt-2"></div>
                                            <div class="form-text" style="color: #b8c5d1;">
                                                <i class="bi bi-info-circle me-1"></i>JPG, PNG, or GIF (max 10MB)
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                <div class="col-12">
                                    <div class="mb-3">
                                        <label for="edit_description" class="form-label fw-semibold" style="color: #e8f4fd;">
                                            <i class="bi bi-card-text me-1"></i>Description
                                        </label>
                                        <textarea class="form-control" id="edit_description" name="description" rows="3" maxlength="1000" <?php echo $inputStyle; ?> placeholder="Enter item description (e.g., size, specifications, usage, etc.)"></textarea>
                                        <div class="form-text" style="color: #b8c5d1;">
                                            <i class="bi bi-info-circle me-1"></i>Optional: Describe the item, its size, specifications, or usage (max 1000 characters)
                                        </div>
                                    </div>
                                </div>
                            </div>
                        <?php else: ?>
                            <div class="mb-3">
                                <label for="edit_item_name" class="form-label">
                                    <i class="bi bi-tag me-1"></i>Item Name
                                </label>
                                <input type="text" class="form-control" id="edit_item_name" name="item_name" required maxlength="255">
                            </div>
                            <div class="mb-3">
                                <label for="edit_brand" class="form-label">
                                    <i class="bi bi-building me-1"></i>Brand
                                </label>
                                <input type="text" class="form-control" id="edit_brand" name="brand" maxlength="100">
                            </div>
                            <div class="mb-3">
                                <label for="edit_category" class="form-label">
                                    <i class="bi bi-grid-3x3-gap me-1"></i>Category
                                </label>
                                <input type="text" class="form-control" id="edit_category" name="category" maxlength="100">
                            </div>
                            <div class="mb-3">
                                <label for="edit_sku" class="form-label">
                                    <i class="bi bi-upc-scan me-1"></i>SKU
                                </label>
                                <input type="text" class="form-control" id="edit_sku" name="sku" maxlength="100">
                            </div>
                            <div class="mb-3">
                                <label for="edit_quantity" class="form-label">
                                    <i class="bi bi-123 me-1"></i>Quantity
                                </label>
                                <input type="number" class="form-control" id="edit_quantity" name="quantity" min="0" max="300" required>
                            </div>
                            <div class="mb-3">
                                <label for="edit_price" class="form-label">
                                    <span style="font-weight: 600;">₱</span> Price (₱)
                                </label>
                                <input type="number" class="form-control" id="edit_price" name="price" min="0" step="0.01" required>
                            </div>
                        <?php endif; ?>
                    </div>
                    <div class="modal-footer" <?php echo $footerStyle; ?>>
                        <button type="button" class="btn <?php echo $isManager ? '' : 'btn-secondary'; ?>" data-bs-dismiss="modal" style="border-radius: 8px; <?php echo $isManager ? 'background: #6c757d; color: #ffffff; border: none;' : ''; ?>">
                            <i class="bi bi-x-circle me-1"></i>Cancel
                        </button>
                        <button type="submit" name="update_item" class="btn <?php echo $isManager ? '' : 'btn-primary'; ?>" style="border-radius: 8px; <?php echo $isManager ? 'background: #28a745; color: #ffffff; border: none;' : ''; ?>">
                            <i class="bi bi-check-circle me-1"></i>Update Item
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    <?php
}
?>

