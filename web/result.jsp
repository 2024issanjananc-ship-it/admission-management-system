<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // 1. Securely fetch the student ID from the session
    Object studentIdObj = session.getAttribute("current_std_id");
    
    // Redirect to login if the session has expired or user isn't logged in
    if (studentIdObj == null) {
        response.sendRedirect("student_login.jsp");
        return;
    }

    String studentIdStr = studentIdObj.toString();
    boolean isReleased = false;
    String rankMsg = "";
    String studentName = (String) session.getAttribute("student_name");

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");

        // 2. Check the "Master Switch" (is_released)
        Statement st = conn.createStatement();
        ResultSet rsStatus = st.executeQuery("SELECT is_released FROM result_status WHERE status_id = 1");
        if (rsStatus.next()) {
            isReleased = rsStatus.getBoolean("is_released");
        }

        // 3. If Admin has released results, fetch the specific rank
        if (isReleased) {
            PreparedStatement pstmt = conn.prepareStatement("SELECT Streams_rank FROM result WHERE stdid = ?");
            pstmt.setString(1, studentIdStr);
            ResultSet rsRank = pstmt.executeQuery();
            
            if (rsRank.next()) {
                rankMsg = "Your Rank is: # " + rsRank.getInt("Streams_rank");
            } else {
                rankMsg = "Rank data not yet available for ID: " + studentIdStr;
            }
            pstmt.close();
        }
        conn.close();
    } catch (Exception e) {
        rankMsg = "Database Error: " + e.getMessage();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>KEA | View Result</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background: #f4f7f6; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .result-card { background: white; padding: 40px; border-radius: 15px; box-shadow: 0 10px 25px rgba(0,0,0,0.1); text-align: center; max-width: 400px; width: 90%; }
        h2 { color: #003366; margin-bottom: 10px; }
        .welcome { color: #666; margin-bottom: 30px; font-size: 14px; }
        
        .status-box { padding: 20px; border-radius: 10px; margin-bottom: 20px; }
        .pending { background: #fff3cd; color: #856404; border: 1px solid #ffeeba; }
        .success { background: #d4edda; color: #155724; border: 1px solid #c3e6cb; font-size: 22px; font-weight: bold; }
        
        .btn-back { display: inline-block; margin-top: 20px; text-decoration: none; color: #003366; font-weight: bold; border: 1px solid #003366; padding: 10px 20px; border-radius: 5px; transition: 0.3s; }
        .btn-back:hover { background: #003366; color: white; }
    </style>
</head>
<body>

<div class="result-card">
    <h2>Entrance Result</h2>
    <p class="welcome">Candidate: <strong><%= (studentName != null) ? studentName : "Student" %></strong></p>

    <% if (!isReleased) { %>
        <div class="status-box pending">
            <div style="font-size: 40px;">⏳</div>
            <p><strong>Results Under Process</strong></p>
            <p style="font-size: 13px;">The KEA authorities haven't published the ranks yet. Please check back later.</p>
        </div>
    <% } else { %>
        <div class="status-box success">
            <%= rankMsg %>
        </div>
        <p style="color: #666;">Congratulations on your performance!</p>
    <% } %>

    <a href="student_dashboard.jsp" class="btn-back">Return to Dashboard</a>
</div>

</body>
</html>