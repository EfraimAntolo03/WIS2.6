// Supplier Inventory JavaScript - Uses common.js utilities
document.addEventListener('DOMContentLoaded', function() {
    // Initialize all functionality
    initializeEditButtons();
    initializeDeleteButtons();
    initializeFormValidation();
    initializeSearchFunctionality();
    initializeModalEnhancements();
    AnimationUtils.initializePaginationScroll();
    KeyboardUtils.initialize({'n': '[data-bs-target="#addItemModal"]'});
});

// Initialize Edit Buttons
function initializeEditButtons() {
    const editButtons = document.querySelectorAll('.edit-btn');
    const editModal = new bootstrap.Modal(document.getElementById('editItemModal'));
    
    editButtons.forEach(button => {
        button.addEventListener('click', function() {
            const itemId = this.getAttribute('data-id');
            const itemName = this.getAttribute('data-item-name');
            const brand = this.getAttribute('data-brand');
            const category = this.getAttribute('data-category');
            const sku = this.getAttribute('data-sku');
            const quantity = this.getAttribute('data-quantity');
            const price = this.getAttribute('data-price');
            
            document.getElementById('edit_id').value = itemId;
            document.getElementById('edit_item_name').value = itemName;
            document.getElementById('edit_brand').value = brand;
            document.getElementById('edit_category').value = category;
            document.getElementById('edit_sku').value = sku;
            document.getElementById('edit_quantity').value = quantity;
            document.getElementById('edit_price').value = price;
            
            editModal.show();
        });
    });
}

// Initialize Delete Buttons
function initializeDeleteButtons() {
    const deleteButtons = document.querySelectorAll('.delete-btn');
    const deleteModal = new bootstrap.Modal(document.getElementById('deleteItemModal'));
    
    deleteButtons.forEach(button => {
        button.addEventListener('click', function() {
            document.getElementById('delete_id').value = this.getAttribute('data-id');
            document.getElementById('delete_item_name').textContent = this.getAttribute('data-item-name');
            deleteModal.show();
        });
    });
}

// Initialize Form Validation
function initializeFormValidation() {
    const addForm = document.querySelector('form[action=""]');
    if (addForm) {
        addForm.addEventListener('submit', function(e) {
            if (!FormValidation.validateForm(this)) {
                e.preventDefault();
            }
        });
    }
    
    const editForm = document.getElementById('editItemForm');
    if (editForm) {
        editForm.addEventListener('submit', function(e) {
            if (!FormValidation.validateForm(this)) {
                e.preventDefault();
            }
        });
    }
    
    const inputFields = document.querySelectorAll('input[type="text"], input[type="number"]');
    inputFields.forEach(field => {
        field.addEventListener('blur', function() {
            FormValidation.validateField(this);
        });
        field.addEventListener('input', function() {
            FormValidation.clearFieldError(this);
        });
    });
}

// Initialize Search Functionality
function initializeSearchFunctionality() {
    const searchInput = document.querySelector('input[name="search"]');
    if (searchInput) {
        SearchUtils.initializeSearch(searchInput, 500);
    }
}

// Initialize Modal Enhancements
function initializeModalEnhancements() {
    ModalUtils.initializeModalEnhancements();
    ModalUtils.clearFormOnModalHide('addItemModal');
}

// Export for global use
window.SupplierInventory = {
    showNotification: NotificationUtils.showNotification,
    setButtonLoading: ButtonUtils.setLoading,
    formatCurrency: FormatUtils.formatCurrency,
    formatNumber: FormatUtils.formatNumber,
    debounce: debounce
};
