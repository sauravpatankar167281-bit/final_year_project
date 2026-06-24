<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    String username = request.getParameter("username");
    String adminPassword = request.getParameter("password");
    if(username == null || username.trim().isEmpty() || adminPassword == null || adminPassword.trim().isEmpty()) {
        response.sendRedirect("adminLogin.jsp?error=Username and password required");
        return;
    }
    PreparedStatement ps = null; ResultSet rs = null;
    try {
        ps = con.prepareStatement("SELECT admin_id FROM admin WHERE username=? AND password=?");
        ps.setString(1, username); ps.setString(2, adminPassword);
        rs = ps.executeQuery();
        if(rs.next()) {
            session.setAttribute("admin_id", rs.getInt("admin_id"));
            session.setAttribute("admin_username", username);
            response.sendRedirect("adminDashboard.jsp");
        } else response.sendRedirect("adminLogin.jsp?error=Invalid username or password");
    } catch(Exception e) { e.printStackTrace(); response.sendRedirect("adminLogin.jsp?error=Database error");
    } finally { try { if(rs != null) rs.close(); if(ps != null) ps.close(); } catch(Exception e) {} }
%>