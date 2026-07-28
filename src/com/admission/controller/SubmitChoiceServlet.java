package com.admission.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.LocalTime;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/SubmitChoiceServlet")
public class SubmitChoiceServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int studentId = Integer.parseInt(request.getParameter("studentId"));
        int roundNo = Integer.parseInt(request.getParameter("roundNo"));
        int selectedChoice = Integer.parseInt(request.getParameter("allotmentChoice"));

        String url = "jdbc:mysql://localhost:3306/kea_admission";
        String user = "root";
        String pass = "your_password_here";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(url, user, pass);

            // Double Check: Ensure no choice already exists for this composite key
            String verifySql = "SELECT Choice_Type FROM post_allotment_choice WHERE stdid = ? AND round_no = ?";
            PreparedStatement verifyStmt = conn.prepareStatement(verifySql);
            verifyStmt.setInt(1, studentId);
            verifyStmt.setInt(2, roundNo);
            ResultSet rs = verifyStmt.executeQuery();

            if (rs.next()) {
                // Security Check failed: entry already locked down
                rs.close();
                verifyStmt.close();
                conn.close();
                response.sendRedirect("post_allotment.jsp?msg=Error: Choice already locked in!");
                return;
            }
            rs.close();
            verifyStmt.close();

            // Insert into the exact table with current date and time splits
            String insertSql = "INSERT INTO post_allotment_choice (stdid, round_no, Choice_Type, Choice_Date, Choice_Time) VALUES (?, ?, ?, ?, ?)";
            PreparedStatement pstmt = conn.prepareStatement(insertSql);
            
            pstmt.setInt(1, studentId);
            pstmt.setInt(2, roundNo);
            pstmt.setInt(3, selectedChoice);
            
            // Set dynamic current local date and time values
            pstmt.setDate(4, java.sql.Date.valueOf(LocalDate.now()));
            pstmt.setTime(5, java.sql.Time.valueOf(LocalTime.now()));

            pstmt.executeUpdate();
            pstmt.close();
            conn.close();

            // Redirect back with clean success flags
            response.sendRedirect("post_allotment.jsp?msg=Choice Entry Saved Successfully");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Database Insertion Error: " + e.getMessage());
        }
    }
}