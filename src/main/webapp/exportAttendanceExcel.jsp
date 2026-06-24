<%@ page import="java.sql.*, java.io.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    String eventIdParam = request.getParameter("event_id");
    if(eventIdParam == null) {
        response.sendRedirect("attendanceReport.jsp");
        return;
    }
    int eventId = Integer.parseInt(eventIdParam);

    // Get event name
    String eventName = "";
    PreparedStatement ps = con.prepareStatement("SELECT event_name FROM event WHERE event_id=?");
    ps.setInt(1, eventId);
    ResultSet rs = ps.executeQuery();
    if(rs.next()) eventName = rs.getString("event_name");
    rs.close(); ps.close();

    // Set response headers for CSV download
    response.setContentType("text/csv");
    response.setHeader("Content-Disposition", "attachment; filename=\"" + eventName + "_attendance.csv\"");

    PrintWriter pw = response.getWriter();
    // Write CSV header
    pw.println("Student ID,Name,Email,Checked In At");

    // Write data rows
    ps = con.prepareStatement(
        "SELECT s.student_id, s.name, s.email, a.checked_in_at " +
        "FROM attendance a JOIN student s ON a.student_id = s.student_id " +
        "WHERE a.event_id = ? ORDER BY a.checked_in_at"
    );
    ps.setInt(1, eventId);
    rs = ps.executeQuery();
    while(rs.next()) {
        pw.print(rs.getInt("student_id") + ",");
        pw.print("\"" + rs.getString("name") + "\","); // wrap in quotes to handle commas
        pw.print("\"" + rs.getString("email") + "\",");
        Timestamp ts = rs.getTimestamp("checked_in_at");
        pw.println(ts != null ? ts.toString() : "");
    }
    rs.close(); ps.close();
    pw.close();
%>