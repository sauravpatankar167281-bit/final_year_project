<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) { response.sendRedirect("adminLogin.jsp"); return; }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Event | Admin</title>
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

        /* Modern glassmorphism navbar (consistent with admin dashboard) */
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

        .container {
            max-width: 650px;
            margin: 0 auto;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(20px);
            border-radius: 30px;
            padding: 40px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 25px 50px rgba(0, 0, 0, 0.3);
        }

        h2 {
            text-align: center;
            font-size: 2rem;
            margin-bottom: 30px;
            text-shadow: 0 2px 4px rgba(0,0,0,0.2);
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 500;
            color: #e9e9ff;
        }

        .form-group input,
        .form-group textarea,
        .form-group select {
            width: 100%;
            padding: 14px;
            border-radius: 12px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            background: rgba(255, 255, 255, 0.05);
            color: white;
            font-size: 1rem;
            outline: none;
            transition: all 0.3s;
        }

        .form-group select option {
            background: #1f1c4b;
            color: white;
        }

        .form-group textarea {
            resize: vertical;
            min-height: 100px;
        }

        .form-group input:focus,
        .form-group textarea:focus,
        .form-group select:focus {
            border-color: #5563de;
            box-shadow: 0 0 12px rgba(85, 99, 222, 0.5);
            background: rgba(255, 255, 255, 0.08);
        }

        button {
            width: 100%;
            padding: 14px;
            border-radius: 40px;
            border: none;
            background: linear-gradient(135deg, #5563de, #1f3c88);
            color: white;
            font-weight: 700;
            font-size: 1.1rem;
            cursor: pointer;
            transition: all 0.3s;
            margin-top: 10px;
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.2);
        }

        button:hover {
            transform: translateY(-3px);
            box-shadow: 0 12px 30px rgba(85, 99, 222, 0.4);
        }

        .error {
            background: rgba(220, 53, 69, 0.2);
            border: 1px solid #dc3545;
            color: #ff9999;
            padding: 12px;
            border-radius: 8px;
            margin-bottom: 20px;
            text-align: center;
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
            .container {
                padding: 25px;
            }
            h2 {
                font-size: 1.6rem;
            }
        }
    </style>
</head>
<body>
<div class="navbar">
    <div class="admin-info">👑 Admin: <%= session.getAttribute("admin_username") %></div>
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

<div class="container">
    <h2>➕ Add New Event</h2>
    <% if(request.getParameter("error") != null) { %>
        <div class="error"><%= request.getParameter("error") %></div>
    <% } %>
    <form action="addEventProcess.jsp" method="post">
        <div class="form-group">
            <label>Event Name</label>
            <input type="text" name="name" required>
        </div>
        <div class="form-group">
            <label>Description</label>
            <textarea name="desc" placeholder="Optional description..."></textarea>
        </div>
        <div class="form-group">
            <label>Event Date</label>
            <input type="date" name="date" required>
        </div>
        <div class="form-group">
            <label>Venue</label>
            <input type="text" name="venue" required>
        </div>
        <div class="form-group">
            <label>Category</label>
            <select name="category_id" required>
                <option value="">-- Select Category --</option>
                <%
                    Statement st = null;
                    ResultSet rs = null;
                    try {
                        st = con.createStatement();
                        rs = st.executeQuery("SELECT category_id, category_name FROM event_category ORDER BY category_name");
                        while(rs.next()) {
                %>
                <option value="<%= rs.getInt("category_id") %>"><%= rs.getString("category_name") %></option>
                <%
                        }
                    } catch(Exception e) {
                        e.printStackTrace();
                    } finally {
                        try { if(rs != null) rs.close(); } catch(Exception e) {}
                        try { if(st != null) st.close(); } catch(Exception e) {}
                    }
                %>
            </select>
        </div>
        <button type="submit">Create Event</button>
    </form>
</div>
</body>
</html>