package com.admission.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String stdId = request.getParameter("stdid");
        String password = request.getParameter("password");
        PrintWriter out = response.getWriter();

        // Database credentials
        String dbUrl = "jdbc:mysql://localhost:3306/kea_admission";
        String dbUser = "root";
        String dbPass = "your_password_here";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);

            // Correct Order: 1. SQL -> 2. Prepare -> 3. Set -> 4. Execute
            // Now checking BOTH stdid and password
            String sql = "SELECT * FROM student WHERE stdid = ? AND password = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, Integer.parseInt(stdId));
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                // Credentials matched! Set session and redirect
                HttpSession session = request.getSession();
                session.setAttribute("current_std_id", stdId);
                session.setAttribute("student_name", rs.getString("Name"));
                response.sendRedirect("student_dashboard.jsp");
            } else {
                // Either ID or password was wrong - don't reveal which (basic good practice)
                out.println("<script>alert('Invalid Student ID or Password'); window.location='student_login.jsp';</script>");
            }
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
            out.println("Error: " + e.getMessage());
        }
    }
}