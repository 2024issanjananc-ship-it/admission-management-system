package com.admission.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/HallTicketServlet")
public class HallTicketServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
     // Replace your current session.getAttribute line with this:
        Object sessionId = session.getAttribute("current_std_id");
        Integer stdid = null;

        if (sessionId instanceof String) {
            stdid = Integer.parseInt((String) sessionId);
        } else if (sessionId instanceof Integer) {
            stdid = (Integer) sessionId;
        }

        if (stdid == null) {
            response.sendRedirect("student_login.jsp");
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");

            // Fetch personal data + assigned center
            String sql = "SELECT s.Name, s.DOB, s.Streams, e.Name AS Center, e.Date, e.Time " +
                         "FROM student s JOIN exam_center e ON s.stdid = e.stdid " +
                         "WHERE s.stdid = ?";
            
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, stdid);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                request.setAttribute("stdName", rs.getString("Name"));
                request.setAttribute("stdDob", rs.getString("DOB"));
                request.setAttribute("stdStream", rs.getString("Streams"));
                request.setAttribute("examCenter", rs.getString("Center"));
                request.setAttribute("examDate", rs.getString("Date"));
                request.setAttribute("examTime", rs.getString("Time"));
                
                request.getRequestDispatcher("hallticket.jsp").forward(request, response);
            } else {
                response.getWriter().println("<script>alert('Center not alloted yet!'); window.location='student_dashboard.jsp';</script>");
            }
            conn.close();
        } catch (Exception e) { e.printStackTrace(); }
    }
}