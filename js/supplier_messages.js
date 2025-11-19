// Supplier Messages JavaScript - Uses common.js utilities
document.addEventListener('DOMContentLoaded', function() {
    initializeMessageSelection();
    initializeReplyFunctionality();
    initializeFormValidation();
    initializeDeliveryForm();
    initializeModalEnhancements();
    initializeEnhancedAnimations();
    
    const dashboardScript = document.createElement("script");
    dashboardScript.src = "js/dashboard.js";
    document.head.appendChild(dashboardScript);
});

// Initialize Message Selection
function initializeMessageSelection() {
    let selectionMode = false;

    window.toggleMessageSelection = function() {
        selectionMode = !selectionMode;
        const checkboxes = document.querySelectorAll('.message-checkbox');
        const selectBtn = document.getElementById('selectMessagesBtn');
        const deleteSelectedBtn = document.getElementById('deleteSelectedBtn');
        
        if (selectionMode) {
            checkboxes.forEach(checkbox => checkbox.style.display = 'block');
            selectBtn.innerHTML = '<i class="bi bi-x-square"></i> Cancel Selection';
            selectBtn.className = 'btn btn-secondary btn-sm';
        } else {
            checkboxes.forEach(checkbox => {
                checkbox.style.display = 'none';
                const input = checkbox.querySelector('input');
                if (input) input.checked = false;
            });
            selectBtn.innerHTML = '<i class="bi bi-check-square"></i> Select Messages';
            selectBtn.className = 'btn btn-warning btn-sm';
            deleteSelectedBtn.style.display = 'none';
        }
        updateDeleteButton();
    };

    function updateDeleteButton() {
        const checkedBoxes = document.querySelectorAll('.message-checkbox-input:checked');
        const deleteSelectedBtn = document.getElementById('deleteSelectedBtn');
        const selectedCount = document.getElementById('selectedCount');
        
        if (checkedBoxes.length > 0) {
            deleteSelectedBtn.style.display = 'inline-block';
            if (selectedCount) selectedCount.textContent = checkedBoxes.length;
        } else {
            deleteSelectedBtn.style.display = 'none';
        }
    }

    // Add event listeners to checkboxes
    document.querySelectorAll('.message-checkbox-input').forEach(checkbox => {
        checkbox.addEventListener('change', updateDeleteButton);
    });

    // Update delete selected modal when opened
    const deleteSelectedModal = document.getElementById('deleteSelectedModal');
    if (deleteSelectedModal) {
        deleteSelectedModal.addEventListener('show.bs.modal', function () {
            const checkedBoxes = document.querySelectorAll('.message-checkbox-input:checked');
            const selectedCount = document.getElementById('selectedCount');
            const selectedMessagesInputs = document.getElementById('selectedMessagesInputs');
            
            if (selectedCount) selectedCount.textContent = checkedBoxes.length;
            
            // Clear previous inputs
            if (selectedMessagesInputs) {
                selectedMessagesInputs.innerHTML = '';
                
                // Add hidden inputs for selected messages
                checkedBoxes.forEach(checkbox => {
                    const input = document.createElement('input');
                    input.type = 'hidden';
                    input.name = 'selected_messages[]';
                    input.value = checkbox.value;
                    selectedMessagesInputs.appendChild(input);
                });
            }
        });
    }
}

// Initialize Reply Functionality
function initializeReplyFunctionality() {
    const replyButtons = document.querySelectorAll('.reply-btn');
    const receiverSelect = document.getElementById('receiver_id');
    const messageTextarea = document.getElementById('message');

    replyButtons.forEach(button => {
        button.addEventListener('click', function () {
            const senderId = this.getAttribute('data-sender-id');

            // Set the receiver in the compose form
            if (receiverSelect) receiverSelect.value = senderId;

            // Focus on the message textarea
            if (messageTextarea) {
                messageTextarea.focus();
                messageTextarea.value = '';
            }
        });
    });
}

// Initialize Form Validation
function initializeFormValidation() {
    const messageTextarea = document.getElementById('message');
    const charCount = document.getElementById('charCount');
    
    if (messageTextarea && charCount) {
        messageTextarea.addEventListener('input', function() {
            const currentLength = this.value.length;
            charCount.textContent = currentLength;
            charCount.style.color = currentLength > 180 ? '#e74a3b' : (currentLength > 150 ? '#f6c23e' : '#1cc88a');
        });
    }

    const forms = document.querySelectorAll('form');
    forms.forEach(form => {
        form.addEventListener('submit', function(e) {
            if (!FormValidation.validateForm(this)) {
                e.preventDefault();
            }
        });
    });
}

// Initialize Delivery Form
function initializeDeliveryForm() {
    // This function will be called from the main page's JavaScript
    // to set up the delivery form functionality
    console.log('Delivery form functionality initialized');
}

// Initialize Modal Enhancements
function initializeModalEnhancements() {
    ModalUtils.initializeModalEnhancements();
    document.querySelectorAll('.modal').forEach(modal => {
        ModalUtils.clearFormOnModalHide(modal.id);
    });
}

// Initialize Enhanced Animations
function initializeEnhancedAnimations() {
    // Enhanced form animations
    const forms = document.querySelectorAll('form');
    forms.forEach(form => {
        form.addEventListener('submit', function(e) {
            const submitBtn = this.querySelector('button[type="submit"]');
            if (submitBtn && !submitBtn.disabled) {
                submitBtn.innerHTML = '<i class="bi bi-hourglass-split"></i> Processing...';
            }
        });
    });

    // Enhanced tab switching with animations
    const tabButtons = document.querySelectorAll('[data-bs-toggle="tab"]');
    tabButtons.forEach(button => {
        button.addEventListener('click', function() {
            const targetTab = document.querySelector(this.getAttribute('data-bs-target'));
            if (targetTab) {
                targetTab.style.opacity = '0.5';
                targetTab.style.transform = 'translateY(10px)';
                setTimeout(() => {
                    targetTab.style.transition = 'all 0.3s ease';
                    targetTab.style.opacity = '1';
                    targetTab.style.transform = 'translateY(0)';
                }, 150);
            }
        });
    });

    // Use shared animation helpers
    AnimationHelpers.animateMessageItems('.message-item');
    AnimationHelpers.addMessageItemHover('.message-item');
    AnimationHelpers.addButtonHover('.btn');
    AnimationHelpers.addFormFieldFocus('.form-control, .form-select', 'rgba(78, 115, 223, 0.3)');
    AnimationHelpers.addReplyButtonEffects('.reply-btn');
    AnimationHelpers.addCheckboxSelection('.message-checkbox-input');
    AnimationHelpers.animateEmptyState('.empty-state');
    AnimationHelpers.addTransitionStyles();
}

// Export functions for global use
window.SupplierMessages = {
    showNotification: NotificationUtils.showNotification,
    setButtonLoading: ButtonUtils.setLoading,
    formatCurrency: FormatUtils.formatCurrency,
    formatNumber: FormatUtils.formatNumber,
    debounce: debounce,
    validateForm: FormValidation.validateForm,
    validateField: FormValidation.validateField
};

