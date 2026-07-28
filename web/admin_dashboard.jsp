<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>KEA Admin Dashboard</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, sans-serif; background: #f4f7f6; margin: 0; padding: 20px; }
        .header { text-align: center; color: #003366; border-bottom: 2px solid #003366; padding-bottom: 10px; }
        .msg-bar { max-width: 1200px; margin: 20px auto; padding: 15px; background: #d4edda; color: #155724; border-radius: 5px; text-align: center; font-weight: bold; }
        .admin-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 20px; max-width: 1200px; margin: 0 auto 40px auto; }
        .admin-card { background: white; padding: 20px; border-radius: 10px; text-align: center; text-decoration: none; color: #333; box-shadow: 0 4px 6px rgba(0,0,0,0.1); border-top: 5px solid #003366; transition: 0.3s; }
        .admin-card:hover { transform: translateY(-5px); box-shadow: 0 6px 12px rgba(0,0,0,0.15); }
        .table-container { max-width: 1100px; margin: 0 auto; background: white; padding: 20px; border-radius: 10px; box-shadow: 0 4px 10px rgba(0,0,0,0.1); }
        
        /* Flexbox header container to align control action buttons next to heading */
        .table-header-actions { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .action-btn-group { display: flex; gap: 10px; }
        
        .btn-action { padding: 10px 18px; border-radius: 5px; font-weight: bold; text-decoration: none; color: white; border: none; cursor: pointer; transition: 0.2s; }
        .btn-recalculate { background: #007bff; }
        .btn-recalculate:hover { background: #0056b3; }
        .btn-release { background: #dc3545; }
        .btn-release:hover { background: #bd2130; }

        table { width: 100%; border-collapse: collapse; }
        th, td { padding: 12px; border: 1px solid #eee; text-align: left; }
        th { background: #003366; color: white; text-transform: uppercase; font-size: 14px; }
    </style>
</head>
<body>

<div class="header"><h1>KEA Management Portal</h1></div>
<a href="logout.jsp" style="display:block; text-align:center; margin-bottom:20px; color:#dc3545; text-decoration:none; font-weight:bold;">Logout System</a>

<%-- Handle feedback message alerts --%>
<% if(request.getParameter("msg") != null) { %>
    <div class="msg-bar"><%= request.getParameter("msg") %></div>
<% } else if(request.getAttribute("msg") != null) { %>
    <div class="msg-bar"><%= request.getAttribute("msg") %></div>
<% } %>

<%-- The Core Upper Command Action Navigation Cards Grid --%>
<div class="admin-grid">
    <a href="TestAllocation" class="admin-card"><h3>🎯 Exam Centers</h3></a>
    <a href="GenerateRankServlet" class="admin-card"><h3>🏆 Generate Ranks</h3></a>
    
    <form action="AllotmentServlet" method="post" style="display:contents;">
        <button type="submit" class="admin-card" style="width:100%; cursor:pointer; border-top-color:#28a745; border-left:none; border-right:none; border-bottom:none; background:white; font-size: inherit;">
            <h3>🏢 Run Seat Allotment</h3>
            <p>Assign Colleges (Round 1)</p>
        </button>
    </form>

    <form action="RoundTwoAllotmentServlet" method="post" style="display:contents;" onsubmit="return confirm('Run Round 2 Allotment? Make sure all students have submitted their post-allotment choice first.');">
        <button type="submit" class="admin-card" style="width:100%; cursor:pointer; border-top-color:#fd7e14; border-left:none; border-right:none; border-bottom:none; background:white; font-size: inherit;">
            <h3>🔁 Run Round 2 Allotment</h3>
            <p>Upgrade / Retain Seats (Round 2)</p>
        </button>
    </form>

    <a href="admin_view_status.jsp" class="admin-card" style="border-top-color: #ffc107;"><h3>📊 Student Status</h3></a>
    <a href="admin_dashboard.jsp?view=colleges" class="admin-card" style="border-top-color: #17a2b8;"><h3>🎓 College Matrix</h3></a>
</div>

<%-- The Merit Table displays only when view parameter matches 'students' --%>
<% if ("students".equals(request.getParameter("view"))) { %>
    <div class="table-container">
        
        <div class="table-header-actions">
            <h2 style="color: #003366; margin: 0;">Student Merit Overview</h2>
            
            <div class="action-btn-group">
                <a href="GenerateRankServlet" class="btn-action btn-recalculate">🔄 Recalculate Result</a>
                <a href="ReleaseResultServlet" class="btn-action btn-release">📢 Release Results</a>
            </div>
        </div>

        <table>
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Name</th>
                    <th>Stream</th>
                    <th>Rank</th>
                </tr>
            </thead>
            <tbody>
                <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");
                        
                        // Cleaned up SQL query to fetch ONLY basic student registration data and their generated rankings
                        String sql = "SELECT s.stdid, s.Name AS sname, s.Streams, r.Streams_rank " +
                                     "FROM student s " +
                                     "LEFT JOIN result r ON s.stdid = r.stdid " +
                                     "ORDER BY r.Streams_rank ASC";
                        
                        Statement st = conn.createStatement();
                        ResultSet rs = st.executeQuery(sql);
                        while(rs.next()) {
                %>
                <tr>
                    <td><%= rs.getInt("stdid") %></td>
                    <td><%= rs.getString("sname") %></td>
                    <td><%= rs.getString("Streams") %></td>
                    <td><%= rs.getObject("Streams_rank") != null ? "#" + rs.getInt("Streams_rank") : "Pending" %></td>
                </tr>
                <% 
                        } 
                        conn.close(); 
                    } catch(Exception e) { 
                        out.println("<tr><td colspan='4'>Error: " + e.getMessage() + "</td></tr>"); 
                    } 
                %>
            </tbody>
        </table>
    </div>
<% } %>

</body>
</html>