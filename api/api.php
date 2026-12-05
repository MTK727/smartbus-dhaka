<?php
header("Content-Type: application/json");
require_once "db.php";

$action = $_GET['action'] ?? '';

// 1. Get all active buses with route info and available seat counts
if ($action === 'get_buses') {
    $sql = "SELECT b.*, r.route_name, r.start_point, r.end_point, r.base_fare,
            (SELECT COUNT(*) FROM seats s WHERE s.bus_id = b.id AND s.is_booked = 0) AS available_seats,
            (SELECT COUNT(*) FROM seats s WHERE s.bus_id = b.id AND s.is_booked = 0 AND s.is_women_only = 1) AS women_seats
            FROM buses b
            JOIN routes r ON b.route_id = r.id
            WHERE b.status = 'active'";
    $result = $conn->query($sql);
    echo json_encode($result->fetch_all(MYSQLI_ASSOC));
    exit();
}

// 2. Get all seats for a specific bus
if ($action === 'get_seats') {
    $bus_id = intval($_GET['bus_id'] ?? 1);
    $stmt = $conn->prepare("SELECT * FROM seats WHERE bus_id = ? ORDER BY seat_number ASC");
    $stmt->bind_param("i", $bus_id);
    $stmt->execute();
    echo json_encode($stmt->get_result()->fetch_all(MYSQLI_ASSOC));
    exit();
}

// 3. Atomic seat booking (prevents double-booking)
if ($action === 'book_seat' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    $user_id = intval($data['user_id'] ?? 1); // Default demo passenger
    $bus_id  = intval($data['bus_id'] ?? 0);
    $seat_id = intval($data['seat_id'] ?? 0);

    $conn->begin_transaction();
    try {
        // Lock the seat row to prevent race conditions
        $stmt = $conn->prepare("SELECT is_booked, seat_number FROM seats WHERE id = ? AND bus_id = ? FOR UPDATE");
        $stmt->bind_param("ii", $seat_id, $bus_id);
        $stmt->execute();
        $seat = $stmt->get_result()->fetch_assoc();

        if (!$seat || $seat['is_booked']) {
            $conn->rollback();
            echo json_encode(["success" => false, "message" => "Seat is already booked!"]);
            exit();
        }

        // Get bus fare
        $fareStmt = $conn->prepare("SELECT r.base_fare FROM buses b JOIN routes r ON b.route_id = r.id WHERE b.id = ?");
        $fareStmt->bind_param("i", $bus_id);
        $fareStmt->execute();
        $fare = $fareStmt->get_result()->fetch_assoc()['base_fare'];

        // Mark seat as booked
        $upd = $conn->prepare("UPDATE seats SET is_booked = 1 WHERE id = ?");
        $upd->bind_param("i", $seat_id);
        $upd->execute();

        // Create reservation with unique QR code ID
        $res_code = "SB-" . strtoupper(substr(md5(uniqid()), 0, 8));
        $ins = $conn->prepare("INSERT INTO reservations (reservation_code, user_id, bus_id, seat_id, fare) VALUES (?, ?, ?, ?, ?)");
        $ins->bind_param("siiid", $res_code, $user_id, $bus_id, $seat_id, $fare);
        $ins->execute();

        $conn->commit();
        echo json_encode([
            "success" => true,
            "reservation_code" => $res_code,
            "seat_number" => $seat['seat_number'],
            "fare" => $fare
        ]);
    } catch (Exception $e) {
        $conn->rollback();
        echo json_encode(["success" => false, "message" => "Booking failed."]);
    }
    exit();
}

// 4. Operator GPS & ETA Simulator update
if ($action === 'update_gps' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    $bus_id = intval($data['bus_id'] ?? 1);
    $lat    = floatval($data['lat'] ?? 23.7937);
    $lng    = floatval($data['lng'] ?? 90.4066);
    $eta    = intval($data['eta'] ?? 5);

    $stmt = $conn->prepare("UPDATE buses SET current_lat = ?, current_lng = ?, eta_minutes = ? WHERE id = ?");
    $stmt->bind_param("ddii", $lat, $lng, $eta, $bus_id);
    $stmt->execute();

    echo json_encode(["success" => true, "message" => "GPS & ETA updated!"]);
    exit();
}

// 5. Passenger SOS Safety Alert
if ($action === 'trigger_sos' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);
    $user_id = intval($data['user_id'] ?? 1);
    $bus_id  = intval($data['bus_id'] ?? 1);
    $lat     = floatval($data['lat'] ?? 23.7937);
    $lng     = floatval($data['lng'] ?? 90.4066);
    $msg     = $data['message'] ?? 'Emergency SOS triggered by passenger';

    $stmt = $conn->prepare("INSERT INTO sos_alerts (user_id, bus_id, lat, lng, message) VALUES (?, ?, ?, ?, ?)");
    $stmt->bind_param("iidds", $user_id, $bus_id, $lat, $lng, $msg);
    $stmt->execute();

    echo json_encode(["success" => true, "message" => "SOS Alert sent to Control Room & Emergency Contact!"]);
    exit();
}

// 6. Admin Dashboard data (Reservations & SOS Alerts)
if ($action === 'get_admin_data') {
    $res = $conn->query("SELECT r.reservation_code, u.name AS passenger, b.bus_number, s.seat_number, r.fare, r.created_at
                         FROM reservations r
                         JOIN users u ON r.user_id = u.id
                         JOIN buses b ON r.bus_id = b.id
                         JOIN seats s ON r.seat_id = s.id
                         ORDER BY r.created_at DESC LIMIT 10")->fetch_all(MYSQLI_ASSOC);

    $sos = $conn->query("SELECT a.id, u.name AS passenger, u.phone, b.bus_number, a.lat, a.lng, a.message, a.status, a.created_at
                         FROM sos_alerts a
                         JOIN users u ON a.user_id = u.id
                         JOIN buses b ON a.bus_id = b.id
                         ORDER BY a.created_at DESC LIMIT 10")->fetch_all(MYSQLI_ASSOC);

    echo json_encode(["reservations" => $res, "sos_alerts" => $sos]);
    exit();
}

echo json_encode(["error" => "Invalid action"]);
?>