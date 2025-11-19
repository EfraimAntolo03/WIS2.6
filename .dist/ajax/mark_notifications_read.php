<?php
require_once '../config.php';
requireLogin();

$response = ['success' => false];

try {
    $stmt = $pdo->prepare("UPDATE notification_logs SET is_read = 1 WHERE user_id = ?");
    $stmt->execute([$_SESSION['user_id']]);
    
    $response['success'] = true;
} catch (PDOException $e) {
    $response['error'] = $e->getMessage();
}

header('Content-Type: application/json');
echo json_encode($response);
?>
