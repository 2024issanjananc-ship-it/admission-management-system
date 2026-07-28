<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if (session.getAttribute("current_std_id") == null) {
        response.sendRedirect("student_login.jsp");
        return; 
    }

    String rawId = session.getAttribute("current_std_id").toString();
    Integer studentId = Integer.parseInt(rawId);
    boolean isReleased = false;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");
        Statement st = conn.createStatement();
        ResultSet rs = st.executeQuery("SELECT is_released FROM result_status WHERE status_id = 1");
        if (rs.next()) { isReleased = rs.getBoolean("is_released"); }
        conn.close();
    } catch (Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Student Dashboard</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background-color: #f0f2f5; margin: 0; }
        .navbar { background: #003366; color: white; padding: 15px 30px; display: flex; justify-content: space-between; align-items: center; }
        .container { max-width: 1100px; margin: 40px auto; padding: 0 20px; }
        .welcome-section { background: white; padding: 20px; border-radius: 10px; margin-bottom: 30px; box-shadow: 0 2px 5px rgba(0,0,0,0.1); }
        .dashboard-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px; }
        .card { background: white; padding: 30px; border-radius: 12px; text-decoration: none; color: #333; text-align: center; box-shadow: 0 4px 6px rgba(0,0,0,0.1); border-top: 5px solid #003366; transition: 0.3s; }
        .card:hover { transform: translateY(-5px); background: #f8fbff; }
        .card.disabled { opacity: 0.6; cursor: not-allowed; border-top-color: #ccc; }
        .logout-btn { background: #ff4d4d; color: white; padding: 8px 15px; border-radius: 5px; text-decoration: none; font-weight: bold; }
    </style>
</head>
<body>
    <div class="navbar">
        <div style="font-size: 20px; font-weight: bold;">KEA Admission Portal</div>
        <a href="logout.jsp" class="logout-btn">Logout</a>
    </div>
    <div class="container">
        <div class="welcome-section">
            <h2>Welcome, <%= session.getAttribute("student_name") %>!</h2>
            <p><strong>Student ID:</strong> <%= studentId %></p>
        </div>
        <div class="dashboard-grid">
            <a href="application.jsp" class="card"><h3>📝 Application</h3><p>View your academic history.</p></a>
            <a href="HallTicketServlet" class="card"><h3>🎫 Hall Ticket</h3><p>Download exam pass.</p></a>
            <a href="result.jsp" class="card"><h3>📊 View Result</h3><p>Check marks and rank.</p></a>
            <% if (isReleased) { %>
                <a href="option_entry.jsp" class="card"><h3>⚙️ Option Entry</h3><p>Select preferences.</p></a>
            <% } else { %>
                <div class="card disabled"><h3>🔒 Option Entry</h3><p>Locked until results.</p></div>
            <% } %>
            <a href="view_status.jsp" class="card"><h3>🔍 View Status</h3><p>Check seat allotment details.</p></a>
            <a href="post_allotment.jsp" class="card"><h3>✅ Post Allotment</h3><p>Confirm and pay fees.</p></a>
        </div>
    </div>
</body>
</html>