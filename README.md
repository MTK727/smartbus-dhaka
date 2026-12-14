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
```

---

## 3. Local Installation Guide

### Option A: Windows (Using XAMPP)

1. **Install XAMPP**
   * Download and install [XAMPP](https://www.apachefriends.org/) (default installation with Apache, MySQL, PHP, and phpMyAdmin).
2. **Clone or Download the Repository**
   * Open your XAMPP `htdocs` folder (e.g., `C:\xampp\htdocs\` or `H:\xampp\htdocs\`).
   * Clone this repository into `htdocs`:
     ```bash
     git clone https://github.com/MTK727/smartbus-dhaka.git
     ```
     *(Or download the ZIP from GitHub, extract it, and place the `smartbus-dhaka` folder inside `htdocs`.)*
3. **Start Apache & MySQL**
   * Open the **XAMPP Control Panel** and click **Start** next to **Apache** and **MySQL** until both turn green.
4. **Import the Database**
   * Open your browser and go to `http://localhost/phpmyadmin`.
   * Click the **Import** tab at the top.
   * Click **Choose File** and select `smartbus-dhaka/sql/database.sql`.
   * Scroll down and click **Import** (or **Go**).
   * Verify that the database `smartbus_db` appears in the left sidebar with 6 tables (`users`, `routes`, `buses`, `seats`, `reservations`, `sos_alerts`).
5. **Verify Database Credentials**
   * Open `api/db.php` and confirm the default XAMPP credentials match your setup:
     ```php
     $host = "localhost";
     $user = "root";
     $pass = "";
     $dbname = "smartbus_db";
     ```
6. **Run the Application**
   * Open your browser and visit:
     ```text
     http://localhost/smartbus-dhaka/
     ```

---

### Option B: Linux / Ubuntu (Using LAMP Stack)

1. **Install Apache, MySQL, and PHP**
   ```bash
   sudo apt update
   sudo apt install apache2 mysql-server php libapache2-mod-php php-mysql -y
   sudo service apache2 restart
   ```
2. **Clone the Repository into Apache Web Root**
   ```bash
   cd /var/www/html/
   sudo git clone https://github.com/MTK727/smartbus-dhaka.git
   sudo chown -R $USER:$USER /var/www/html/smartbus-dhaka
   ```
3. **Import the Database**
   ```bash
   sudo mysql < /var/www/html/smartbus-dhaka/sql/database.sql
   ```
4. **Configure Database Credentials**
   * Update `$user` and `$pass` inside `api/db.php` to match your MySQL user credentials.
5. **Run the Application**
   * Open your browser and visit `http://localhost/smartbus-dhaka/`.

---

## 4. How to Test the Application
1. **Passenger Portal (Default Tab):**
   * Click any active bus card (e.g., *Uttara - Motijheel Express*) to view its live position on the Dhaka map.
   * Click any available **pink (Women-Only)** or **grey (General)** seat to book it atomically and generate a **Digital QR Boarding Pass**.
   * Click **TRIGGER EMERGENCY SOS** to send a live emergency alert with the bus's coordinates.
2. **Operator GPS Simulator Tab:**
   * Select a bus, enter new Dhaka coordinates (e.g., `23.7509`, `90.3935` for Farmgate) and an updated ETA, then click **Push Live GPS Update**. Switch back to the Passenger Portal to see the map marker move.
3. **Admin Dashboard Tab:**
   * View all newly confirmed seat reservations (with QR codes) and incoming SOS alerts in real time.

---

## 5. Pre-Seeded Demo Accounts (Reference)
| Role | Email | Password |
| :--- | :--- | :--- |
| Passenger | `passenger@smartbus.com` | `123456` |
| Operator | `operator@smartbus.com` | `123456` |
| Admin | `admin@smartbus.com` | `123456` |


## AWS Cloud Migration Architecture
SmartBus Dhaka is deployed on AWS (`eu-north-1`) using a multi-tier, high-availability VPC architecture:
- **VPC & Subnets:** Custom VPC (`192.168.0.0/24`) segmented into two public subnets (`192.168.0.0/26`, `192.168.0.64/26`) and two private subnets (`192.168.0.128/26`, `192.168.0.192/26`) across two Availability Zones.
- **Web Tier (Public):** Apache + PHP 8.6 EC2 instances managed by an Auto Scaling Group and Launch Template (`aws/user-data.sh`) behind an Application Load Balancer.
- **Database Tier (Private):** MariaDB 10.5 hosted on an isolated EC2 instance in `Private-a` (`192.168.0.167`) with no public IP, outbound package updates routed via NAT Gateway, and inbound port `3306`/`22` restricted solely to the Public Web Security Group.
- **Layered Security:** Custom Network ACL (`finalassignment-monem-NACL`) attached across all four subnets alongside tier-specific Security Groups.
