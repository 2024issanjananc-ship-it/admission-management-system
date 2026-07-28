<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Invalidate the current session (clears current_std_id, student_name, etc.)
    session.invalidate();

    // Send the user back to the starting choice page (student/admin)
    response.sendRedirect("index.jsp");
%>