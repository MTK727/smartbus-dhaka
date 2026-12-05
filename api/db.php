<?php
// Database configuration (XAMPP default settings)
$host = "localhost";
$user = "root";
$pass = "";
$dbname = "smartbus_db";

// Create connection
$conn = new mysqli($host, $user, $pass, $dbname);

// Check connection
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode(["error" => "Database connection failed: " . $conn->connect_error]);
    exit();
}

$conn->set_charset("utf8mb4");
?>