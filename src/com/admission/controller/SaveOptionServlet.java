package com.admission.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/SaveOptionServlet")
public class SaveOptionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        
        if (session.getAttribute("current_std_id") == null) {
            response.sendRedirect("student_login.jsp");
            return;
        }

        // Convert session ID to int to match your DB 'int' type for stdid
        int stdId = Integer.parseInt(session.getAttribute("current_std_id").toString());
        String action = request.getParameter("action");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");

            if ("add".equals(action)) {
                // Matching your specific column names: Preference, clgid, Branch, Round_No
                int preference = Integer.parseInt(request.getParameter("priority"));
                int clgid = Integer.parseInt(request.getParameter("clgid"));
                String branch = request.getParameter("branch");
                int roundNo = 1; // Defaulting to Round 1 for your demo

                String sql = "INSERT INTO option_entry (stdid, clgid, Branch, Preference, Round_No, finalized) VALUES (?, ?, ?, ?, ?, 0)";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setInt(1, stdId);
                ps.setInt(2, clgid);
                ps.setString(3, branch);
                ps.setInt(4, preference);
                ps.setInt(5, roundNo);
                
                ps.executeUpdate();
                response.sendRedirect("option_entry.jsp");

            } else if ("finalize".equals(action)) {
                // Update finalized status to 1
                String sql = "UPDATE option_entry SET finalized = 1 WHERE stdid = ?";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setInt(1, stdId);
                ps.executeUpdate();
                
                response.sendRedirect("option_entry.jsp");
            }

            conn.close();
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("SQL Error: " + e.getMessage());
        }
    }
}