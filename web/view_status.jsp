<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if (session.getAttribute("current_std_id") == null) {
        response.sendRedirect("student_login.jsp");
        return; 
    }
    String rawId = session.getAttribute("current_std_id").toString();
    Integer studentId = Integer.parseInt(rawId);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Seat Allotment Status</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background-color: #f0f2f5; padding: 40px; }
        .status-box { max-width: 900px; margin: 0 auto; background: white; padding: 30px; border-radius: 15px; box-shadow: 0 10px 30px rgba(0,0,0,0.1); }
        h2 { color: #003366; border-bottom: 2px solid #eee; padding-bottom: 15px; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        th, td { padding: 15px; border: 1px solid #ddd; text-align: left; }
        th { background-color: #003366; color: white; }
        .no-data { text-align: center; padding: 40px; color: #666; font-size: 1.2em; }
        .back-btn { display: inline-block; margin-top: 20px; color: #003366; text-decoration: none; font-weight: bold; }
    </style>
</head>
<body>

<div class="status-box">
    <h2>Admission & Allotment Status</h2>
    
    <%
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");
            
            // ALTERED SQL: Order by round_no DESC and LIMIT 1 to always present the latest processing round details dynamically
            String sql = "SELECT s.stdid, s.Name AS std_name, c.Name AS clg_name, a.Branch, a.round_no " +
                         "FROM student s " +
                         "JOIN student_allotment a ON s.stdid = a.stdid " +
                         "JOIN college c ON a.clgid = c.clgid " +
                         "WHERE s.stdid = ? " +
                         "ORDER BY a.round_no DESC LIMIT 1";
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, studentId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
    %>
                <table>
                    <tr><th>Student ID</th><td><%= rs.getInt("stdid") %></td></tr>
                    <tr><th>Student Name</th><td><%= rs.getString("std_name") %></td></tr>
                    <tr><th>Allotted College</th><td style="color: #28a745; font-weight: bold;"><%= rs.getString("clg_name") %></td></tr>
                    <tr><th>Branch</th><td><%= rs.getString("Branch") %></td></tr>
                    <tr><th>Round Number</th><td>Round <%= rs.getInt("round_no") %></td></tr>
                    <tr><th>Status</th><td style="color: #28a745; font-weight: bold;">SEAT ALLOTTED</td></tr>
                </table>
    <%
            } else {
    %>
                <div class="no-data">
                    <p>No seat has been allotted to you yet.</p>
                    <p style="font-size: 0.8em;">Please ensure you have completed Option Entry and wait for the official round results.</p>
                </div>
    <%
            }
            conn.close();
        } catch (Exception e) {
            out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
        }
    %>
    
    <a href="student_dashboard.jsp" class="back-btn">← Back to Dashboard</a>
</div>

</body>
</html>