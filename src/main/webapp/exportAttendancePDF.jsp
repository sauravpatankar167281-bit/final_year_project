<%@ page import="java.sql.*, java.io.*, com.itextpdf.text.*, com.itextpdf.text.pdf.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    Integer adminId = (Integer) session.getAttribute("admin_id");
    if(adminId == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    String eventIdParam = request.getParameter("event_id");
    if(eventIdParam == null) {
        response.sendRedirect("attendanceReport.jsp");
        return;
    }
    int eventId = Integer.parseInt(eventIdParam);

    // Get event name
    String eventName = "";
    PreparedStatement ps = con.prepareStatement("SELECT event_name FROM event WHERE event_id=?");
    ps.setInt(1, eventId);
    ResultSet rs = ps.executeQuery();
    if(rs.next()) eventName = rs.getString("event_name");
    rs.close(); ps.close();

    // Set response headers
    response.setContentType("application/pdf");
    response.setHeader("Content-Disposition", "attachment; filename=\"" + eventName + "_attendance.pdf\"");

    // Create PDF document
    Document document = new Document(PageSize.A4.rotate());
    ByteArrayOutputStream baos = new ByteArrayOutputStream();
    PdfWriter.getInstance(document, baos);
    document.open();

    // Title
    Font titleFont = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD);
    Paragraph title = new Paragraph("Attendance Report: " + eventName, titleFont);
    title.setAlignment(Element.ALIGN_CENTER);
    document.add(title);
    document.add(Chunk.NEWLINE);

    // Table with 4 columns
    PdfPTable table = new PdfPTable(4);
    table.setWidthPercentage(100);
    table.setSpacingBefore(10f);
    table.setSpacingAfter(10f);

    // Table headers
    Font headerFont = new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD);
    String[] headers = {"Student ID", "Name", "Email", "Checked In At"};
    for (String h : headers) {
        PdfPCell cell = new PdfPCell(new Phrase(h, headerFont));
        cell.setHorizontalAlignment(Element.ALIGN_CENTER);
        cell.setBackgroundColor(BaseColor.LIGHT_GRAY);
        table.addCell(cell);
    }

    // Fetch attendance data
    ps = con.prepareStatement(
        "SELECT s.student_id, s.name, s.email, a.checked_in_at " +
        "FROM attendance a JOIN student s ON a.student_id = s.student_id " +
        "WHERE a.event_id = ? ORDER BY a.checked_in_at"
    );
    ps.setInt(1, eventId);
    rs = ps.executeQuery();

    Font cellFont = new Font(Font.FontFamily.HELVETICA, 10);
    while(rs.next()) {
        table.addCell(new Phrase(String.valueOf(rs.getInt("student_id")), cellFont));
        table.addCell(new Phrase(rs.getString("name"), cellFont));
        table.addCell(new Phrase(rs.getString("email"), cellFont));
        Timestamp ts = rs.getTimestamp("checked_in_at");
        table.addCell(new Phrase(ts != null ? ts.toString() : "-", cellFont));
    }
    rs.close(); ps.close();

    document.add(table);
    document.close();

    // Write PDF to response
    response.getOutputStream().write(baos.toByteArray());
    response.getOutputStream().flush();
    response.getOutputStream().close();
%>