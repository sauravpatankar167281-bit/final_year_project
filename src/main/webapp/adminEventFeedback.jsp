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
    int eventId = 0;
    if(eventIdParam != null && !eventIdParam.isEmpty()) {
        eventId = Integer.parseInt(eventIdParam);
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Event Feedback | Admin</title>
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
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 50px;
            padding: 15px 30px;
            margin-bottom: 30px;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        .navbar a {
            color: white;
            text-decoration: none;
            margin-left: 20px;
            font-weight: 600;
        }
        .navbar a:hover {
            text-decoration: underline;
        }
        h1 {
            text-align: center;
            margin-bottom: 30px;
            font-size: 36px;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.2);
        }
        .selector {
            text-align: center;
            margin-bottom: 30px;
        }
        select, button {
            padding: 12px 20px;
            border-radius: 12px;
            border: none;
            font-size: 16px;
        }
        select {
            background: rgba(255, 255, 255, 0.1);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.2);
            min-width: 300px;
        }
        button {
            background: linear-gradient(135deg, #5563de, #1f3c88);
            color: white;
            cursor: pointer;
            transition: 0.3s;
        }
        button:hover {
            transform: translateY(-2px);
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: rgba(255, 255, 255, 0.05);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            overflow: hidden;
            margin-top: 20px;
        }
        th {
            background: rgba(85, 99, 222, 0.3);
            padding: 15px;
            text-align: left;
        }
        td {
            padding: 12px 15px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }
        tr:hover {
            background: rgba(255, 255, 255, 0.1);
        }
        .no-data {
            text-align: center;
            padding: 40px;
            color: rgba(255, 255, 255, 0.5);
        }
        .back-link {
            display: inline-block;
            margin-bottom: 20px;
            color: white;
            text-decoration: none;
            padding: 8px 16px;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 30px;
        }
        .back-link:hover {
            background: rgba(255, 255, 255, 0.2);
        }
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
        <a href="adminEventFeedback.jsp">Feedback</a>
        <a href="logout.jsp">Logout</a>
    </div>
</div>

<h1>📝 Event Feedback</h1>

<a href="adminDashboard.jsp" class="back-link">← Back to Dashboard</a>

<form method="get" class="selector">
    <select name="event_id" required>
        <option value="">-- Select Event --</option>
        <%
            Statement st = null;
            ResultSet rs1 = null; // renamed to avoid conflict
            try {
                st = con.createStatement();
                rs1 = st.executeQuery("SELECT event_id, event_name FROM event ORDER BY event_date DESC");
                while(rs1.next()) {
                    int eid = rs1.getInt("event_id");
                    String ename = rs1.getString("event_name");
        %>
        <option value="<%= eid %>" <%= (eid == eventId) ? "selected" : "" %>><%= ename %></option>
        <%
                }
            } catch(Exception e) {
                e.printStackTrace();
            } finally {
                try { if(rs1 != null) rs1.close(); } catch(Exception e) {}
                try { if(st != null) st.close(); } catch(Exception e) {}
            }
        %>
    </select>
    <button type="submit">View Feedback</button>
</form>

<%
    if(eventId > 0) {
        PreparedStatement ps = null;
        ResultSet rs2 = null; // different name
        try {
            ps = con.prepareStatement(
                "SELECT s.name, s.email, f.rating, f.comments, f.submitted_at " +
                "FROM feedback f JOIN student s ON f.student_id = s.student_id WHERE f.event_id=? ORDER BY f.submitted_at DESC"
            );
            ps.setInt(1, eventId);
            rs2 = ps.executeQuery();
            boolean hasData = false;
%>
<table>
    <thead>
        <tr>
            <th>Student</th>
            <th>Email</th>
            <th>Rating</th>
            <th>Comments</th>
            <th>Date</th>
        </tr>
    </thead>
    <tbody>
    <% while(rs2.next()) { 
        hasData = true;
    %>
        <tr>
            <td><%= rs2.getString("name") %></td>
            <td><%= rs2.getString("email") %></td>
            <td><%= rs2.getInt("rating") %> ⭐</td>
            <td><%= rs2.getString("comments") != null ? rs2.getString("comments") : "-" %></td>
            <td><%= rs2.getTimestamp("submitted_at") %></td>
        </tr>
    <% } %>
    </tbody>
</table>
<%
            if(!hasData) {
                out.println("<p class='no-data'>No feedback yet for this event.</p>");
            }
        } catch(Exception e) {
            e.printStackTrace();
        } finally {
            try { if(rs2 != null) rs2.close(); } catch(Exception e) {}
            try { if(ps != null) ps.close(); } catch(Exception e) {}
        }
    } else if(eventIdParam != null && eventIdParam.isEmpty()) {
        out.println("<p class='no-data'>Please select an event.</p>");
    }
%>
</body>
</html>