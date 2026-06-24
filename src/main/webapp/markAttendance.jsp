<%@ page import="java.sql.*" %>
<%@ include file="dbconnection.jsp" %>
<%
    String token = request.getParameter("token");
    if (token == null || token.trim().isEmpty()) {
        out.print("❌ No token provided");
        return;
    }

    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        // Find registration by token
        ps = con.prepareStatement("SELECT reg_id, student_id, event_id FROM registration WHERE qr_token=?");
        ps.setString(1, token);
        rs = ps.executeQuery();
        if (!rs.next()) {
            out.print("❌ Invalid QR code – registration not found");
            return;
        }
        int regId = rs.getInt("reg_id");
        int studentId = rs.getInt("student_id");
        int eventId = rs.getInt("event_id");
        rs.close(); ps.close();

        // Check if already marked attendance
        ps = con.prepareStatement("SELECT attendance_id, checked_in_at FROM attendance WHERE registration_id=?");
        ps.setInt(1, regId);
        rs = ps.executeQuery();
        if (rs.next()) {
            Timestamp t = rs.getTimestamp("checked_in_at");
            out.print("⚠️ Attendance already marked at " + t);
            return;
        }
        rs.close(); ps.close();

        // Insert attendance
        ps = con.prepareStatement("INSERT INTO attendance (registration_id, student_id, event_id) VALUES (?,?,?)");
        ps.setInt(1, regId);
        ps.setInt(2, studentId);
        ps.setInt(3, eventId);
        int inserted = ps.executeUpdate();
        if (inserted > 0) {
            out.print("✅ Attendance marked successfully!");
        } else {
            out.print("❌ Failed to mark attendance");
        }
    } catch (Exception e) {
        e.printStackTrace();
        out.print("❌ Server error: " + e.getMessage());
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (ps != null) ps.close(); } catch (Exception e) {}
    }
%>