<%
    session.invalidate();
    response.sendRedirect("index.jsp?logout=success");
%>