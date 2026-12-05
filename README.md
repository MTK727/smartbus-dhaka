# SmartBus Dhaka — Cloud-Based Realtime Bus Ticketing System

**Course:** CSE-472 Cloud Computing (Autumn 2026)  
**Instructor:** Dr. Rubaiyat Islam  
**Team Members:**
* **Monem Tazwar** (ID: 1722112)
* **Fayzan Muhammad Kabir** (ID: 2110885)

---

## 1. Project Overview
**SmartBus Dhaka** is a cloud-ready, real-time public bus tracking and digital ticketing web application designed for commuters in Dhaka, Bangladesh—with dedicated safety and accessibility features for women commuters.

### Core Features
* **Live Bus Tracking & ETA:** Interactive Dhaka map (powered by Leaflet.js & OpenStreetMap) displaying real-time bus coordinates and estimated arrival times.
* **Women-Friendly Safe-Zone Seating:** Visual seat layout highlighting dedicated women-only seats (`A1–A4`) alongside general seating.
* **Atomic Seat Reservation:** Uses MySQL transactions (`FOR UPDATE` row locking) to prevent double-booking when multiple passengers select the same seat simultaneously.
* **Instant Digital QR Boarding Pass:** Generates a unique QR code reservation pass immediately upon booking to eliminate cash handling and boarding queues.
* **Women's Safety & Emergency SOS:** Displays verified conductor details before boarding and includes a one-click **Emergency SOS** button that logs the passenger's live bus coordinates directly to the control room.
* **Operator GPS Simulator:** Allows bus operators to push live latitude, longitude, and ETA updates to the cloud database.
* **Admin Control Dashboard:** Real-time overview of recent seat reservations and active SOS safety alerts.

---

## 2. Architecture & Tech Stack
* **Frontend:** HTML5, CSS3, Vanilla JavaScript, Leaflet.js (Live Map), QRCode.js
* **Backend:** PHP 8+ (RESTful JSON API)
* **Database:** MySQL (InnoDB with transactional row locking)
* **Local Web Server:** Apache (via XAMPP on Windows or LAMP on Linux)
* **Target Cloud Deployment:** AWS EC2 (LAMP Stack), Amazon RDS / MySQL, AMI & Auto Scaling Group

### Project Structure
```text
smartbus-dhaka/
├── api/
│   ├── db.php          # MySQL database connection
│   └── api.php         # REST API (buses, seats, atomic booking, GPS, SOS, admin)
├── assets/
│   └── app.js          # Frontend map, seat selection, QR generation, and polling logic
├── sql/
│   └── database.sql    # Database schema & pre-seeded Dhaka routes/buses/users
├── index.html          # Main application UI (Passenger, Operator, Admin portals)
└── README.md           # Project documentation & local installation guide