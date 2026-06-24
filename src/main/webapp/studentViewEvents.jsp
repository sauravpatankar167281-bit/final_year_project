<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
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
    <title>Available Events | College Event Management</title>
    <style>
    @import url('https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;500;600;700&display=swap');
    * { margin:0; padding:0; box-sizing:border-box; font-family:'Montserrat',sans-serif; }
    body { background:linear-gradient(145deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%); color:#fff; padding:20px; }
    .navbar {
        display:flex; justify-content:space-between; align-items:center;
        background:rgba(255,255,255,0.1); backdrop-filter:blur(15px); border-radius:50px;
        padding:15px 35px; margin-bottom:40px; border:1px solid rgba(255,255,255,0.2);
        box-shadow:0 8px 32px rgba(0,0,0,0.3);
    }
    .navbar h2 { font-size:1.2rem; font-weight:500; color:#fff; text-shadow:0 2px 4px rgba(0,0,0,0.3); }
    .navbar a {
        color:#fff; text-decoration:none; margin-left:25px; font-weight:600; padding:8px 18px;
        border-radius:30px; transition:all 0.3s; background:rgba(255,255,255,0.05);
        border:1px solid rgba(255,255,255,0.1);
    }
    .navbar a:hover { background:rgba(255,255,255,0.2); transform:translateY(-2px); border-color:rgba(255,255,255,0.4); }
    h1 { text-align:center; margin-bottom:20px; font-size:2.8rem; font-weight:700; text-shadow:0 4px 15px rgba(0,0,0,0.5); position:relative; }
    h1:after { content:''; display:block; width:100px; height:4px; background:linear-gradient(90deg,#ffd700,#ffa500); margin:15px auto 0; border-radius:2px; }
    .filter-container { text-align:center; margin-bottom:30px; }
    .filter-select {
        padding:12px 25px; border-radius:40px; background:rgba(255,255,255,0.1); color:white;
        border:1px solid rgba(255,255,255,0.2); font-size:1rem; cursor:pointer; outline:none;
        min-width:250px; backdrop-filter:blur(5px);
    }
    .filter-select option { background:#1a1a2e; color:white; }
    .filter-select:hover { border-color:#ffd700; }
    .events-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(340px,1fr)); gap:30px; max-width:1400px; margin:0 auto; padding:10px; }
    .event-card {
        background:rgba(255,255,255,0.08); backdrop-filter:blur(15px); border-radius:28px;
        padding:28px; border:1px solid rgba(255,255,255,0.15); transition:all 0.4s cubic-bezier(0.175,0.885,0.32,1.275);
    }
    .event-card:hover { transform:translateY(-12px) scale(1.02); background:rgba(255,255,255,0.15); border-color:rgba(255,215,0,0.4); }
    .event-card h3 { font-size:1.8rem; margin-bottom:15px; color:#ffd966; border-bottom:1px solid rgba(255,255,255,0.2); padding-bottom:12px; }
    .event-card p { margin:10px 0; color:#e0e0ff; font-size:0.95rem; line-height:1.6; }
    .event-card strong { color:#fff; font-weight:600; }
    .category-tag {
        display:inline-block; background:rgba(255,215,0,0.15); color:#ffd700; padding:4px 12px;
        border-radius:30px; font-size:0.8rem; font-weight:600; margin:5px 0;
        border:1px solid rgba(255,215,0,0.3);
    }
    .status { display:inline-block; padding:6px 14px; border-radius:30px; font-size:0.8rem; font-weight:700; text-transform:uppercase; }
    .status-ACTIVE { background:rgba(40,167,69,0.25); color:#28a745; border:1px solid #28a745; }
    .btn {
        display:inline-block; padding:10px 20px; border-radius:40px; text-decoration:none;
        font-size:0.9rem; font-weight:600; transition:all 0.3s; margin:8px 8px 0 0;
        box-shadow:0 4px 12px rgba(0,0,0,0.2);
    }
    .btn-register { background:linear-gradient(135deg,#17a2b8,#138496); color:white; }
    .btn-register:hover { background:#138496; transform:translateY(-3px); box-shadow:0 8px 20px rgba(23,162,184,0.4); }
    .rating { margin:10px 0; font-size:1rem; color:#ffd700; }
    .rating span { color:#e0e0ff; font-size:0.9rem; margin-left:5px; }
    .message {
        background:rgba(40,167,69,0.2); border:1px solid #28a745; color:#d4ffd4;
        padding:15px 20px; border-radius:12px; margin:20px auto; max-width:800px; text-align:center;
        backdrop-filter:blur(8px); font-weight:500; animation:slideDown 0.5s ease;
    }
    .error { background:rgba(220,53,69,0.2); border:1px solid #dc3545; color:#ffb3b3; }
    @keyframes slideDown { from{opacity:0; transform:translateY(-20px);} to{opacity:1; transform:translateY(0);} }
    .no-events { grid-column:1/-1; text-align:center; padding:60px 20px; background:rgba(255,255,255,0.05); border-radius:30px; font-size:1.2rem; color:rgba(255,255,255,0.7); }
    @media (max-width:768px) {
        .navbar { flex-direction:column; gap:10px; padding:15px; }
        .navbar a { margin:0 5px; padding:6px 12px; }
        h1 { font-size:2rem; }
        .events-grid { grid-template-columns:1fr; }
        .filter-select { width:90%; }
    }
    </style>
</head>
<body>
<div class="navbar">
    <h2>Welcome, <%= session.getAttribute("student_name") %></h2>
    <div><a href="studentViewEvents.jsp">Available Events</a><a href="myEvents.jsp">My Registrations</a><a href="logout.jsp">Logout</a></div>
</div>
<h1>📅 Available Events</h1>
<% if(request.getParameter("msg") != null) { %><div class="message"><%= request.getParameter("msg") %></div><% } %>
<% if(request.getParameter("error") != null) { %><div class="message error"><%= request.getParameter("error") %></div><% } %>

<%
    String catFilter = request.getParameter("category");
    int categoryId = 0;
    if(catFilter != null && !catFilter.isEmpty() && !catFilter.equals("all")) {
        try { categoryId = Integer.parseInt(catFilter); } catch(NumberFormatException e) { categoryId = 0; }
    }
%>
<div class="filter-container">
    <form method="get" action="studentViewEvents.jsp" style="display:inline-block;">
        <select name="category" class="filter-select" onchange="this.form.submit()">
            <option value="all" <%= (categoryId == 0) ? "selected" : "" %>>All Categories</option>
            <%
                Statement catSt = null; ResultSet catRs = null;
                try {
                    catSt = con.createStatement();
                    catRs = catSt.executeQuery("SELECT category_id, category_name FROM event_category ORDER BY category_name");
                    while(catRs.next()) {
                        int cid = catRs.getInt("category_id");
                        String cname = catRs.getString("category_name");
            %>
            <option value="<%= cid %>" <%= (categoryId == cid) ? "selected" : "" %>><%= cname %></option>
            <%
                    }
                } catch(Exception e) { e.printStackTrace(); }
                finally { try { if(catRs != null) catRs.close(); if(catSt != null) catSt.close(); } catch(Exception e) {} }
            %>
        </select>
        <noscript><button type="submit">Filter</button></noscript>
    </form>
</div>

<div class="events-grid">
<%
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        String query = "SELECT e.*, c.category_name FROM event e LEFT JOIN event_category c ON e.category_id = c.category_id WHERE e.status='ACTIVE' AND e.event_id NOT IN (SELECT event_id FROM registration WHERE student_id=?)";
        if(categoryId > 0) query += " AND e.category_id = ?";
        query += " ORDER BY e.event_date";
        ps = con.prepareStatement(query);
        ps.setInt(1, studentId);
        if(categoryId > 0) ps.setInt(2, categoryId);
        rs = ps.executeQuery();
        boolean hasEvents = false;
        while(rs.next()) {
            hasEvents = true;
            int eid = rs.getInt("event_id");
            String name = rs.getString("event_name");
            String desc = rs.getString("event_desc");
            String date = rs.getString("event_date");
            String venue = rs.getString("venue");
            String categoryName = rs.getString("category_name");
            if(categoryName == null) categoryName = "Uncategorized";
            double avgRating = 0; int reviewCount = 0;
            PreparedStatement ratingPs = con.prepareStatement("SELECT AVG(rating) as avg, COUNT(*) as cnt FROM feedback WHERE event_id=?");
            ratingPs.setInt(1, eid);
            ResultSet ratingRs = ratingPs.executeQuery();
            if(ratingRs.next()) { avgRating = ratingRs.getDouble("avg"); reviewCount = ratingRs.getInt("cnt"); }
            ratingRs.close(); ratingPs.close();
%>
    <div class="event-card">
        <h3><%= name %></h3>
        <p><%= desc != null ? desc : "No description" %></p>
        <p><strong>Date:</strong> <%= date %></p>
        <p><strong>Venue:</strong> <%= venue %></p>
        <p><span class="category-tag">📌 <%= categoryName %></span></p>
        <p><strong>Status:</strong> <span class="status status-ACTIVE">ACTIVE</span></p>
        <div class="rating">⭐ <%= (avgRating > 0) ? String.format("%.1f", avgRating) : "No ratings yet" %><% if(reviewCount > 0) { %><span>(<%= reviewCount %> review<%= reviewCount > 1 ? "s" : "" %>)</span><% } %></div>
        <a href="registerEvent.jsp?event_id=<%= eid %>" class="btn btn-register" onclick="return confirm('Register for this event?')">Register</a>
    </div>
<%
        }
        if(!hasEvents) out.println("<p class='no-events'>No active events available in this category.</p>");
    } catch(Exception e) { e.printStackTrace(); }
    finally { try { if(rs!=null) rs.close(); if(ps!=null) ps.close(); } catch(Exception e){} }
%>
</div>
</body>
</html>