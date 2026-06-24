<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Integer studentId = (Integer) session.getAttribute("otp_student_id");
    if(studentId == null) {
        response.sendRedirect("studentLogin.jsp");
        return;
    }

    String enteredOTP = request.getParameter("otp");
    if(enteredOTP == null || enteredOTP.isEmpty()) {
        response.sendRedirect("verifyOTP.jsp?error=Please enter OTP");
        return;
    }

    Integer storedOTP = (Integer) session.getAttribute("otp_" + studentId);
    Long expiry = (Long) session.getAttribute("otp_expiry_" + studentId);

    if(storedOTP == null || expiry == null) {
        response.sendRedirect("studentLogin.jsp?error=OTP expired or not found. Please login again.");
        return;
    }

    if(System.currentTimeMillis() > expiry) {
        session.removeAttribute("otp_" + studentId);
        session.removeAttribute("otp_expiry_" + studentId);
        response.sendRedirect("studentLogin.jsp?error=OTP expired. Please login again.");
        return;
    }

    if(storedOTP == Integer.parseInt(enteredOTP)) {
        session.setAttribute("student_id", studentId);
        session.setAttribute("student_name", session.getAttribute("otp_student_name"));

        session.removeAttribute("otp_" + studentId);
        session.removeAttribute("otp_expiry_" + studentId);
        session.removeAttribute("otp_student_id");
        session.removeAttribute("otp_student_name");
        session.removeAttribute("otp_email");

        response.sendRedirect("studentViewEvents.jsp");
    } else {
        response.sendRedirect("verifyOTP.jsp?error=Invalid OTP");
    }
%>