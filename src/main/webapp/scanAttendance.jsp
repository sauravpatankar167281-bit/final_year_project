<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Scan QR Attendance</title>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700&display=swap" rel="stylesheet">
    <script src="https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js"></script>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Montserrat', sans-serif;
        }

        body {
            background: linear-gradient(135deg, #1f1c4b, #2b2a6e);
            color: white;
            padding: 20px;
        }

        .navbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: rgba(255, 255, 255, 0.08);
            backdrop-filter: blur(15px);
            border-radius: 50px;
            padding: 12px 30px;
            margin-bottom: 40px;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }

        .navbar .admin-info {
            font-size: 1.1rem;
            font-weight: 500;
        }

        .navbar .nav-links {
            display: flex;
            gap: 5px;
            flex-wrap: wrap;
        }

        .navbar .nav-links a {
            color: #fff;
            text-decoration: none;
            padding: 8px 18px;
            border-radius: 40px;
            font-weight: 500;
            font-size: 0.95rem;
            transition: all 0.3s ease;
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.15);
        }

        .navbar .nav-links a:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: translateY(-2px);
        }

        .container {
            max-width: 800px;
            margin: 0 auto;
            background: rgba(255, 255, 255, 0.05);
            backdrop-filter: blur(10px);
            border-radius: 30px;
            padding: 30px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            text-align: center;
        }

        h1 {
            font-size: 2rem;
            margin-bottom: 10px;
        }

        .subtitle {
            color: #e9e9ff;
            margin-bottom: 20px;
        }

        #reader {
            width: 100%;
            max-width: 500px;
            margin: 20px auto;
        }

        .result {
            margin: 20px auto;
            padding: 15px;
            border-radius: 12px;
            text-align: center;
            font-weight: 600;
            max-width: 500px;
        }

        .result.success {
            background: rgba(40, 167, 69, 0.2);
            border: 1px solid #28a745;
            color: #98ff98;
        }

        .result.error {
            background: rgba(220, 53, 69, 0.2);
            border: 1px solid #dc3545;
            color: #ffb3b3;
        }

        .manual-test {
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid rgba(255,255,255,0.2);
            text-align: left;
        }

        .manual-test input, .manual-test button {
            padding: 8px 16px;
            border-radius: 30px;
            border: none;
            margin: 5px;
        }

        .manual-test input {
            background: rgba(255,255,255,0.1);
            color: white;
            border: 1px solid rgba(255,255,255,0.2);
            width: 300px;
        }

        .manual-test button {
            background: linear-gradient(135deg, #5563de, #1f3c88);
            color: white;
            cursor: pointer;
        }
    </style>
</head>
<body>
<div class="navbar">
    <div class="admin-info">👑 Admin: <%= session.getAttribute("admin_username") %></div>
    <div class="nav-links">
        <a href="adminDashboard.jsp">Dashboard</a>
        <a href="adminViewEvents.jsp">Manage Events</a>
        <a href="addEvent.jsp">Add Event</a>
        <a href="viewRegistrations.jsp">Registrations</a>
        <a href="manageCategories.jsp">Categories</a>
        <a href="scanAttendance.jsp">Scan QR</a>
        <a href="attendanceReport.jsp">Attendance Report</a>
        <a href="adminEventFeedback.jsp">Feedback</a>
        <a href="logout.jsp">Logout</a>
    </div>
</div>

<div class="container">
    <h1>📷 Scan Student QR Code</h1>
    <div class="subtitle">Use your camera or upload a QR code image</div>

    <!-- This div will host the scanner UI provided by the library -->
    <div id="reader"></div>

    <div id="result" class="result"></div>

    <!-- Manual token entry for testing -->
    <div class="manual-test">
        <p><strong>Manual test:</strong> Enter token directly</p>
        <input type="text" id="testToken" placeholder="Enter token from QR code">
        <button onclick="testToken()">Test Token</button>
    </div>
</div>

<script>
    let html5QrCode = null;

    function showMessage(text, isSuccess) {
        const resultDiv = document.getElementById('result');
        resultDiv.style.display = 'block';
        resultDiv.innerHTML = text;
        resultDiv.className = 'result ' + (isSuccess ? 'success' : 'error');
    }

    function processToken(token) {
        showMessage('⏳ Verifying...', true);
        fetch('markAttendance.jsp', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: 'token=' + encodeURIComponent(token)
        })
        .then(response => response.text())
        .then(data => {
            const isSuccess = data.startsWith('✅');
            showMessage(data, isSuccess);
        })
        .catch(error => {
            showMessage('❌ Server error: ' + error, false);
        });
    }

    function onScanSuccess(decodedText) {
        // Extract token from URL (assuming QR code contains full URL with token parameter)
        try {
            const url = new URL(decodedText);
            const token = url.searchParams.get('token');
            if (token) {
                processToken(token);
            } else {
                showMessage('❌ QR code does not contain a valid token.', false);
            }
        } catch (e) {
            // If it's not a URL, maybe it's just the token itself (old style)
            processToken(decodedText);
        }
    }

    function onScanError(error) {
        // Ignore continuous scanning errors
    }

    // Initialize the scanner
    html5QrCode = new Html5Qrcode("reader");
    const config = { fps: 10, qrbox: { width: 250, height: 250 } };
    html5QrCode.start({ facingMode: "environment" }, config, onScanSuccess, onScanError)
        .catch(err => {
            console.error("Camera start error:", err);
            showMessage('⚠️ Camera not accessible. Use the "Choose File" button below the camera view.', false);
        });

    // Manual test function
    function testToken() {
        const token = document.getElementById('testToken').value.trim();
        if (!token) {
            showMessage('Please enter a token.', false);
            return;
        }
        processToken(token);
    }
</script>
</body>
</html>