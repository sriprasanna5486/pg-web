package com.pgmanagement.controller;

import com.pgmanagement.util.DatabaseUtil;
import com.pgmanagement.model.User;
import com.pgmanagement.dao.TenantDAO;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/tenant-bills")
public class ViewTenantBillsServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        List<Object[]> bills = new ArrayList<>();

        try {
            Connection conn = DatabaseUtil.getConnection();

            // 🔹 Get tenantId
            TenantDAO dao = new TenantDAO();
            int tenantId = dao.getTenantIdByUserId(user.getId());

            String sql = "SELECT * FROM bills WHERE tenant_id = ? ORDER BY generated_at DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, tenantId);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                bills.add(new Object[]{
                        rs.getString("month"),
                        rs.getInt("year"),
                        rs.getDouble("rent_amount"),
                        rs.getDouble("food_amount"),
                        rs.getDouble("total_amount"),
                        rs.getString("status")
                });
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("bills", bills);

        try {
            request.getRequestDispatcher("tenant-bills.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}