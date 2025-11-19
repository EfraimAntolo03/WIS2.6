<?php
/**
 * Lightweight schema helpers to prevent unreliable runtime ALTER TABLE calls
 */

/**
 * Ensure a column exists on the target table, adding it when missing.
 *
 * @param PDO $pdo
 * @param string $table Table name without backticks
 * @param string $column Column name without backticks
 * @param string $definition Column definition (e.g., "TINYINT(1) DEFAULT 0")
 * @return bool True when the column was added, false if it already existed
 * @throws InvalidArgumentException When identifiers contain invalid characters
 * @throws PDOException When the ALTER TABLE statement fails
 */
function ensureColumnExists(PDO $pdo, $table, $column, $definition) {
    static $cache = [];
    
    if (!preg_match('/^[a-zA-Z0-9_]+$/', $table) || !preg_match('/^[a-zA-Z0-9_]+$/', $column)) {
        throw new InvalidArgumentException('Invalid table or column identifier provided.');
    }
    
    $cacheKey = strtolower($table . '.' . $column);
    if (array_key_exists($cacheKey, $cache)) {
        return $cache[$cacheKey];
    }
    
    $stmt = $pdo->prepare("
        SELECT COUNT(*) 
        FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_SCHEMA = DATABASE() 
          AND TABLE_NAME = ? 
          AND COLUMN_NAME = ?
    ");
    $stmt->execute([$table, $column]);
    $exists = (int)$stmt->fetchColumn() > 0;
    
    if ($exists) {
        $cache[$cacheKey] = false;
        return false;
    }
    
    $pdo->exec(sprintf("ALTER TABLE `%s` ADD COLUMN %s", $table, $definition));
    $cache[$cacheKey] = true;
    
    return true;
}

