<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="dbconnection.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Certificate Verification</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Montserrat:wght@400;600;700&display=swap');
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Montserrat',sans-serif; }
        body {
            min-height:100vh; background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);
            display:flex; justify-content:center; align-items:center; padding:20px;
        }
        .container {
            max-width:500px; background:rgba(255,255,255,0.1); backdrop-filter:blur(20px);
            border-radius:30px; padding:60px 40px; text-align:center;
            box-shadow:0 25px 50px rgba(0,0,0,0.3); border:1px solid rgba(255,255,255,0.2);
        }
        .valid { color:#28a745; font-size:2rem; margin-bottom:15px; }
        .invalid { color:#ff6b6b; font-size:2rem; margin-bottom:15px; }
        p { color:#e9e9ff; font-size:1.1rem; margin:10px 0; }
        strong { color:#fff; }
    </style>
</head>
<body>
<div class="container">
<%
    String studentParam = request.getParameter("student");
    String eventParam = request.getParameter("event");

    // Check if both parameters are present
    if (studentParam == null || eventParam == null || studentParam.isEmpty() || eventParam.isEmpty()) {
%>
        <h1 class="invalid">❌ Invalid Verification Link</h1>
        <p>Missing student or event information.</p>
<%
        return;
    }

    int studentId = 0;
    int eventId = 0;
    try {
        studentId = Integer.parseInt(studentParam);
        eventId = Integer.parseInt(eventParam);
    } catch (NumberFormatException e) {
%>
        <h1 class="invalid">❌ Invalid Verification Link</h1>
        <p>Invalid student or event ID format.</p>
<%
        return;
    }

    String studentName = null;
    String eventName = null;
    boolean valid = false;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        ps = con.prepareStatement(
            "SELECT s.name AS student_name, e.event_name " +
            "FROM attendance a " +
            "JOIN student s ON a.student_id = s.student_id " +
            "JOIN event e ON a.event_id = e.event_id " +
            "WHERE a.student_id = ? AND a.event_id = ?"
        );
        ps.setInt(1, studentId);
        ps.setInt(2, eventId);
        rs = ps.executeQuery();

        if (rs.next()) {
            studentName = rs.getString("student_name");
            eventName = rs.getString("event_name");
            valid = true;
        }
    } catch (SQLException e) {
        e.printStackTrace();
        // Fall through to show invalid message
    } finally {
        try { if (rs != null) rs.close(); } catch (SQLException e) { /* ignore */ }
        try { if (ps != null) ps.close(); } catch (SQLException e) { /* ignore */ }
    }

    if (valid) {
%>
        <h1 class="valid">✅ Valid Certificate</h1>
        <p>This certificate was issued to <strong><%= studentName %></strong> for the event <strong><%= eventName %></strong>.</p>
<%
    } else {
%>
        <h1 class="invalid">❌ Invalid Certificate</h1>
        <p>No matching attendance record found.</p>
<%
    }
%>
</div>
</body>
</html>