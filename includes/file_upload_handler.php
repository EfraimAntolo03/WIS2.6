<?php
/**
 * Shared File Upload Handler
 * Eliminates duplication in inventory_crud.php
 */

/**
 * Handle file upload for inventory items
 * @param string $fieldName Form field name (default: 'photo')
 * @param array $allowedTypes Allowed MIME types
 * @param int $maxSize Maximum file size in bytes
 * @return array ['success' => bool, 'path' => string|null, 'message' => string]
 */
function handleInventoryFileUpload($fieldName = 'photo', $allowedTypes = ['image/jpeg', 'image/png', 'image/gif'], $maxSize = 10485760) {
    if (!isset($_FILES[$fieldName]) || $_FILES[$fieldName]['error'] !== UPLOAD_ERR_OK) {
        return ['success' => true, 'path' => null, 'message' => '']; // No file uploaded is OK
    }
    
    $fileValidation = validateFileUpload($_FILES[$fieldName], $allowedTypes, $maxSize);
    if (!$fileValidation['valid']) {
        return ['success' => false, 'path' => null, 'message' => $fileValidation['message']];
    }
    
    $newFileName = generateSecureFileName($_FILES[$fieldName]['name']);
    $uploadFileDir = __DIR__ . '/../uploads/';
    
    if (!is_dir($uploadFileDir)) {
        mkdir($uploadFileDir, 0755, true);
    }
    
    $dest_path = $uploadFileDir . $newFileName;
    $photo = 'uploads/' . $newFileName;
    
    if (!move_uploaded_file($_FILES[$fieldName]['tmp_name'], $dest_path)) {
        return ['success' => false, 'path' => null, 'message' => "Error moving the uploaded file."];
    }
    
    return ['success' => true, 'path' => $photo, 'message' => ''];
}
?>

