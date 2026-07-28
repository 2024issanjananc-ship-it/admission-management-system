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

@WebServlet("/ApplicationServlet")
public class ApplicationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();

        // 1. Get data from application.jsp (CRITICAL: Case sensitivity corrected)
        String stdid = request.getParameter("stdid");    // name="stdid"
        String name = request.getParameter("Name");      // name="Name"
        String email = request.getParameter("Email");    // name="Email"
        String dob = request.getParameter("DOB");        // name="DOB"
        String category = request.getParameter("category"); // name="category"
        String phone = request.getParameter("Phone");    // name="Phone"
        String streams = request.getParameter("streams"); // name="streams"

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");

            // 2. Update logic: Using your DB column names (Name, Email, DOB, Category, Phone, Streams)
            String sql = "UPDATE student SET Name=?, Email=?, DOB=?, Category=?, Phone=?, Streams=? WHERE stdid=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            
            // 3. Mapping variables to indices 1-7
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, dob);
            ps.setString(4, category);
            ps.setString(5, phone);
            ps.setString(6, streams);
            ps.setInt(7, Integer.parseInt(stdid));

            int rows = ps.executeUpdate();

            if (rows > 0) {
                // Success redirect
                out.println("<script>alert('Application Updated Successfully!'); window.location='student_dashboard.jsp';</script>");
            } else {
                out.println("<h3>Error: No record found for ID " + stdid + "</h3>");
            }
            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
            out.println("<h3>Database Error: " + e.getMessage() + "</h3>");
        }
    }
}