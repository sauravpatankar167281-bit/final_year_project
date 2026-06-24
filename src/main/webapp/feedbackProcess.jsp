<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer studentId = (Integer) session.getAttribute("student_id");
    if(studentId == null) { response.sendRedirect("studentLogin.jsp"); return; }
    String eventIdParam = request.getParameter("event_id");
    String ratingParam = request.getParameter("rating");
    String comments = request.getParameter("comments");
    if(eventIdParam == null || ratingParam == null) { response.sendRedirect("myEvents.jsp?error=Invalid submission"); return; }
    int eventId = Integer.parseInt(eventIdParam);
    int rating = Integer.parseInt(ratingParam);
    if(rating < 1 || rating > 5) { response.sendRedirect("submitFeedback.jsp?event_id=" + eventId + "&error=Invalid rating"); return; }
    // Verify attendance again (security)
    PreparedStatement ps = con.prepareStatement("SELECT * FROM attendance WHERE student_id=? AND event_id=?");
    ps.setInt(1, studentId); ps.setInt(2, eventId);
    ResultSet rs = ps.executeQuery();
    if(!rs.next()) { response.sendRedirect("myEvents.jsp?error=You must attend the event to rate it"); return; }
    rs.close(); ps.close();
    // Insert feedback
    ps = con.prepareStatement("INSERT INTO feedback (student_id, event_id, rating, comments) VALUES (?,?,?,?)");
    ps.setInt(1, studentId); ps.setInt(2, eventId); ps.setInt(3, rating); ps.setString(4, comments);
    int inserted = ps.executeUpdate();
    ps.close();
    if(inserted > 0) response.sendRedirect("myEvents.jsp?msg=Thank you for your feedback!");
    else response.sendRedirect("submitFeedback.jsp?event_id=" + eventId + "&error=Submission failed");
%>