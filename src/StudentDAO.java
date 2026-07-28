import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.Date;

public class StudentDAO {
    
    public void registerStudent(String stdid, String name, String dob, String category, long phone, String stream) {
        // The SQL query matching your ER attributes
        String query = "INSERT INTO Student (stdid, name, DOB, category, streams, email) VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setString(1, stdid);
            pstmt.setString(2, name);
            pstmt.setDate(3, Date.valueOf(dob)); // Format: "YYYY-MM-DD"
            pstmt.setString(4, category);
            pstmt.setLong(5, phone);
            pstmt.setString(6, stream);
            
            int rows = pstmt.executeUpdate();
            if (rows > 0) {
                System.out.println("✅ " + name + " successfully added to the KEA database.");
            }
            
        } catch (Exception e) {
            System.out.println("❌ SQL Error: " + e.getMessage());
        }
    }

    public static void main(String[] args) {
        StudentDAO dao = new StudentDAO();
        // Test with your actual attributes
        dao.registerStudent("2026E01", "Sanjana", "2005-05-08", "GM", 9876543210L, "Engineering");
    }
}