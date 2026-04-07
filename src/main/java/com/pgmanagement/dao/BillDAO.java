package com.pgmanagement.dao;

import com.pgmanagement.model.Bill;
import com.pgmanagement.util.DatabaseUtil;
import com.pgmanagement.util.FoodCalculator;
import java.sql.*;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.Month;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

public class BillDAO {

    /**
     * Get all bills of a specific tenant
     */
    public List<Bill> getBillsByTenant(int tenantId) {

        List<Bill> list = new ArrayList<>();

        String sql = "SELECT b.*, r.room_number "
                   + "FROM bills b "
                   + "JOIN tenants t ON b.tenant_id = t.id "
                   + "JOIN rooms r ON t.room_id = r.id "
                   + "WHERE b.tenant_id = ? "
                   + "ORDER BY b.year DESC, b.month DESC";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, tenantId);

            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapBill(rs));
            }

        } catch (SQLException e) {
            System.err.println(" Get bills error: " + e.getMessage());
        }

        return list;
    }

    
    public List<Bill> getAllBills() {

        List<Bill> list = new ArrayList<>();

        String sql = "SELECT b.*, u.name AS tenant_name, r.room_number "
                   + "FROM bills b "
                   + "JOIN tenants t ON b.tenant_id = t.id "
                   + "JOIN users u ON t.user_id = u.id "
                   + "JOIN rooms r ON t.room_id = r.id "
                   + "ORDER BY b.year DESC, b.month DESC";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            while (rs.next()) {
                Bill b = mapBill(rs);
                b.setTenantName(rs.getString("tenant_name"));
                list.add(b);
            }

        } catch (SQLException e) {
            System.err.println(" Get all bills error: " + e.getMessage());
        }

        return list;
    }

   
    public Bill generateMonthlyBill(int tenantId, int month, int year) {

        if (billExists(tenantId, month, year)) {
            System.out.println("️ Bill already exists for this month!");
            return null;
        }

        String sql = "SELECT t.*, r.rent, r.room_number, "
                   + "t.checkin_date, t.checkin_time, "
                   + "t.checkout_date, t.checkout_time "
                   + "FROM tenants t "
                   + "JOIN rooms r ON t.room_id = r.id "
                   + "WHERE t.id = ? AND t.status = 'APPROVED'";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, tenantId);

            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {
                System.out.println(" No approved tenant found!");
                return null;
            }

            double rent = rs.getDouble("rent");

            double foodAmount = calculateFoodForMonth(rs, month, year);

            double total = rent + foodAmount;

            String insertSql = "INSERT INTO bills "
                             + "(tenant_id, month, year, rent_amount, "
                             + "food_amount, total_amount) "
                             + "VALUES (?, ?, ?, ?, ?, ?)";

            PreparedStatement insertPs = conn.prepareStatement(
                insertSql,
                Statement.RETURN_GENERATED_KEYS
            );
            insertPs.setInt(1, tenantId);
            insertPs.setString(2, Month.of(month).name());
            insertPs.setInt(3, year);
            insertPs.setDouble(4, rent);
            insertPs.setDouble(5, foodAmount);
            insertPs.setDouble(6, total);

            insertPs.executeUpdate();

            ResultSet keys = insertPs.getGeneratedKeys();
            if (keys.next()) {
                Bill bill = new Bill();
                bill.setId(keys.getInt(1));
                bill.setTenantId(tenantId);
                bill.setMonth(Month.of(month).name());
                bill.setYear(year);
                bill.setRentAmount(rent);
                bill.setFoodAmount(foodAmount);
                bill.setTotalAmount(total);
                bill.setStatus("UNPAID");
                return bill;
            }

        } catch (SQLException e) {
            System.err.println(" Generate bill error: " + e.getMessage());
        }

        return null;
    }

    public boolean markAsPaid(int billId, double amount, String method) {

        String sql = "UPDATE bills "
                   + "SET paid_amount = paid_amount + ?, "
                   + "status = 'PAID', "
                   + "paid_at = CURRENT_TIMESTAMP "
                   + "WHERE id = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setDouble(1, amount);
            ps.setInt(2, billId);
            ps.executeUpdate();

            String paymentSql = "INSERT INTO payments "
                              + "(bill_id, tenant_id, amount, payment_method) "
                              + "SELECT ?, tenant_id, ?, ? "
                              + "FROM bills WHERE id = ?";

            PreparedStatement payPs = conn.prepareStatement(paymentSql);
            payPs.setInt(1, billId);
            payPs.setDouble(2, amount);
            payPs.setString(3, method);
            payPs.setInt(4, billId);
            payPs.executeUpdate();

            return true;

        } catch (SQLException e) {
            System.err.println("❌ Mark paid error: " + e.getMessage());
        }

        return false;
    }

    
    public double getTotalRevenue() {

        String sql = "SELECT SUM(paid_amount) FROM bills WHERE status = 'PAID'";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            if (rs.next()) {
                return rs.getDouble(1);
            }

        } catch (SQLException e) {
            System.err.println("❌ Get revenue error: " + e.getMessage());
        }

        return 0;
    }

    /**
     * Count unpaid bills - for dashboard stats
     */
    public int countUnpaidBills() {

        String sql = "SELECT COUNT(*) FROM bills WHERE status = 'UNPAID'";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (SQLException e) {
            System.err.println("❌ Count unpaid bills error: " + e.getMessage());
        }

        return 0;
    }

    /**
     * Check if bill already exists for a tenant in given month/year
     */
    public boolean billExists(int tenantId, int month, int year) {

        String sql = "SELECT id FROM bills "
                   + "WHERE tenant_id = ? "
                   + "AND month = ? "
                   + "AND year = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, tenantId);
            ps.setString(2, Month.of(month).name());
            ps.setInt(3, year);

            ResultSet rs = ps.executeQuery();
            return rs.next();

        } catch (SQLException e) {
            System.err.println("Bill exists check error: " + e.getMessage());
        }

        return false;
    }

   
    private double calculateFoodForMonth(ResultSet rs,int month,int year) throws SQLException {

        DateTimeFormatter dateFmt = DateTimeFormatter.ofPattern("yyyy-MM-dd");
        DateTimeFormatter timeFmt = DateTimeFormatter.ofPattern("HH:mm:ss");

        // Month boundaries
        LocalDate monthStart = LocalDate.of(year, month, 1);
        LocalDate monthEnd   = monthStart.withDayOfMonth(
                                   monthStart.lengthOfMonth()
                               );

        // Default - full month
        LocalDate effectiveStart = monthStart;
        LocalDate effectiveEnd   = monthEnd;
        LocalTime checkinTime    = LocalTime.of(0, 0);

        // Adjust start if tenant checked in this month
        String checkinDateStr = rs.getString("checkin_date");
        String checkinTimeStr = rs.getString("checkin_time");

        if (checkinDateStr != null) {
            LocalDate checkinDate = LocalDate.parse(checkinDateStr, dateFmt);
            if (checkinDate.isAfter(monthStart)) {
                effectiveStart = checkinDate;
            }
            if (checkinTimeStr != null) {
                checkinTime = LocalTime.parse(checkinTimeStr, timeFmt);
            }
        }

        // Adjust end if tenant checked out this month
        String checkoutDateStr = rs.getString("checkout_date");
        if (checkoutDateStr != null) {
            LocalDate checkoutDate = LocalDate.parse(checkoutDateStr, dateFmt);
            if (checkoutDate.isBefore(monthEnd)) {
                effectiveEnd = checkoutDate;
            }
        }

        // Calculate food using FoodCalculator
        return FoodCalculator.calculateCheckinFood(
            effectiveStart,
            checkinTime,
            effectiveEnd
        );
    }

    /**
     * Helper method - converts database row to Bill object
     */
    private Bill mapBill(ResultSet rs) throws SQLException {
        Bill b = new Bill();
        b.setId(rs.getInt("id"));
        b.setTenantId(rs.getInt("tenant_id"));
        b.setMonth(rs.getString("month"));
        b.setYear(rs.getInt("year"));
        b.setRentAmount(rs.getDouble("rent_amount"));
        b.setFoodAmount(rs.getDouble("food_amount"));
        b.setTotalAmount(rs.getDouble("total_amount"));
        b.setPaidAmount(rs.getDouble("paid_amount"));
        b.setStatus(rs.getString("status"));
        b.setGeneratedAt(rs.getString("generated_at"));

        try {
            b.setRoomNumber(rs.getString("room_number"));
        } catch (Exception ignored) {}

        return b;
    }
}
