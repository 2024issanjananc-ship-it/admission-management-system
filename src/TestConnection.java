import java.sql.Connection;
import java.sql.DriverManager;

public class TestConnection {
    public static void main(String[] args) {
        String url = "jdbc:mysql://localhost:3306/KEA_Admission";
        String user = "root";
        String password = "your_password_here"; // Use your MySQL password

        try {
            Connection con = DriverManager.getConnection(url, user, password);
            System.out.println("Success! KEA Database is connected.");
            con.close();
        } catch (Exception e) {
            System.out.println("Error: " + e.getMessage());
        }
    }
}