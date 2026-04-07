package com.pgmanagement.controller;

import com.pgmanagement.dao.RoomDAO;
import com.pgmanagement.model.Room;
import com.pgmanagement.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/view-rooms")
public class ViewRoomsServlet extends HttpServlet {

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

        RoomDAO dao = new RoomDAO();
        List<Room> rooms = dao.getAllRooms();

        request.setAttribute("rooms", rooms);
        request.getRequestDispatcher("view-rooms.jsp")
               .forward(request, response);
    }

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        // Add new room
        String roomNumber = request.getParameter("roomNumber");
        String roomType   = request.getParameter("roomType");
        String capacityStr = request.getParameter("capacity");

        try {
            Room room = new Room();
            room.setRoomNumber(roomNumber.trim());
            room.setRoomType(roomType);
            room.setAc("AC".equals(roomType));
            room.setRent("AC".equals(roomType) ? 5500 : 4500);
            room.setCapacity(
                Integer.parseInt(capacityStr.trim())
            );
            room.setOccupied(0);

            RoomDAO dao = new RoomDAO();
            if (dao.addRoom(room)) {
                response.sendRedirect(
                    "view-rooms?msg=Room added successfully!"
                );
            } else {
                response.sendRedirect(
                    "view-rooms?error=Failed to add room!"
                );
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(
                "view-rooms?error=Error adding room!"
            );
        }
    }
}
