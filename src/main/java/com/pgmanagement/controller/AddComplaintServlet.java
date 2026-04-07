package com.pgmanagement.controller;

import com.pgmanagement.dao.ComplaintDAO;
import com.pgmanagement.model.Complaint;
import com.pgmanagement.model.User;
import com.pgmanagement.dao.TenantDAO;


import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/add-complaint")
public class AddComplaintServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        User user = (User) request.getSession().getAttribute("user");

        if (user == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String category = request.getParameter("category");
        String priority = request.getParameter("priority");
        
        Complaint complaint = new Complaint();
        
        complaint.setPriority(priority);
        TenantDAO tenantDAO = new TenantDAO();
        int tenantId = tenantDAO.getTenantIdByUserId(user.getId());

        complaint.setTenantId(tenantId);        
        complaint.setTitle(title);
        complaint.setDescription(description);
        complaint.setCategory(category);

        ComplaintDAO dao = new ComplaintDAO();
        boolean success = dao.addComplaint(complaint);

        if (success) {
            request.setAttribute("success", "Complaint submitted!");
        } else {
            request.setAttribute("error", "Failed to submit complaint");
        }

        request.getRequestDispatcher("raise-complaint.jsp").forward(request, response);
    }
}