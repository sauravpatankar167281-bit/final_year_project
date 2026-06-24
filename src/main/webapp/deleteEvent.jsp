<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) { response.sendRedirect("adminLogin.jsp"); return; }
    String idParam = request.getParameter("id");
    if(idParam == null) { response.sendRedirect("adminViewEvents.jsp?error=Invalid event ID"); return; }
    int eventId = Integer.parseInt(idParam);
    PreparedStatement ps1 = null, ps2 = null;
    try {
        con.setAutoCommit(false);
        ps1 = con.prepareStatement("DELETE FROM registration WHERE event_id=?");
        ps1.setInt(1, eventId); ps1.executeUpdate();
        ps2 = con.prepareStatement("DELETE FROM event WHERE event_id=?");
        ps2.setInt(1, eventId);
        int deleted = ps2.executeUpdate();
        if(deleted > 0) { con.commit(); response.sendRedirect("adminViewEvents.jsp?msg=Event deleted successfully"); }
        else { con.rollback(); response.sendRedirect("adminViewEvents.jsp?error=Event not found"); }
    } catch(Exception e) {
        try { con.rollback(); } catch(Exception ex) {}
        e.printStackTrace();
        response.sendRedirect("adminViewEvents.jsp?error=" + e.getMessage());
    } finally {
        try { con.setAutoCommit(true); } catch(Exception e) {}
        try { if(ps1 != null) ps1.close(); } catch(Exception e) {}
        try { if(ps2 != null) ps2.close(); } catch(Exception e) {}
    }
%>