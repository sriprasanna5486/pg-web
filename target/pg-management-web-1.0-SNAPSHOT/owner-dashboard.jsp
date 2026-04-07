<%@ page import="com.pgmanagement.model.User, com.pgmanagement.dao.*, com.pgmanagement.model.*, com.pgmanagement.util.*, java.util.*" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    if (!"OWNER".equals(user.getRole())) { response.sendRedirect("tenant-dashboard.jsp"); return; }

    TenantDAO tDao = new TenantDAO();
    RoomDAO rDao   = new RoomDAO();
    ComplaintDAO cDao = new ComplaintDAO();
    BillDAO bDao   = new BillDAO();

    int totalTenants   = tDao.countActiveTenants();
    int totalRooms     = rDao.getTotalRooms();
    int occupiedRooms  = rDao.getOccupiedRooms();
    int openComplaints = cDao.countOpenComplaints();
    int pendingReqs    = tDao.getPendingRequests().size();
    double revenue     = bDao.getTotalRevenue();
    List<Complaint> complaints = cDao.getAllComplaints();
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Owner Dashboard - StayEase PG</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Segoe UI', Arial, sans-serif; background: #f0f4ff; display: flex; min-height: 100vh; }
        .sidebar { width: 240px; background: #1e3a5f; min-height: 100vh; position: fixed; left: 0; top: 0; display: flex; flex-direction: column; }
        .sidebar-header { padding: 24px 18px; border-bottom: 1px solid rgba(255,255,255,0.1); }
        .sidebar-logo { font-size: 1.2rem; font-weight: 700; color: #fff; }
        .sidebar-logo span { color: #fbbf24; }
        .user-name { color: #fff; font-size: 0.88rem; font-weight: 600; margin-top: 10px; }
        .role-badge { display: inline-block; background: #2563eb; color: #fff; font-size: 0.65rem; font-weight: 700; padding: 2px 8px; border-radius: 10px; margin-top: 4px; }
        .sidebar-nav { padding: 14px 10px; flex: 1; }
        .nav-label { color: rgba(255,255,255,0.35); font-size: 0.65rem; text-transform: uppercase; letter-spacing: 0.1em; padding: 0 8px; margin: 14px 0 6px; }
        .nav-item { display: block; padding: 10px 12px; border-radius: 8px; color: rgba(255,255,255,0.6); font-size: 0.88rem; text-decoration: none; margin-bottom: 2px; transition: all 0.2s; }
        .nav-item:hover { background: rgba(255,255,255,0.08); color: #fff; }
        .nav-item.active { background: rgba(251,191,36,0.2); color: #fbbf24; font-weight: 600; }
        .sidebar-footer { padding: 14px 10px; border-top: 1px solid rgba(255,255,255,0.1); }
        .logout-link { display: block; padding: 10px 12px; border-radius: 8px; background: rgba(239,68,68,0.15); color: #fca5a5; text-decoration: none; font-size: 0.88rem; }
        .logout-link:hover { background: rgba(239,68,68,0.25); }
        .main { margin-left: 240px; flex: 1; }
        .topbar { background: #fff; padding: 0 28px; height: 60px; display: flex; align-items: center; justify-content: space-between; border-bottom: 1px solid #e2e8f0; }
        .topbar-title { font-size: 1.2rem; font-weight: 700; color: #1e293b; }
        .content { padding: 28px; }
        .alert-success { background: #f0fdf4; border: 1px solid #bbf7d0; color: #16a34a; padding: 12px 16px; border-radius: 10px; margin-bottom: 20px; font-size: 0.88rem; }
        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 18px; margin-bottom: 24px; }
        .stat-card { background: #fff; border-radius: 14px; padding: 20px; border: 1px solid #e2e8f0; }
        .stat-icon { width: 40px; height: 40px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 0.8rem; font-weight: 700; margin-bottom: 14px; }
        .stat-icon.blue { background: #dbeafe; color: #2563eb; }
        .stat-icon.green { background: #dcfce7; color: #16a34a; }
        .stat-icon.orange { background: #ffedd5; color: #ea580c; }
        .stat-icon.red { background: #fee2e2; color: #dc2626; }
        .stat-value { font-size: 1.8rem; font-weight: 700; color: #1e293b; margin-bottom: 4px; }
        .stat-label { color: #94a3b8; font-size: 0.78rem; }
        .grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
        .card { background: #fff; border-radius: 14px; border: 1px solid #e2e8f0; overflow: hidden; }
        .card-header { padding: 16px 20px; border-bottom: 1px solid #f1f5f9; display: flex; justify-content: space-between; align-items: center; }
        .card-title { font-size: 0.95rem; font-weight: 600; color: #1e293b; }
        table { width: 100%; border-collapse: collapse; }
        th { background: #f8fafc; padding: 10px 16px; text-align: left; font-size: 0.72rem; font-weight: 700; color: #64748b; text-transform: uppercase; }
        td { padding: 12px 16px; font-size: 0.86rem; color: #1e293b; border-top: 1px solid #f1f5f9; }
        .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.7rem; font-weight: 700; }
        .badge-green { background: #dcfce7; color: #16a34a; }
        .badge-red { background: #fee2e2; color: #dc2626; }
        .badge-blue { background: #dbeafe; color: #2563eb; }
        .badge-yellow { background: #fef9c3; color: #ca8a04; }
        .summary-row { display: flex; justify-content: space-between; padding: 11px 20px; border-top: 1px solid #f1f5f9; }
        .summary-label { color: #64748b; font-size: 0.88rem; }
        .summary-val { font-weight: 700; color: #1e293b; font-size: 0.9rem; }
        .quick-actions { display: flex; gap: 10px; padding: 16px 20px; }
        .action-btn { padding: 9px 18px; border-radius: 8px; text-decoration: none; font-size: 0.82rem; font-weight: 600; }
        .action-btn.primary { background: #1e3a5f; color: #fff; }
        .action-btn.gold { background: #f59e0b; color: #1e293b; }
        .link-btn { padding: 6px 14px; background: #f1f5f9; color: #1e293b; border-radius: 6px; text-decoration: none; font-size: 0.78rem; font-weight: 600; }
        .empty { text-align: center; padding: 32px; color: #94a3b8; }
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
        <a href="owner-dashboard.jsp" class="nav-item active">Dashboard</a>
        <div class="nav-label">Management</div>
        <a href="view-tenants" class="nav-item">Tenants</a>
        <a href="view-rooms" class="nav-item">Rooms</a>
        <a href="view-requests" class="nav-item">Requests</a>
        <div class="nav-label">Finance</div>
        <a href="view-bills" class="nav-item">Bills</a>
        <a href="view-payments" class="nav-item">Payments</a>
        <div class="nav-label">Support</div>
        <a href="view-complaints" class="nav-item">Complaints</a>
    </nav>
    <div class="sidebar-footer">
        <a href="logout" class="logout-link">Logout</a>
    </div>
</aside>

<main class="main">
    <div class="topbar">
        <div class="topbar-title">Dashboard Overview</div>
        <div style="color:#94a3b8;font-size:0.82rem;"><%= java.time.LocalDate.now() %></div>
    </div>
    <div class="content">
        <% if (msg != null && !msg.isEmpty()) { %>
            <div class="alert-success"><%= msg %></div>
        <% } %>

        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon blue">Ten</div>
                <div class="stat-value"><%= totalTenants %></div>
                <div class="stat-label">Total Tenants</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon green">Rev</div>
                <div class="stat-value" style="font-size:1.4rem;">Rs.<%= String.format("%.0f", revenue) %></div>
                <div class="stat-label">Total Revenue</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon orange">Req</div>
                <div class="stat-value"><%= pendingReqs %></div>
                <div class="stat-label">Pending Requests</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon red">Cmp</div>
                <div class="stat-value"><%= openComplaints %></div>
                <div class="stat-label">Open Complaints</div>
            </div>
        </div>

        <div class="grid-2">
            <div class="card">
                <div class="card-header">
                    <div class="card-title">Recent Complaints</div>
                    <a href="view-complaints" class="link-btn">View All</a>
                </div>
                <% int maxC = Math.min(5, complaints.size()); %>
                <% if (complaints.isEmpty()) { %>
                    <div class="empty">No complaints!</div>
                <% } else { %>
                <table>
                    <thead><tr><th>Tenant</th><th>Issue</th><th>Priority</th><th>Status</th></tr></thead>
                    <tbody>
                    <% for (int i = 0; i < maxC; i++) { Complaint c = complaints.get(i); %>
                        <tr>
                            <td><%= c.getTenantName() %></td>
                            <td><%= c.getTitle() %></td>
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
                        </tr>
                    <% } %>
                    </tbody>
                </table>
                <% } %>
            </div>

            <div class="card">
                <div class="card-header">
                    <div class="card-title">Room Summary</div>
                    <a href="view-rooms" class="link-btn">Manage</a>
                </div>
                <div class="summary-row"><span class="summary-label">Total Rooms</span><span class="summary-val"><%= totalRooms %></span></div>
                <div class="summary-row"><span class="summary-label">Occupied</span><span class="summary-val"><span class="badge badge-red"><%= occupiedRooms %></span></span></div>
                <div class="summary-row"><span class="summary-label">Available</span><span class="summary-val"><span class="badge badge-green"><%= totalRooms - occupiedRooms %></span></span></div>
                <div class="summary-row"><span class="summary-label">Occupancy Rate</span><span class="summary-val"><%= totalRooms > 0 ? String.format("%.0f", (occupiedRooms * 100.0 / totalRooms)) : 0 %>%</span></div>
                <div class="quick-actions">
                    <a href="view-requests" class="action-btn primary">Review Requests</a>
                    <a href="view-bills" class="action-btn gold">Manage Bills</a>
                </div>
            </div>
        </div>
    </div>
</main>
</body>
</html>
