<!-- student_login.jsp -->
<!DOCTYPE html>
<html>
<head>
    <title>Student Login</title>
    <link rel="stylesheet" type="text/css" href="style.css"> <!-- Use the same CSS from image_a17cc9.png -->
</head>
<body>
    <div class="login-container">
        <h2>Student Login</h2>
        <form action="LoginServlet" method="POST">
            <div class="input-group">
                <label for="stdid">Enter Student ID:</label>
                <input type="text" id="stdid" name="stdid" required placeholder="e.g., 4NI23IS001">
            </div>
            <div class="input-group">
                <label for="password">Enter Password:</label>
                <input type="password" id="password" name="password" required placeholder="Password">
            </div>
            <button type="submit" class="btn student-btn">Login</button>
        </form>

        <!-- For students who don't have a current PUC register number yet -->
        <div style="margin-top: 15px; text-align: center;">
            <p style="margin-bottom: 8px; font-size: 0.9em;">New Student? Don't have a current PUC register number?</p>
            <a href="register.jsp">
                <button type="button" class="btn" style="background:#003366; color:white; width:100%;">Register Using Last Year's PUC Number</button>
            </a>
        </div>

        <!-- Error message display if login fails -->
        <% String error = (String) request.getAttribute("errorMessage"); 
           if(error != null) { %>
            <p style="color:red;"><%= error %></p>
        <% } %>
    </div>
</body>
</html>