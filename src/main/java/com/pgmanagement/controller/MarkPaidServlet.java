package com.pgmanagement.controller;

import com.pgmanagement.dao.BillDAO;
import com.pgmanagement.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/mark-paid")
public class MarkPaidServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        if (!"OWNER".equals(user.getRole())) {
            response.sendRedirect("tenant-dashboard.jsp");
            return;
        }

        try {
            int billId = Integer.parseInt(
                request.getParameter("billId")
            );
            double amount = Double.parseDouble(
                request.getParameter("amount")
            );

            BillDAO dao = new BillDAO();
            boolean success = dao.markAsPaid(
                billId, amount, "CASH"
            );

            if (success) {
                response.sendRedirect(
                    "view-bills?msg=Bill marked as paid!"
                );
            } else {
                response.sendRedirect(
                    "view-bills?error=Failed to mark bill!"
                );
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(
                "view-bills?error=Error processing bill!"
            );
        }
    }
}
