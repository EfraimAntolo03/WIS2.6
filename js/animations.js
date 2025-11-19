/**
 * Shared Animation Utilities
 * Eliminates duplication across JavaScript files
 */

const AnimationHelpers = {
    /**
     * Animate message items on load
     */
    animateMessageItems: function(selector = '.message-item', delay = 100) {
        const items = document.querySelectorAll(selector);
        items.forEach((item, index) => {
            item.style.opacity = '0';
            item.style.transform = 'translateY(20px)';
            
            setTimeout(() => {
                item.style.transition = 'all 0.5s ease';
                item.style.opacity = '1';
                item.style.transform = 'translateY(0)';
            }, index * delay);
        });
    },
    
    /**
     * Add hover effects to message items
     */
    addMessageItemHover: function(selector = '.message-item') {
        const items = document.querySelectorAll(selector);
        items.forEach(item => {
            item.addEventListener('mouseenter', function() {
                this.style.transform = 'translateX(8px)';
                this.style.boxShadow = '0 8px 25px rgba(0, 0, 0, 0.15)';
            });
            
            item.addEventListener('mouseleave', function() {
                this.style.transform = 'translateX(0)';
                this.style.boxShadow = 'none';
            });
        });
    },
    
    /**
     * Add button hover effects
     */
    addButtonHover: function(selector = '.btn') {
        const buttons = document.querySelectorAll(selector);
        buttons.forEach(button => {
            button.addEventListener('mouseenter', function() {
                this.style.transform = 'translateY(-2px)';
            });
            
            button.addEventListener('mouseleave', function() {
                this.style.transform = 'translateY(0)';
            });
            
            button.addEventListener('mousedown', function() {
                this.style.transform = 'translateY(0)';
            });
        });
    },
    
    /**
     * Add form field focus effects
     */
    addFormFieldFocus: function(selector = '.form-control, .form-select', color = 'rgba(78, 115, 223, 0.3)') {
        const controls = document.querySelectorAll(selector);
        controls.forEach(control => {
            control.addEventListener('focus', function() {
                this.style.transform = 'scale(1.02)';
                this.style.boxShadow = `0 0 0 0.3rem ${color}`;
            });
            
            control.addEventListener('blur', function() {
                this.style.transform = 'scale(1)';
                this.style.boxShadow = `0 0 0 0.2rem ${color.replace('0.3', '0.25')}`;
            });
        });
    },
    
    /**
     * Add delivery message hover effects
     */
    addDeliveryMessageHover: function(selector = '.delivery-message') {
        const messages = document.querySelectorAll(selector);
        messages.forEach(message => {
            message.addEventListener('mouseenter', function() {
                this.style.background = 'linear-gradient(135deg, #fff3cd 0%, #ffeaa7 100%)';
                this.style.borderLeft = '6px solid #f6c23e';
            });
            
            message.addEventListener('mouseleave', function() {
                this.style.background = '';
                this.style.borderLeft = '';
            });
        });
    },
    
    /**
     * Add checkbox selection effects
     */
    addCheckboxSelection: function(selector = '.message-checkbox-input') {
        const checkboxes = document.querySelectorAll(selector);
        checkboxes.forEach(checkbox => {
            checkbox.addEventListener('change', function() {
                const messageItem = this.closest('.message-item');
                if (this.checked) {
                    messageItem.style.background = 'linear-gradient(135deg, #fff3cd 0%, #ffeaa7 100%)';
                    messageItem.style.border = '2px solid #f6c23e';
                    messageItem.style.transform = 'scale(1.02)';
                } else {
                    messageItem.style.background = '';
                    messageItem.style.border = '';
                    messageItem.style.transform = '';
                }
            });
        });
    },
    
    /**
     * Add empty state animation
     */
    animateEmptyState: function(selector = '.empty-state', delay = 500) {
        const emptyState = document.querySelector(selector);
        if (emptyState) {
            emptyState.style.opacity = '0';
            setTimeout(() => {
                emptyState.style.transition = 'opacity 0.5s ease';
                emptyState.style.opacity = '1';
            }, delay);
        }
    },
    
    /**
     * Add reply button effects
     */
    addReplyButtonEffects: function(selector = '.reply-btn') {
        const buttons = document.querySelectorAll(selector);
        buttons.forEach(button => {
            button.addEventListener('click', function() {
                this.style.transform = 'scale(0.95)';
                setTimeout(() => {
                    this.style.transform = 'scale(1)';
                }, 150);
                
                const composeForm = document.querySelector('.compose-form');
                if (composeForm) {
                    composeForm.scrollIntoView({ 
                        behavior: 'smooth',
                        block: 'center'
                    });
                }
            });
        });
    },
    
    /**
     * Add CSS transitions
     */
    addTransitionStyles: function() {
        if (document.getElementById('animation-transitions')) return;
        
        const style = document.createElement('style');
        style.id = 'animation-transitions';
        style.textContent = `
            .message-item {
                transition: all 0.3s ease;
            }
            
            .btn {
                transition: all 0.3s ease;
            }
            
            .form-control,
            .form-select {
                transition: all 0.3s ease;
            }
            
            .modal {
                transition: all 0.3s ease;
            }
            
            .nav-link {
                transition: all 0.3s ease;
            }
            
            .tab-pane {
                transition: all 0.3s ease;
            }
            
            .empty-state {
                transition: opacity 0.5s ease;
            }
            
            .message-checkbox-input {
                transition: all 0.3s ease;
            }
            
            .compose-card {
                transition: all 0.3s ease;
            }
            
            .messages-card {
                transition: all 0.3s ease;
            }
            
            .delivery-actions {
                transition: all 0.3s ease;
            }
            
            .delivery-summary {
                transition: all 0.3s ease;
            }
            
            .avatar {
                transition: all 0.3s ease;
            }
            
            .badge {
                transition: all 0.3s ease;
            }
            
            .delivery-message {
                transition: all 0.3s ease;
            }
        `;
        document.head.appendChild(style);
    }
};

// Export for global use
window.AnimationHelpers = AnimationHelpers;

