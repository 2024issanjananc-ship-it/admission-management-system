<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>KEA Hall Ticket</title>
    <style>
        body { font-family: 'Times New Roman', serif; background-color: #f0f0f0; padding: 20px; }
        .ticket { width: 800px; margin: auto; background: white; border: 2px solid #000; padding: 30px; position: relative; }
        .header { text-align: center; border-bottom: 2px solid #000; margin-bottom: 20px; padding-bottom: 10px; }
        .header h1 { margin: 5px; color: #003366; }
        .photo-box { width: 130px; height: 160px; border: 1px solid #000; position: absolute; top: 110px; right: 40px; text-align: center; line-height: 160px; font-size: 12px; }
        .details-table { width: 80%; border-collapse: collapse; margin-top: 20px; }
        .details-table td { padding: 10px; font-size: 18px; }
        .instruction { margin-top: 40px; font-size: 14px; color: #555; }
        .footer { margin-top: 60px; display: flex; justify-content: space-between; font-weight: bold; }
        .print-btn { display: block; width: 200px; margin: 20px auto; padding: 10px; background: #003366; color: white; text-align: center; cursor: pointer; text-decoration: none; border-radius: 5px; }
        @media print { .no-print { display: none; } body { background: white; padding: 0; } .ticket { border: none; width: 100%; } }
    </style>
</head>
<body>

<div class="ticket">
    <div class="header">
        <img src="https://upload.wikimedia.org/wikipedia/commons/d/d2/Seal_of_Karnataka.svg" alt="KEA" width="60">
        <h1>KARNATAKA EXAMINATION AUTHORITY</h1>
        <h3>COMMON ENTRANCE TEST (CET) - 2026</h3>
    </div>

    <div class="photo-box">Affix Recent Passport Photo</div>

    <table class="details-table">
        <tr><td><strong>Student ID:</strong></td><td><%= session.getAttribute("current_std_id") %></td></tr>
        <tr><td><strong>Candidate Name:</strong></td><td><%= request.getAttribute("stdName") %></td></tr>
        <tr><td><strong>Date of Birth:</strong></td><td><%= request.getAttribute("stdDob") %></td></tr>
        <tr><td><strong>Applied Stream:</strong></td><td><%= request.getAttribute("stdStream") %></td></tr>
        <tr><td><strong>Exam Center:</strong></td><td><strong style="color:red;"><%= request.getAttribute("examCenter") %></strong></td></tr>
        <tr><td><strong>Exam Date:</strong></td><td><%= request.getAttribute("examDate") %></td></tr>
        <tr><td><strong>Reporting Time:</strong></td><td><%= request.getAttribute("examTime") %></td></tr>
    </table>

    <div class="instruction">
        <p><strong>Instructions to Candidates:</strong></p>
        <ul>
            <li>Bring this Hall Ticket along with an original Photo ID proof.</li>
            <li>Reach the center 60 minutes before the Reporting Time.</li>
            <li>No electronic gadgets (Smartwatches, Mobile phones) are allowed inside the hall.</li>
        </ul>
    </div>

    <div class="footer">
        <span>Candidate Signature</span>
        <span>Controller of Examinations</span>
    </div>
</div>

<a href="#" onclick="window.print()" class="print-btn no-print">Download as PDF / Print</a>

</body>
</html>