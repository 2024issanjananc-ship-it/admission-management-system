package com.admission.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/GenerateRankServlet")
public class GenerateRankServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            // 1. Connect to your DB
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");

            // 2. The Ranking Algorithm
            // This SQL command tells the database: 
            // "Look at students by their Stream, sort them by Marks (highest first), 
            // and give them a rank number. Then, put that number in the Streams_rank column."
            String sql = "UPDATE result r " +
                         "JOIN (" +
                         "    SELECT s.stdid, RANK() OVER (PARTITION BY s.Streams ORDER BY r.Marks DESC) as calc_rank " +
                         "    FROM student s JOIN result r ON s.stdid = r.stdid" +
                         ") AS rank_data ON r.stdid = rank_data.stdid " +
                         "SET r.Streams_rank = rank_data.calc_rank";

            Statement st = conn.createStatement();
            st.executeUpdate(sql);
            
            conn.close();

            // 3. Go back to the Admin Dashboard to see the results
            response.sendRedirect("admin_dashboard.jsp?view=students");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error: " + e.getMessage());
        }
    }
}