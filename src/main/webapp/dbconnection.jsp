<%@ page import="java.sql.*" %>
<%
    String url = "jdbc:mysql://localhost:3306/campus_events_db?useSSL=false&serverTimezone=UTC&useUnicode=true&characterEncoding=UTF-8";
    String user = "root";
    String dbPassword = "saurav167281";   // ← change to your MySQL password

    Connection con = null;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(url, user, dbPassword);
        pageContext.setAttribute("dbConnection", con);
    } catch(Exception e) {
        e.printStackTrace();
        throw new RuntimeException("Database connection failed: " + e.getMessage());
    }
%>