<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.LocalTime" %>

<%
    // Security Check: Bounce back unauthorized or timed-out user sessions
    if (session.getAttribute("current_std_id") == null) {
        response.sendRedirect("student_login.jsp");
        return; 
    }

    // Capture dynamic session attributes from your login authentication context
    String rawId = session.getAttribute("current_std_id").toString();
    Integer studentId = Integer.parseInt(rawId);
    String studentName = (session.getAttribute("student_name") != null) ? session.getAttribute("student_name").toString() : "Student";

    int currentRound = 1; // Explicit current counseling execution round
    boolean choiceExists = false;
    int savedChoice = 0;
    String savedDate = "";
    String savedTime = "";

    // Step 1: Database inspection utilizing your exact schema mappings
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");
        
        String checkSql = "SELECT Choice_Type, Choice_Date, Choice_Time FROM post_allotment_choice WHERE stdid = ? AND round_no = ?";
        PreparedStatement pstmt = conn.prepareStatement(checkSql);
        pstmt.setInt(1, studentId);
        pstmt.setInt(2, currentRound);
        
        ResultSet rs = pstmt.executeQuery();
        if(rs.next()) {
            choiceExists = true;
            savedChoice = rs.getInt("Choice_Type");
            savedDate = rs.getString("Choice_Date");
            savedTime = rs.getString("Choice_Time");
        }
        rs.close();
        pstmt.close();
        conn.close();
    } catch(Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>KEA - Post Allotment Choice Entry</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background-color: #f0f2f5; margin: 0; }
        .navbar { background: #003366; color: white; padding: 15px 30px; display: flex; justify-content: space-between; align-items: center; }
        .back-btn { background: #555; color: white; padding: 8px 15px; border-radius: 5px; text-decoration: none; font-weight: bold; font-size: 14px; }
        .container { max-width: 800px; margin: 40px auto; padding: 0 20px; }
        
        .content-card { background: white; padding: 35px; border-radius: 12px; box-shadow: 0 4px 10px rgba(0,0,0,0.1); border-top: 5px solid #003366; }
        .header-title { color: #003366; margin-top: 0; border-bottom: 2px solid #eee; padding-bottom: 10px; text-align: center; }
        
        /* Status Notification Banners */
        .info-box { background: #e2e3e5; color: #383d41; padding: 15px; border-radius: 6px; margin-bottom: 25px; border-left: 5px solid #6c757d; font-size: 14px; line-height: 1.5; }
        .success-box { background: #d4edda; color: #155724; padding: 15px; border-radius: 6px; margin-bottom: 25px; border-left: 5px solid #28a745; font-weight: bold; text-align: center; }
        .warning-box { background: #fff3cd; color: #856404; padding: 15px; border-radius: 6px; margin-bottom: 25px; border-left: 5px solid #ffc107; font-weight: bold; font-size: 15px; }
        
        /* Choice Options Layout */
        .choice-option { background: #f8f9fa; padding: 18px; margin: 15px 0; border: 1px solid #dee2e6; border-radius: 8px; display: flex; align-items: flex-start; gap: 15px; cursor: pointer; transition: 0.2s; }
        .choice-option:hover { background: #e9ecef; border-color: #003366; }
        .choice-option input { margin-top: 4px; transform: scale(1.3); cursor: pointer; }
        .option-text strong { color: #003366; font-size: 16px; display: inline-block; margin-bottom: 4px; }
        .option-text p { margin: 0; color: #555; font-size: 14px; }
        
        /* Receipt / Locked Overview Summary Card */
        .receipt-container { background: #fdfdfd; border: 1px solid #ced4da; border-radius: 8px; padding: 25px; margin-top: 20px; box-shadow: inset 0 2px 4px rgba(0,0,0,0.02); }
        .receipt-title { font-size: 18px; font-weight: bold; color: #003366; margin-bottom: 20px; display: block; border-bottom: 1px solid #dee2e6; padding-bottom: 8px; }
        .receipt-item { display: flex; justify-content: space-between; padding: 12px 0; border-bottom: 1px dashed #dee2e6; font-size: 15px; }
        .receipt-item:last-child { border: none; }
        .label { font-weight: bold; color: #555; }
        .value { color: #003366; font-weight: bold; }
        
        .btn-submit { background: #003366; color: white; border: none; padding: 14px; font-size: 16px; font-weight: bold; border-radius: 6px; cursor: pointer; width: 100%; margin-top: 20px; transition: 0.2s; }
        .btn-submit:hover { background: #002244; box-shadow: 0 4px 8px rgba(0,0,0,0.1); }
    </style>
</head>
<body>

    <div class="navbar">
        <div style="font-size: 20px; font-weight: bold;">KEA Admission Portal</div>
        <a href="student_dashboard.jsp" class="back-btn">⬅ Back to Dashboard</a>
    </div>

    <div class="container">
        <div class="content-card">
            <h2 class="header-title">Post-Allotment Choice Entry</h2>

            <%-- Success Alert Parameter Display Handler --%>
            <% if(request.getParameter("msg") != null) { %>
                <div class="success-box">✔ <%= request.getParameter("msg") %></div>
            <% } %>

            <% if (choiceExists) { %>
                <div class="warning-box">
                    📢 SUCCESS: Choice selection process is complete. Your entry details have been safely verified and submitted. Updates are locked.
                </div>
                
                <div class="receipt-container">
                    <span class="receipt-title">Official Acknowledgement Receipt</span>
                    <div class="receipt-item">
                        <span class="label">Student Name:</span>
                        <span class="value"><%= studentName %></span>
                    </div>
                    <div class="receipt-item">
                        <span class="label">Student ID:</span>
                        <span class="value"><%= studentId %></span>
                    </div>
                    <div class="receipt-item">
                        <span class="label">Counseling Allotment Round:</span>
                        <span class="value">Round <%= currentRound %></span>
                    </div>
                    <div class="receipt-item">
                        <span class="label">Exercised Option Choice:</span>
                        <span class="value" style="color: #28a745; font-size: 16px;">
                            <%
                                if(savedChoice == 1) out.print("Choice 1 — Accept Allotted Seat & Freeze");
                                else if(savedChoice == 2) out.print("Choice 2 — Hold Seat & Attend Next Round");
                                else if(savedChoice == 3) out.print("Choice 3 — Refuse Seat & Attend Next Round");
                                else if(savedChoice == 4) out.print("Choice 4 — Exit Counselling Process");
                            %>
                        </span>
                    </div>
                    <div class="receipt-item">
                        <span class="label">Date Submitted:</span>
                        <span class="value"><%= savedDate %></span>
                    </div>
                    <div class="receipt-item">
                        <span class="label">Timestamp Logged:</span>
                        <span class="value"><%= savedTime %></span>
                    </div>
                </div>

            <% } else { %>
                <div class="info-box">
                    <strong>Critical Instructions:</strong> Please read choices 1 through 4 carefully. Once you click submit, your decision is permanently locked to your Student ID and **cannot be modified, edited, or re-entered** under any circumstances.
                </div>

                <form action="SubmitChoiceServlet" method="POST">
                    <input type="hidden" name="studentId" value="<%= studentId %>">
                    <input type="hidden" name="roundNo" value="<%= currentRound %>">
                    
                    <h3 style="color: #333; margin-bottom: 15px;">Exercise Your Option:</h3>

                    <label class="choice-option">
                        <input type="radio" name="allotmentChoice" value="1" required>
                        <div class="option-text">
                            <strong>Choice 1: Accept the allotted seat</strong>
                            <p>I am satisfied with my allotment. I accept and freeze this seat. I will proceed with fee payment and physical college reporting mapping workflows.</p>
                        </div>
                    </label>

                    <label class="choice-option">
                        <input type="radio" name="allotmentChoice" value="2">
                        <div class="option-text">
                            <strong>Choice 2: Hold seat and attend next round</strong>
                            <p>I accept the current seat but wish to participate in the next allotment round for higher preferred college allocations. If an upgrade occurs, this seat is dropped.</p>
                        </div>
                    </label>

                    <label class="choice-option">
                        <input type="radio" name="allotmentChoice" value="3">
                        <div class="option-text">
                            <strong>Choice 3: Refuse allotted seat and attend next round</strong>
                            <p>I completely reject this allotted option, but I want to stay in the counseling pipeline for subsequent rounds to access my remaining higher choices.</p>
                        </div>
                    </label>

                    <label class="choice-option">
                        <input type="radio" name="allotmentChoice" value="4">
                        <div class="option-text">
                            <strong>Choice 4: Exit counseling process</strong>
                            <p>I completely reject the allotted seat and wish to quit the KEA seat allocation process entirely. I will not be mapped to any further rounds.</p>
                        </div>
                    </label>

                    <button type="submit" class="btn-submit" onclick="return confirm('Confirm Selection? You CANNOT change your choice once submitted.');">
                        Confirm & Lock Choice Entry
                    </button>
                </form>
            <% } %>
        </div>
    </div>

</body>
</html>