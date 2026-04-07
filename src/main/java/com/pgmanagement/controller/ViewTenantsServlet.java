package com.pgmanagement.controller;

import com.pgmanagement.dao.TenantDAO;
import com.pgmanagement.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/view-tenants")
public class ViewTenantsServlet extends HttpServlet {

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

        TenantDAO dao = new TenantDAO();
        List<Object[]> tenants = dao.getAllActiveTenants();

        request.setAttribute("tenants", tenants);
        request.getRequestDispatcher("view-tenants.jsp")
               .forward(request, response);
    }
}
