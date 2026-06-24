<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.google.zxing.qrcode.QRCodeWriter" %>
<%@ page import="com.google.zxing.common.BitMatrix" %>
<%@ page import="com.google.zxing.BarcodeFormat" %>
<%@ page import="com.google.zxing.client.j2se.MatrixToImageWriter" %>
<%@ page import="java.io.ByteArrayOutputStream" %>
<%@ page import="java.util.Base64" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) { response.sendRedirect("adminLogin.jsp"); return; }

    String studentIdParam = request.getParameter("student_id");
    String eventIdParam = request.getParameter("event_id");

    if(studentIdParam == null || eventIdParam == null) {
        response.sendRedirect("viewRegistrations.jsp?error=Invalid parameters");
        return;
    }
    int studentId = Integer.parseInt(studentIdParam);
    int eventId = Integer.parseInt(eventIdParam);

    PreparedStatement ps = null;
    try {
        ps = con.prepareStatement("DELETE FROM registration WHERE student_id=? AND event_id=?");
        ps.setInt(1, studentId);
        ps.setInt(2, eventId);
        int deleted = ps.executeUpdate();
        if(deleted > 0) response.sendRedirect("viewRegistrations.jsp?event_id=" + eventId + "&msg=Registration removed");
        else response.sendRedirect("viewRegistrations.jsp?event_id=" + eventId + "&error=Registration not found");
    } catch(Exception e) {
        e.printStackTrace();
        response.sendRedirect("viewRegistrations.jsp?event_id=" + eventId + "&error=" + e.getMessage());
    } finally {
        try { if(ps != null) ps.close(); } catch(Exception e) {}
    }
%>