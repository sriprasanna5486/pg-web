<%@ page import="com.pgmanagement.model.User, com.pgmanagement.model.Complaint, java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    if (!"OWNER".equals(user.getRole())) { response.sendRedirect("tenant-dashboard.jsp"); return; }
    List<Complaint> list = (List<Complaint>) request.getAttribute("complaints");
    if (list == null) list = new java.util.ArrayList<>();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Complaints - StayEase PG</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Segoe UI', Arial, sans-serif; background: #f0f4ff; display: flex; min-height: 100vh; }
        .sidebar { width: 240px; background: #1e3a5f; min-height: 100vh; position: fixed; left: 0; top: 0; display: flex; flex-direction: column; }
        .sidebar-header { padding: 24px 18px; border-bottom: 1px solid rgba(255,255,255,0.1); }
        .sidebar-logo { font-size: 1.2rem; font-weight: 700; color: #fff; }.sidebar-logo span { color: #fbbf24; }
        .user-name { color: #fff; font-size: 0.88rem; margin-top: 10px; }
        .role-badge { display: inline-block; background: #2563eb; color: #fff; font-size: 0.65rem; font-weight: 700; padding: 2px 8px; border-radius: 10px; margin-top: 4px; }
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
        .content { padding: 28px; }
        .card { background: #fff; border-radius: 14px; border: 1px solid #e2e8f0; overflow: hidden; }
        table { width: 100%; border-collapse: collapse; }
        th { background: #f8fafc; padding: 10px 16px; text-align: left; font-size: 0.72rem; font-weight: 700; color: #64748b; text-transform: uppercase; }
        td { padding: 12px 16px; font-size: 0.86rem; color: #1e293b; border-top: 1px solid #f1f5f9; }
        .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.7rem; font-weight: 700; }
        .badge-green { background: #dcfce7; color: #16a34a; }
        .badge-red { background: #fee2e2; color: #dc2626; }
        .badge-blue { background: #dbeafe; color: #2563eb; }
        .badge-yellow { background: #fef9c3; color: #ca8a04; }
        .btn-respond { padding: 5px 12px; background: #8b5cf6; color: #fff; border-radius: 6px; text-decoration: none; font-size: 0.78rem; font-weight: 600; }
        .empty { text-align: center; padding: 40px; color: #94a3b8; }
    </style>
</head>
<body>
<aside class="sidebar">
    <div class="sidebar-header">
        <div class="sidebar-logo">StayEase <span>PG</span></div>
        <div class="user-name"><%= user.getName() %></div>
        <span class="role-badge">OWNER</span>
    </div>
    <nav class="sidebar-nav">
        <div class="nav-label">Main</div>
        <a href="owner-dashboard.jsp" class="nav-item">Dashboard</a>
        <div class="nav-label">Management</div>
        <a href="view-tenants" class="nav-item">Tenants</a>
        <a href="view-rooms" class="nav-item">Rooms</a>
        <a href="view-requests" class="nav-item">Requests</a>
        <div class="nav-label">Finance</div>
        <a href="view-bills" class="nav-item">Bills</a>
        <a href="view-payments" class="nav-item">Payments</a>
        <div class="nav-label">Support</div>
        <a href="view-complaints" class="nav-item active">Complaints</a>
    </nav>
    <div class="sidebar-footer"><a href="logout" class="logout-link">Logout</a></div>
</aside>
<main class="main">
    <div class="topbar"><div class="topbar-title">Complaint Management</div></div>
    <div class="content">
        <div class="card">
            <% if (list.isEmpty()) { %>
                <div class="empty">No complaints found!</div>
            <% } else { %>
            <table>
                <thead><tr><th>Tenant</th><th>Title</th><th>Category</th><th>Priority</th><th>Status</th><th>Date</th><th>Action</th></tr></thead>
                <tbody>
                <% for (Complaint c : list) { %>
                    <tr>
                        <td><%= c.getTenantName() %></td>
                        <td><strong><%= c.getTitle() %></strong></td>
                        <td><span class="badge badge-blue"><%= c.getCategory() %></span></td>
                        <td>
                            <% if ("HIGH".equals(c.getPriority())) { %><span class="badge badge-red"><%= c.getPriority() %></span>
                            <% } else if ("MEDIUM".equals(c.getPriority())) { %><span class="badge badge-yellow"><%= c.getPriority() %></span>
                            <% } else { %><span class="badge badge-green"><%= c.getPriority() %></span><% } %>
                        </td>
                        <td>
                            <% if ("RESOLVED".equals(c.getStatus())) { %><span class="badge badge-green"><%= c.getStatus() %></span>
                            <% } else if ("IN_PROGRESS".equals(c.getStatus())) { %><span class="badge badge-blue"><%= c.getStatus() %></span>
                            <% } else { %><span class="badge badge-red"><%= c.getStatus() %></span><% } %>
                        </td>
                        <td style="color:#94a3b8; font-size:0.8rem;"><%= c.getCreatedAt() != null && c.getCreatedAt().length() > 10 ? c.getCreatedAt().substring(0,10) : "--" %></td>
                        <td><a href="update-complaint.jsp?id=<%= c.getId() %>" class="btn-respond">Respond</a></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
            <% } %>
        </div>
    </div>
</main>
</body>
</html>
