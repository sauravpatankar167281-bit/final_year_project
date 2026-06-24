<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }
    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Categories | Admin</title>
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
            max-width:800px; margin:0 auto; background:rgba(255,255,255,0.05);
            backdrop-filter:blur(10px); border-radius:20px; padding:30px;
        }
        .form-group { margin-bottom:20px; }
        .form-group input {
            width:100%; padding:14px; border-radius:12px; border:1px solid rgba(255,255,255,0.2);
            background:rgba(255,255,255,0.05); color:white; font-size:15px;
        }
        button {
            padding:14px 30px; border-radius:12px; border:none;
            background:linear-gradient(135deg,#5563de,#1f3c88); color:white;
            font-weight:600; cursor:pointer; transition:0.3s;
        }
        button:hover { transform:translateY(-2px); }
        table {
            width:100%; margin-top:30px; border-collapse:collapse;
            background:rgba(255,255,255,0.02); border-radius:10px; overflow:hidden;
        }
        th {
            background:rgba(85,99,222,0.3); padding:12px; text-align:left;
            font-weight:600;
        }
        td { padding:10px; border-bottom:1px solid rgba(255,255,255,0.1); }
        tr:hover { background:rgba(255,255,255,0.05); }
        .btn-delete {
            color:#ff6b6b; text-decoration:none; font-weight:600;
        }
        .btn-delete:hover { text-decoration:underline; }
        .message {
            padding:12px; border-radius:8px; margin:20px auto; max-width:800px; text-align:center;
        }
        .success { background:rgba(40,167,69,0.2); border:1px solid #28a745; color:#98ff98; }
        .error { background:rgba(220,53,69,0.2); border:1px solid #dc3545; color:#ff9999; }
        .back-link {
            display:inline-block; margin-bottom:20px; color:white; text-decoration:none;
            padding:8px 16px; background:rgba(255,255,255,0.1); border-radius:30px;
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
        <a href="manageCategories.jsp">Categories</a>
        <a href="logout.jsp">Logout</a>
    </div>
</div>

<div class="container">
    <a href="adminDashboard.jsp" class="back-link">← Back to Dashboard</a>
    <h1>📂 Manage Event Categories</h1>

    <% if(msg != null) { %><div class="message success"><%= msg %></div><% } %>
    <% if(error != null) { %><div class="message error"><%= error %></div><% } %>

    <form action="addCategory.jsp" method="post">
        <div class="form-group">
            <input type="text" name="category_name" placeholder="Category Name (e.g., Technical)" required>
        </div>
        <div class="form-group">
            <input type="text" name="description" placeholder="Description (optional)">
        </div>
        <button type="submit">➕ Add Category</button>
    </form>

    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Category Name</th>
                <th>Description</th>
                <th>Action</th>
            </tr>
        </thead>
        <tbody>
        <%
            Statement st = con.createStatement();
            ResultSet rs = st.executeQuery("SELECT * FROM event_category ORDER BY category_name");
            while(rs.next()) {
                int catId = rs.getInt("category_id");
                String catName = rs.getString("category_name");
                String desc = rs.getString("description");
        %>
            <tr>
                <td><%= catId %></td>
                <td><%= catName %></td>
                <td><%= desc != null ? desc : "" %></td>
                <td>
                    <a href="deleteCategory.jsp?id=<%= catId %>" class="btn-delete" onclick="return confirm('Delete category? Events in this category will have category set to NULL.')">Delete</a>
                </td>
            </tr>
        <%
            }
            rs.close(); st.close();
        %>
        </tbody>
    </table>
</div>
</body>
</html>