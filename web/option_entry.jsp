<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // 1. Session Check
    Object studentIdObj = session.getAttribute("current_std_id");
    if (studentIdObj == null) {
        response.sendRedirect("student_login.jsp");
        return;
    }
    
    // Ensure we handle stdId as the correct type (Your DB shows it as INT)
    String stdIdStr = studentIdObj.toString();
    String studentName = (session.getAttribute("student_name") != null) ? session.getAttribute("student_name").toString() : "Candidate";
    
    String studentStream = ""; 
    boolean alreadyFinalized = false;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");
        
        // 2. Fetch Stream - Using TRIM() to remove accidental spaces
        PreparedStatement psStream = conn.prepareStatement("SELECT TRIM(Streams) FROM student WHERE stdid = ?");
        psStream.setString(1, stdIdStr);
        ResultSet rsStream = psStream.executeQuery();
        if(rsStream.next()) {
            studentStream = rsStream.getString(1);
        }

        // 3. Check Finalized
        PreparedStatement psFinal = conn.prepareStatement("SELECT COUNT(*) FROM option_entry WHERE stdid = ? AND finalized = 1");
        psFinal.setString(1, stdIdStr);
        ResultSet rsFinal = psFinal.executeQuery();
        if(rsFinal.next() && rsFinal.getInt(1) > 0) {
            alreadyFinalized = true;
        }
        conn.close();
    } catch(Exception e) { 
        e.printStackTrace(); 
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>KEA | Option Entry</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background: #f4f7f6; padding: 20px; }
        .container { background: white; max-width: 850px; margin: auto; padding: 30px; border-radius: 15px; box-shadow: 0 5px 20px rgba(0,0,0,0.1); }
        h2 { color: #003366; text-align: center; border-bottom: 2px solid #eee; padding-bottom: 15px; }
        .info-bar { background: #e9ecef; padding: 10px; border-radius: 5px; margin-bottom: 20px; font-size: 0.9em; display: flex; justify-content: space-between; }
        .msg-done { background: #d4edda; color: #155724; padding: 20px; border-radius: 10px; text-align: center; border: 1px solid #c3e6cb; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 12px; text-align: left; }
        th { background: #003366; color: white; }
        .form-group { margin-bottom: 15px; }
        label { font-weight: bold; display: block; margin-bottom: 5px; }
        select, input { width: 100%; padding: 10px; border: 1px solid #ccc; border-radius: 5px; box-sizing: border-box; }
        .btn { padding: 12px 25px; border: none; border-radius: 5px; cursor: pointer; font-weight: bold; width: 100%; font-size: 16px; }
        .btn-add { background: #003366; color: white; margin-top: 10px; }
        .btn-finish { background: #28a745; color: white; margin-top: 20px; }
    </style>
</head>
<body>

<div class="container">
    <h2>Option Entry Portal</h2>
    
    <div class="info-bar">
        <span>Candidate: <strong><%= studentName %></strong></span>
        <span>Stream: <strong><%= (studentStream.isEmpty()) ? "NOT FOUND" : studentStream %></strong></span>
    </div>

    <% if (alreadyFinalized) { %>
        <div class="msg-done">
            <h3>✅ Submission Locked</h3>
            <p>Your choices are saved and finalized.</p>
        </div>
        
        <table>
            <tr><th>Preference</th><th>College ID</th><th>Branch</th></tr>
            <%
                try {
                    Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");
                    PreparedStatement ps = conn.prepareStatement("SELECT * FROM option_entry WHERE stdid = ? ORDER BY Preference ASC");
                    ps.setString(1, stdIdStr);
                    ResultSet rs = ps.executeQuery();
                    while(rs.next()) {
                        out.println("<tr><td>" + rs.getInt("Preference") + "</td><td>" + rs.getInt("clgid") + "</td><td>" + rs.getString("Branch") + "</td></tr>");
                    }
                    conn.close();
                } catch(Exception e) { }
            %>
        </table>
        <div style="text-align: center; margin-top: 20px;"><a href="student_dashboard.jsp">← Back</a></div>

    <% } else { %>
        <form action="SaveOptionServlet" method="POST">
            <div class="form-group">
                <label>Preference Order:</label>
                <input type="number" name="priority" required min="1">
            </div>

            <div class="form-group">
                <label>Select College:</label>
                <select name="clgid" required>
                    <% if(studentStream.isEmpty()) { %>
                        <option value="">Error: No stream found for this student</option>
                    <% } else { %>
                        <option value="">-- Select a <%= studentStream %> College --</option>
                        <%
                            try {
                                Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");
                                // CASE INSENSITIVE SEARCH
                                PreparedStatement ps = conn.prepareStatement("SELECT clgid, Name FROM college WHERE UPPER(Type) = UPPER(?)");
                                ps.setString(1, studentStream);
                                ResultSet rs = ps.executeQuery();
                                int count = 0;
                                while(rs.next()) {
                                    count++;
                                    out.println("<option value='" + rs.getInt("clgid") + "'>" + rs.getString("Name") + "</option>");
                                }
                                if(count == 0) {
                                    out.println("<option value=''>No colleges found for stream: " + studentStream + "</option>");
                                }
                                conn.close();
                            } catch(Exception e) { out.println("<option>Error: "+e.getMessage()+"</option>"); }
                        %>
                    <% } %>
                </select>
            </div>

            <div class="form-group">
                <label>Branch:</label>
                <% if (studentStream.equalsIgnoreCase("Engineering")) { %>
                    <select name="branch" required>
                        <option value="ISE">Information Science</option>
                        <option value="CSE">Computer Science</option>
                        <option value="ECE">Electronics</option>
                    </select>
                <% } else { %>
                    <input type="text" name="branch" value="<%= (studentStream.equalsIgnoreCase("Medical")) ? "MBBS" : "B.Arch" %>" readonly>
                <% } %>
            </div>

            <button type="submit" name="action" value="add" class="btn btn-add">Add Priority</button>
        </form>

        <form action="SaveOptionServlet" method="POST">
            <button type="submit" name="action" value="finalize" class="btn btn-finish" onclick="return confirm('Finalize?')">Finalize</button>
        </form>
    <% } %>
</div>
</body>
</html>