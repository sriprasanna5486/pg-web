package com.pgmanagement.controller;

import com.pgmanagement.dao.ComplaintDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/update-complaint")
public class UpdateComplaintServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        String status = request.getParameter("status");
        String resp = request.getParameter("response");

        ComplaintDAO dao = new ComplaintDAO();
        boolean success = dao.respondToComplaint(id, status, resp);

        if (success) {
            response.sendRedirect("view-complaints");
        } else {
            response.getWriter().println("Update failed");
        }
    }
}