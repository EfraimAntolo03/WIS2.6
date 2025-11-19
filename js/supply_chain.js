document.addEventListener("DOMContentLoaded", () => {
  // Character counter for message textarea
  const messageTextarea = document.getElementById('message');
  const charCount = document.getElementById('charCount');
  
  if (messageTextarea && charCount) {
    messageTextarea.addEventListener('input', function() {
      const currentLength = this.value.length;
      charCount.textContent = currentLength;
      charCount.style.color = currentLength > 180 ? '#e74a3b' : (currentLength > 150 ? '#f6c23e' : '#1cc88a');
    });
  }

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

  // Use shared animation helpers
  AnimationHelpers.animateMessageItems('.message-item');
  AnimationHelpers.addMessageItemHover('.message-item');
  AnimationHelpers.addDeliveryMessageHover('.delivery-message');
  AnimationHelpers.addButtonHover('.btn');
  AnimationHelpers.addFormFieldFocus('.form-control, .form-select', 'rgba(28, 200, 138, 0.3)');
  AnimationHelpers.addCheckboxSelection('.message-checkbox-input');
  AnimationHelpers.animateEmptyState('.empty-state');
  AnimationHelpers.addTransitionStyles();

  // Enhanced modal animations - use common utilities
  ModalUtils.initializeModalEnhancements();

  // Enhanced delivery action buttons
  const deliveryActions = document.querySelectorAll('.delivery-actions');
  deliveryActions.forEach(action => {
    action.addEventListener('mouseenter', function() {
      this.style.background = 'rgba(255, 255, 255, 0.95)';
      this.style.transform = 'translateY(-2px)';
      this.style.boxShadow = '0 8px 25px rgba(0, 0, 0, 0.15)';
    });

    action.addEventListener('mouseleave', function() {
      this.style.background = 'rgba(255, 255, 255, 0.8)';
      this.style.transform = 'translateY(0)';
      this.style.boxShadow = 'none';
    });
  });

  // Enhanced accept/reject buttons - don't disable, just show feedback
  const acceptButtons = document.querySelectorAll('button[name="accept_delivery"]');
  acceptButtons.forEach(button => {
    button.addEventListener('click', function() {
      // Don't disable button - let form submit
      if (!this.disabled) {
        this.innerHTML = '<i class="bi bi-hourglass-split"></i> Accepting...';
      }
    });
  });

  const rejectButtons = document.querySelectorAll('.reject-btn');
  rejectButtons.forEach(button => {
    button.addEventListener('click', function() {
      // Add visual feedback
      this.style.transform = 'scale(0.95)';
      setTimeout(() => {
        this.style.transform = 'scale(1)';
      }, 150);
    });
  });

  // Enhanced reply button functionality
  const replyButtons = document.querySelectorAll('.reply-btn');
  replyButtons.forEach(button => {
    button.addEventListener('click', function() {
      // Add visual feedback
      this.style.transform = 'scale(0.95)';
      setTimeout(() => {
        this.style.transform = 'scale(1)';
      }, 150);

      // Scroll to compose form
      const composeForm = document.querySelector('.compose-form');
      if (composeForm) {
        composeForm.scrollIntoView({ 
          behavior: 'smooth',
          block: 'center'
        });
      }
    });
  });

  // Enhanced message selection
  const checkboxes = document.querySelectorAll('.message-checkbox-input');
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

  // Enhanced empty state animation
  const emptyState = document.querySelector('.empty-state');
  if (emptyState) {
    emptyState.style.opacity = '0';
    setTimeout(() => {
      emptyState.style.transition = 'opacity 0.5s ease';
      emptyState.style.opacity = '1';
    }, 500);
  }

  // Enhanced delivery summary interactions
  const deliverySummaries = document.querySelectorAll('.delivery-summary');
  deliverySummaries.forEach(summary => {
    summary.addEventListener('mouseenter', function() {
      this.style.background = 'rgba(28, 200, 138, 0.05)';
      this.style.borderRadius = '8px';
      this.style.padding = '8px';
    });

    summary.addEventListener('mouseleave', function() {
      this.style.background = '';
      this.style.borderRadius = '';
      this.style.padding = '';
    });
  });

  // Enhanced avatar interactions
  const avatars = document.querySelectorAll('.avatar');
  avatars.forEach(avatar => {
    avatar.addEventListener('mouseenter', function() {
      this.style.transform = 'scale(1.1) rotate(5deg)';
      this.style.boxShadow = '0 8px 25px rgba(0, 0, 0, 0.2)';
    });

    avatar.addEventListener('mouseleave', function() {
      this.style.transform = 'scale(1) rotate(0deg)';
      this.style.boxShadow = '0 4px 12px rgba(0, 0, 0, 0.15)';
    });
  });

  // Enhanced badge interactions
  const badges = document.querySelectorAll('.badge');
  badges.forEach(badge => {
    badge.addEventListener('mouseenter', function() {
      this.style.transform = 'scale(1.1)';
      this.style.boxShadow = '0 4px 12px rgba(0, 0, 0, 0.15)';
    });

    badge.addEventListener('mouseleave', function() {
      this.style.transform = 'scale(1)';
      this.style.boxShadow = 'none';
    });
  });

  // Add CSS for enhanced animations
  const style = document.createElement('style');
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
});

