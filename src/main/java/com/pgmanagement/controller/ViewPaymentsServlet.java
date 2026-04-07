package com.pgmanagement.controller;

import com.pgmanagement.util.DatabaseUtil;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.util.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/view-payments")
public class ViewPaymentsServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        List<Object[]> list = new ArrayList<>();

        try {
            Connection conn = DatabaseUtil.getConnection();

            String sql = "SELECT u.name, b.month, b.year, b.total_amount, b.status, b.paid_at "
                       + "FROM bills b "
                       + "JOIN tenants t ON b.tenant_id = t.id "
                       + "JOIN users u ON t.user_id = u.id";

            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            while (rs.next()) {
                list.add(new Object[]{
                        rs.getString(1),
                        rs.getString(2),
                        rs.getInt(3),
                        rs.getDouble(4),
                        rs.getString(5),
                        rs.getTimestamp(6)
                });
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("payments", list);

        try {
            request.getRequestDispatcher("payments.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}