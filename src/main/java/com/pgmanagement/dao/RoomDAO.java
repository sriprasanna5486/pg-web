package com.pgmanagement.dao;

import com.pgmanagement.model.Room;
import com.pgmanagement.util.DatabaseUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class RoomDAO {

    
    public List<Room> getAllRooms() {

        List<Room> list = new ArrayList<>();
        String sql = "SELECT * FROM rooms ORDER BY room_number";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            while (rs.next()) {
                list.add(mapRoom(rs));
            }

        } catch (SQLException e) {
            System.err.println(" Get all rooms error: " + e.getMessage());
        }

        return list;
    }

    
    public List<Room> getAvailableRooms() {

        List<Room> list = new ArrayList<>();
        String sql = "SELECT * FROM rooms WHERE occupied < capacity "
                   + "ORDER BY room_number";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            while (rs.next()) {
                list.add(mapRoom(rs));
            }

        } catch (SQLException e) {
            System.err.println(" Get available rooms error: " + e.getMessage());
        }

        return list;
    }

   
    public Room getRoomById(int id) {

        String sql = "SELECT * FROM rooms WHERE id = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapRoom(rs);
            }

        } catch (SQLException e) {
            System.err.println(" Get room by id error: " + e.getMessage());
        }

        return null;
    }

   
    public boolean addRoom(Room room) {

        String sql = "INSERT INTO rooms (room_number, room_type, capacity, rent, is_ac) "
                   + "VALUES (?, ?, ?, ?, ?)";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, room.getRoomNumber());
            ps.setString(2, room.getRoomType());
            ps.setInt(3, room.getCapacity());
            ps.setDouble(4, room.getRent());
            ps.setInt(5, room.isAc() ? 1 : 0);

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println(" Add room error: " + e.getMessage());
        }

        return false;
    }

   
    public boolean updateOccupancy(int roomId, int delta) {

        String sql = "UPDATE rooms SET occupied = occupied + ? WHERE id = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, delta);
            ps.setInt(2, roomId);

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println(" Update occupancy error: " + e.getMessage());
        }

        return false;
    }

    
    public boolean deleteRoom(int roomId) {

        String sql = "DELETE FROM rooms WHERE id = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, roomId);

            int rows = ps.executeUpdate();
            return rows > 0;

        } catch (SQLException e) {
            System.err.println(" Delete room error: " + e.getMessage());
        }

        return false;
    }

    
    public int getTotalRooms() {

        String sql = "SELECT COUNT(*) FROM rooms";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (SQLException e) {
            System.err.println(" Count rooms error: " + e.getMessage());
        }

        return 0;
    }

    
    public int getOccupiedRooms() {

        String sql = "SELECT COUNT(*) FROM rooms WHERE occupied > 0";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            if (rs.next()) {
                return rs.getInt(1);
            }

        } catch (SQLException e) {
            System.err.println(" Count occupied rooms error: " + e.getMessage());
        }

        return 0;
    }

    
    private Room mapRoom(ResultSet rs) throws SQLException {
        Room room = new Room();
        room.setId(rs.getInt("id"));
        room.setRoomNumber(rs.getString("room_number"));
        room.setRoomType(rs.getString("room_type"));
        room.setCapacity(rs.getInt("capacity"));
        room.setOccupied(rs.getInt("occupied"));
        room.setRent(rs.getDouble("rent"));
        room.setAc(rs.getInt("is_ac") == 1);
        return room;
    }
}