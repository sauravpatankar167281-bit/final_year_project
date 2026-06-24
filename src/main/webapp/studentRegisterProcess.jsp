<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String studentPassword = request.getParameter("password");   // renamed

    if(name == null || name.trim().isEmpty() || email == null || email.trim().isEmpty() || studentPassword == null || studentPassword.trim().isEmpty()) {
        response.sendRedirect("studentRegister.jsp?error=All fields are required");
        return;
    }

    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        // Check if email already exists
        ps = con.prepareStatement("SELECT student_id FROM student WHERE email=?");
        ps.setString(1, email);
        rs = ps.executeQuery();
        if(rs.next()) {
            response.sendRedirect("studentRegister.jsp?error=Email already registered");
            return;
        }
        rs.close(); ps.close();

        // Insert new student
        ps = con.prepareStatement("INSERT INTO student (name, email, password) VALUES (?,?,?)");
        ps.setString(1, name);
        ps.setString(2, email);
        ps.setString(3, studentPassword);
        int inserted = ps.executeUpdate();

        if(inserted > 0) {
            response.sendRedirect("success.jsp?type=registration");
        } else {
            response.sendRedirect("studentRegister.jsp?error=Registration failed");
        }
    } catch(Exception e) {
        e.printStackTrace();
        response.sendRedirect("studentRegister.jsp?error=" + e.getMessage());
    } finally {
        try { if(rs != null) rs.close(); if(ps != null) ps.close(); } catch(Exception e) {}
    }
%>