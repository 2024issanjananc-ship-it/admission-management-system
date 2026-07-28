# Admission Management System (KEA-Style Counseling Portal)

A full-stack Java web application that simulates a real merit-based, multi-round admission counseling process — modeled on KEA (Karnataka Examinations Authority) — across three courses: **Engineering, Architecture, and Medicine**.

The system handles the complete student journey: registration → application → rank generation → Round 1 seat allotment → post-allotment choice (retain / upgrade / forfeit) → Round 2 re-allotment → result release.

## Features

- **Student registration & login** with password-based authentication
- **Merit rank generation** using SQL window functions (`RANK() OVER (PARTITION BY Streams ORDER BY Marks DESC)`), computed per stream (Engineering / Architecture / Medicine)
- **Option entry** — students rank their college + branch preferences in priority order
- **Round 1 seat allotment** — rank-based allocation respecting fixed seat capacity (5 seats per branch per college)
- **Post-allotment choices** — students can Accept & Freeze, Hold for upgrade, Refuse for upgrade, or Exit the process, mirroring real KEA counseling rules
- **Round 2 re-allotment** — processes upgrades, retains seats for students who didn't get upgraded, and forfeits seats for students who exited, all within a single DB transaction with rollback on failure
- **Admin dashboard** — run allotment rounds, view live merit rankings, and track every student's allotment + choice history in one audit view
- **Result release control** — a single admin-controlled flag governs when results become visible to students

## Tech Stack

- **Backend:** Java Servlets (Jakarta/Java EE)
- **Frontend:** JSP, HTML, CSS
- **Database:** MySQL (JDBC via PreparedStatement)
- **Server:** Apache Tomcat

## Project Structure

```
Admission_management/
├── src/
│   ├── DBConnection.java              # Centralized DB connection utility
│   ├── db.properties                  # DB credentials (gitignored - not committed)
│   └── com/admission/controller/
│       ├── LoginServlet.java
│       ├── RegisterServlet.java
│       ├── ApplicationServlet.java
│       ├── GenerateRankServlet.java
│       ├── AllotmentServlet.java          # Round 1 allotment logic
│       ├── RoundTwoAllotmentServlet.java  # Round 2 re-allotment logic
│       ├── SaveOptionServlet.java
│       ├── SubmitChoiceServlet.java
│       ├── ReleaseResultServlet.java
│       └── HallTicketServlet.java
└── web/
    ├── index.jsp                      # Student / Admin entry point
    ├── student_login.jsp
    ├── register.jsp
    ├── student_dashboard.jsp
    ├── option_entry.jsp
    ├── post_allotment.jsp
    ├── admin_dashboard.jsp
    ├── admin_view_status.jsp
    └── logout.jsp
```

## Setup

1. Create a MySQL database named `kea_admission` and import your schema.
2. Copy `src/db.properties.example` to `src/db.properties` and fill in your local MySQL credentials:
   ```properties
   db.url=jdbc:mysql://localhost:3306/kea_admission
   db.user=your_mysql_username
   db.password=your_mysql_password
   ```
3. Import the project into Eclipse as a Dynamic Web Project, add it to a Tomcat server.
4. Run `add_password_column.sql` if setting up against existing seed data without a password column.
5. Deploy and access via `index.jsp` to choose Student or Admin flow.

## Domain Rules Modeled

- 3 courses: Engineering, Architecture, Medicine
- Engineering colleges offer multiple branches (CSE, ECE, EEE, MECH, CIVIL); Architecture and Medicine offer a single program per college
- 5 colleges per course, 5 seats per branch/program per college
- Allotment is strictly rank-ordered per stream, processing each student's preferences in priority order and stopping at their first available seat

## Known Limitations / Possible Extensions

- Passwords are currently stored in plaintext; a production version would use hashed passwords (e.g. bcrypt)
- Seat capacity (5 per branch/college) is currently a fixed constant rather than a configurable seats table, since capacity is uniform for this project's scope
- JSPs use inline JDBC in places rather than a full MVC/DAO separation — a natural next refactor for a larger-scale version

## Author

Built as a full-stack practice project simulating real-world government counseling systems, covering database design, transaction handling, rank computation, and multi-round allocation logic.
