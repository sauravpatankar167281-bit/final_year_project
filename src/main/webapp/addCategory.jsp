<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    String catName = request.getParameter("category_name");
    String desc = request.getParameter("description");

    if(catName == null || catName.trim().isEmpty()) {
        response.sendRedirect("manageCategories.jsp?error=Category name required");
        return;
    }

    PreparedStatement ps = null;
    try {
        ps = con.prepareStatement("INSERT INTO event_category (category_name, description) VALUES (?,?)");
        ps.setString(1, catName);
        ps.setString(2, desc);
        ps.executeUpdate();
        response.sendRedirect("manageCategories.jsp?msg=Category added");
    } catch(Exception e) {
        e.printStackTrace();
        response.sendRedirect("manageCategories.jsp?error=" + e.getMessage());
    } finally {
        try { if(ps != null) ps.close(); } catch(Exception e) {}
    }
%>