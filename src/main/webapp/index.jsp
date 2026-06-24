<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>College Event Management System</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Montserrat:wght@400;500;600;700&display=swap');
        * { margin:0; padding:0; box-sizing:border-box; font-family:'Montserrat',sans-serif; }
        body {
            min-height:100vh; display:flex; flex-direction:column; align-items:center;
            background:linear-gradient(-45deg,#1f3c88,#5563de,#74abe2,#162447);
            background-size:400% 400%; animation:gradientBG 15s ease infinite; color:#fff;
        }
        @keyframes gradientBG { 0%{background-position:0% 50%;} 50%{background-position:100% 50%;} 100%{background-position:0% 50%;} }
        .navbar {
            width:100%; display:flex; justify-content:space-between; align-items:center;
            padding:15px 40px; position:fixed; top:0; left:0; z-index:100;
            background:rgba(0,0,0,0.25); backdrop-filter:blur(12px); border-bottom:1px solid rgba(255,255,255,0.1);
        }
        .logo { font-size:22px; font-weight:700; color:#fff; text-decoration:none; }
        .nav-links a {
            color:#fff; text-decoration:none; margin-left:25px; font-weight:500;
            padding:8px 16px; border-radius:30px; transition:0.3s;
            background:rgba(255,255,255,0.1); border:1px solid rgba(255,255,255,0.2);
        }
        .nav-links a:hover { background:rgba(255,255,255,0.25); transform:translateY(-2px); }
        .container { margin-top:140px; text-align:center; display:flex; flex-direction:column; align-items:center; gap:30px; padding:0 20px; width:100%; }
        h1 { font-size:52px; font-weight:700; text-shadow:2px 2px 12px rgba(0,0,0,0.4); animation:fadeInDown 1s ease; }
        p { font-size:18px; max-width:750px; line-height:1.7; color:#f0f0ff; animation:fadeIn 1.5s ease; }
        @keyframes fadeInDown { 0%{opacity:0; transform:translateY(-30px);} 100%{opacity:1; transform:translateY(0);} }
        @keyframes fadeIn { 0%{opacity:0;} 100%{opacity:1;} }
        .logout-message {
            background:rgba(40,167,69,0.2); border:1px solid #28a745; color:#d4ffd4;
            padding:14px 30px; border-radius:50px; font-weight:500; backdrop-filter:blur(8px);
            animation:slideDown 0.5s ease; margin-bottom:10px;
        }
        @keyframes slideDown { from{opacity:0; transform:translateY(-20px);} to{opacity:1; transform:translateY(0);} }
        .cards-wrapper { display:flex; flex-wrap:wrap; justify-content:center; gap:35px; margin-top:20px; }
        .card {
            background:rgba(255,255,255,0.08); border-radius:30px; backdrop-filter:blur(15px);
            padding:35px 25px; width:280px; text-align:center;
            box-shadow:0 20px 40px rgba(0,0,0,0.4); border:1px solid rgba(255,255,255,0.15);
            transition:0.4s; cursor:default;
        }
        .card:hover { transform:translateY(-12px) scale(1.03); background:rgba(255,255,255,0.15); box-shadow:0 30px 60px rgba(0,0,0,0.5); }
        .card i { font-size:56px; margin-bottom:20px; color:#ffd966; text-shadow:0 0 15px rgba(255,215,0,0.5); }
        .card h3 { font-size:22px; margin-bottom:12px; color:#fff; font-weight:600; }
        .card p { font-size:14px; margin-bottom:25px; color:#e0e0ff; line-height:1.5; }
        .card a {
            display:inline-block; padding:12px 28px; border-radius:40px; font-weight:600; font-size:15px;
            text-decoration:none; color:#fff; background:linear-gradient(135deg,#1f3c88,#3a4fb1);
            border:1px solid rgba(255,255,255,0.2); box-shadow:0 8px 20px rgba(0,0,0,0.3);
            transition:0.3s; letter-spacing:0.5px;
        }
        .card a:hover { background:linear-gradient(135deg,#2a4a9e,#4a5fc9); transform:translateY(-3px); box-shadow:0 15px 30px rgba(0,0,0,0.4); }
        footer {
            width:100%; text-align:center; padding:25px; margin-top:70px; color:#ccc; font-size:14px;
            border-top:1px solid rgba(255,255,255,0.1); background:rgba(0,0,0,0.2); backdrop-filter:blur(5px);
        }
        @media (max-width:900px) {
            .navbar { flex-direction:column; gap:10px; padding:15px 20px; }
            .nav-links a { margin:0 10px; }
            h1 { font-size:38px; }
            .cards-wrapper { flex-direction:column; align-items:center; }
        }
    </style>
</head>
<body>
<div class="navbar">
    <a href="index.jsp" class="logo">🎓 EventHub</a>
    <div class="nav-links">
        <a href="index.jsp">Home</a>
        <a href="viewEvents.jsp">📅 Public Events</a>
        <a href="studentLogin.jsp">Student Login</a>
        <a href="adminLogin.jsp">Admin</a>
    </div>
</div>
<div class="container">
    <% if(request.getParameter("logout") != null && request.getParameter("logout").equals("success")) { %>
        <div class="logout-message"><i class="fas fa-check-circle" style="margin-right:8px;"></i> You have been successfully logged out.</div>
    <% } %>
    <h1>College Event Management System</h1>
    <p>Effortlessly manage all campus events, registrations, and approvals with a modern, professional system designed for students and admins alike.</p>
    <div class="cards-wrapper">
        <div class="card"><i class="fas fa-user-plus"></i><h3>Student Registration</h3><p>Create your account to explore and register for exciting campus events.</p><a href="studentRegister.jsp">Register Now</a></div>
        <div class="card"><i class="fas fa-sign-in-alt"></i><h3>Student Login</h3><p>Access your personalized dashboard and track your event registrations.</p><a href="studentLogin.jsp">Login</a></div>
        <div class="card"><i class="fas fa-user-shield"></i><h3>Admin Panel</h3><p>Manage events, approve registrations, and monitor system activity.</p><a href="adminLogin.jsp">Admin Login</a></div>
        <div class="card"><i class="fas fa-calendar-alt"></i><h3>Public Events</h3><p>Browse all upcoming events without logging in.</p><a href="viewEvents.jsp">View Events</a></div>
    </div>
</div>
<footer>&copy; 2026 College Event Management System. All rights reserved. <span style="opacity:0.6;">| Designed with ❤️ for campus</span></footer>
</body>
</html>