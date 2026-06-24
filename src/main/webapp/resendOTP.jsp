<%@ page import="java.sql.*, java.util.Random" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="sendMail.jsp" %>
<%
    Integer studentId = (Integer) session.getAttribute("otp_student_id");
    if(studentId == null) {
        response.sendRedirect("studentLogin.jsp");
        return;
    }

    String studentName = (String) session.getAttribute("otp_student_name");
    String email = (String) session.getAttribute("otp_email");

    if(email == null) {
        response.sendRedirect("studentLogin.jsp?error=Session expired. Please login again.");
        return;
    }

    Random rand = new Random();
    int otp = 100000 + rand.nextInt(900000);

    session.setAttribute("otp_" + studentId, otp);
    session.setAttribute("otp_expiry_" + studentId, System.currentTimeMillis() + 5 * 60 * 1000);

    String subject = "Your New OTP for EventHub Login";
    String body = "<h2>Hello " + studentName + ",</h2>"
                + "<p>Your new OTP is:</p>"
                + "<h1 style='font-size:32px; color:#007bff;'>" + otp + "</h1>"
                + "<p>Valid for 5 minutes.</p>";
    sendEmail(email, subject, body);

    response.sendRedirect("verifyOTP.jsp?msg=OTP resent successfully");
%>