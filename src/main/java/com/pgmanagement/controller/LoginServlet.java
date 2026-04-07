package com.pgmanagement.controller;

import com.pgmanagement.dao.UserDAO;
import com.pgmanagement.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        UserDAO userDAO = new UserDAO();
        User user = userDAO.login(email, password); 

        if (user != null) {
            HttpSession session = request.getSession();
            session.setAttribute("user", user);

            if ("OWNER".equals(user.getRole())) {
                response.sendRedirect("owner-dashboard.jsp");
            } else {
                response.sendRedirect("tenant-dashboard.jsp");
            }

        } else {
            request.setAttribute("error", "Invalid Credentials");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}