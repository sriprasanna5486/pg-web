<%@ page import="com.pgmanagement.model.User, com.pgmanagement.model.Bill, java.util.List, java.time.LocalDate" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    if (!"OWNER".equals(user.getRole())) { response.sendRedirect("tenant-dashboard.jsp"); return; }
    List<Bill> bills = (List<Bill>) request.getAttribute("bills");
    if (bills == null) bills = new java.util.ArrayList<>();
    String msg = request.getParameter("msg");
    String err = request.getParameter("error");
    double totalRevenue = bills.stream().mapToDouble(Bill::getPaidAmount).sum();
    double totalPending = bills.stream().filter(b -> !"PAID".equals(b.getStatus())).mapToDouble(b -> b.getTotalAmount() - b.getPaidAmount()).sum();
    long unpaidCount = bills.stream().filter(b -> !"PAID".equals(b.getStatus())).count();
    int currentMonth = LocalDate.now().getMonthValue();
    int currentYear  = LocalDate.now().getYear();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bills - StayEase PG</title>
    <style>
        *{box-sizing:border-box;margin:0;padding:0;}
        body{font-family:'Segoe UI',Arial,sans-serif;background:#f0f4ff;display:flex;min-height:100vh;}
        .sidebar{width:240px;background:#1e3a5f;min-height:100vh;position:fixed;left:0;top:0;display:flex;flex-direction:column;}
        .sidebar-header{padding:24px 18px;border-bottom:1px solid rgba(255,255,255,0.1);}
        .sidebar-logo{font-size:1.2rem;font-weight:700;color:#fff;}.sidebar-logo span{color:#fbbf24;}
        .user-name{color:#fff;font-size:0.88rem;margin-top:10px;}
        .role-badge{display:inline-block;background:#2563eb;color:#fff;font-size:0.65rem;font-weight:700;padding:2px 8px;border-radius:10px;margin-top:4px;}
        .sidebar-nav{padding:14px 10px;flex:1;}
        .nav-label{color:rgba(255,255,255,0.35);font-size:0.65rem;text-transform:uppercase;padding:0 8px;margin:14px 0 6px;}
        .nav-item{display:block;padding:10px 12px;border-radius:8px;color:rgba(255,255,255,0.6);font-size:0.88rem;text-decoration:none;margin-bottom:2px;}
        .nav-item:hover{background:rgba(255,255,255,0.08);color:#fff;}
        .nav-item.active{background:rgba(251,191,36,0.2);color:#fbbf24;font-weight:600;}
        .sidebar-footer{padding:14px 10px;border-top:1px solid rgba(255,255,255,0.1);}
        .logout-link{display:block;padding:10px 12px;border-radius:8px;background:rgba(239,68,68,0.15);color:#fca5a5;text-decoration:none;font-size:0.88rem;}
        .main{margin-left:240px;flex:1;}
        .topbar{background:#fff;padding:0 28px;height:60px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid #e2e8f0;position:sticky;top:0;z-index:40;}
        .topbar-title{font-size:1.2rem;font-weight:700;color:#1e293b;}
        .content{padding:28px;}
        .alert-success{background:#f0fdf4;border:1px solid #bbf7d0;color:#16a34a;padding:12px 16px;border-radius:10px;margin-bottom:20px;font-size:0.88rem;}
        .alert-error{background:#fef2f2;border:1px solid #fecaca;color:#dc2626;padding:12px 16px;border-radius:10px;margin-bottom:20px;font-size:0.88rem;}
        .stats-bar{display:grid;grid-template-columns:repeat(3,1fr);gap:16px;margin-bottom:20px;}
        .stat-mini{background:#fff;border-radius:12px;padding:18px 20px;border:1px solid #e2e8f0;}
        .stat-mini-label{color:#94a3b8;font-size:0.75rem;font-weight:600;text-transform:uppercase;margin-bottom:8px;}
        .stat-mini-val{font-size:1.5rem;font-weight:800;color:#1e293b;}
        .generate-box{background:#fff;border-radius:14px;border:1px solid #e2e8f0;padding:20px;margin-bottom:20px;display:flex;align-items:center;gap:16px;flex-wrap:wrap;}
        .generate-box label{font-size:0.75rem;font-weight:700;color:#374151;text-transform:uppercase;display:block;margin-bottom:4px;}
        .generate-box select{padding:9px 12px;border:1.5px solid #e2e8f0;border-radius:8px;font-size:0.88rem;outline:none;font-family:inherit;}
        .generate-box select:focus{border-color:#2563eb;}
        .btn-generate{padding:10px 22px;background:#f59e0b;color:#1e293b;border:none;border-radius:8px;font-size:0.88rem;font-weight:700;cursor:pointer;font-family:inherit;}
        .btn-generate:hover{background:#fbbf24;}
        .card{background:#fff;border-radius:14px;border:1px solid #e2e8f0;overflow:hidden;}
        .card-header{padding:16px 20px;border-bottom:1px solid #f1f5f9;display:flex;justify-content:space-between;align-items:center;}
        .card-title{font-size:0.95rem;font-weight:600;color:#1e293b;}
        table{width:100%;border-collapse:collapse;}
        th{background:#f8fafc;padding:10px 16px;text-align:left;font-size:0.72rem;font-weight:700;color:#64748b;text-transform:uppercase;}
        td{padding:13px 16px;font-size:0.86rem;color:#1e293b;border-top:1px solid #f1f5f9;}
        tr:hover td{background:#f8fafc;}
        .badge{display:inline-block;padding:3px 10px;border-radius:20px;font-size:0.7rem;font-weight:700;}
        .badge-green{background:#dcfce7;color:#16a34a;}
        .badge-red{background:#fee2e2;color:#dc2626;}
        .badge-yellow{background:#fef9c3;color:#ca8a04;}
        .btn-pay{padding:5px 12px;background:#22c55e;color:#fff;border-radius:6px;text-decoration:none;font-size:0.78rem;font-weight:600;border:none;cursor:pointer;}
        .btn-pay:hover{background:#16a34a;}
        .empty{text-align:center;padding:40px;color:#94a3b8;}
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
        <a href="view-bills" class="nav-item active">Bills</a>
        <a href="view-payments" class="nav-item">Payments</a>
        <div class="nav-label">Support</div>
        <a href="view-complaints" class="nav-item">Complaints</a>
    </nav>
    <div class="sidebar-footer"><a href="logout" class="logout-link">Logout</a></div>
</aside>

<main class="main">
    <div class="topbar">
        <div class="topbar-title">Bill Management</div>
        <a href="generate-bill.jsp" style="padding:8px 18px;background:#1e3a5f;color:#fff;border-radius:8px;text-decoration:none;font-size:0.82rem;font-weight:600;">Generate Single Bill</a>
    </div>
    <div class="content">
        <% if (msg != null && !msg.isEmpty()) { %><div class="alert-success"><%= msg %></div><% } %>
        <% if (err != null && !err.isEmpty()) { %><div class="alert-error"><%= err %></div><% } %>

        <!-- STATS -->
        <div class="stats-bar">
            <div class="stat-mini">
                <div class="stat-mini-label">Total Revenue</div>
                <div class="stat-mini-val">Rs. <%= String.format("%.0f", totalRevenue) %></div>
            </div>
            <div class="stat-mini">
                <div class="stat-mini-label">Pending Amount</div>
                <div class="stat-mini-val" style="color:#dc2626;">Rs. <%= String.format("%.0f", totalPending) %></div>
            </div>
            <div class="stat-mini">
                <div class="stat-mini-label">Unpaid Bills</div>
                <div class="stat-mini-val" style="color:#d97706;"><%= unpaidCount %></div>
            </div>
        </div>

        <!-- GENERATE BULK BILLS -->
        <div class="generate-box">
            <div style="font-size:0.95rem;font-weight:700;color:#1e293b;flex-shrink:0;">Generate Monthly Bills</div>
            <form action="view-bills" method="post" style="display:flex;gap:12px;align-items:flex-end;flex-wrap:wrap;">
                <div>
                    <label>Month</label>
                    <select name="month">
                        <% String[] months = {"January","February","March","April","May","June","July","August","September","October","November","December"};
                           for (int i = 1; i <= 12; i++) { %>
                            <option value="<%= i %>" <%= i == currentMonth ? "selected" : "" %>><%= months[i-1] %></option>
                        <% } %>
                    </select>
                </div>
                <div>
                    <label>Year</label>
                    <select name="year">
                        <option value="2024" <%= currentYear == 2024 ? "selected" : "" %>>2024</option>
                        <option value="2025" <%= currentYear == 2025 ? "selected" : "" %>>2025</option>
                        <option value="2026" <%= currentYear == 2026 ? "selected" : "" %>>2026</option>
                    </select>
                </div>
                <button type="submit" class="btn-generate">Generate for All Tenants</button>
            </form>
        </div>

        <!-- BILLS TABLE -->
        <div class="card">
            <div class="card-header">
                <div class="card-title">All Bills</div>
                <span style="color:#94a3b8;font-size:0.82rem;"><%= bills.size() %> bills total</span>
            </div>
            <% if (bills.isEmpty()) { %>
                <div class="empty">No bills generated yet. Use the form above to generate bills.</div>
            <% } else { %>
            <table>
                <thead>
                    <tr><th>Tenant</th><th>Room</th><th>Period</th><th>Rent</th><th>Food</th><th>Total</th><th>Paid</th><th>Status</th><th>Action</th></tr>
                </thead>
                <tbody>
                <% for (Bill b : bills) { %>
                    <tr>
                        <td><strong><%= b.getTenantName() != null ? b.getTenantName() : "Tenant #" + b.getTenantId() %></strong></td>
                        <td><%= b.getRoomNumber() != null ? b.getRoomNumber() : "--" %></td>
                        <td style="color:#64748b;"><%= b.getMonth() %> <%= b.getYear() %></td>
                        <td>Rs. <%= String.format("%.0f", b.getRentAmount()) %></td>
                        <td>Rs. <%= String.format("%.0f", b.getFoodAmount()) %></td>
                        <td><strong>Rs. <%= String.format("%.0f", b.getTotalAmount()) %></strong></td>
                        <td style="color:#16a34a;">Rs. <%= String.format("%.0f", b.getPaidAmount()) %></td>
                        <td>
                            <% if ("PAID".equals(b.getStatus())) { %>
                                <span class="badge badge-green">PAID</span>
                            <% } else if ("PARTIAL".equals(b.getStatus())) { %>
                                <span class="badge badge-yellow">PARTIAL</span>
                            <% } else { %>
                                <span class="badge badge-red">UNPAID</span>
                            <% } %>
                        </td>
                        <td>
                            <% if (!"PAID".equals(b.getStatus())) { %>
                                <a href="mark-paid?billId=<%= b.getId() %>&amount=<%= b.getTotalAmount() - b.getPaidAmount() %>" class="btn-pay"
                                   onclick="return confirm('Mark this bill as paid?')">Mark Paid</a>
                            <% } %>
                        </td>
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
