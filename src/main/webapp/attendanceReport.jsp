<%@ page import="java.sql.*, java.text.SimpleDateFormat" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    String selectedEventId = request.getParameter("event_id");
    int eventId = 0;
    String eventName = "";
    if(selectedEventId != null && !selectedEventId.trim().isEmpty()) {
        eventId = Integer.parseInt(selectedEventId);
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Attendance Report</title>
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
        .container {
            max-width:1200px; margin:0 auto; background:rgba(255,255,255,0.05);
            backdrop-filter:blur(10px); border-radius:20px; padding:30px;
        }
        .selector {
            display:flex; gap:15px; justify-content:center; margin-bottom:30px;
            flex-wrap:wrap;
        }
        select, button {
            padding:12px 20px; border-radius:12px; border:none; font-size:16px;
        }
        select {
            background:rgba(255,255,255,0.1); color:white; border:1px solid rgba(255,255,255,0.2);
            min-width:300px;
        }
        button {
            background:linear-gradient(135deg,#5563de,#1f3c88); color:white; cursor:pointer;
            transition:0.3s;
        }
        button:hover { transform:translateY(-2px); }
        .stats {
            display:grid; grid-template-columns:repeat(auto-fit,minmax(150px,1fr));
            gap:20px; margin-bottom:30px;
        }
        .stat-card {
            background:rgba(255,255,255,0.1); border-radius:15px; padding:20px;
            text-align:center;
        }
        .stat-number { font-size:36px; font-weight:700; color:#ffd700; }
        .stat-label { font-size:14px; color:#e9e9ff; margin-top:5px; }
        table {
            width:100%; border-collapse:collapse; margin-top:20px;
            background:rgba(255,255,255,0.02); border-radius:10px; overflow:hidden;
        }
        th {
            background:rgba(85,99,222,0.3); padding:15px; text-align:left;
            font-weight:600;
        }
        td { padding:12px 15px; border-bottom:1px solid rgba(255,255,255,0.1); }
        tr:hover { background:rgba(255,255,255,0.05); }
        .btn {
            display:inline-block; padding:10px 20px; border-radius:30px;
            text-decoration:none; font-weight:600; transition:0.3s; margin:5px;
        }
        .btn-excel { background:#28a745; color:white; }
        .btn-pdf { background:#dc3545; color:white; }
        .btn:hover { transform:translateY(-2px); box-shadow:0 5px 15px rgba(0,0,0,0.3); }
        .no-data {
            text-align:center; padding:40px; color:rgba(255,255,255,0.5);
            font-size:18px;
        }
        .back-link {
            display:inline-block; margin-bottom:20px; color:white;
            text-decoration:none; padding:8px 16px; background:rgba(255,255,255,0.1);
            border-radius:30px;
        }
        .back-link:hover { background:rgba(255,255,255,0.2); }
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
            <a href="attendanceReport.jsp">Attendance Report</a>
            <a href="logout.jsp">Logout</a>
        </div>
    </div>

    <h1>📊 Attendance Report</h1>

    <div class="container">
        <a href="adminDashboard.jsp" class="back-link">← Back to Dashboard</a>

        <form method="get" action="attendanceReport.jsp" class="selector">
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
            <button type="submit">View Report</button>
        </form>

        <%
            if(eventId > 0) {
                // Get event name
                PreparedStatement ps = con.prepareStatement("SELECT event_name FROM event WHERE event_id=?");
                ps.setInt(1, eventId);
                rs = ps.executeQuery();
                if(rs.next()) eventName = rs.getString("event_name");
                rs.close(); ps.close();

                // Get total registrations
                ps = con.prepareStatement("SELECT COUNT(*) FROM registration WHERE event_id=?");
                ps.setInt(1, eventId);
                rs = ps.executeQuery();
                int totalReg = 0;
                if(rs.next()) totalReg = rs.getInt(1);
                rs.close(); ps.close();

                // Get total attended
                ps = con.prepareStatement("SELECT COUNT(*) FROM attendance WHERE event_id=?");
                ps.setInt(1, eventId);
                rs = ps.executeQuery();
                int totalAttended = 0;
                if(rs.next()) totalAttended = rs.getInt(1);
                rs.close(); ps.close();

                double percentage = (totalReg > 0) ? (totalAttended * 100.0 / totalReg) : 0;
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        %>

        <h2 style="text-align:center; margin-bottom:20px;">📌 <%= eventName %></h2>

        <div class="stats">
            <div class="stat-card">
                <div class="stat-number"><%= totalReg %></div>
                <div class="stat-label">Total Registrations</div>
            </div>
            <div class="stat-card">
                <div class="stat-number"><%= totalAttended %></div>
                <div class="stat-label">Attended</div>
            </div>
            <div class="stat-card">
                <div class="stat-number"><%= String.format("%.1f", percentage) %>%</div>
                <div class="stat-label">Attendance Rate</div>
            </div>
        </div>

        <div style="text-align:right; margin-bottom:20px;">
            <a href="exportAttendanceExcel.jsp?event_id=<%= eventId %>" class="btn btn-excel">📥 Export to Excel</a>
            <a href="exportAttendancePDF.jsp?event_id=<%= eventId %>" class="btn btn-pdf">📥 Export to PDF</a>
        </div>

        <table>
            <thead>
                <tr>
                    <th>Student ID</th>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Checked In At</th>
                </tr>
            </thead>
            <tbody>
                <%
                    ps = con.prepareStatement(
                        "SELECT s.student_id, s.name, s.email, a.checked_in_at " +
                        "FROM attendance a JOIN student s ON a.student_id = s.student_id " +
                        "WHERE a.event_id = ? ORDER BY a.checked_in_at"
                    );
                    ps.setInt(1, eventId);
                    rs = ps.executeQuery();
                    boolean hasData = false;
                    while(rs.next()) {
                        hasData = true;
                        Timestamp ts = rs.getTimestamp("checked_in_at");
                        String checkInTime = (ts != null) ? sdf.format(ts) : "-";
                %>
                <tr>
                    <td><%= rs.getInt("student_id") %></td>
                    <td><%= rs.getString("name") %></td>
                    <td><%= rs.getString("email") %></td>
                    <td><%= checkInTime %></td>
                </tr>
                <%
                    }
                    rs.close(); ps.close();
                    if(!hasData) {
                %>
                <tr><td colspan="4" class="no-data">No attendance records for this event.</td></tr>
                <%
                    }
                %>
            </tbody>
        </table>
        <% } else { %>
        <div class="no-data">Please select an event to view attendance.</div>
        <% } %>
    </div>
</body>
</html>