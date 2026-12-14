#!/bin/bash
# AWS EC2 Launch Template User Data for SmartBus Dhaka (Amazon Linux 2023)
dnf update -y
dnf install -y httpd php php-mysqlnd git
systemctl enable --now httpd php-fpm

git clone https://github.com/MTK727/smartbus-dhaka.git /tmp/smartbus-dhaka
cp -r /tmp/smartbus-dhaka/index.html /tmp/smartbus-dhaka/api /tmp/smartbus-dhaka/assets /var/www/html/

cat <<'EOF' > /var/www/html/api/db.php
<?php
$host = "192.168.0.167"; // Private-a MariaDB instance IP
$user = "smartbus_user";
$pass = "<DB_PASSWORD>"; // Set during deployment
$dbname = "smartbus_db";

$conn = new mysqli($host, $user, $pass, $dbname);

if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode(["error" => "Database connection failed: " . $conn->connect_error]);
    exit();
}

$conn->set_charset("utf8mb4");
EOF

chown -R apache:apache /var/www/html
systemctl restart httpd
