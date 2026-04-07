package com.pgmanagement.util;

import com.pgmanagement.model.User;

public class SessionManager {

    private static SessionManager instance;

    private User currentUser;
    private int currentTenantId = -1;

    // Private constructor
    private SessionManager() {}

    // Get the single instance
    public static SessionManager getInstance() {
        if (instance == null) {
            instance = new SessionManager();
        }
        return instance;
    }

    // Store logged in user
    public void setCurrentUser(User user) {
        this.currentUser = user;
    }

    // Get logged in user
    public User getCurrentUser() {
        return currentUser;
    }

    // Store tenant ID
    public void setCurrentTenantId(int id) {
        this.currentTenantId = id;
    }

    // Get tenant ID
    public int getCurrentTenantId() {
        return currentTenantId;
    }

    // Check if logged in user is Owner
    public boolean isOwner() {
        return currentUser != null && "OWNER".equals(currentUser.getRole());
    }

    // Check if logged in user is Tenant
    public boolean isTenant() {
        return currentUser != null && "TENANT".equals(currentUser.getRole());
    }

    // Logout - clear everything
    public void logout() {
        currentUser = null;
        currentTenantId = -1;
    }
}