<%@ page import="java.sql.*, com.google.zxing.*, com.google.zxing.qrcode.*, com.google.zxing.common.*, com.google.zxing.client.j2se.*, java.io.*, java.util.Base64" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer studentId = (Integer) session.getAttribute("student_id");
    if(studentId == null) { response.sendRedirect("studentLogin.jsp"); return; }
    String regIdParam = request.getParameter("reg_id");
    if(regIdParam == null) { response.sendRedirect("studentViewEvents.jsp"); return; }
    int regId = Integer.parseInt(regIdParam);
    PreparedStatement ps = con.prepareStatement("SELECT qr_token, event_name FROM registration r JOIN event e ON r.event_id = e.event_id WHERE r.reg_id=? AND r.student_id=?");
    ps.setInt(1, regId); ps.setInt(2, studentId);
    ResultSet rs = ps.executeQuery();
    if(!rs.next()) { response.sendRedirect("studentViewEvents.jsp"); return; }
    String token = rs.getString("qr_token");
    String eventName = rs.getString("event_name");
    rs.close(); ps.close();
    String qrContent = "http://localhost:8080/CEMS/markAttendance.jsp?token=" + token;
    QRCodeWriter qrWriter = new QRCodeWriter();
    BitMatrix bitMatrix = qrWriter.encode(qrContent, BarcodeFormat.QR_CODE, 250, 250);
    ByteArrayOutputStream pngOut = new ByteArrayOutputStream();
    MatrixToImageWriter.writeToStream(bitMatrix, "PNG", pngOut);
    String qrBase64 = Base64.getEncoder().encodeToString(pngOut.toByteArray());
%>
<!DOCTYPE html>
<html>
<head><title>Registration Successful</title><style>/* same style */</style></head>
<body><div class="card"><h2>✅ Registration Successful!</h2><p>Your QR code for event entry:</p><img src="data:image/png;base64,<%= qrBase64 %>"><p>Show this QR code at the event entrance.</p><a href="myEvents.jsp" class="btn">Go to My Events</a></div></body>
</html>