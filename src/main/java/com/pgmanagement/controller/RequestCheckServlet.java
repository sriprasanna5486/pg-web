package com.pgmanagement.controller;

import com.pgmanagement.util.DatabaseUtil;
import com.pgmanagement.model.User;
import com.pgmanagement.dao.TenantDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.Date;
import java.sql.Time;

@WebServlet("/request-check")
public class RequestCheckServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User user = (User) request.getSession().getAttribute("user");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String type = request.getParameter("type");
        String date = request.getParameter("date");
        String time = request.getParameter("time");
        String reason = request.getParameter("reason");

        try {
            Connection conn = DatabaseUtil.getConnection();

            String sql = "INSERT INTO checkout_requests "
                    + "(tenant_id, request_type, requested_date, requested_time, reason) "
                    + "VALUES (?, ?, ?, ?, ?)";

            PreparedStatement ps = conn.prepareStatement(sql);

            TenantDAO tenantDAO = new TenantDAO();
            int tenantId = tenantDAO.getTenantIdByUserId(user.getId());


            // ❗ Safety check
            if (tenantId == -1) {
                request.setAttribute("error", "Tenant not found!");
                request.getRequestDispatcher("request-check.jsp").forward(request, response);
                return;
            }

            ps.setInt(1, tenantId); // ONLY THIS (remove duplicate)
            ps.setString(2, type);
            ps.setDate(3, Date.valueOf(date));
            ps.setTime(4, Time.valueOf(time + ":00"));
            ps.setString(5, reason);

            ps.executeUpdate();

            request.setAttribute("success", "Request submitted!");

        } catch (Exception e) {
            e.printStackTrace(); 
            request.setAttribute("error", "Failed to submit request");
        }

        request.getRequestDispatcher("request-check.jsp").forward(request, response);
    }
}