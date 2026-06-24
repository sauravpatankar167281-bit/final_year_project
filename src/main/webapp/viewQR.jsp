<%@ page import="java.sql.*, com.google.zxing.*, com.google.zxing.qrcode.*, com.google.zxing.common.*, com.google.zxing.client.j2se.*, java.io.*, java.util.Base64" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer studentId = (Integer) session.getAttribute("student_id");
    if(studentId == null) { response.sendRedirect("studentLogin.jsp"); return; }

    String regIdParam = request.getParameter("reg_id");
    if(regIdParam == null) { response.sendRedirect("myEvents.jsp?error=Invalid registration"); return; }

    int regId = 0;
    try {
        regId = Integer.parseInt(regIdParam);
    } catch (NumberFormatException e) {
        response.sendRedirect("myEvents.jsp?error=Invalid registration ID");
        return;
    }

    PreparedStatement ps = null;
    ResultSet rs = null;
    String token = null;
    String eventName = null;

    try {
        ps = con.prepareStatement(
            "SELECT qr_token, e.event_name FROM registration r " +
            "JOIN event e ON r.event_id = e.event_id " +
            "WHERE r.reg_id = ? AND r.student_id = ?"
        );
        ps.setInt(1, regId);
        ps.setInt(2, studentId);
        rs = ps.executeQuery();

        if(!rs.next()) {
            response.sendRedirect("myEvents.jsp?error=Registration not found");
            return;
        }
        token = rs.getString("qr_token");
        eventName = rs.getString("event_name");
    } catch (SQLException e) {
        e.printStackTrace();
        response.sendRedirect("myEvents.jsp?error=Database error");
        return;
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(ps != null) ps.close(); } catch(Exception e) {}
    }

    // Check if token is valid
    if(token == null || token.trim().isEmpty()) {
        response.sendRedirect("myEvents.jsp?error=QR code not available");
        return;
    }

    // Build dynamic base URL (fixes hardcoded localhost)
    String baseUrl = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort() + request.getContextPath() + "/";
    String qrContent = baseUrl + "markAttendance.jsp?token=" + token;

    // Generate QR code
    QRCodeWriter qrWriter = new QRCodeWriter();
    BitMatrix bitMatrix = qrWriter.encode(qrContent, BarcodeFormat.QR_CODE, 300, 300);
    ByteArrayOutputStream pngOut = new ByteArrayOutputStream();
    MatrixToImageWriter.writeToStream(bitMatrix, "PNG", pngOut);
    String qrBase64 = Base64.getEncoder().encodeToString(pngOut.toByteArray());
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Your QR Code</title>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Montserrat',sans-serif; }
        body {
            background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);
            display:flex; justify-content:center; align-items:center; min-height:100vh;
            padding:20px;
        }
        .card {
            max-width:500px; width:100%;
            background:rgba(255,255,255,0.1); backdrop-filter:blur(20px);
            border-radius:30px; padding:40px; text-align:center;
            box-shadow:0 25px 50px rgba(0,0,0,0.3); border:1px solid rgba(255,255,255,0.2);
        }
        h2 { color:white; font-size:2rem; margin-bottom:10px; }
        .event-name { color:#ffd700; font-size:1.5rem; margin:10px 0 20px; }
        img { max-width:100%; border:2px solid white; border-radius:15px; margin:20px 0; }
        p { color:#e9e9ff; margin-bottom:20px; }
        .btn {
            display:inline-block; padding:12px 30px; border-radius:40px; text-decoration:none;
            background:linear-gradient(135deg,#667eea,#764ba2); color:white; font-weight:600;
            transition:0.3s;
        }
        .btn:hover { transform:translateY(-3px); box-shadow:0 8px 20px rgba(0,0,0,0.3); }
        @media (max-width:480px) {
            .card { padding:25px; }
            h2 { font-size:1.6rem; }
        }
    </style>
</head>
<body>
<div class="card">
    <h2>🎫 Entry QR Code</h2>
    <div class="event-name"><%= eventName %></div>
    <img src="data:image/png;base64,<%= qrBase64 %>" alt="QR Code">
    <p>Show this code at the event entrance.</p>
    <a href="myEvents.jsp" class="btn">Back to My Events</a>
</div>
</body>
</html>