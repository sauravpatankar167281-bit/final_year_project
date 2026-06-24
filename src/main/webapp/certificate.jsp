<%@ page import="java.sql.*, java.util.Base64, java.text.SimpleDateFormat, java.util.Date" %>
<%@ page import="com.google.zxing.*, com.google.zxing.qrcode.*, com.google.zxing.common.*, com.google.zxing.client.j2se.*, java.io.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer studentId = (Integer) session.getAttribute("student_id");
    Integer adminId = (Integer) session.getAttribute("admin_id");
    boolean isAdmin = (adminId != null);
    String reqStudentId = request.getParameter("student_id");
    String eventIdParam = request.getParameter("event_id");
    if(eventIdParam == null || eventIdParam.isEmpty()) {
        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing event ID");
        return;
    }
    int eventId = Integer.parseInt(eventIdParam);
    int targetStudentId = 0;
    if(studentId != null) targetStudentId = studentId;
    else if(isAdmin && reqStudentId != null) targetStudentId = Integer.parseInt(reqStudentId);
    else {
        response.sendRedirect("studentLogin.jsp");
        return;
    }

    // Verify attendance
    PreparedStatement ps = con.prepareStatement(
        "SELECT s.name AS student_name, e.event_name, e.event_date " +
        "FROM attendance a JOIN student s ON a.student_id = s.student_id " +
        "JOIN event e ON a.event_id = e.event_id " +
        "WHERE a.student_id = ? AND a.event_id = ?"
    );
    ps.setInt(1, targetStudentId);
    ps.setInt(2, eventId);
    ResultSet rs = ps.executeQuery();
    if(!rs.next()) {
        response.sendError(HttpServletResponse.SC_FORBIDDEN, "Attendance not found");
        return;
    }
    String studentName = rs.getString("student_name");
    String eventName = rs.getString("event_name");
    Date eventDate = rs.getDate("event_date");
    rs.close();
    ps.close();

    // Safely format event date (handle null)
    String eventDateStr = (eventDate != null) ? eventDate.toString() : "Date not available";

    // Build verification URL
    String baseUrl = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + request.getContextPath() + "/";
    String verificationUrl = baseUrl + "verifyCertificate.jsp?student=" + targetStudentId + "&event=" + eventId;

    // Generate QR code (200x200 for better scanning)
    QRCodeWriter qrWriter = new QRCodeWriter();
    BitMatrix bitMatrix = qrWriter.encode(verificationUrl, BarcodeFormat.QR_CODE, 200, 200);
    ByteArrayOutputStream qrOut = new ByteArrayOutputStream();
    MatrixToImageWriter.writeToStream(bitMatrix, "PNG", qrOut);
    String qrBase64 = Base64.getEncoder().encodeToString(qrOut.toByteArray());

    // Format issue date
    String issueDate = new SimpleDateFormat("MMMM dd, yyyy").format(new java.util.Date());
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Certificate of Participation</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700&family=Great+Vibes&display=swap');

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            min-height: 100vh;
            background: linear-gradient(145deg, #f5f7fa 0%, #e8ecf2 100%);
            display: flex;
            justify-content: center;
            align-items: center;
            font-family: 'Montserrat', sans-serif;
            padding: 20px;
        }

        .certificate-wrapper {
            max-width: 950px;
            width: 100%;
            background: white;
            border-radius: 30px;
            padding: 50px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.2);
            border: 1px solid #d4af37;
            position: relative;
            overflow: hidden;
        }

        .certificate-wrapper::before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: radial-gradient(circle, rgba(212, 175, 55, 0.05) 0%, transparent 70%);
            animation: rotate 20s linear infinite;
            z-index: 0;
        }

        @keyframes rotate {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        .certificate-content {
            position: relative;
            z-index: 1;
            text-align: center;
        }

        h1 {
            font-size: 48px;
            font-weight: 700;
            color: #2c3e50;
            letter-spacing: 2px;
            text-transform: uppercase;
            border-bottom: 3px double #d4af37;
            display: inline-block;
            padding-bottom: 15px;
            margin-bottom: 30px;
        }

        .subtitle {
            font-size: 22px;
            color: #7f8c8d;
            margin-bottom: 20px;
            font-style: italic;
        }

        .name {
            font-family: 'Great Vibes', cursive;
            font-size: 58px;
            font-weight: 700;
            color: #b8860b;
            margin: 20px 0;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.1);
        }

        .desc {
            font-size: 22px;
            color: #34495e;
            margin: 15px 0;
        }

        .event-name {
            font-size: 42px;
            font-weight: 700;
            color: #1e3c72;
            margin: 20px 0;
            border-bottom: 2px dashed #d4af37;
            display: inline-block;
            padding-bottom: 10px;
        }

        .date {
            font-size: 22px;
            color: #555;
            margin: 30px 0 40px;
        }

        .footer {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            margin-top: 50px;
            border-top: 1px solid #ccc;
            padding-top: 30px;
        }

        .signature {
            text-align: center;
        }

        .signature p {
            font-family: 'Great Vibes', cursive;
            font-size: 24px;
            color: #2c3e50;
            margin-bottom: 5px;
        }

        .signature span {
            font-size: 14px;
            color: #7f8c8d;
        }

        .qr-section {
            text-align: center;
        }

        .qr-section img {
            width: 120px;
            height: 120px;
            border: 2px solid #d4af37;
            border-radius: 10px;
            padding: 5px;
            background: white;
        }

        .qr-section p {
            font-size: 12px;
            color: #777;
            margin-top: 5px;
        }

        .watermark {
            position: absolute;
            bottom: 20px;
            right: 40px;
            font-size: 100px;
            color: rgba(212, 175, 55, 0.1);
            font-weight: bold;
            transform: rotate(-15deg);
            pointer-events: none;
            z-index: 0;
        }

        /* Print button */
        .print-btn {
            display: inline-block;
            margin-top: 30px;
            padding: 12px 30px;
            background: linear-gradient(135deg, #5563de, #1f3c88);
            color: white;
            border: none;
            border-radius: 40px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: 0.3s;
            box-shadow: 0 4px 12px rgba(0,0,0,0.2);
        }

        .print-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(85,99,222,0.4);
        }

        /* Print styles */
        @media print {
            body {
                background: white;
                padding: 0;
            }
            .certificate-wrapper {
                box-shadow: none;
                border: 2px solid #d4af37;
                border-radius: 0;
                padding: 30px;
            }
            .print-btn {
                display: none;
            }
            .certificate-wrapper::before {
                display: none;
            }
        }

        @media (max-width: 768px) {
            .certificate-wrapper {
                padding: 25px;
            }
            h1 {
                font-size: 32px;
            }
            .name {
                font-size: 40px;
            }
            .event-name {
                font-size: 30px;
            }
            .footer {
                flex-direction: column;
                align-items: center;
                gap: 20px;
            }
            .qr-section img {
                width: 100px;
                height: 100px;
            }
        }
    </style>
</head>
<body>
<div class="certificate-wrapper">
    <div class="certificate-content">
        <h1>Certificate of Participation</h1>
        <div class="subtitle">proudly presented to</div>

        <div class="name"><%= studentName %></div>

        <div class="desc">for outstanding participation in</div>

        <div class="event-name"><%= eventName %></div>

        <div class="date">held on <strong><%= eventDateStr %></strong></div>

        <div class="footer">
            <div class="signature">
                <p>__________________</p>
                <span>Authorized Signature</span>
            </div>
            <div class="signature">
                <p>__________________</p>
                <span>Date: <%= issueDate %></span>
            </div>
            <div class="qr-section">
                <img src="data:image/png;base64,<%= qrBase64 %>" alt="Verification QR Code">
                <p>Scan to verify</p>
            </div>
        </div>

        <div class="watermark">EVENTHUB</div>

        <!-- Print / Save as PDF button -->
        <button class="print-btn" onclick="window.print()">🖨️ Print / Save as PDF</button>
    </div>
</div>
</body>
</html>