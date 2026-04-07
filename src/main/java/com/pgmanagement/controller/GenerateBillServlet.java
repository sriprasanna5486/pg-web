package com.pgmanagement.controller;

import com.pgmanagement.util.DatabaseUtil;
import com.pgmanagement.util.FoodCalculator;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.time.LocalDate;

@WebServlet("/generate-bill")
public class GenerateBillServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String tenantParam = request.getParameter("tenantId");

        if (tenantParam == null || tenantParam.isEmpty()) {
            response.getWriter().println("Tenant ID is missing!");
            return;
        }

        int tenantId = Integer.parseInt(tenantParam);
        boolean success = false;

        try {
            Connection conn = DatabaseUtil.getConnection();

            // 🔹 1. Get tenant + room details
            String tenantSql = "SELECT t.*, r.rent FROM tenants t "
                    + "JOIN rooms r ON t.room_id = r.id "
                    + "WHERE t.id=?";

            PreparedStatement ps1 = conn.prepareStatement(tenantSql);
            ps1.setInt(1, tenantId);
            ResultSet rs1 = ps1.executeQuery();

            if (!rs1.next()) {
                response.getWriter().println("Tenant not found");
                return;
            }

            double rent = rs1.getDouble("rent");
            Date checkinDateDB = rs1.getDate("checkin_date");
            Time checkinTimeDB = rs1.getTime("checkin_time");

            LocalDate startDate = checkinDateDB.toLocalDate();
            LocalDate endDate;

            // 🔹 2. Get latest approved checkout request
            String reqSql = "SELECT * FROM checkout_requests "
                    + "WHERE tenant_id=? AND status='APPROVED' "
                    + "ORDER BY id DESC LIMIT 1";

            PreparedStatement ps2 = conn.prepareStatement(reqSql);
            ps2.setInt(1, tenantId);
            ResultSet rs2 = ps2.executeQuery();

            boolean hasCheckout = false;
            Date checkoutDateDB = null;
            Time checkoutTimeDB = null;

            if (rs2.next()) {
                hasCheckout = true;
                checkoutDateDB = rs2.getDate("requested_date");
                checkoutTimeDB = rs2.getTime("requested_time");
                endDate = checkoutDateDB.toLocalDate();
            } else {
                endDate = LocalDate.now();
            }

            // 🔹 3. FOOD CALCULATION (SMART LOGIC)

            double food;

            // Case 1: Check-in based calculation
            if (checkinTimeDB != null) {
                food = FoodCalculator.calculateCheckinFood(
                        startDate,
                        checkinTimeDB.toLocalTime(),
                        endDate
                );
            } else {
                // fallback
                food = FoodCalculator.calculateMonthlyFood(startDate, endDate);
            }

            // Case 2: Deduct after checkout
            if (hasCheckout && checkoutTimeDB != null) {

                double deduction = FoodCalculator.calculateCheckoutDeduction(
                        checkoutDateDB.toLocalDate(),
                        checkoutTimeDB.toLocalTime(),
                        endDate
                );

                food = food - deduction;
            }

            double total = rent + food;

            // 🔹 4. Insert bill
            String billSql = "INSERT INTO bills "
                    + "(tenant_id, month, year, rent_amount, food_amount, total_amount) "
                    + "VALUES (?, ?, ?, ?, ?, ?)";

            PreparedStatement ps3 = conn.prepareStatement(billSql);
            ps3.setInt(1, tenantId);
            ps3.setString(2, endDate.getMonth().toString());
            ps3.setInt(3, endDate.getYear());
            ps3.setDouble(4, rent);
            ps3.setDouble(5, food);
            ps3.setDouble(6, total);

            int rows = ps3.executeUpdate();
            if(rows > 0) {
                success = true;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        if (success) {
            response.sendRedirect("owner-dashboard.jsp?msg=Bill Generated");
        } else {
            response.sendRedirect("owner-dashboard.jsp?msg=Bill Failed");
        }
    }
}