package com.pgmanagement.dao;

import com.pgmanagement.model.User;
import com.pgmanagement.util.DatabaseUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    
    public User login(String email, String password) {

        String sql = "SELECT * FROM users WHERE email = ? AND password = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, email);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                return mapUser(rs); // found → return user
            }

        } catch (SQLException e) {
            System.err.println(" Login error: " + e.getMessage());
        }

        return null; // not found
    }

    
    public boolean register(User user) {

        String sql = "INSERT INTO users (name, email, password, phone, role) "
                   + "VALUES (?, ?, ?, ?, ?)";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, user.getName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPassword());
            ps.setString(4, user.getPhone());
            ps.setString(5, "TENANT"); // always register as tenant

            int rows = ps.executeUpdate();
            return rows > 0; // true if inserted

        } catch (SQLException e) {
            System.err.println(" Register error: " + e.getMessage());
        }

        return false;
    }

   
    public boolean emailExists(String email) {

        String sql = "SELECT id FROM users WHERE email = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, email);

            ResultSet rs = ps.executeQuery();
            return rs.next(); // true if found

        } catch (SQLException e) {
            System.err.println(" Email check error: " + e.getMessage());
        }

        return false;
    }

    
    public List<User> getAllTenants() {

        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM users WHERE role = 'TENANT'";

        try {
            Connection conn = DatabaseUtil.getConnection();
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery(sql);

            while (rs.next()) {
                list.add(mapUser(rs));
            }

        } catch (SQLException e) {
            System.err.println(" Get tenants error: " + e.getMessage());
        }

        return list;
    }

    
    public User getUserById(int id) {

        String sql = "SELECT * FROM users WHERE id = ?";

        try {
            Connection conn = DatabaseUtil.getConnection();
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return mapUser(rs);
            }

        } catch (SQLException e) {
            System.err.println(" Get user error: " + e.getMessage());
        }

        return null;
    }

    
    private User mapUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getInt("id"));
        user.setName(rs.getString("name"));
        user.setEmail(rs.getString("email"));
        user.setPhone(rs.getString("phone"));
        user.setRole(rs.getString("role"));
        user.setPassword(rs.getString("password"));
        return user;
    }
}