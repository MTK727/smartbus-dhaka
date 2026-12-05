let map, markers = {};
let busesData = [];
let selectedBus = null;

// Initialize Leaflet map centered on Dhaka
function initMap() {
    map = L.map('map').setView([23.7808, 90.4000], 12);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '&copy; OpenStreetMap contributors'
    }).addTo(map);
}

// Switch between Passenger, Operator, and Admin tabs
function switchTab(tabId, btn) {
    document.querySelectorAll('.section').forEach(s => s.classList.remove('active'));
    document.querySelectorAll('.tabs button').forEach(b => b.classList.remove('active'));
    document.getElementById(tabId).classList.add('active');
    btn.classList.add('active');

    if (tabId === 'passenger') {
        setTimeout(() => map.invalidateSize(), 200);
        loadBuses();
    } else if (tabId === 'admin') {
        loadAdminData();
    }
}

// Load active buses and update map markers
async function loadBuses() {
    const res = await fetch('api/api.php?action=get_buses');
    busesData = await res.json();

    const listEl = document.getElementById('bus-list');
    listEl.innerHTML = '';

    busesData.forEach(bus => {
        // Update or create map marker
        const lat = parseFloat(bus.current_lat);
        const lng = parseFloat(bus.current_lng);
        const popupText = `<b>${bus.bus_number}</b><br>${bus.route_name}<br>ETA: ${bus.eta_minutes} mins`;

        if (markers[bus.id]) {
            markers[bus.id].setLatLng([lat, lng]).setPopupContent(popupText);
        } else {
            markers[bus.id] = L.marker([lat, lng]).addTo(map).bindPopup(popupText);
        }

        // Render bus card
        const div = document.createElement('div');
        div.className = 'bus-item' + (selectedBus && selectedBus.id == bus.id ? ' selected' : '');
        div.innerHTML = `
            <strong>${bus.route_name}</strong> (${bus.bus_number})<br>
            <span class="badge badge-green">ETA: ${bus.eta_minutes} mins</span>
            <span class="badge badge-green">Open Seats: ${bus.available_seats}</span>
            <span class="badge badge-pink">Women Safe-Zone: ${bus.women_seats}</span>
            <div style="font-size:0.82rem; color:#555; margin-top:4px;">Fare: ${bus.base_fare} BDT | Conductor: ${bus.conductor_name} (${bus.conductor_id})</div>
        `;
        div.onclick = () => selectBus(bus);
        listEl.appendChild(div);
    });

    // Auto-select first bus on initial load
    if (!selectedBus && busesData.length > 0) {
        selectBus(busesData[0]);
    }
}

// Select a bus and load its seats
async function selectBus(bus) {
    selectedBus = bus;
    document.getElementById('selected-bus-title').textContent = bus.bus_number;
    document.getElementById('conductor-info').textContent = `${bus.conductor_name} (ID: ${bus.conductor_id})`;
    map.setView([parseFloat(bus.current_lat), parseFloat(bus.current_lng)], 13);

    const res = await fetch(`api/api.php?action=get_seats&bus_id=${bus.id}`);
    const seats = await res.json();

    const grid = document.getElementById('seat-grid');
    grid.innerHTML = '';

    seats.forEach(seat => {
        const div = document.createElement('div');
        let cls = 'seat ';
        if (seat.is_booked == 1) {
            cls += 'booked';
        } else if (seat.is_women_only == 1) {
            cls += 'women';
        } else {
            cls += 'available';
        }
        div.className = cls;
        div.textContent = seat.seat_number;

        if (seat.is_booked == 0) {
            div.onclick = () => bookSeat(bus.id, seat.id, seat.seat_number);
        }
        grid.appendChild(div);
    });
}

// Atomic seat booking + QR Code generation
async function bookSeat(busId, seatId, seatNum) {
    if (!confirm(`Confirm booking for Seat ${seatNum}?`)) return;

    const res = await fetch('api/api.php?action=book_seat', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ user_id: 1, bus_id: busId, seat_id: seatId })
    });
    const data = await res.json();

    if (data.success) {
        const ticketBox = document.getElementById('ticket-box');
        const qrEl = document.getElementById('qrcode');
        qrEl.innerHTML = '';
        new QRCode(qrEl, { text: data.reservation_code, width: 120, height: 120 });

        document.getElementById('ticket-details').textContent =
            `Code: ${data.reservation_code} | Seat: ${data.seat_number} | Fare: ${data.fare} BDT`;
        ticketBox.style.display = 'block';

        loadBuses();
        selectBus(selectedBus);
    } else {
        alert(data.message);
    }
}

// Trigger Women's Safety SOS Alert
async function triggerSOS() {
    if (!selectedBus) return alert("Please select a bus first.");
    if (!confirm("Send Emergency SOS with live bus location to Control Room?")) return;

    const res = await fetch('api/api.php?action=trigger_sos', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            user_id: 1,
            bus_id: selectedBus.id,
            lat: selectedBus.current_lat,
            lng: selectedBus.current_lng,
            message: "Emergency SOS triggered by passenger"
        })
    });
    const data = await res.json();
    alert(data.message);
}

// Operator GPS & ETA Update
async function updateGPS() {
    const bus_id = document.getElementById('op-bus-id').value;
    const lat = document.getElementById('op-lat').value;
    const lng = document.getElementById('op-lng').value;
    const eta = document.getElementById('op-eta').value;

    const res = await fetch('api/api.php?action=update_gps', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ bus_id, lat, lng, eta })
    });
    const data = await res.json();
    alert(data.message);
}

// Load Admin Dashboard tables
async function loadAdminData() {
    const res = await fetch('api/api.php?action=get_admin_data');
    const data = await res.json();

    const resBody = document.getElementById('admin-reservations');
    resBody.innerHTML = data.reservations.map(r => `
        <tr>
            <td><strong>${r.reservation_code}</strong></td>
            <td>${r.passenger}</td>
            <td>${r.bus_number}</td>
            <td>${r.seat_number}</td>
            <td>${r.fare}</td>
            <td>${r.created_at}</td>
        </tr>
    `).join('') || '<tr><td colspan="6">No reservations yet.</td></tr>';

    const sosBody = document.getElementById('admin-sos');
    sosBody.innerHTML = data.sos_alerts.map(a => `
        <tr>
            <td>${a.passenger}</td>
            <td>${a.phone}</td>
            <td>${a.bus_number}</td>
            <td>${a.lat}, ${a.lng}</td>
            <td>${a.message}</td>
            <td>${a.created_at}</td>
        </tr>
    `).join('') || '<tr><td colspan="6">No SOS alerts.</td></tr>';
}

// Start app & auto-refresh bus locations every 10 seconds
initMap();
loadBuses();
setInterval(loadBuses, 10000);