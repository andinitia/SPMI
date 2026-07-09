<?php
// config/database.php
// Database connection singleton using PDO
// Usage:
//   require_once __DIR__ . '/database.php';
//   $pdo = db();
//   $stmt = $pdo->prepare('SELECT * FROM users WHERE id = :id');
//   $stmt->execute([':id' => 1]);
// Notes:
// - Change the credentials below for your XAMPP environment (default user: root, password: '')
// - For production, move credentials to environment variables or a separate protected config file
// - This class enforces PDO::ATTR_EMULATE_PREPARES = false to use native prepared statements

class Database
{
    private static $instance = null;
    private $pdo;

    // Prevent direct object creation
    private function __construct()
    {
        // Default XAMPP settings (change as needed)
        $dbHost = '127.0.0.1';
        $dbName = 'sqa';
        $dbUser = 'root';
        $dbPass = '';
        $dbCharset = 'utf8mb4';

        $dsn = "mysql:host={$dbHost};dbname={$dbName};charset={$dbCharset}";

        $options = [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            // Use real prepared statements to prevent SQL injection
            PDO::ATTR_EMULATE_PREPARES => false,
            // DO NOT use persistent connections by default; change if you know what you're doing
            PDO::ATTR_PERSISTENT => false,
        ];

        try {
            $this->pdo = new PDO($dsn, $dbUser, $dbPass, $options);
        } catch (PDOException $e) {
            // Log error detail to a file for debugging (do NOT display to users)
            error_log('Database connection error: ' . $e->getMessage());
            // Friendly message for the user
            http_response_code(500);
            exit('Database connection failed. Check logs for details.');
        }
    }

    // Prevent cloning
    private function __clone() {}

    // Get singleton instance
    public static function getInstance()
    {
        if (self::$instance === null) {
            self::$instance = new self();
        }
        return self::$instance;
    }

    // Get raw PDO connection
    public function getConnection()
    {
        return $this->pdo;
    }

    // Convenience wrapper for prepared queries
    public function query(string $sql, array $params = [])
    {
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute($params);
        return $stmt;
    }
}

// Global helper function to get PDO connection: db()
if (!function_exists('db')) {
    function db(): PDO
    {
        return Database::getInstance()->getConnection();
    }
}

// Optional: example usage (uncomment to test during development)
// try {
//     $pdo = db();
//     $stmt = $pdo->query('SELECT COUNT(*) as c FROM users');
//     $row = $stmt->fetch();
//     var_dump($row);
// } catch (Exception $e) {
//     // ignore in production
// }
