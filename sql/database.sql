CREATE DATABASE IF NOT EXISTS smartbus_db;
USE smartbus_db;

-- 1. Users table (Passengers, Operators, Admins)
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('passenger', 'operator', 'admin') DEFAULT 'passenger',
    gender ENUM('female', 'male', 'other') DEFAULT 'female',
    phone VARCHAR(20),
    emergency_contact VARCHAR(20)
);

-- 2. Routes table
CREATE TABLE routes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    route_name VARCHAR(100) NOT NULL,
    start_point VARCHAR(100) NOT NULL,
    end_point VARCHAR(100) NOT NULL,
    base_fare DECIMAL(6,2) NOT NULL
);

-- 3. Buses table (Includes live GPS coordinates & ETA)
CREATE TABLE buses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_number VARCHAR(50) NOT NULL,
    route_id INT NOT NULL,
    conductor_name VARCHAR(100) NOT NULL,
    conductor_id VARCHAR(50) NOT NULL,
    current_lat DECIMAL(10,7) NOT NULL,
    current_lng DECIMAL(10,7) NOT NULL,
    eta_minutes INT DEFAULT 10,
    status ENUM('active', 'inactive') DEFAULT 'active',
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (route_id) REFERENCES routes(id)
);

-- 4. Seats table (Supports women-only safe-zone seats)
CREATE TABLE seats (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_id INT NOT NULL,
    seat_number VARCHAR(10) NOT NULL,
    is_women_only BOOLEAN DEFAULT FALSE,
    is_booked BOOLEAN DEFAULT FALSE,
    UNIQUE KEY unique_bus_seat (bus_id, seat_number),
    FOREIGN KEY (bus_id) REFERENCES buses(id)
);

-- 5. Reservations table (Atomic booking with QR code ID)
CREATE TABLE reservations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    reservation_code VARCHAR(50) UNIQUE NOT NULL,
    user_id INT NOT NULL,
    bus_id INT NOT NULL,
    seat_id INT NOT NULL,
    fare DECIMAL(6,2) NOT NULL,
    status ENUM('confirmed', 'cancelled') DEFAULT 'confirmed',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (bus_id) REFERENCES buses(id),
    FOREIGN KEY (seat_id) REFERENCES seats(id)
);

-- 6. SOS Safety Alerts table
CREATE TABLE sos_alerts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    bus_id INT NOT NULL,
    lat DECIMAL(10,7) NOT NULL,
    lng DECIMAL(10,7) NOT NULL,
    message VARCHAR(255) DEFAULT 'Emergency SOS triggered',
    status ENUM('open', 'resolved') DEFAULT 'open',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (bus_id) REFERENCES buses(id)
);

-- Sample Demo Users
INSERT INTO users (name, email, password, role, gender, phone, emergency_contact) VALUES
('Nusrat Jahan', 'passenger@smartbus.com', '123456', 'passenger', 'female', '01711000001', '01711999999'),
('Kamal Hossain', 'operator@smartbus.com', '123456', 'operator', 'male', '01711000002', NULL),
('System Admin', 'admin@smartbus.com', '123456', 'admin', 'male', '01711000003', NULL);

-- Sample Dhaka Routes
INSERT INTO routes (route_name, start_point, end_point, base_fare) VALUES
('Uttara - Motijheel Express', 'Uttara House Building', 'Motijheel Shapla Chattar', 45.00),
('Mirpur 10 - Farmgate Shuttle', 'Mirpur 10 Circle', 'Farmgate Ananda Cinema', 30.00);

-- Sample Active Buses (Dhaka Coordinates)
INSERT INTO buses (bus_number, route_id, conductor_name, conductor_id, current_lat, current_lng, eta_minutes) VALUES
('DHAKA-METRO-BA-11-4520', 1, 'Md. Rafiqul Islam', 'COND-1042', 23.7937000, 90.4066000, 8),
('DHAKA-METRO-BA-14-8891', 2, 'Md. Sumon Mia', 'COND-2088', 23.8069000, 90.3687000, 5);

-- Sample Seats for Bus 1 (Seats A1-A4 are Women-Only Safe Zone)
INSERT INTO seats (bus_id, seat_number, is_women_only, is_booked) VALUES
(1, 'A1', TRUE, FALSE), (1, 'A2', TRUE, FALSE), (1, 'A3', TRUE, TRUE), (1, 'A4', TRUE, FALSE),
(1, 'B1', FALSE, FALSE), (1, 'B2', FALSE, TRUE), (1, 'B3', FALSE, FALSE), (1, 'B4', FALSE, FALSE),
(1, 'C1', FALSE, FALSE), (1, 'C2', FALSE, FALSE), (1, 'C3', FALSE, FALSE), (1, 'C4', FALSE, FALSE);

-- Sample Seats for Bus 2 (Seats A1-A4 are Women-Only Safe Zone)
INSERT INTO seats (bus_id, seat_number, is_women_only, is_booked) VALUES
(2, 'A1', TRUE, FALSE), (2, 'A2', TRUE, FALSE), (2, 'A3', TRUE, FALSE), (2, 'A4', TRUE, FALSE),
(2, 'B1', FALSE, FALSE), (2, 'B2', FALSE, FALSE), (2, 'B3', FALSE, TRUE), (2, 'B4', FALSE, FALSE);