<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Student Registration | College Event Management</title>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Montserrat',sans-serif; }
        body {
            min-height:100vh; background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);
            display:flex; justify-content:center; align-items:center; padding:20px;
        }
        .register-container {
            width:100%; max-width:480px; background:rgba(255,255,255,0.1); backdrop-filter:blur(20px);
            border-radius:30px; padding:50px 40px; box-shadow:0 25px 50px rgba(0,0,0,0.3);
            border:1px solid rgba(255,255,255,0.2); animation:slideUp 0.8s ease-out;
        }
        @keyframes slideUp { from{opacity:0; transform:translateY(30px);} to{opacity:1; transform:translateY(0);} }
        h2 { color:white; font-size:32px; font-weight:700; text-align:center; margin-bottom:30px; }
        .form-group { margin-bottom:20px; }
        .form-group input {
            width:100%; padding:16px; border-radius:12px; border:1px solid rgba(255,255,255,0.2);
            background:rgba(255,255,255,0.05); color:white; font-size:15px; outline:none; transition:0.3s;
        }
        .form-group input::placeholder { color:rgba(255,255,255,0.6); }
        .form-group input:focus { border-color:#667eea; box-shadow:0 0 14px rgba(102,126,234,0.5); background:rgba(255,255,255,0.08); }
        button {
            width:100%; padding:16px; border-radius:12px; border:none;
            background:linear-gradient(135deg,#667eea,#764ba2); color:white; font-weight:700; font-size:16px;
            cursor:pointer; transition:0.3s; box-shadow:0 8px 28px rgba(0,0,0,0.3);
        }
        button:hover { transform:translateY(-3px); box-shadow:0 12px 40px rgba(0,0,0,0.4); }
        .error {
            background:rgba(220,53,69,0.2); border:1px solid #dc3545; color:#ff9999;
            padding:12px; border-radius:8px; margin-bottom:20px; text-align:center;
        }
        .links { text-align:center; margin-top:20px; }
        .links a { color:white; text-decoration:none; font-size:14px; transition:0.3s; }
        .links a:hover { text-decoration:underline; color:#ddd; }
    </style>
</head>
<body>
<div class="register-container">
    <h2>Student Registration</h2>
    <% if(request.getParameter("error") != null) { %>
        <div class="error"><%= request.getParameter("error") %></div>
    <% } %>
    <form action="studentRegisterProcess.jsp" method="post">
        <div class="form-group"><input type="text" name="name" placeholder="Full Name" required></div>
        <div class="form-group"><input type="email" name="email" placeholder="Email Address" required></div>
        <div class="form-group"><input type="password" name="password" placeholder="Password" required></div>
        <button type="submit">Register</button>
    </form>
    <div class="links">
        <a href="studentLogin.jsp">Already registered? Login</a><br>
        <a href="index.jsp">Back to Home</a>
    </div>
</div>
</body>
</html>