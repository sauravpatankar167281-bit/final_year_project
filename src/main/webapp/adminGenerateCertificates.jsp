<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    String eventIdParam = request.getParameter("event_id");
    if(eventIdParam == null || eventIdParam.isEmpty()) {
        response.sendRedirect("adminViewEvents.jsp");
        return;
    }
    int eventId = Integer.parseInt(eventIdParam);

    // Get event name
    String eventName = "";
    PreparedStatement ps = con.prepareStatement("SELECT event_name FROM event WHERE event_id=?");
    ps.setInt(1, eventId);
    ResultSet rs = ps.executeQuery();
    if(rs.next()) eventName = rs.getString("event_name");
    rs.close(); ps.close();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Generate Certificates - <%= eventName %></title>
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
        h1 { text-align:center; margin-bottom:20px; font-size:36px; }
        h2 { text-align:center; margin-bottom:30px; color:#ffd700; }
        .container {
            max-width:1200px; margin:0 auto; background:rgba(255,255,255,0.05);
            backdrop-filter:blur(10px); border-radius:20px; padding:30px;
        }
        .back-link {
            display:inline-block; margin-bottom:20px; color:white; text-decoration:none;
            padding:8px 16px; background:rgba(255,255,255,0.1); border-radius:30px;
        }
        .back-link:hover { background:rgba(255,255,255,0.2); }
        table {
            width:100%; border-collapse:collapse; background:rgba(255,255,255,0.02);
            border-radius:10px; overflow:hidden;
        }
        th {
            background:rgba(85,99,222,0.3); padding:15px; text-align:left;
            font-weight:600;
        }
        td { padding:12px 15px; border-bottom:1px solid rgba(255,255,255,0.1); }
        tr:hover { background:rgba(255,255,255,0.05); }
        .btn {
            display:inline-block; padding:8px 16px; border-radius:20px; text-decoration:none;
            font-size:13px; font-weight:600; transition:0.3s; color:white; border:none;
        }
        .btn-cert { background:#28a745; }
        .btn-cert:hover { background:#218838; transform:translateY(-2px); }
        .no-data { text-align:center; padding:40px; color:rgba(255,255,255,0.5); }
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
        <a href="scanAttendance.jsp">Scan QR</a>
        <a href="logout.jsp">Logout</a>
    </div>
</div>

<div class="container">
    <a href="adminViewEvents.jsp" class="back-link">← Back to Events</a>
    <h1>Generate Certificates</h1>
    <h2><%= eventName %></h2>

    <table>
        <thead>
            <tr>
                <th>Student ID</th>
                <th>Name</th>
                <th>Email</th>
                <th>Attended On</th>
                <th>Action</th>
            </tr>
        </thead>
        <tbody>
        <%
            ps = con.prepareStatement(
                "SELECT s.student_id, s.name, s.email, a.checked_in_at " +
                "FROM attendance a JOIN student s ON a.student_id = s.student_id " +
                "WHERE a.event_id = ? ORDER BY s.name"
            );
            ps.setInt(1, eventId);
            rs = ps.executeQuery();
            boolean hasAttendees = false;
            while(rs.next()) {
                hasAttendees = true;
                int sid = rs.getInt("student_id");
                String sname = rs.getString("name");
                String email = rs.getString("email");
                Timestamp attendedAt = rs.getTimestamp("checked_in_at");
        %>
            <tr>
                <td><%= sid %></td>
                <td><%= sname %></td>
                <td><%= email %></td>
                <td><%= attendedAt != null ? attendedAt.toString() : "-" %></td>
                <td>
                    <a href="certificate.jsp?student_id=<%= sid %>&event_id=<%= eventId %>" class="btn btn-cert" target="_blank">Download Certificate</a>
                </td>
            </tr>
        <%
            }
            rs.close(); ps.close();
            if(!hasAttendees) {
                out.println("<tr><td colspan='5' class='no-data'>No attendees recorded for this event.</td></tr>");
            }
        %>
        </tbody>
    </table>
</div>
</body>
</html>