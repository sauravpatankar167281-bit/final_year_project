<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) { response.sendRedirect("adminLogin.jsp"); return; }
    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Events | Admin</title>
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

        /* Modern glassmorphism navbar (same as admin dashboard) */
        .navbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: rgba(255, 255, 255, 0.08);
            backdrop-filter: blur(15px);
            -webkit-backdrop-filter: blur(15px);
            border-radius: 50px;
            padding: 12px 30px;
            margin-bottom: 40px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.2);
        }

        .navbar .admin-info {
            font-size: 1.1rem;
            font-weight: 500;
            color: #fff;
            text-shadow: 0 2px 4px rgba(0,0,0,0.2);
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
            border-color: rgba(255, 255, 255, 0.4);
            box-shadow: 0 8px 20px rgba(0,0,0,0.2);
        }

        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            flex-wrap: wrap;
            gap: 15px;
        }

        h1 {
            font-size: 2rem;
            font-weight: 700;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.2);
            position: relative;
        }

        h1:after {
            content: '';
            display: block;
            width: 80px;
            height: 3px;
            background: linear-gradient(90deg, #ffd700, #ffa500);
            margin-top: 8px;
            border-radius: 2px;
        }

        .add-btn {
            padding: 10px 24px;
            background: linear-gradient(135deg, #5563de, #1f3c88);
            color: white;
            text-decoration: none;
            border-radius: 40px;
            font-weight: 600;
            transition: all 0.3s;
            box-shadow: 0 4px 12px rgba(0,0,0,0.2);
        }

        .add-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 20px rgba(85,99,222,0.4);
        }

        .message {
            padding: 12px;
            border-radius: 8px;
            margin: 20px auto;
            max-width: 800px;
            text-align: center;
            backdrop-filter: blur(8px);
            font-weight: 500;
        }

        .success {
            background: rgba(40, 167, 69, 0.2);
            border: 1px solid #28a745;
            color: #98ff98;
        }

        .error {
            background: rgba(220, 53, 69, 0.2);
            border: 1px solid #dc3545;
            color: #ff9999;
        }

        .events-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
            gap: 30px;
            max-width: 1400px;
            margin: 0 auto;
        }

        .event-card {
            background: rgba(255, 255, 255, 0.08);
            backdrop-filter: blur(15px);
            border-radius: 28px;
            padding: 25px;
            border: 1px solid rgba(255, 255, 255, 0.15);
            transition: all 0.3s ease;
        }

        .event-card:hover {
            transform: translateY(-5px);
            background: rgba(255, 255, 255, 0.12);
            border-color: #ffd966;
        }

        .event-card h3 {
            font-size: 1.6rem;
            margin-bottom: 12px;
            color: #ffd966;
            border-bottom: 1px solid rgba(255, 255, 255, 0.2);
            padding-bottom: 8px;
        }

        .event-card p {
            margin: 8px 0;
            color: #e9e9ff;
            font-size: 0.9rem;
            line-height: 1.5;
        }

        .status {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 30px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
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

        .rating {
            margin: 12px 0;
            font-size: 1rem;
            color: #ffd700;
        }

        .rating span {
            color: #e9e9ff;
            font-size: 0.85rem;
            margin-left: 5px;
        }

        .action-buttons {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 15px;
        }

        .btn {
            padding: 8px 16px;
            border-radius: 30px;
            text-decoration: none;
            font-size: 0.8rem;
            font-weight: 600;
            transition: all 0.3s;
            color: white;
            border: none;
            cursor: pointer;
        }

        .btn-activate {
            background: #28a745;
        }

        .btn-activate:hover {
            background: #218838;
            transform: translateY(-2px);
        }

        .btn-cancel {
            background: #dc3545;
        }

        .btn-cancel:hover {
            background: #c82333;
            transform: translateY(-2px);
        }

        .btn-view {
            background: #17a2b8;
        }

        .btn-view:hover {
            background: #138496;
            transform: translateY(-2px);
        }

        .btn-cert {
            background: #ffc107;
            color: #333;
        }

        .btn-cert:hover {
            background: #e0a800;
            transform: translateY(-2px);
        }

        @media (max-width: 768px) {
            .navbar {
                flex-direction: column;
                gap: 10px;
                padding: 15px;
            }
            .navbar .nav-links {
                justify-content: center;
            }
            .navbar .nav-links a {
                padding: 6px 12px;
                font-size: 0.85rem;
            }
            .header {
                flex-direction: column;
                text-align: center;
            }
            h1:after {
                margin-left: auto;
                margin-right: auto;
            }
        }
    </style>
</head>
<body>
<div class="navbar">
    <div class="admin-info"><%= session.getAttribute("admin_username") %></div>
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

<div class="header">
    <h1>Manage Events</h1>
    <a href="addEvent.jsp" class="add-btn">+ Add New Event</a>
</div>

<% if(msg != null) { %><div class="message success"><%= msg %></div><% } %>
<% if(error != null) { %><div class="message error"><%= error %></div><% } %>

<div class="events-grid">
<%
    Statement st = null;
    ResultSet rs = null;
    try {
        st = con.createStatement();
        rs = st.executeQuery("SELECT * FROM event ORDER BY event_date DESC");
        boolean hasEvents = false;
        while(rs.next()) {
            hasEvents = true;
            int eid = rs.getInt("event_id");
            String name = rs.getString("event_name");
            String desc = rs.getString("event_desc");
            String date = rs.getString("event_date");
            String venue = rs.getString("venue");
            String status = rs.getString("status");

            double avgRating = 0;
            int reviewCount = 0;
            PreparedStatement ratingPs = con.prepareStatement("SELECT AVG(rating) as avg, COUNT(*) as cnt FROM feedback WHERE event_id=?");
            ratingPs.setInt(1, eid);
            ResultSet ratingRs = ratingPs.executeQuery();
            if(ratingRs.next()) {
                avgRating = ratingRs.getDouble("avg");
                reviewCount = ratingRs.getInt("cnt");
            }
            ratingRs.close();
            ratingPs.close();
%>
    <div class="event-card">
        <h3><%= name %></h3>
        <p><%= desc != null ? desc : "No description" %></p>
        <p><strong>Date:</strong> <%= date %></p>
        <p><strong>Venue:</strong> <%= venue %></p>
        <p><strong>Status:</strong> <span class="status status-<%= status %>"><%= status %></span></p>
        <div class="rating">
            ⭐ <%= (avgRating > 0) ? String.format("%.1f", avgRating) : "No ratings yet" %>
            <% if(reviewCount > 0) { %><span>(<%= reviewCount %> review<%= reviewCount > 1 ? "s" : "" %>)</span><% } %>
        </div>
        <div class="action-buttons">
            <% if(!"ACTIVE".equals(status)) { %>
                <a href="updateEventStatus.jsp?id=<%= eid %>&status=ACTIVE" class="btn btn-activate" onclick="return confirm('Activate this event?')">Activate</a>
            <% } %>
            <% if(!"CANCELLED".equals(status)) { %>
                <a href="updateEventStatus.jsp?id=<%= eid %>&status=CANCELLED" class="btn btn-cancel" onclick="return confirm('Cancel this event?')">Cancel</a>
            <% } %>
            <a href="viewRegistrations.jsp?event_id=<%= eid %>" class="btn btn-view">Registrations</a>
            <a href="deleteEvent.jsp?id=<%= eid %>" class="btn btn-cancel" onclick="return confirm('Delete this event permanently?')">Delete</a>
            <a href="adminGenerateCertificates.jsp?event_id=<%= eid %>" class="btn btn-cert">Generate Certificates</a>
        </div>
    </div>
<%
        }
        if(!hasEvents) out.println("<p style='grid-column:1/-1; text-align:center; padding:50px;'>No events found.</p>");
    } catch(Exception e) {
        e.printStackTrace();
        out.println("<p style='color:red; text-align:center;'>Error loading events: " + e.getMessage() + "</p>");
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(st != null) st.close(); } catch(Exception e) {}
    }
%>
</div>
</body>
</html>