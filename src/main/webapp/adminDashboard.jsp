<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }
    int totalEvents = 0, activeEvents = 0, pendingEvents = 0, totalRegistrations = 0;
    try {
        Statement st = con.createStatement();
        ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM event");
        if(rs.next()) totalEvents = rs.getInt(1);
        rs.close();

        rs = st.executeQuery("SELECT COUNT(*) FROM event WHERE status='ACTIVE'");
        if(rs.next()) activeEvents = rs.getInt(1);
        rs.close();

        rs = st.executeQuery("SELECT COUNT(*) FROM event WHERE status='PENDING'");
        if(rs.next()) pendingEvents = rs.getInt(1);
        rs.close();

        rs = st.executeQuery("SELECT COUNT(*) FROM registration");
        if(rs.next()) totalRegistrations = rs.getInt(1);
        rs.close();

        st.close();
    } catch(Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard | College Event Management</title>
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

        /* Modern glassmorphism navbar */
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

        h1 {
            text-align: center;
            margin-bottom: 30px;
            font-size: 2.5rem;
            font-weight: 700;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.2);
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

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 25px;
            max-width: 1200px;
            margin: 0 auto 40px;
        }

        .stat-card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(15px);
            border-radius: 20px;
            padding: 30px;
            text-align: center;
            border: 1px solid rgba(255, 255, 255, 0.2);
            transition: transform 0.3s ease;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 35px rgba(0,0,0,0.4);
        }

        .stat-number {
            font-size: 3rem;
            font-weight: 700;
            color: #ffd700;
            margin-bottom: 10px;
        }

        .stat-label {
            font-size: 1rem;
            color: #e9e9ff;
        }

        .action-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 25px;
            max-width: 1200px;
            margin: 0 auto;
        }

        .action-card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(15px);
            border-radius: 20px;
            padding: 30px;
            text-align: center;
            text-decoration: none;
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.2);
            transition: all 0.3s ease;
        }

        .action-card:hover {
            transform: translateY(-5px);
            background: rgba(85, 99, 222, 0.2);
            border-color: #5563de;
        }

        .action-icon {
            font-size: 3rem;
            margin-bottom: 15px;
            display: block;
        }

        .action-card h3 {
            font-size: 1.2rem;
            margin-bottom: 10px;
        }

        .action-card p {
            color: rgba(255, 255, 255, 0.7);
            font-size: 0.85rem;
        }

        @media (max-width: 768px) {
            .navbar {
                flex-direction: column;
                gap: 12px;
                padding: 15px;
            }
            .navbar .nav-links {
                justify-content: center;
            }
            .navbar .nav-links a {
                padding: 6px 12px;
                font-size: 0.85rem;
            }
            h1 {
                font-size: 1.8rem;
            }
            .stats-grid, .action-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
<div class="navbar">
    <div class="admin-info"> <%= session.getAttribute("admin_username") %></div>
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

<h1>Admin Dashboard</h1>

<div class="stats-grid">
    <div class="stat-card">
        <div class="stat-number"><%= totalEvents %></div>
        <div class="stat-label">Total Events</div>
    </div>
    <div class="stat-card">
        <div class="stat-number"><%= activeEvents %></div>
        <div class="stat-label">Active Events</div>
    </div>
    <div class="stat-card">
        <div class="stat-number"><%= pendingEvents %></div>
        <div class="stat-label">Pending Events</div>
    </div>
    <div class="stat-card">
        <div class="stat-number"><%= totalRegistrations %></div>
        <div class="stat-label">Total Registrations</div>
    </div>
</div>

<div class="action-grid">
    <a href="addEvent.jsp" class="action-card">
        <span class="action-icon">➕</span>
        <h3>Add New Event</h3>
        <p>Create a new event</p>
    </a>
    <a href="adminViewEvents.jsp" class="action-card">
        <span class="action-icon">📋</span>
        <h3>Manage Events</h3>
        <p>View, edit, and delete events</p>
    </a>
    <a href="viewRegistrations.jsp" class="action-card">
        <span class="action-icon">👥</span>
        <h3>Registrations</h3>
        <p>View all registrations</p>
    </a>
    <a href="manageCategories.jsp" class="action-card">
        <span class="action-icon">🏷️</span>
        <h3>Categories</h3>
        <p>Manage event categories</p>
    </a>
    <a href="scanAttendance.jsp" class="action-card">
        <span class="action-icon">📷</span>
        <h3>Scan QR</h3>
        <p>Mark attendance by scanning QR</p>
    </a>
</div>
</body>
</html>