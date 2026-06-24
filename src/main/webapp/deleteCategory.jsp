<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    String idParam = request.getParameter("id");
    if(idParam == null) {
        response.sendRedirect("manageCategories.jsp?error=Invalid ID");
        return;
    }
    int catId = Integer.parseInt(idParam);

    PreparedStatement ps = null;
    try {
        ps = con.prepareStatement("DELETE FROM event_category WHERE category_id=?");
        ps.setInt(1, catId);
        int deleted = ps.executeUpdate();
        if(deleted > 0)
            response.sendRedirect("manageCategories.jsp?msg=Category deleted");
        else
            response.sendRedirect("manageCategories.jsp?error=Category not found");
    } catch(Exception e) {
        e.printStackTrace();
        response.sendRedirect("manageCategories.jsp?error=" + e.getMessage());
    } finally {
        try { if(ps != null) ps.close(); } catch(Exception e) {}
    }
%>