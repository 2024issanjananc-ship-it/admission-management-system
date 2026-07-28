<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Security check to ensure user is logged in
    if (session.getAttribute("current_std_id") == null) {
        response.sendRedirect("student_login.jsp");
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admission Application Form</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background-color: #f4f7f6; padding: 20px; }
        .form-container { max-width: 600px; margin: auto; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 5px 15px rgba(0,0,0,0.1); }
        h2 { color: #003366; text-align: center; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; }
        input, select { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 5px; box-sizing: border-box; }
        .btn { width: 100%; padding: 12px; background: #003366; color: white; border: none; border-radius: 5px; cursor: pointer; font-size: 16px; margin-top: 10px; }
        .btn:hover { background: #002244; }
    </style>
</head>
<body>

<div class="form-container">
    <h2>Student Application Form</h2>
    <form action="ApplicationServlet" method="post">
        
        <div class="form-group">
            <label>Student ID (Read Only)</label>
            <input type="text" name="stdid" value="<%= session.getAttribute("current_std_id") %>" readonly>
        </div>

        <div class="form-group">
            <label>Full Name</label>
            <input type="text" name="Name" value="<%= session.getAttribute("student_name") %>" required>
        </div>

        <div class="form-group">
            <label>Email Address</label>
            <input type="email" name="Email" placeholder="example@gmail.com" required>
        </div>

        <div class="form-group">
            <label>Date of Birth</label>
            <input type="date" name="DOB" required>
        </div>

        <div class="form-group">
            <label>Category</label>
            <select name="category">
                <option value="GM">General Merit (GM)</option>
                <option value="OBC">OBC</option>
                <option value="SC">SC</option>
                <option value="ST">ST</option>
            </select>
        </div>

        <div class="form-group">
            <label>Phone Number</label>
            <input type="tel" name="Phone" placeholder="10 Digit Number" pattern="[0-9]{10}" required>
        </div>

        <div class="form-group">
            <label>Applied Stream</label>
            <select name="streams">
                <option value="Engineering">Engineering</option>
                <option value="Medical">Medical</option>
                <option value="Architecture">Architecture</option>
            </select>
        </div>

        <button type="submit" class="btn">Submit Application</button>
    </form>
</div>

</body>
</html>