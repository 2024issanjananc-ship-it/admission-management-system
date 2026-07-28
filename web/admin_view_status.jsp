<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin - Student Choice Tracking</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, sans-serif; background: #f4f7f6; margin: 0; padding: 20px; }
        .header { text-align: center; color: #003366; border-bottom: 2px solid #003366; padding-bottom: 10px; margin-bottom: 30px; }
        .back-btn { background: #555; color: white; padding: 10px 15px; border-radius: 5px; text-decoration: none; font-weight: bold; font-size: 14px; display: inline-block; margin-bottom: 20px; }
        .back-btn:hover { background: #333; }
        .table-container { max-width: 1200px; margin: 0 auto; background: white; padding: 25px; border-radius: 10px; box-shadow: 0 4px 10px rgba(0,0,0,0.1); }
        h2 { color: #003366; margin-top: 0; }
        table { width: 100%; border-collapse: collapse; margin-top: 15px; }
        th, td { padding: 12px; border: 1px solid #eee; text-align: left; }
        th { background: #003366; color: white; text-transform: uppercase; font-size: 13px; letter-spacing: 0.5px; }
        tr:hover { background-color: #f8f9fa; }
        
        /* Choice Status Badges */
        .badge { padding: 6px 12px; border-radius: 20px; font-weight: bold; font-size: 13px; display: inline-block; }
        .badge-pending { background: #ffeeba; color: #856404; }
        .badge-c1 { background: #d4edda; color: #155724; } /* Accept & Freeze */
        .badge-c2 { background: #cce5ff; color: #004085; } /* Hold & Next Round */
        .badge-c3 { background: #f8d7da; color: #721c24; } /* Refuse & Next Round */
        .badge-c4 { background: #e2e3e5; color: #383d41; } /* Exit Process */
    </style>
</head>
<body>

<div class="header">
    <h1>KEA Management Portal — Administrative Tools</h1>
</div>

<div class="table-container">
    <a href="admin_dashboard.jsp" class="back-btn">⬅ Back to Dashboard</a>

    <%-- Show success/info message passed via redirect, if any --%>
    <% if(request.getParameter("msg") != null) { %>
        <div style="background:#d4edda; color:#155724; padding:12px; border-radius:5px; margin-bottom:15px; font-weight:bold;">
            <%= request.getParameter("msg") %>
        </div>
    <% } %>

    <h2>Detailed Student Status & Choice Logs</h2>
    <p style="color: #666; font-size: 14px;">Real-time audit tracking showing Round Allotments alongside logged Post-Allotment decisions.</p>
    
    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Name</th>
                <th>Stream</th>
                <th>Allotted College</th>
                <th>Branch</th>
                <th>Round No</th>
                <th>Exercised Choice</th>
                <th>Submission Timestamp</th>
            </tr>
        </thead>
        <tbody>
            <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");
                    
                    // Comprehensive SQL Join altered to seamlessly link multi-round tracking across allotments and choices
                    String sql = "SELECT s.stdid, s.Name AS sname, s.Streams, c.Name AS cname, a.Branch, a.round_no AS allot_round, " +
                                 "       ch.round_no AS choice_round, ch.Choice_Type, ch.Choice_Date, ch.Choice_Time " +
                                 "FROM student s " +
                                 "LEFT JOIN student_allotment a ON s.stdid = a.stdid " +
                                 "LEFT JOIN college c ON a.clgid = c.clgid " +
                                 "LEFT JOIN post_allotment_choice ch ON s.stdid = ch.stdid AND a.round_no = ch.round_no " +
                                 "ORDER BY s.stdid ASC, a.round_no ASC";
                    
                    Statement st = conn.createStatement();
                    ResultSet rs = st.executeQuery(sql);
                    while(rs.next()) {
                        String collegeName = rs.getString("cname");
                        String branch = rs.getString("Branch");
                        int roundNo = rs.getInt("allot_round");
                        int choiceType = rs.getInt("Choice_Type");
                        Date cDate = rs.getDate("Choice_Date");
                        Time cTime = rs.getTime("Choice_Time");
            %>
            <tr>
                <td><b><%= rs.getInt("stdid") %></b></td>
                <td><%= rs.getString("sname") %></td>
                <td><%= rs.getString("Streams") %></td>
                <td><%= (collegeName != null) ? collegeName : "<span style='color:#999;'>Not Allotted</span>" %></td>
                <td><%= (branch != null) ? branch : "—" %></td>
                <td><%= (roundNo > 0) ? "Round " + roundNo : "—" %></td>
                <td>
                    <% if (choiceType == 0 && !rs.wasNull()) { %>
                        <span class="badge badge-pending">Pending Action</span>
                    <% } else { 
                        if(choiceType == 1) { %>
                            <span class="badge badge-c1">Choice 1: Accepted & Frozen</span>
                        <% } else if(choiceType == 2) { %>
                            <span class="badge badge-c2">Choice 2: Holding & Next Rd</span>
                        <% } else if(choiceType == 3) { %>
                            <span class="badge badge-c3">Choice 3: Refused & Next Rd</span>
                        <% } else if(choiceType == 4) { %>
                            <span class="badge badge-c4">Choice 4: Exited Track</span>
                        <% } else { %>
                            <span class="badge badge-pending">Pending Action</span>
                        <% } 
                    } %>
                </td>
                <td>
                    <%= (cDate != null && cTime != null) ? cDate + " @ " + cTime : "—" %>
                </td>
            </tr>
            <% 
                    } 
                    conn.close(); 
                } catch(Exception e) { 
                    out.println("<tr><td colspan='8' style='color:red; font-weight:bold;'>Data Loading Error: " + e.getMessage() + "</td></tr>"); 
                } 
            %>
        </tbody>
    </table>
</div>

</body>
</html>