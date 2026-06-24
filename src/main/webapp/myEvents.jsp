<%@ page import="java.sql.*, java.text.SimpleDateFormat, java.util.Date" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer studentId = (Integer) session.getAttribute("student_id");
    if(studentId == null) {
        response.sendRedirect("studentLogin.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Registered Events</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;500;600;700&display=swap');

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Montserrat', sans-serif;
        }

        body {
            min-height: 100vh;
            background: linear-gradient(145deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
            color: #fff;
            padding: 20px;
        }

        .navbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(15px);
            -webkit-backdrop-filter: blur(15px);
            border-radius: 50px;
            padding: 15px 35px;
            margin-bottom: 40px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
        }

        .navbar span {
            font-size: 1.2rem;
            font-weight: 500;
            color: #fff;
            text-shadow: 0 2px 4px rgba(0,0,0,0.3);
        }

        .navbar a {
            color: #fff;
            text-decoration: none;
            margin-left: 25px;
            font-weight: 600;
            padding: 8px 18px;
            border-radius: 30px;
            transition: all 0.3s ease;
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.1);
        }

        .navbar a:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: translateY(-2px);
            border-color: rgba(255, 255, 255, 0.4);
            box-shadow: 0 8px 20px rgba(0,0,0,0.3);
        }

        h1 {
            text-align: center;
            margin-bottom: 40px;
            font-size: 2.8rem;
            font-weight: 700;
            text-shadow: 0 4px 15px rgba(0,0,0,0.5);
            letter-spacing: 1px;
            position: relative;
        }

        h1:after {
            content: '';
            display: block;
            width: 100px;
            height: 4px;
            background: linear-gradient(90deg, #ffd700, #ffa500);
            margin: 15px auto 0;
            border-radius: 2px;
        }

        .events-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
            gap: 30px;
            max-width: 1400px;
            margin: 0 auto;
            padding: 10px;
        }

        .event-card {
            background: rgba(255, 255, 255, 0.08);
            backdrop-filter: blur(15px);
            -webkit-backdrop-filter: blur(15px);
            border-radius: 28px;
            padding: 28px;
            border: 1px solid rgba(255, 255, 255, 0.15);
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.5);
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }

        .event-card:hover {
            transform: translateY(-12px) scale(1.02);
            background: rgba(255, 255, 255, 0.15);
            border-color: rgba(255, 215, 0, 0.4);
            box-shadow: 0 25px 50px rgba(0, 0, 0, 0.6);
        }

        .event-card h3 {
            font-size: 1.8rem;
            margin-bottom: 15px;
            color: #ffd966;
            text-shadow: 0 2px 10px rgba(255, 215, 0, 0.4);
            border-bottom: 1px solid rgba(255, 255, 255, 0.2);
            padding-bottom: 12px;
        }

        .event-card p {
            margin: 10px 0;
            color: #e0e0ff;
            font-size: 0.95rem;
            line-height: 1.6;
        }

        .event-card strong {
            color: #fff;
            font-weight: 600;
        }

        .status {
            display: inline-block;
            padding: 6px 14px;
            border-radius: 30px;
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.2);
        }

        .status-PENDING {
            background: rgba(255, 193, 7, 0.25);
            color: #ffc107;
            border: 1px solid #ffc107;
        }

        .status-ACTIVE {
            background: rgba(40, 167, 69, 0.25);
            color: #28a745;
            border: 1px solid #28a745;
        }

        .status-CANCELLED {
            background: rgba(220, 53, 69, 0.25);
            color: #dc3545;
            border: 1px solid #dc3545;
        }

        .btn {
            display: inline-block;
            padding: 10px 20px;
            border-radius: 40px;
            text-decoration: none;
            font-size: 0.9rem;
            font-weight: 600;
            transition: all 0.3s ease;
            margin: 8px 8px 0 0;
            border: none;
            cursor: pointer;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
        }

        .btn-view {
            background: #17a2b8;
            color: white;
        }

        .btn-view:hover {
            background: #138496;
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(23, 162, 184, 0.4);
        }

        .btn-cancel {
            background: #dc3545;
            color: white;
        }

        .btn-cancel:hover {
            background: #c82333;
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(220, 53, 69, 0.4);
        }

        .btn-cert {
            background: linear-gradient(135deg, #28a745, #1e7e34);
            color: white;
        }

        .btn-cert:hover {
            background: linear-gradient(135deg, #218838, #1c7430);
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(40, 167, 69, 0.4);
        }

        .btn-feedback {
            background: #ffc107;
            color: #333;
        }

        .btn-feedback:hover {
            background: #e0a800;
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(255, 193, 7, 0.4);
        }

        .message {
            background: rgba(40, 167, 69, 0.2);
            border: 1px solid #28a745;
            color: #d4ffd4;
            padding: 15px 20px;
            border-radius: 12px;
            margin: 20px auto;
            max-width: 800px;
            text-align: center;
            backdrop-filter: blur(8px);
            font-weight: 500;
            animation: slideDown 0.5s ease;
        }

        .error {
            background: rgba(220, 53, 69, 0.2);
            border: 1px solid #dc3545;
            color: #ffb3b3;
        }

        @keyframes slideDown {
            from { opacity: 0; transform: translateY(-20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        @media (max-width: 768px) {
            .navbar {
                flex-direction: column;
                gap: 10px;
                padding: 15px;
            }
            .navbar a {
                margin: 0 5px;
                padding: 6px 12px;
            }
            h1 { font-size: 2rem; }
            .events-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<div class="navbar">
    <span>Welcome, <%= session.getAttribute("student_name") %></span>
    <div><a href="studentViewEvents.jsp">Available Events</a><a href="logout.jsp">Logout</a></div>
</div>
<h1>📋 My Registered Events</h1>
<% if(request.getParameter("msg") != null) { %><div class="message"><%= request.getParameter("msg") %></div><% } %>
<% if(request.getParameter("error") != null) { %><div class="message error"><%= request.getParameter("error") %></div><% } %>
<div class="events-grid">
<%
    PreparedStatement ps = null;
    ResultSet rs = null;
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    Date today = new Date();
    try {
        String query = "SELECT e.event_id, e.event_name, e.event_desc, e.event_date, e.venue, e.status, r.reg_id " +
                       "FROM event e " +
                       "JOIN registration r ON e.event_id = r.event_id " +
                       "WHERE r.student_id = ? " +
                       "ORDER BY e.event_date";
        ps = con.prepareStatement(query);
        ps.setInt(1, studentId);
        rs = ps.executeQuery();
        boolean hasEvents = false;
        while(rs.next()) {
            hasEvents = true;
            int eid = rs.getInt("event_id");
            int regId = rs.getInt("reg_id");
            String name = rs.getString("event_name");
            String desc = rs.getString("event_desc");
            String dateStr = rs.getString("event_date");
            String venue = rs.getString("venue");
            String status = rs.getString("status");

            // Check if student attended and event date is past
            boolean attended = false;
            boolean pastEvent = false;
            PreparedStatement attPs = con.prepareStatement("SELECT * FROM attendance WHERE student_id=? AND event_id=?");
            attPs.setInt(1, studentId);
            attPs.setInt(2, eid);
            ResultSet attRs = attPs.executeQuery();
            attended = attRs.next();
            attRs.close();
            attPs.close();

            try {
                Date eventDate = sdf.parse(dateStr);
                pastEvent = !eventDate.after(today);
            } catch(Exception e) { pastEvent = false; }

            // Check if already gave feedback
            boolean hasFeedback = false;
            PreparedStatement fbPs = con.prepareStatement("SELECT feedback_id FROM feedback WHERE student_id=? AND event_id=?");
            fbPs.setInt(1, studentId);
            fbPs.setInt(2, eid);
            ResultSet fbRs = fbPs.executeQuery();
            hasFeedback = fbRs.next();
            fbRs.close();
            fbPs.close();
%>
    <div class="event-card">
        <h3><%= name %></h3>
        <p><%= desc != null ? desc : "" %></p>
        <p><strong>Date:</strong> <%= dateStr %></p>
        <p><strong>Venue:</strong> <%= venue %></p>
        <p><strong>Status:</strong> <span class="status status-<%= status %>"><%= status %></span></p>

        <% if(attended && pastEvent) { %>
            <a href="certificate.jsp?event_id=<%= eid %>" class="btn btn-cert">🎓 Certificate</a>
        <% } %>

        <% if(attended && pastEvent && !hasFeedback) { %>
            <a href="submitFeedback.jsp?event_id=<%= eid %>" class="btn btn-feedback">⭐ Rate Event</a>
        <% } %>

        <a href="viewQR.jsp?reg_id=<%= regId %>" class="btn btn-view">Show QR</a>
        <a href="cancelRegistration.jsp?event_id=<%= eid %>" class="btn btn-cancel" onclick="return confirm('Cancel registration?')">Cancel</a>
    </div>
<%
        }
        if(!hasEvents) {
            out.println("<p style='grid-column:1/-1; text-align:center; padding:50px;'>You have not registered for any events.</p>");
        }
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(ps != null) ps.close(); } catch(Exception e) {}
    }
%>
</div>
</body>
</html>