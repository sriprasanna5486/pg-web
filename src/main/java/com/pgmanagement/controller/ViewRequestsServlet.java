package com.pgmanagement.controller;

import com.pgmanagement.util.DatabaseUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/view-requests")
public class ViewRequestsServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Map<String, String>> list = new ArrayList<>();

        try {
            Connection conn = DatabaseUtil.getConnection();

            String sql = "SELECT cr.*, u.name "
                       + "FROM checkout_requests cr "
                       + "JOIN tenants t ON cr.tenant_id = t.id "
                       + "JOIN users u ON t.user_id = u.id";

            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            while (rs.next()) {
                Map<String, String> row = new HashMap<>();
                row.put("id", rs.getString("id"));
                row.put("name", rs.getString("name"));
                row.put("type", rs.getString("request_type"));
                row.put("date", rs.getString("requested_date"));
                row.put("status", rs.getString("status"));
                list.add(row);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("requests", list);
        request.getRequestDispatcher("view-requests.jsp").forward(request, response);
    }
}