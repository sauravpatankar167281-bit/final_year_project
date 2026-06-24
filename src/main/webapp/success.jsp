<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Success | College Event Management</title>
    <style>
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Montserrat',sans-serif; }
        body {
            min-height:100vh; background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);
            display:flex; justify-content:center; align-items:center; padding:20px;
        }
        .success-box {
            max-width:500px; background:rgba(255,255,255,0.1); backdrop-filter:blur(20px);
            border-radius:30px; padding:60px 40px; text-align:center;
            box-shadow:0 25px 50px rgba(0,0,0,0.3); border:1px solid rgba(255,255,255,0.2);
            animation:pop 0.6s ease-out;
        }
        @keyframes pop { 0%{transform:scale(0.8); opacity:0;} 100%{transform:scale(1); opacity:1;} }
        .success-box h1 { font-size:48px; color:#28a745; margin-bottom:20px; }
        .success-box h2 { color:white; font-size:28px; margin-bottom:15px; }
        .success-box p { color:#e9e9ff; margin-bottom:30px; }
        .btn {
            display:inline-block; padding:14px 30px; border-radius:30px; text-decoration:none;
            font-weight:600; transition:0.3s; margin:5px;
        }
        .btn-primary { background:linear-gradient(135deg,#667eea,#764ba2); color:white; }
        .btn-secondary { background:rgba(255,255,255,0.2); color:white; border:1px solid rgba(255,255,255,0.3); }
        .btn:hover { transform:translateY(-3px); box-shadow:0 10px 25px rgba(0,0,0,0.3); }
    </style>
</head>
<body>
<div class="success-box">
    <h1>✓</h1>
    <h2><% if("registration".equals(request.getParameter("type"))) { %>Registration Successful!<% } else { %>Operation Successful!<% } %></h2>
    <p><% if("registration".equals(request.getParameter("type"))) { %>You can now login with your credentials.<% } else { %>Your action was completed successfully.<% } %></p>
    <a href="studentLogin.jsp" class="btn btn-primary">Login</a>
    <a href="index.jsp" class="btn btn-secondary">Home</a>
</div>
</body>
</html>