package com.pgmanagement.controller;

import com.pgmanagement.util.DatabaseUtil;
import com.pgmanagement.model.User;
import com.pgmanagement.dao.TenantDAO;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;

@WebServlet("/pay-bill")
public class PayBillServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            Connection conn = DatabaseUtil.getConnection();

            TenantDAO dao = new TenantDAO();
            int tenantId = dao.getTenantIdByUserId(user.getId());

            String sql = "UPDATE bills SET status='PAID', paid_amount=total_amount, paid_at=NOW() "
                       + "WHERE tenant_id=? AND status='UNPAID'";

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, tenantId);

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("tenant-bills");
    }
}