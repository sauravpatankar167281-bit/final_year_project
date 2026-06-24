<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer studentId = (Integer) session.getAttribute("student_id");
    if(studentId == null) { response.sendRedirect("studentLogin.jsp"); return; }
    String eventIdParam = request.getParameter("event_id");
    if(eventIdParam == null) { response.sendRedirect("myEvents.jsp?error=Invalid event"); return; }
    int eventId = Integer.parseInt(eventIdParam);
    PreparedStatement ps = null;
    try {
        ps = con.prepareStatement("DELETE FROM registration WHERE student_id=? AND event_id=?");
        ps.setInt(1, studentId); ps.setInt(2, eventId);
        int deleted = ps.executeUpdate();
        if(deleted > 0) response.sendRedirect("myEvents.jsp?msg=Registration cancelled");
        else response.sendRedirect("myEvents.jsp?error=Registration not found");
    } catch(Exception e) {
        e.printStackTrace();
        response.sendRedirect("myEvents.jsp?error=" + e.getMessage());
    } finally {
        try { if(ps != null) ps.close(); } catch(Exception e) {}
    }
%>