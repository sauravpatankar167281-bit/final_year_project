<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.google.zxing.qrcode.QRCodeWriter" %>
<%@ page import="com.google.zxing.common.BitMatrix" %>
<%@ page import="com.google.zxing.BarcodeFormat" %>
<%@ page import="com.google.zxing.client.j2se.MatrixToImageWriter" %>
<%@ page import="java.io.ByteArrayOutputStream" %>
<%@ page import="java.util.Base64" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) { response.sendRedirect("adminLogin.jsp"); return; }

    String eventIdParam = request.getParameter("event_id");
    int eventId = 0;
    String eventName = "";
    if(eventIdParam != null && !eventIdParam.trim().isEmpty()) eventId = Integer.parseInt(eventIdParam);
    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>View Registrations | Admin</title>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Montserrat',sans-serif; }
        body { background:linear-gradient(135deg,#1f1c4b,#2b2a6e); color:white; padding:20px; }
        .navbar {
            display:flex; justify-content:space-between; align-items:center;
            background:rgba(255,255,255,0.1); backdrop-filter:blur(10px); border-radius:50px;
            padding:15px 30px; margin-bottom:30px; border:1px solid rgba(255,255,255,0.2);
        }
        .navbar a { color:white; text-decoration:none; margin-left:20px; font-weight:600; }
        .navbar a:hover { text-decoration:underline; }
        h1 { text-align:center; margin-bottom:30px; font-size:36px; }
        .selector { text-align:center; margin-bottom:30px; }
        select, button {
            padding:12px 20px; border-radius:12px; border:none; font-size:16px;
        }
        select { background:rgba(255,255,255,0.1); color:white; border:1px solid rgba(255,255,255,0.2); }
        button {
            background:linear-gradient(135deg,#5563de,#1f3c88); color:white; cursor:pointer; transition:0.3s;
        }
        button:hover { transform:translateY(-2px); }
        table {
            width:100%; border-collapse:collapse; background:rgba(255,255,255,0.05);
            backdrop-filter:blur(10px); border-radius:20px; overflow:hidden; margin-top:20px;
        }
        th { background:rgba(85,99,222,0.3); padding:15px; text-align:left; }
        td { padding:12px 15px; border-bottom:1px solid rgba(255,255,255,0.1); }
        tr:hover { background:rgba(255,255,255,0.1); }
        .btn {
            padding:6px 12px; border-radius:6px; text-decoration:none; color:white;
            background:#dc3545; font-size:13px; transition:0.3s;
        }
        .btn:hover { background:#c82333; transform:translateY(-2px); }
        .message {
            padding:12px; border-radius:8px; margin:20px auto; max-width:800px; text-align:center;
        }
        .success { background:rgba(40,167,69,0.2); border:1px solid #28a745; color:#98ff98; }
        .error { background:rgba(220,53,69,0.2); border:1px solid #dc3545; color:#ff9999; }
    </style>
</head>
<body>
<div class="navbar">
    <span>Admin: <%= session.getAttribute("admin_username") %></span>
    <div>
        <a href="adminDashboard.jsp">Dashboard</a>
        <a href="adminViewEvents.jsp">Manage Events</a>
        <a href="addEvent.jsp">Add Event</a>
        <a href="viewRegistrations.jsp">Registrations</a>
        <a href="logout.jsp">Logout</a>
    </div>
</div>
<h1>Event Registrations</h1>
<% if(msg != null) { %><div class="message success"><%= msg %></div><% } %>
<% if(error != null) { %><div class="message error"><%= error %></div><% } %>
<form method="get" action="viewRegistrations.jsp" class="selector">
    <select name="event_id" required>
        <option value="">-- Select Event --</option>
        <%
            Statement st = con.createStatement();
            ResultSet rs = st.executeQuery("SELECT event_id, event_name FROM event ORDER BY event_date DESC");
            while(rs.next()) {
                int eid = rs.getInt("event_id");
                String ename = rs.getString("event_name");
        %>
        <option value="<%= eid %>" <%= (eid == eventId) ? "selected" : "" %>><%= ename %></option>
        <%
            }
            rs.close(); st.close();
        %>
    </select>
    <button type="submit">View</button>
</form>
<% if(eventId > 0) {
    PreparedStatement ps = con.prepareStatement("SELECT event_name FROM event WHERE event_id=?");
    ps.setInt(1, eventId);
    rs = ps.executeQuery();
    if(rs.next()) eventName = rs.getString("event_name");
    rs.close(); ps.close();
%>
    <h2>Registrations for: <%= eventName %></h2>
    <table>
        <thead><tr><th>Reg ID</th><th>Student ID</th><th>Student Name</th><th>Email</th><th>Action</th></tr></thead>
        <tbody>
        <%
            ps = con.prepareStatement("SELECT r.reg_id, s.student_id, s.name, s.email FROM registration r JOIN student s ON r.student_id = s.student_id WHERE r.event_id=?");
            ps.setInt(1, eventId);
            rs = ps.executeQuery();
            boolean hasRows = false;
            while(rs.next()) {
                hasRows = true;
        %>
            <tr>
                <td><%= rs.getInt("reg_id") %></td>
                <td><%= rs.getInt("student_id") %></td>
                <td><%= rs.getString("name") %></td>
                <td><%= rs.getString("email") %></td>
                <td><a href="deleteRegistration.jsp?student_id=<%= rs.getInt("student_id") %>&event_id=<%= eventId %>" class="btn" onclick="return confirm('Remove this registration?')">Remove</a></td>
            </tr>
        <%
            }
            if(!hasRows) out.println("<tr><td colspan='5' style='text-align:center; padding:30px;'>No registrations found</td></tr>");
            rs.close(); ps.close();
        %>
        </tbody>
    </table>
<% } %>
</body>
</html>