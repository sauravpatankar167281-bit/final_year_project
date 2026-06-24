<%@ page import="java.sql.*, java.util.Random" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="dbconnection.jsp" %>
<%@ include file="sendMail.jsp" %>
<%
    String email = request.getParameter("email");
    String studentPassword = request.getParameter("password");

    if(email == null || email.trim().isEmpty() || studentPassword == null || studentPassword.trim().isEmpty()) {
        response.sendRedirect("studentLogin.jsp?error=Email and password required");
        return;
    }

    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        ps = con.prepareStatement("SELECT student_id, name FROM student WHERE email=? AND password=?");
        ps.setString(1, email);
        ps.setString(2, studentPassword);
        rs = ps.executeQuery();

        if(rs.next()) {
            int studentId = rs.getInt("student_id");
            String studentName = rs.getString("name");

            Random rand = new Random();
            int otp = 100000 + rand.nextInt(900000);

            session.setAttribute("otp_" + studentId, otp);
            session.setAttribute("otp_expiry_" + studentId, System.currentTimeMillis() + 5 * 60 * 1000);
            session.setAttribute("otp_student_id", studentId);
            session.setAttribute("otp_student_name", studentName);
            session.setAttribute("otp_email", email);

            String subject = "Your OTP for EventHub Login";
            String body = "<h2>Hello " + studentName + ",</h2>"
                        + "<p>Your One-Time Password (OTP) for login is:</p>"
                        + "<h1 style='font-size:32px; color:#007bff;'>" + otp + "</h1>"
                        + "<p>This OTP is valid for 5 minutes.</p>"
                        + "<p>If you did not request this, please ignore.</p>";
            sendEmail(email, subject, body);

            response.sendRedirect("verifyOTP.jsp");
        } else {
            response.sendRedirect("studentLogin.jsp?error=Invalid email or password");
        }
    } catch(Exception e) {
        e.printStackTrace();
        response.sendRedirect("studentLogin.jsp?error=Database error");
    } finally {
        try { if(rs != null) rs.close(); if(ps != null) ps.close(); } catch(Exception e) {}
    }
%>