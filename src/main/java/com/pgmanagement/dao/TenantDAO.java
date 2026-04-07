package com.pgmanagement.dao;

import com.pgmanagement.util.DatabaseUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class TenantDAO {

    
    public int getTenantIdByUserId(int userId) {

        String sql = "SELECT id FROM tenants "
                   + "WHERE user_id = ? "
                   + "AND status = 'APPROVED' "
                   + "LIMIT 1";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt("id");
            }

        } catch (SQLException e) {
            System.err.println(" Get tenant id error: " + e.getMessage());
        }

        return -1;
    }

    
    public boolean requestCheckin(int userId, int roomId,
                                   String date, String time,
                                   String reason) {

        String sql = "INSERT INTO tenants "
                   + "(user_id, room_id, checkin_date, "
                   + "checkin_time, status) "
                   + "VALUES (?, ?, ?, ?, 'PENDING')";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(
                sql,
                Statement.RETURN_GENERATED_KEYS
            );
            ps.setInt(1, userId);
            ps.setInt(2, roomId);
            ps.setString(3, date);
            ps.setString(4, time);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                // Get the new tenant ID
                ResultSet keys = ps.getGeneratedKeys();
                if (keys.next()) {
                    int tenantId = keys.getInt(1);

                    // Also save in checkout_requests table
                    saveCheckinRequest(conn, tenantId,
                                       date, time, reason);
                }
                return true;
            }

        } catch (SQLException e) {
            System.err.println(" Request checkin error: "
                             + e.getMessage());
        }

        return false;
    }

   
    private void saveCheckinRequest(Connection conn, int tenantId,
                                     String date, String time,
                                     String reason) {
        String sql = "INSERT INTO checkout_requests "
                   + "(tenant_id, request_type, requested_date, "
                   + "requested_time, reason) "
                   + "VALUES (?, 'CHECKIN', ?, ?, ?)";

        try {
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, tenantId);
            ps.setString(2, date);
            ps.setString(3, time);
            ps.setString(4, reason != null ? reason : "");
            ps.executeUpdate();

        } catch (SQLException e) {
            System.err.println(" Save checkin request error: "
                             + e.getMessage());
        }
    }

    
    public boolean requestCheckout(int tenantId, String date,
                                    String time, String reason) {

        String sql = "INSERT INTO checkout_requests "
                   + "(tenant_id, request_type, requested_date, "
                   + "requested_time, reason) "
                   + "VALUES (?, 'CHECKOUT', ?, ?, ?)";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, tenantId);
            ps.setString(2, date);
            ps.setString(3, time);
            ps.setString(4, reason != null ? reason : "");

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println(" Request checkout error: "
                             + e.getMessage());
        }

        return false;
    }

   
    public boolean approveCheckin(int tenantId, int ownerId) {

        String sql = "UPDATE tenants "
                   + "SET status = 'APPROVED', "
                   + "approved_by = ? "
                   + "WHERE id = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, ownerId);
            ps.setInt(2, tenantId);
            ps.executeUpdate();

            // Update request status
            updateRequestStatus(conn, tenantId,
                                "CHECKIN", ownerId);

            // Increase room occupancy by 1
            int roomId = getRoomIdByTenantId(tenantId);
            if (roomId > 0) {
                new RoomDAO().updateOccupancy(roomId, 1);
            }

            return true;

        } catch (SQLException e) {
            System.err.println(" Approve checkin error: "
                             + e.getMessage());
        }

        return false;
    }

    
    public boolean approveCheckout(int requestId, int tenantId,
                                    int ownerId) {

        try {
            Connection conn = DatabaseUtil.getConnection();

            // Get checkout date and time from request
            String dateSql = "SELECT requested_date, requested_time "
                           + "FROM checkout_requests WHERE id = ?";
            PreparedStatement datePs = conn.prepareStatement(dateSql);
            datePs.setInt(1, requestId);
            ResultSet rs = datePs.executeQuery();

            if (rs.next()) {
                String date = rs.getString("requested_date");
                String time = rs.getString("requested_time");

                // Update tenant record
                String tenantSql = "UPDATE tenants "
                                 + "SET checkout_date = ?, "
                                 + "checkout_time = ?, "
                                 + "status = 'CHECKED_OUT' "
                                 + "WHERE id = ?";
                PreparedStatement tenantPs =
                    conn.prepareStatement(tenantSql);
                tenantPs.setString(1, date);
                tenantPs.setString(2, time);
                tenantPs.setInt(3, tenantId);
                tenantPs.executeUpdate();

                // Update request status
                String reqSql = "UPDATE checkout_requests "
                              + "SET status = 'APPROVED', "
                              + "approved_by = ?, "
                              + "approved_at = CURRENT_TIMESTAMP "
                              + "WHERE id = ?";
                PreparedStatement reqPs =
                    conn.prepareStatement(reqSql);
                reqPs.setInt(1, ownerId);
                reqPs.setInt(2, requestId);
                reqPs.executeUpdate();

                // Decrease room occupancy by 1
                int roomId = getRoomIdByTenantId(tenantId);
                if (roomId > 0) {
                    new RoomDAO().updateOccupancy(roomId, -1);
                }

                return true;
            }

        } catch (SQLException e) {
            System.err.println(" Approve checkout error: "
                             + e.getMessage());
        }

        return false;
    }

    
    public List<Object[]> getPendingRequests() {

        List<Object[]> list = new ArrayList<>();

        String sql = "SELECT cr.id, cr.tenant_id, u.name, "
                   + "r.room_number, cr.request_type, "
                   + "cr.requested_date, cr.requested_time, "
                   + "cr.reason, cr.created_at "
                   + "FROM checkout_requests cr "
                   + "JOIN tenants t ON cr.tenant_id = t.id "
                   + "JOIN users u ON t.user_id = u.id "
                   + "JOIN rooms r ON t.room_id = r.id "
                   + "WHERE cr.status = 'PENDING' "
                   + "ORDER BY cr.created_at DESC";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            while (rs.next()) {
                list.add(new Object[]{
                    rs.getInt("id"),
                    rs.getInt("tenant_id"),
                    rs.getString("name"),
                    rs.getString("room_number"),
                    rs.getString("request_type"),
                    rs.getString("requested_date"),
                    rs.getString("requested_time"),
                    rs.getString("reason"),
                    rs.getString("created_at")
                });
            }

        } catch (SQLException e) {
            System.err.println(" Get pending requests error: "
                             + e.getMessage());
        }

        return list;
    }

    public List<Object[]> getAllActiveTenants() {

        List<Object[]> list = new ArrayList<>();

        String sql = "SELECT t.id, u.name, u.email, u.phone, "
                   + "r.room_number, r.room_type, "
                   + "t.checkin_date, t.status "
                   + "FROM tenants t "
                   + "JOIN users u ON t.user_id = u.id "
                   + "JOIN rooms r ON t.room_id = r.id "
                   + "WHERE t.status IN ('APPROVED', 'PENDING') "
                   + "ORDER BY t.checkin_date DESC";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            while (rs.next()) {
                list.add(new Object[]{
                    rs.getInt("id"),
                    rs.getString("name"),
                    rs.getString("email"),
                    rs.getString("phone"),
                    rs.getString("room_number"),
                    rs.getString("room_type"),
                    rs.getString("checkin_date"),
                    rs.getString("status")
                });
            }

        } catch (SQLException e) {
            System.err.println(" Get active tenants error: "
                             + e.getMessage());
        }

        return list;
    }

    
    public Object[] getTenantDetails(int tenantId) {

        String sql = "SELECT t.*, u.name, u.email, u.phone, "
                   + "r.room_number, r.room_type, "
                   + "r.rent, r.is_ac "
                   + "FROM tenants t "
                   + "JOIN users u ON t.user_id = u.id "
                   + "JOIN rooms r ON t.room_id = r.id "
                   + "WHERE t.id = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, tenantId);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return new Object[]{
                    rs.getString("name"),
                    rs.getString("email"),
                    rs.getString("phone"),
                    rs.getString("room_number"),
                    rs.getString("room_type"),
                    rs.getDouble("rent"),
                    rs.getInt("is_ac") == 1,
                    rs.getString("checkin_date"),
                    rs.getString("status")
                };
            }

        } catch (SQLException e) {
            System.err.println(" Get tenant details error: "
                             + e.getMessage());
        }

        return null;
    }

   
    public int countActiveTenants() {

        String sql = "SELECT COUNT(*) FROM tenants "
                   + "WHERE status = 'APPROVED'";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (SQLException e) {
            System.err.println(" Count tenants error: "
                             + e.getMessage());
        }

        return 0;
    }

    
    private int getRoomIdByTenantId(int tenantId) {

        String sql = "SELECT room_id FROM tenants WHERE id = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, tenantId);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt("room_id");
            }

        } catch (SQLException e) {
            System.err.println(" Get room id error: "
                             + e.getMessage());
        }

        return -1;
    }

    
    private void updateRequestStatus(Connection conn, int tenantId,
                                      String type, int ownerId) {

        String sql = "UPDATE checkout_requests "
                   + "SET status = 'APPROVED', "
                   + "approved_by = ?, "
                   + "approved_at = CURRENT_TIMESTAMP "
                   + "WHERE tenant_id = ? "
                   + "AND request_type = ? "
                   + "AND status = 'PENDING'";

        try {
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, ownerId);
            ps.setInt(2, tenantId);
            ps.setString(3, type);
            ps.executeUpdate();

        } catch (SQLException e) {
            System.err.println("❌ Update request status error: "
                             + e.getMessage());
        }
    }
}