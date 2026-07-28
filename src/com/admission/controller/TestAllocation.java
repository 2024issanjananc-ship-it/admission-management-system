package com.admission.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/TestAllocation")
public class TestAllocation extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();

        // 1. Your 6 dedicated centers
        String[] centers = {
            "Sadvidya College Mysuru", 
            "Teresian College Mysuru", 
            "JSS College Bengaluru", 
            "Manipal College Hassan", 
            "Govt PU College Bidar", 
            "Chaitanya College Chitradurga"
        };

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");

            // 2. Clear previous allocations to avoid "Duplicate Entry" errors during testing
            Statement clearStmt = conn.createStatement();
            clearStmt.executeUpdate("DELETE FROM exam_center");

            // 3. Get all 15 students from your student table
            String getStudents = "SELECT stdid FROM student";
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(getStudents);

            // 4. Prepare the assignment query
            String assignSQL = "INSERT INTO exam_center (stdid, Name, Date, Time) VALUES (?, ?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(assignSQL);

            int i = 0;
            while (rs.next()) {
                int studentId = rs.getInt("stdid");
                
                // ALGORITHM: Use modulo (%) to cycle through the 6 centers
                String assignedCenter = centers[i % centers.length];

                ps.setInt(1, studentId);
                ps.setString(2, assignedCenter);
                ps.setString(3, "2026-06-25"); // Exam Date
                ps.setString(4, "10:30:00");   // Exam Time
                ps.addBatch(); 

                i++;
            }
            
            ps.executeBatch(); // Efficiently inserts all 15 records
            
            out.println("<html><body>");
            out.println("<h2>Allocation Successful!</h2>");
            out.println("<p>Assigned " + i + " students to " + centers.length + " centers.</p>");
            out.println("<a href='admin_dashboard.jsp</a>");
            out.println("</body></html>");

            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
            out.println("Error during allocation: " + e.getMessage());
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}