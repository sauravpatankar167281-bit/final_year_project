<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>All Events | College Event Management</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700&display=swap');
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Montserrat',sans-serif; }
        body { background:linear-gradient(135deg,#1f1c4b,#2b2a6e); color:white; padding:20px; }
        .navbar {
            display:flex; justify-content:space-between; align-items:center;
            background:rgba(255,255,255,0.1); backdrop-filter:blur(10px); border-radius:50px;
            padding:15px 30px; margin-bottom:30px; border:1px solid rgba(255,255,255,0.2);
        }
        .navbar a { color:white; text-decoration:none; margin-left:20px; font-weight:600; }
        .navbar a:hover { text-decoration:underline; }
        h1 { text-align:center; margin-bottom:30px; font-size:36px; text-shadow:2px 2px 4px rgba(0,0,0,0.2); }
        .events-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(300px,1fr)); gap:25px; max-width:1400px; margin:0 auto; }
        .event-card {
            background:rgba(255,255,255,0.1); backdrop-filter:blur(10px); border-radius:20px;
            padding:25px; border:1px solid rgba(255,255,255,0.2); transition:0.3s;
        }
        .event-card:hover { transform:translateY(-5px); box-shadow:0 15px 35px rgba(0,0,0,0.4); }
        .event-card h3 { font-size:22px; color:#ffd700; margin-bottom:10px; }
        .event-card p { margin:8px 0; color:#e9e9ff; }
        .status {
            display:inline-block; padding:5px 12px; border-radius:20px; font-size:12px; font-weight:600;
        }
        .status-PENDING { background:rgba(255,193,7,0.2); color:#ffc107; border:1px solid #ffc107; }
        .status-ACTIVE { background:rgba(40,167,69,0.2); color:#28a745; border:1px solid #28a745; }
        .status-CANCELLED { background:rgba(220,53,69,0.2); color:#dc3545; border:1px solid #dc3545; }
        .btn {
            display:inline-block; padding:8px 16px; background:rgba(255,255,255,0.2); color:white;
            text-decoration:none; border-radius:20px; margin-top:10px; transition:0.3s;
        }
        .btn:hover { background:rgba(255,255,255,0.3); }
        .nav { text-align:right; margin-bottom:20px; }
        .nav a { color:white; text-decoration:none; margin-left:20px; }
    </style>
</head>
<body>
<div class="navbar">
    <span>🎓 EventHub</span>
    <div><a href="index.jsp">Home</a><a href="studentLogin.jsp">Student Login</a><a href="adminLogin.jsp">Admin</a></div>
</div>
<h1>📢 All Events</h1>
<div class="events-grid">
    <%
        Statement st = null;
        ResultSet rs = null;
        try {
            st = con.createStatement();
            rs = st.executeQuery("SELECT * FROM event ORDER BY event_date");
            while(rs.next()) {
                String name = rs.getString("event_name");
                String desc = rs.getString("event_desc");
                String date = rs.getString("event_date");
                String venue = rs.getString("venue");
                String status = rs.getString("status");
    %>
    <div class="event-card">
        <h3><%= name %></h3>
        <p><%= desc != null ? desc : "" %></p>
        <p><strong>Date:</strong> <%= date %></p>
        <p><strong>Venue:</strong> <%= venue %></p>
        <p><strong>Status:</strong> <span class="status status-<%= status %>"><%= status %></span></p>
    </div>
    <%
            }
        } catch(Exception e) { e.printStackTrace(); }
        finally { try { if(rs!=null) rs.close(); if(st!=null) st.close(); } catch(Exception e){} }
    %>
</div>
</body>
</html>