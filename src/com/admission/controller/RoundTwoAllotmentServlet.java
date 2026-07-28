package com.admission.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/RoundTwoAllotmentServlet")
public class RoundTwoAllotmentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String url = "jdbc:mysql://localhost:3306/kea_admission";
        String user = "root";
        String pass = "your_password_here";

        Connection conn = null;
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(url, user, pass);
            conn.setAutoCommit(false); // Begin transaction block

            // 1. Forfeit and free up seats for Choice 3 and Choice 4 students from Round 1
            String forfeitSql = "DELETE FROM student_allotment WHERE round_no = 1 AND stdid IN " +
                                "(SELECT stdid FROM post_allotment_choice WHERE round_no = 1 AND Choice_Type IN (3, 4))";
            PreparedStatement forfeitStmt = conn.prepareStatement(forfeitSql);
            forfeitStmt.executeUpdate();
            forfeitStmt.close();

            // 1b. Clear any previous Round 2 run so re-running this servlet doesn't create duplicates
            String clearRound2Sql = "DELETE FROM student_allotment WHERE round_no = 2";
            PreparedStatement clearStmt = conn.prepareStatement(clearRound2Sql);
            clearStmt.executeUpdate();
            clearStmt.close();

            // 2. Query all candidates eligible to be processed in Round 2 ordered by their merit rank
            String eligibleQuery = "SELECT s.stdid, s.Streams, r.Streams_rank, p.Choice_Type " +
                                   "FROM student s " +
                                   "JOIN result r ON s.stdid = r.stdid " +
                                   "LEFT JOIN post_allotment_choice p ON s.stdid = p.stdid AND p.round_no = 1 " +
                                   "WHERE p.Choice_Type IS NULL OR p.Choice_Type IN (2, 3) " +
                                   "ORDER BY r.Streams_rank ASC";

            PreparedStatement eligibleStmt = conn.prepareStatement(eligibleQuery);
            ResultSet rs = eligibleStmt.executeQuery();

            // Each branch in each college has exactly 5 seats - track how many are filled as we go
            final int SEATS_PER_BRANCH = 5;
            java.util.Map<String, Integer> seatsFilledCount = new java.util.HashMap<>();

            while (rs.next()) {
                int studentId = rs.getInt("stdid");
                String stream = rs.getString("Streams");
                boolean choiceIsNull = rs.wasNull(); // true if Choice_Type column was actually NULL
                int choiceType = rs.getInt("Choice_Type"); // 0 if it was NULL
                boolean upgraded = false;

                // 3. Look up the student's existing preferred options from your options table
                String optionsSql = "SELECT clgid, Branch, Preference FROM option_entry WHERE stdid = ? ORDER BY Preference ASC";
                PreparedStatement optStmt = conn.prepareStatement(optionsSql);
                optStmt.setInt(1, studentId);
                ResultSet optRs = optStmt.executeQuery();

                while (optRs.next()) {
                    int preferredCollegeId = optRs.getInt("clgid");
                    String preferredBranch = optRs.getString("Branch");

                    // 4. Check seat capacity - only allot if this (college, branch) hasn't hit 5 yet
                    String seatKey = preferredCollegeId + "-" + preferredBranch;
                    int filledSoFar = seatsFilledCount.getOrDefault(seatKey, 0);

                    if (filledSoFar < SEATS_PER_BRANCH) {
                        String allotSql = "INSERT INTO student_allotment (stdid, clgid, Branch, round_no) VALUES (?, ?, ?, 2)";
                        PreparedStatement allotStmt = conn.prepareStatement(allotSql);
                        allotStmt.setInt(1, studentId);
                        allotStmt.setInt(2, preferredCollegeId);
                        allotStmt.setString(3, preferredBranch);
                        allotStmt.executeUpdate();
                        allotStmt.close();

                        seatsFilledCount.put(seatKey, filledSoFar + 1);
                        upgraded = true;
                        break; // Seat allocated! Stop processing lower priorities for this student.
                    }
                    // else: that (college, branch) is full - try this student's next preference
                }
                optRs.close();
                optStmt.close();

                // 5. Safety net: if a student didn't get upgraded, and either explicitly chose
                // "retain" (Choice_Type = 2) OR never submitted a post-allotment choice at all
                // (Choice_Type was NULL), keep their Round 1 seat instead of letting them vanish.
                // Choice_Type = 3 (forfeit) students are intentionally excluded - their Round 1
                // seat was already deleted in step 1, so they correctly get nothing here.
                if (!upgraded && (choiceType == 2 || choiceIsNull)) {
                    String fetchOldSeatSql = "SELECT clgid, Branch FROM student_allotment WHERE stdid = ? AND round_no = 1";
                    PreparedStatement fetchOldSeatStmt = conn.prepareStatement(fetchOldSeatSql);
                    fetchOldSeatStmt.setInt(1, studentId);
                    ResultSet oldSeatRs = fetchOldSeatStmt.executeQuery();

                    if (oldSeatRs.next()) {
                        int oldCollegeId = oldSeatRs.getInt("clgid");
                        String oldBranch = oldSeatRs.getString("Branch");

                        String retainSql = "INSERT INTO student_allotment (stdid, clgid, Branch, round_no) VALUES (?, ?, ?, 2)";
                        PreparedStatement retainStmt = conn.prepareStatement(retainSql);
                        retainStmt.setInt(1, studentId);
                        retainStmt.setInt(2, oldCollegeId);
                        retainStmt.setString(3, oldBranch);
                        retainStmt.executeUpdate();
                        retainStmt.close();

                        // Count this retained seat too, so it still counts toward the 5-seat cap
                        String retainedKey = oldCollegeId + "-" + oldBranch;
                        seatsFilledCount.put(retainedKey, seatsFilledCount.getOrDefault(retainedKey, 0) + 1);
                    }
                    oldSeatRs.close();
                    fetchOldSeatStmt.close();
                }
            }

            rs.close();
            eligibleStmt.close();
            conn.commit(); // Save transaction block completely
            conn.close();
            
            response.sendRedirect("admin_view_status.jsp?msg=Round 2 Seat Allotment processed cleanly!");

        } catch (Exception e) {
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback(); // Undo any partial changes from this failed run
            } catch (SQLException rollbackEx) {
                rollbackEx.printStackTrace();
            }
            response.sendRedirect("admin_dashboard.jsp?msg=Error: Round 2 Allotment Failed - " + e.getMessage());
        } finally {
            try {
                if (conn != null) conn.close();
            } catch (SQLException closeEx) {
                closeEx.printStackTrace();
            }
        }
    }
}