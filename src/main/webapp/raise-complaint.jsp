<%@ page import="com.pgmanagement.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    String err = (String) request.getAttribute("error");
    String suc = (String) request.getAttribute("success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Raise Complaint - StayEase PG</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Segoe UI', Arial, sans-serif; background: #f0f4ff; display: flex; min-height: 100vh; }
        .sidebar { width: 240px; background: #1e3a5f; min-height: 100vh; position: fixed; left: 0; top: 0; display: flex; flex-direction: column; }
        .sidebar-header { padding: 24px 18px; border-bottom: 1px solid rgba(255,255,255,0.1); }
        .sidebar-logo { font-size: 1.2rem; font-weight: 700; color: #fff; }.sidebar-logo span { color: #fbbf24; }
        .user-name { color: #fff; font-size: 0.88rem; margin-top: 10px; }
        .role-badge { display: inline-block; background: #10b981; color: #fff; font-size: 0.65rem; font-weight: 700; padding: 2px 8px; border-radius: 10px; margin-top: 4px; }
        .sidebar-nav { padding: 14px 10px; flex: 1; }
        .nav-label { color: rgba(255,255,255,0.35); font-size: 0.65rem; text-transform: uppercase; padding: 0 8px; margin: 14px 0 6px; }
        .nav-item { display: block; padding: 10px 12px; border-radius: 8px; color: rgba(255,255,255,0.6); font-size: 0.88rem; text-decoration: none; margin-bottom: 2px; }
        .nav-item:hover { background: rgba(255,255,255,0.08); color: #fff; }
        .nav-item.active { background: rgba(251,191,36,0.2); color: #fbbf24; font-weight: 600; }
        .sidebar-footer { padding: 14px 10px; border-top: 1px solid rgba(255,255,255,0.1); }
        .logout-link { display: block; padding: 10px 12px; border-radius: 8px; background: rgba(239,68,68,0.15); color: #fca5a5; text-decoration: none; font-size: 0.88rem; }
        .main { margin-left: 240px; flex: 1; }
        .topbar { background: #fff; padding: 0 28px; height: 60px; display: flex; align-items: center; border-bottom: 1px solid #e2e8f0; }
        .topbar-title { font-size: 1.2rem; font-weight: 700; color: #1e293b; }
        .content { padding: 28px; max-width: 680px; }
        .card { background: #fff; border-radius: 14px; border: 1px solid #e2e8f0; padding: 28px; }
        .card-title { font-size: 1rem; font-weight: 700; color: #1e293b; margin-bottom: 20px; }
        label { display: block; font-size: 0.75rem; font-weight: 700; color: #374151; text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 5px; }
        input, select, textarea { width: 100%; padding: 10px 14px; border: 1.5px solid #e2e8f0; border-radius: 8px; font-size: 0.9rem; color: #1e293b; outline: none; margin-bottom: 14px; font-family: inherit; }
        input:focus, select:focus, textarea:focus { border-color: #2563eb; }
        textarea { min-height: 100px; resize: vertical; }
        .row { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
        .btn { padding: 11px 24px; background: #1e3a5f; color: #fff; border: none; border-radius: 8px; font-size: 0.9rem; font-weight: 700; cursor: pointer; }
        .btn:hover { background: #2563eb; }
        .error { background: #fef2f2; border: 1px solid #fecaca; color: #dc2626; padding: 10px 14px; border-radius: 8px; margin-bottom: 14px; font-size: 0.85rem; }
        .success { background: #f0fdf4; border: 1px solid #bbf7d0; color: #16a34a; padding: 10px 14px; border-radius: 8px; margin-bottom: 14px; font-size: 0.85rem; }
    </style>
</head>
<body>
<aside class="sidebar">
    <div class="sidebar-header">
        <div class="sidebar-logo">StayEase <span>PG</span></div>
        <div class="user-name"><%= user.getName() %></div>
        <span class="role-badge">TENANT</span>
    </div>
    <nav class="sidebar-nav">
        <div class="nav-label">Main</div>
        <a href="tenant-dashboard.jsp" class="nav-item">Dashboard</a>
        <div class="nav-label">My Stay</div>
        <a href="tenant-bills" class="nav-item">My Bills</a>
        <a href="request-check.jsp" class="nav-item">Check-In / Out</a>
        <div class="nav-label">Support</div>
        <a href="raise-complaint.jsp" class="nav-item active">Raise Complaint</a>
        <a href="chatbot.jsp" class="nav-item">PG Assistant</a>
    </nav>
    <div class="sidebar-footer"><a href="logout" class="logout-link">Logout</a></div>
</aside>
<main class="main">
    <div class="topbar"><div class="topbar-title">Raise Complaint</div></div>
    <div class="content">
        <div class="card">
            <div class="card-title">Submit a Complaint</div>
            <% if (err != null) { %><div class="error"><%= err %></div><% } %>
            <% if (suc != null) { %><div class="success"><%= suc %></div><% } %>
            <form action="add-complaint" method="post">
                <label>Complaint Title</label>
                <input type="text" name="title" placeholder="Brief title of your issue" required>
                <div class="row">
                    <div>
                        <label>Category</label>
                        <select name="category" required>
                            <option value="">Select category</option>
                            <option value="Maintenance">Maintenance</option>
                            <option value="WiFi/Internet">WiFi / Internet</option>
                            <option value="Water/Plumbing">Water / Plumbing</option>
                            <option value="Electrical">Electrical</option>
                            <option value="Food">Food</option>
                            <option value="Cleanliness">Cleanliness</option>
                            <option value="Security">Security</option>
                            <option value="Other">Other</option>
                        </select>
                    </div>
                    <div>
                        <label>Priority</label>
                        <select name="priority">
                            <option value="LOW">Low</option>
                            <option value="MEDIUM" selected>Medium</option>
                            <option value="HIGH">High</option>
                        </select>
                    </div>
                </div>
                <label>Description</label>
                <textarea name="description" placeholder="Describe your issue in detail..." required></textarea>
                <button type="submit" class="btn">Submit Complaint</button>
            </form>
        </div>
    </div>
</main>
</body>
</html>
