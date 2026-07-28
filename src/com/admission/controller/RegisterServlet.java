package com.admission.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public RegisterServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Set response type
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        // 1. Get parameters from register.jsp
        String stdId = request.getParameter("stdid");
        String name = request.getParameter("name");
        String password = request.getParameter("password");
        //String email = request.getParameter("email");

        // Database credentials - matching your setup
        String dbUrl = "jdbc:mysql://localhost:3306/kea_admission";
        String dbUser = "root";
        String dbPass = "your_password_here";

        try {
            // 2. Load Driver and Connect
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(dbUrl, dbUser, dbPass);

            // 2b. Check if this stdid is already registered
            String checkSql = "SELECT stdid FROM student WHERE stdid = ?";
            PreparedStatement checkPs = conn.prepareStatement(checkSql);
            checkPs.setInt(1, Integer.parseInt(stdId));
            java.sql.ResultSet checkRs = checkPs.executeQuery();

            if (checkRs.next()) {
                // Already registered - block it, don't insert a duplicate/second row
                out.println("<script type=\"text/javascript\">");
                out.println("alert('This Register Number is already registered. Please login instead.');");
                out.println("location='student_login.jsp';");
                out.println("</script>");
                checkRs.close();
                checkPs.close();
                conn.close();
                return;
            }
            checkRs.close();
            checkPs.close();

            // 3. SQL Query to INSERT new student
            String sql = "INSERT INTO student (stdid, Name, password) VALUES (?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            
            ps.setInt(1, Integer.parseInt(stdId));
            ps.setString(2, name);
            ps.setString(3, password);
            //ps.setString(4, email);

            // 4. Execute the update
            int rowsInserted = ps.executeUpdate();

            if (rowsInserted > 0) {
                // Success: Show alert and redirect to login
                out.println("<script type=\"text/javascript\">");
                out.println("alert('Registration Successful! Welcome " + name + "');");
                out.println("location='student_login.jsp';");
                out.println("</script>");
            }

            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
            out.println("<h3>Error: " + e.getMessage() + "</h3>");
            out.println("<a href='register.jsp'>Try Again</a>");
        }
    }
}