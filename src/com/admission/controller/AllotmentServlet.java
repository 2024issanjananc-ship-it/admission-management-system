package com.admission.controller;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/AllotmentServlet")
public class AllotmentServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        Connection conn = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/kea_admission", "root", "your_password_here");

            // 1. Clear previous Round 1 allotments
            Statement stClear = conn.createStatement();
            stClear.executeUpdate("DELETE FROM student_allotment WHERE round_no = 1");

            // 2. Fetch Students by Rank (Using 'student' and 'result' tables)
            String fetchStudents = "SELECT s.stdid, s.Streams FROM student s " +
                                   "JOIN result r ON s.stdid = r.stdid ORDER BY r.Streams_rank ASC";
            PreparedStatement psStudents = conn.prepareStatement(fetchStudents);
            ResultSet rsStudents = psStudents.executeQuery();

            // Each branch in each college has exactly 5 seats (fixed for this project's scale)
            final int SEATS_PER_BRANCH = 5;
            Map<String, Integer> seatsFilledCount = new HashMap<>();

            while (rsStudents.next()) {
                int studentId = rsStudents.getInt("stdid");

                // 3. Fetch this student's options from 'option_entry'
                String fetchOptions = "SELECT clgid, Branch FROM option_entry WHERE stdid = ? AND Round_No = 1 ORDER BY Preference ASC";
                PreparedStatement psOptions = conn.prepareStatement(fetchOptions);
                psOptions.setInt(1, studentId);
                ResultSet rsOptions = psOptions.executeQuery();

                while (rsOptions.next()) {
                    int collegeId = rsOptions.getInt("clgid");
                    String branch = rsOptions.getString("Branch");

                    // 4. Check availability - keyed by BOTH college AND branch,
                    // and now allows up to SEATS_PER_BRANCH (5) seats instead of just 1
                    String seatKey = collegeId + "-" + branch;
                    int filledSoFar = seatsFilledCount.getOrDefault(seatKey, 0);

                    if (filledSoFar < SEATS_PER_BRANCH) {
                        allotSeat(conn, studentId, collegeId, branch);
                        seatsFilledCount.put(seatKey, filledSoFar + 1);
                        break; 
                    }
                }
                rsOptions.close();
            }

            request.setAttribute("msg", "Seat Allotment Processed Successfully!");
            request.getRequestDispatcher("admin_dashboard.jsp?view=students").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin_dashboard.jsp?error=AllotmentFailed");
        } finally {
            try { if(conn != null) conn.close(); } catch(SQLException e) {}
        }
    }

    private void allotSeat(Connection conn, int sid, int cid, String branch) throws SQLException {
        String sql = "INSERT INTO student_allotment (stdid, clgid, Branch, round_no) VALUES (?, ?, ?, ?)";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, sid);
        ps.setInt(2, cid);
        ps.setString(3, branch);
        ps.setInt(4, 1);
        ps.executeUpdate();
    }
}
