<%@ page import="java.sql.*, java.util.UUID" %>
<%@ include file="dbconnection.jsp" %>
<%@ include file="sendMail.jsp" %>
<%
    Integer studentId = (Integer) session.getAttribute("student_id");
    if(studentId == null) { response.sendRedirect("studentLogin.jsp"); return; }
    String eventIdParam = request.getParameter("event_id");
    if(eventIdParam == null) { response.sendRedirect("studentViewEvents.jsp?error=Invalid event"); return; }
    int eventId = Integer.parseInt(eventIdParam);

    // Check if already registered
    PreparedStatement checkPs = con.prepareStatement("SELECT * FROM registration WHERE student_id=? AND event_id=?");
    checkPs.setInt(1, studentId); checkPs.setInt(2, eventId);
    ResultSet checkRs = checkPs.executeQuery();
    if(checkRs.next()) { response.sendRedirect("studentViewEvents.jsp?error=Already registered"); return; }
    checkRs.close(); checkPs.close();

    // Generate unique token
    String token = UUID.randomUUID().toString().replace("-", "").substring(0, 16);
    PreparedStatement ps = con.prepareStatement("INSERT INTO registration (student_id, event_id, qr_token) VALUES (?,?,?)", Statement.RETURN_GENERATED_KEYS);
    ps.setInt(1, studentId); ps.setInt(2, eventId); ps.setString(3, token);
    int inserted = ps.executeUpdate();
    if(inserted > 0) {
        ResultSet keys = ps.getGeneratedKeys();
        int regId = 0; if(keys.next()) regId = keys.getInt(1); keys.close();
        // Send confirmation email (optional)
        String studentEmail = "", eventName = "", eventDate = "", venue = "";
        PreparedStatement pse = con.prepareStatement("SELECT email FROM student WHERE student_id=?"); pse.setInt(1, studentId);
        ResultSet rse = pse.executeQuery(); if(rse.next()) studentEmail = rse.getString("email"); rse.close(); pse.close();
        PreparedStatement psev = con.prepareStatement("SELECT event_name, event_date, venue FROM event WHERE event_id=?"); psev.setInt(1, eventId);
        ResultSet rsev = psev.executeQuery(); if(rsev.next()) { eventName = rsev.getString("event_name"); eventDate = rsev.getString("event_date"); venue = rsev.getString("venue"); } rsev.close(); psev.close();
        String subject = "Registration Confirmed: " + eventName;
        String body = "<h2>Hello " + session.getAttribute("student_name") + ",</h2><p>You have successfully registered for:</p><h3>" + eventName + "</h3><p><b>Date:</b> " + eventDate + "<br><b>Venue:</b> " + venue + "</p><p>Thank you for using EventHub!</p>";
        sendEmail(studentEmail, subject, body);
        response.sendRedirect("registrationSuccess.jsp?reg_id=" + regId);
    } else {
        response.sendRedirect("studentViewEvents.jsp?error=Registration failed");
    }
    ps.close();
%>