<%@ page import="com.pgmanagement.model.User, com.pgmanagement.dao.*, com.pgmanagement.model.Bill, java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    if (!"TENANT".equals(user.getRole())) { response.sendRedirect("owner-dashboard.jsp"); return; }

    TenantDAO tDao = new TenantDAO();
    BillDAO bDao = new BillDAO();
    int tenantId = tDao.getTenantIdByUserId(user.getId());
    Object[] details = tenantId > 0 ? tDao.getTenantDetails(tenantId) : null;
    List<Bill> bills = tenantId > 0 ? bDao.getBillsByTenant(tenantId) : new java.util.ArrayList<>();
    double pendingAmt = bills.stream().filter(b -> !"PAID".equals(b.getStatus())).mapToDouble(b -> b.getTotalAmount() - b.getPaidAmount()).sum();
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Dashboard - StayEase PG</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Segoe UI', Arial, sans-serif; background: #f0f4ff; display: flex; min-height: 100vh; }
        .sidebar { width: 240px; background: #1e3a5f; min-height: 100vh; position: fixed; left: 0; top: 0; display: flex; flex-direction: column; }
        .sidebar-header { padding: 24px 18px; border-bottom: 1px solid rgba(255,255,255,0.1); }
        .sidebar-logo { font-size: 1.2rem; font-weight: 700; color: #fff; }
        .sidebar-logo span { color: #fbbf24; }
        .user-name { color: #fff; font-size: 0.88rem; font-weight: 600; margin-top: 10px; }
        .role-badge { display: inline-block; background: #10b981; color: #fff; font-size: 0.65rem; font-weight: 700; padding: 2px 8px; border-radius: 10px; margin-top: 4px; }
        .sidebar-nav { padding: 14px 10px; flex: 1; }
        .nav-label { color: rgba(255,255,255,0.35); font-size: 0.65rem; text-transform: uppercase; letter-spacing: 0.1em; padding: 0 8px; margin: 14px 0 6px; }
        .nav-item { display: block; padding: 10px 12px; border-radius: 8px; color: rgba(255,255,255,0.6); font-size: 0.88rem; text-decoration: none; margin-bottom: 2px; }
        .nav-item:hover { background: rgba(255,255,255,0.08); color: #fff; }
        .nav-item.active { background: rgba(251,191,36,0.2); color: #fbbf24; font-weight: 600; }
        .sidebar-footer { padding: 14px 10px; border-top: 1px solid rgba(255,255,255,0.1); }
        .logout-link { display: block; padding: 10px 12px; border-radius: 8px; background: rgba(239,68,68,0.15); color: #fca5a5; text-decoration: none; font-size: 0.88rem; }
        .main { margin-left: 240px; flex: 1; }
        .topbar { background: #fff; padding: 0 28px; height: 60px; display: flex; align-items: center; justify-content: space-between; border-bottom: 1px solid #e2e8f0; }
        .topbar-title { font-size: 1.2rem; font-weight: 700; color: #1e293b; }
        .content { padding: 28px; }
        .alert-warn { background: #fff7ed; border: 1px solid #fed7aa; color: #c2410c; padding: 12px 16px; border-radius: 10px; margin-bottom: 20px; display: flex; justify-content: space-between; align-items: center; }
        .alert-success { background: #f0fdf4; border: 1px solid #bbf7d0; color: #16a34a; padding: 12px 16px; border-radius: 10px; margin-bottom: 20px; }
        .stats-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 18px; margin-bottom: 24px; }
        .stat-card { background: #fff; border-radius: 14px; padding: 20px; border: 1px solid #e2e8f0; }
        .stat-icon { width: 40px; height: 40px; border-radius: 10px; font-size: 0.75rem; font-weight: 700; display: flex; align-items: center; justify-content: center; margin-bottom: 14px; }
        .stat-icon.blue { background: #dbeafe; color: #2563eb; }
        .stat-icon.green { background: #dcfce7; color: #16a34a; }
        .stat-icon.orange { background: #ffedd5; color: #ea580c; }
        .stat-icon.teal { background: #ccfbf1; color: #0f766e; }
        .stat-value { font-size: 1.4rem; font-weight: 700; color: #1e293b; margin-bottom: 4px; }
        .stat-label { color: #94a3b8; font-size: 0.78rem; }
        .grid-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; margin-bottom: 20px; }
        .card { background: #fff; border-radius: 14px; border: 1px solid #e2e8f0; overflow: hidden; }
        .card-header { padding: 16px 20px; border-bottom: 1px solid #f1f5f9; }
        .card-title { font-size: 0.95rem; font-weight: 600; color: #1e293b; }
        .quick-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; padding: 16px; }
        .quick-btn { display: flex; flex-direction: column; align-items: center; padding: 18px 12px; border-radius: 10px; background: #f8fafc; border: 1.5px solid #e2e8f0; text-decoration: none; transition: all 0.2s; }
        .quick-btn:hover { background: #1e3a5f; border-color: #1e3a5f; }
        .quick-btn:hover .quick-label { color: #fff; }
        .quick-icon { font-size: 1.4rem; margin-bottom: 6px; }
        .quick-label { font-size: 0.78rem; font-weight: 600; color: #1e293b; text-align: center; }
        .food-box { padding: 16px 20px; }
        .food-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #f1f5f9; font-size: 0.88rem; }
        .food-row:last-child { border: none; font-weight: 700; }
        .food-price { color: #2563eb; font-weight: 600; }
        table { width: 100%; border-collapse: collapse; }
        th { background: #f8fafc; padding: 10px 16px; text-align: left; font-size: 0.72rem; font-weight: 700; color: #64748b; text-transform: uppercase; }
        td { padding: 12px 16px; font-size: 0.86rem; color: #1e293b; border-top: 1px solid #f1f5f9; }
        .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.7rem; font-weight: 700; }
        .badge-green { background: #dcfce7; color: #16a34a; }
        .badge-red { background: #fee2e2; color: #dc2626; }
        .pay-link { color: #2563eb; font-weight: 600; text-decoration: none; font-size: 0.82rem; }
        .info-note { background: #f0f9ff; border: 1px solid #bae6fd; border-radius: 8px; padding: 12px 14px; margin: 0 20px 16px; font-size: 0.8rem; color: #0369a1; line-height: 1.6; }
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
        <a href="tenant-dashboard.jsp" class="nav-item active">Dashboard</a>
        <div class="nav-label">My Stay</div>
        <a href="tenant-bills" class="nav-item">My Bills</a>
        <a href="request-check.jsp" class="nav-item">Check-In / Out</a>
        <div class="nav-label">Support</div>
        <a href="raise-complaint.jsp" class="nav-item">Raise Complaint</a>
        <a href="chatbot.jsp" class="nav-item">PG Assistant</a>
    </nav>
    <div class="sidebar-footer">
        <a href="logout" class="logout-link">Logout</a>
    </div>
</aside>

<main class="main">
    <div class="topbar">
        <div class="topbar-title">My Dashboard</div>
        <div style="color:#94a3b8;font-size:0.85rem;">Welcome, <%= user.getName() %></div>
    </div>
    <div class="content">
        <% if (msg != null && !msg.isEmpty()) { %><div class="alert-success"><%= msg %></div><% } %>
        <% if (pendingAmt > 0) { %>
        <div class="alert-warn">
            <span>You have a pending bill of <strong>Rs. <%= String.format("%.0f", pendingAmt) %></strong></span>
            <a href="tenant-bills" style="color:#c2410c; font-weight:700; text-decoration:none;">Pay Now</a>
        </div>
        <% } %>

        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon blue">Rm</div>
                <div class="stat-value"><%= details != null ? details[3] : "--" %></div>
                <div class="stat-label">My Room</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon green">Rent</div>
                <div class="stat-value">Rs.<%= details != null ? String.format("%.0f", (Double)details[5]) : "0" %></div>
                <div class="stat-label">Monthly Rent</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon orange">Bill</div>
                <div class="stat-value">Rs.<%= String.format("%.0f", pendingAmt) %></div>
                <div class="stat-label">Pending Amount</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon teal">St</div>
                <div class="stat-value" style="font-size:1rem; margin-top:4px;"><%= details != null ? details[8] : "PENDING" %></div>
                <div class="stat-label">Stay Status</div>
            </div>
        </div>

        <div class="grid-2">
            <div class="card">
                <div class="card-header"><div class="card-title">Quick Actions</div></div>
                <div class="quick-grid">
                    <a href="tenant-bills" class="quick-btn">
                        <span class="quick-icon">Rs</span>
                        <span class="quick-label">View Bills</span>
                    </a>
                    <a href="raise-complaint.jsp" class="quick-btn">
                        <span class="quick-icon">!</span>
                        <span class="quick-label">Raise Complaint</span>
                    </a>
                    <a href="request-check.jsp" class="quick-btn">
                        <span class="quick-icon">In</span>
                        <span class="quick-label">Check-In / Out</span>
                    </a>
                    <a href="chatbot.jsp" class="quick-btn">
                        <span class="quick-icon">AI</span>
                        <span class="quick-label">PG Assistant</span>
                    </a>
                </div>
            </div>

            <div class="card">
                <div class="card-header"><div class="card-title">Food Charges</div></div>
                <div class="food-box">
                    <div class="food-row"><span>Breakfast</span><span class="food-price">Rs. 40 / day</span></div>
                    <div class="food-row"><span>Lunch</span><span class="food-price">Rs. 60 / day</span></div>
                    <div class="food-row"><span>Dinner</span><span class="food-price">Rs. 65 / day</span></div>
                    <div class="food-row"><span>Daily Total</span><span class="food-price">Rs. 165 / day</span></div>
                </div>
                <div class="info-note">
                    Food is charged from your check-in time.<br>
                    Before 10 AM - All 3 meals counted<br>
                    Before 2 PM - Lunch and Dinner only<br>
                    Before 10 PM - Only Dinner
                </div>
            </div>
        </div>

        <% if (!bills.isEmpty()) { %>
        <div class="card">
            <div class="card-header" style="display:flex; justify-content:space-between; align-items:center;">
                <div class="card-title">Recent Bills</div>
                <a href="tenant-bills" style="color:#2563eb; font-size:0.82rem; font-weight:600; text-decoration:none;">View All</a>
            </div>
            <table>
                <thead><tr><th>Month</th><th>Rent</th><th>Food</th><th>Total</th><th>Status</th></tr></thead>
                <tbody>
                <% int bc = Math.min(3, bills.size()); for (int i = 0; i < bc; i++) { Bill b = bills.get(i); %>
                    <tr>
                        <td><%= b.getMonth() %> <%= b.getYear() %></td>
                        <td>Rs. <%= String.format("%.0f", b.getRentAmount()) %></td>
                        <td>Rs. <%= String.format("%.0f", b.getFoodAmount()) %></td>
                        <td><strong>Rs. <%= String.format("%.0f", b.getTotalAmount()) %></strong></td>
                        <td>
                            <% if ("PAID".equals(b.getStatus())) { %><span class="badge badge-green">PAID</span>
                            <% } else { %><span class="badge badge-red">UNPAID</span><% } %>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>
        <% } %>
    </div>
</main>
</body>
</html>
