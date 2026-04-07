package com.pgmanagement.dao;

import com.pgmanagement.model.Complaint;
import com.pgmanagement.util.DatabaseUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ComplaintDAO {

    
    public boolean addComplaint(Complaint complaint) {

        String sql = "INSERT INTO complaints "
                   + "(tenant_id, title, description, category, priority) "
                   + "VALUES (?, ?, ?, ?, ?)";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, complaint.getTenantId());
            ps.setString(2, complaint.getTitle());
            ps.setString(3, complaint.getDescription());
            ps.setString(4, complaint.getCategory());
            ps.setString(5, complaint.getPriority());

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println(" Add complaint error: " + e.getMessage());
        }

        return false;
    }

    
    public List<Complaint> getComplaintsByTenant(int tenantId) {

        List<Complaint> list = new ArrayList<>();
        String sql = "SELECT * FROM complaints "
                   + "WHERE tenant_id = ? "
                   + "ORDER BY created_at DESC";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, tenantId);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapComplaint(rs));
            }

        } catch (SQLException e) {
            System.err.println(" Get complaints error: " + e.getMessage());
        }

        return list;
    }

   
    public List<Complaint> getAllComplaints() {

        List<Complaint> list = new ArrayList<>();

        // JOIN with tenants and users table to get tenant name
        String sql = "SELECT c.*, u.name AS tenant_name "
                   + "FROM complaints c "
                   + "JOIN tenants t ON c.tenant_id = t.id "
                   + "JOIN users u ON t.user_id = u.id "
                   + "ORDER BY c.created_at DESC";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            while (rs.next()) {
                Complaint c = mapComplaint(rs);
                c.setTenantName(rs.getString("tenant_name"));
                list.add(c);
            }

        } catch (SQLException e) {
            System.err.println(" Get all complaints error: " + e.getMessage());
        }

        return list;
    }

    public List<Complaint> getComplaintsByStatus(String status) {

        List<Complaint> list = new ArrayList<>();

        String sql = "SELECT c.*, u.name AS tenant_name "
                   + "FROM complaints c "
                   + "JOIN tenants t ON c.tenant_id = t.id "
                   + "JOIN users u ON t.user_id = u.id "
                   + "WHERE c.status = ? "
                   + "ORDER BY c.created_at DESC";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, status);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Complaint c = mapComplaint(rs);
                c.setTenantName(rs.getString("tenant_name"));
                list.add(c);
            }

        } catch (SQLException e) {
            System.err.println("❌ Get complaints by status error: " + e.getMessage());
        }

        return list;
    }

   
    public boolean respondToComplaint(int complaintId,
                                       String status,
                                       String response) {

        String sql = "UPDATE complaints "
                   + "SET status = ?, response = ?, "
                   + "resolved_at = CURRENT_TIMESTAMP "
                   + "WHERE id = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setString(2, response);
            ps.setInt(3, complaintId);

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println(" Respond complaint error: " + e.getMessage());
        }

        return false;
    }

   
    public int countOpenComplaints() {

        String sql = "SELECT COUNT(*) FROM complaints WHERE status = 'OPEN'";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (SQLException e) {
            System.err.println(" Count complaints error: " + e.getMessage());
        }

        return 0;
    }

    /**
     * Delete a complaint by ID
     */
    public boolean deleteComplaint(int complaintId) {

        String sql = "DELETE FROM complaints WHERE id = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, complaintId);

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println(" Delete complaint error: " + e.getMessage());
        }

        return false;
    }

    /**
     * Helper method - converts database row to Complaint object
     */
    private Complaint mapComplaint(ResultSet rs) throws SQLException {
        Complaint c = new Complaint();
        c.setId(rs.getInt("id"));
        c.setTenantId(rs.getInt("tenant_id"));
        c.setTitle(rs.getString("title"));
        c.setDescription(rs.getString("description"));
        c.setCategory(rs.getString("category"));
        c.setPriority(rs.getString("priority"));
        c.setStatus(rs.getString("status"));
        c.setResponse(rs.getString("response"));
        c.setCreatedAt(rs.getString("created_at"));
        c.setResolvedAt(rs.getString("resolved_at"));
        return c;
    }
}