<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) { response.sendRedirect("adminLogin.jsp"); return; }

    String name = request.getParameter("name");
    String desc = request.getParameter("desc");
    String date = request.getParameter("date");
    String venue = request.getParameter("venue");
    String categoryIdParam = request.getParameter("category_id");

    if(name == null || name.trim().isEmpty() || date == null || date.trim().isEmpty() 
            || venue == null || venue.trim().isEmpty() || categoryIdParam == null || categoryIdParam.isEmpty()) {
        response.sendRedirect("addEvent.jsp?error=All fields except description are required");
        return;
    }

    int categoryId = Integer.parseInt(categoryIdParam);
    PreparedStatement ps = null;
    try {
        ps = con.prepareStatement("INSERT INTO event (event_name, event_desc, event_date, venue, status, category_id) VALUES (?,?,?,?,'PENDING',?)");
        ps.setString(1, name);
        ps.setString(2, desc);
        ps.setString(3, date);
        ps.setString(4, venue);
        ps.setInt(5, categoryId);
        int inserted = ps.executeUpdate();
        if(inserted > 0) response.sendRedirect("adminViewEvents.jsp?msg=Event added successfully");
        else response.sendRedirect("addEvent.jsp?error=Failed to add event");
    } catch(NumberFormatException e) {
        response.sendRedirect("addEvent.jsp?error=Invalid category selection");
    } catch(Exception e) {
        e.printStackTrace();
        response.sendRedirect("addEvent.jsp?error=" + e.getMessage());
    } finally {
        try { if(ps != null) ps.close(); } catch(Exception e) {}
    }
%>