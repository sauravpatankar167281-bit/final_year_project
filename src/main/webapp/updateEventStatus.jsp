<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) { response.sendRedirect("adminLogin.jsp"); return; }
    String idParam = request.getParameter("id");
    String status = request.getParameter("status");
    if(idParam == null || status == null) { response.sendRedirect("adminViewEvents.jsp?error=Invalid request"); return; }
    int eventId = Integer.parseInt(idParam);
    PreparedStatement ps = null;
    try {
        ps = con.prepareStatement("UPDATE event SET status=? WHERE event_id=?");
        ps.setString(1, status);
        ps.setInt(2, eventId);
        int updated = ps.executeUpdate();
        if(updated > 0) response.sendRedirect("adminViewEvents.jsp?msg=Event status updated to " + status);
        else response.sendRedirect("adminViewEvents.jsp?error=Update failed");
    } catch(Exception e) {
        e.printStackTrace();
        response.sendRedirect("adminViewEvents.jsp?error=" + e.getMessage());
    } finally {
        try { if(ps != null) ps.close(); } catch(Exception e) {}
    }
%>