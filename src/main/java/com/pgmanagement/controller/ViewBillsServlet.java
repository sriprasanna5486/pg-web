package com.pgmanagement.controller;

import com.pgmanagement.dao.BillDAO;
import com.pgmanagement.dao.TenantDAO;
import com.pgmanagement.model.Bill;
import com.pgmanagement.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.time.LocalDate;
import java.time.Month;
import java.util.List;
import java.util.Objects;

@WebServlet("/view-bills")
public class ViewBillsServlet extends HttpServlet {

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

        BillDAO dao = new BillDAO();
        List<Bill> bills = dao.getAllBills();

        request.setAttribute("bills", bills);
        request.getRequestDispatcher("view-bills.jsp")
               .forward(request, response);
    }

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // Generate bills for all active tenants
        String monthStr = request.getParameter("month");
        String yearStr  = request.getParameter("year");

        try {
            int month = Integer.parseInt(monthStr);
            int year  = Integer.parseInt(yearStr);

            TenantDAO tDao = new TenantDAO();
            BillDAO bDao   = new BillDAO();

            List<Object[]> tenants =
                tDao.getAllActiveTenants();
            int count = 0;

            for (Object[] t : tenants) {
                if ("APPROVED".equals(t[7])) {
                    Bill b = bDao.generateMonthlyBill(
                        (int) t[0], month, year
                    );
                    if (b != null) count++;
                }
            }

            response.sendRedirect(
                "view-bills?msg=Generated "
                + count + " bills for "
                + Month.of(month).name()
                + " " + year
            );

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(
                "view-bills?error=Failed to generate bills!"
            );
        }
    }
}
