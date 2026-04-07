package com.pgmanagement.controller;

import com.pgmanagement.dao.ComplaintDAO;
import com.pgmanagement.model.Complaint;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;

@WebServlet("/view-complaints")
public class ViewComplaintsServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        ComplaintDAO dao = new ComplaintDAO();
        List<Complaint> complaints = dao.getAllComplaints();

        request.setAttribute("complaints", complaints);
        request.getRequestDispatcher("view-complaints.jsp").forward(request, response);
    }
}