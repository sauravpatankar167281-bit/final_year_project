<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer studentId = (Integer) session.getAttribute("student_id");
    if(studentId == null) { response.sendRedirect("studentLogin.jsp"); return; }
    String eventIdParam = request.getParameter("event_id");
    if(eventIdParam == null) { response.sendRedirect("myEvents.jsp"); return; }
    int eventId = Integer.parseInt(eventIdParam);
    // Verify attendance and not already rated
    PreparedStatement ps = con.prepareStatement("SELECT * FROM attendance WHERE student_id=? AND event_id=?");
    ps.setInt(1, studentId); ps.setInt(2, eventId);
    ResultSet rs = ps.executeQuery();
    if(!rs.next()) { response.sendRedirect("myEvents.jsp?error=You must attend the event to rate it"); return; }
    rs.close(); ps.close();
    ps = con.prepareStatement("SELECT * FROM feedback WHERE student_id=? AND event_id=?");
    ps.setInt(1, studentId); ps.setInt(2, eventId);
    rs = ps.executeQuery();
    if(rs.next()) { response.sendRedirect("myEvents.jsp?error=You have already rated this event"); return; }
    rs.close(); ps.close();
    // Get event name
    String eventName = "";
    ps = con.prepareStatement("SELECT event_name FROM event WHERE event_id=?");
    ps.setInt(1, eventId);
    rs = ps.executeQuery();
    if(rs.next()) eventName = rs.getString("event_name");
    rs.close(); ps.close();
%>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Rate Event</title><style>/* same star rating style */</style></head>
<body>
<div class="container">
    <h2>Rate Event: <%= eventName %></h2>
    <form action="feedbackProcess.jsp" method="post">
        <input type="hidden" name="event_id" value="<%= eventId %>">
        <div class="form-group"><label>Your Rating:</label>
            <div class="star-rating">
                <input type="radio" name="rating" id="star5" value="5"><label for="star5">★</label>
                <input type="radio" name="rating" id="star4" value="4"><label for="star4">★</label>
                <input type="radio" name="rating" id="star3" value="3"><label for="star3">★</label>
                <input type="radio" name="rating" id="star2" value="2"><label for="star2">★</label>
                <input type="radio" name="rating" id="star1" value="1" required><label for="star1">★</label>
            </div>
        </div>
        <div class="form-group"><label>Comments (optional):</label><textarea name="comments" rows="4"></textarea></div>
        <button type="submit" class="btn">Submit Feedback</button>
        <a href="myEvents.jsp" class="btn" style="background:#6c757d;">Cancel</a>
    </form>
</div>
</body>
</html>