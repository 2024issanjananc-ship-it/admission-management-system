import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    // Database credentials
    private static final String URL = "jdbc:mysql://localhost:3306/KEA_Admission";
    private static final String USER = "root";
    private static final String PASS = "your_password_here"; // Update this!

    public static Connection getConnection() {
        Connection conn = null;
        try {
            // Registering the driver (the .jar file you added)
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Getting the connection
            conn = DriverManager.getConnection(URL, USER, PASS);
        } catch (ClassNotFoundException e) {
            System.out.println("Error: JDBC Driver not found.");
        } catch (SQLException e) {
            System.out.println("Error: Could not connect to database. " + e.getMessage());
        }
        return conn;
    }

//Add this to your existing DBConnection class
public static void main(String[] args) {
    Connection testConn = getConnection();
    if (testConn != null) {
        System.out.println("✅ Connection Successful!");
        try {
            testConn.close(); // Always close the test connection
        } catch (Exception e) {
            e.printStackTrace();
        }
    } else {
        System.out.println("❌ Connection Failed. Check console for errors.");
    }}
}
/*package com.admission.controller;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.Properties;

public class DBConnection {

    public static Connection getConnection() throws Exception {
        Properties props = new Properties();
        InputStream input = DBConnection.class.getClassLoader().getResourceAsStream("db.properties");

        if (input == null) {
            throw new RuntimeException("db.properties not found on classpath! Make sure it's directly under /src");
        }

        props.load(input);
        input.close();

        String url = props.getProperty("db.url");
        String user = props.getProperty("db.user");
        String password = props.getProperty("db.password");

        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, user, password);
    }
}*/