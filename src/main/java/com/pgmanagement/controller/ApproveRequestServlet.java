package com.pgmanagement.controller;

import com.pgmanagement.util.DatabaseUtil;
import com.pgmanagement.model.User;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;

@WebServlet("/approve-request")
public class ApproveRequestServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        User user = (User) request.getSession().getAttribute("user");

        try {
            Connection conn = DatabaseUtil.getConnection();

            String sql = "UPDATE checkout_requests "
                       + "SET status='APPROVED', approved_by=?, approved_at=NOW() "
                       + "WHERE id=?";

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, user.getId());
            ps.setInt(2, id);

            ps.executeUpdate();

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("view-requests");
    }
}