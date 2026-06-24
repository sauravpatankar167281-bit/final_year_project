<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    Integer studentId = (Integer) session.getAttribute("otp_student_id");
    if(studentId == null) {
        response.sendRedirect("studentLogin.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Verify OTP</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Montserrat:wght@300;400;600&display=swap');
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Montserrat',sans-serif; }
        body {
            min-height:100vh; background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);
            display:flex; justify-content:center; align-items:center; padding:20px;
        }
        .otp-container {
            width:100%; max-width:420px; background:rgba(255,255,255,0.1);
            backdrop-filter:blur(20px); border-radius:30px; padding:50px 40px;
            box-shadow:0 25px 50px rgba(0,0,0,0.3); border:1px solid rgba(255,255,255,0.2);
            text-align:center;
        }
        h2 { color:white; margin-bottom:20px; }
        p { color:#e0e0ff; margin-bottom:30px; }
        input {
            width:100%; padding:16px; border-radius:12px; border:1px solid rgba(255,255,255,0.2);
            background:rgba(255,255,255,0.05); color:white; font-size:20px;
            text-align:center; letter-spacing:8px; outline:none; margin-bottom:20px;
        }
        button {
            width:100%; padding:16px; border-radius:12px; border:none;
            background:linear-gradient(135deg,#667eea,#764ba2); color:white;
            font-weight:700; font-size:16px; cursor:pointer; transition:0.3s;
        }
        button:hover { transform:translateY(-3px); }
        .resend { margin-top:20px; color:#ccc; font-size:14px; }
        .resend a { color:white; }
        .error { color:#ffb3b3; margin-bottom:15px; }
        .success { color:#98ff98; margin-bottom:15px; }
    </style>
</head>
<body>
    <div class="otp-container">
        <h2>Enter OTP</h2>
        <p>We've sent a 6-digit code to your email.</p>
        <% if(request.getParameter("error") != null) { %>
            <div class="error"><%= request.getParameter("error") %></div>
        <% } %>
        <% if(request.getParameter("msg") != null) { %>
            <div class="success"><%= request.getParameter("msg") %></div>
        <% } %>
        <form action="verifyOTPProcess.jsp" method="post">
            <input type="text" name="otp" maxlength="6" pattern="\d{6}" title="Enter 6-digit OTP" required autofocus>
            <button type="submit">Verify</button>
        </form>
        <div class="resend">
            Didn't receive? <a href="resendOTP.jsp">Resend OTP</a>
        </div>
    </div>
</body>
</html>