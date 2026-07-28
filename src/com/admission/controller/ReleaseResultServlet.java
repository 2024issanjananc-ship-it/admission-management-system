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

@WebServlet("/ReleaseResultServlet")
public class ReleaseResultServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public ReleaseResultServlet() {
        super();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Database credentials - matching your dashboard
        String url = "jdbc:mysql://localhost:3306/kea_admission";
        String user = "root";
        String pass = "your_password_here";

        try {
            // 1. Load Driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(url, user, pass);

            // 2. Query to release results (Master Switch)
            // This assumes you created the result_status table earlier
            String sql = "UPDATE result_status SET is_released = true WHERE status_id = 1";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            
            int rowsUpdated = pstmt.executeUpdate();
            
            pstmt.close();
            conn.close();

            // 3. Redirect back to Admin Dashboard with a message
            if (rowsUpdated > 0) {
                response.sendRedirect("admin_dashboard.jsp?view=students&msg=Results Released Successfully!");
            } else {
                response.sendRedirect("admin_dashboard.jsp?view=students&msg=Error: Result switch not found in DB.");
            }

        } catch (Exception e) {
            e.printStackTrace();
            // Send back error message if something fails
            response.sendRedirect("admin_dashboard.jsp?view=students&msg=Error: " + e.getMessage());
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}