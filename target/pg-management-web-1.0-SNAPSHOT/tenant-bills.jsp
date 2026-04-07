<%@ page import="com.pgmanagement.model.User, com.pgmanagement.model.Bill, java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    List<Bill> bills = (List<Bill>) request.getAttribute("bills");
    if (bills == null) bills = new java.util.ArrayList<>();
    double totalBilled = bills.stream().mapToDouble(Bill::getTotalAmount).sum();
    double totalPaid   = bills.stream().mapToDouble(Bill::getPaidAmount).sum();
    double totalDue    = totalBilled - totalPaid;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Bills - StayEase PG</title>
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
        .topbar { background: #fff; padding: 0 28px; height: 60px; display: flex; align-items: center; justify-content: space-between; border-bottom: 1px solid #e2e8f0; }
        .topbar-title { font-size: 1.2rem; font-weight: 700; color: #1e293b; }
        .content { padding: 28px; }
        .summary-cards { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-bottom: 24px; }
        .sum-card { background: #fff; border-radius: 12px; padding: 20px; border: 1px solid #e2e8f0; }
        .sum-label { font-size: 0.75rem; color: #94a3b8; font-weight: 700; text-transform: uppercase; margin-bottom: 8px; }
        .sum-value { font-size: 1.5rem; font-weight: 700; color: #1e293b; }
        .card { background: #fff; border-radius: 14px; border: 1px solid #e2e8f0; overflow: hidden; }
        .card-header { padding: 16px 20px; border-bottom: 1px solid #f1f5f9; display: flex; justify-content: space-between; align-items: center; }
        .card-title { font-size: 0.95rem; font-weight: 600; color: #1e293b; }
        table { width: 100%; border-collapse: collapse; }
        th { background: #f8fafc; padding: 10px 16px; text-align: left; font-size: 0.72rem; font-weight: 700; color: #64748b; text-transform: uppercase; }
        td { padding: 13px 16px; font-size: 0.86rem; color: #1e293b; border-top: 1px solid #f1f5f9; }
        .badge { display: inline-block; padding: 3px 10px; border-radius: 20px; font-size: 0.7rem; font-weight: 700; }
        .badge-green { background: #dcfce7; color: #16a34a; }
        .badge-red { background: #fee2e2; color: #dc2626; }
        .pay-link { color: #2563eb; font-weight: 600; text-decoration: none; font-size: 0.82rem; padding: 5px 12px; background: #dbeafe; border-radius: 6px; }
        .empty { text-align: center; padding: 40px; color: #94a3b8; }
        .pay-btn { display: inline-block; padding: 9px 20px; background: #1e3a5f; color: #fff; border-radius: 8px; text-decoration: none; font-size: 0.82rem; font-weight: 600; }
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
        <a href="tenant-bills" class="nav-item active">My Bills</a>
        <a href="request-check.jsp" class="nav-item">Check-In / Out</a>
        <div class="nav-label">Support</div>
        <a href="raise-complaint.jsp" class="nav-item">Raise Complaint</a>
        <a href="chatbot.jsp" class="nav-item">PG Assistant</a>
    </nav>
    <div class="sidebar-footer"><a href="logout" class="logout-link">Logout</a></div>
</aside>
<main class="main">
    <div class="topbar">
        <div class="topbar-title">My Bills</div>
        <a href="pay-bill" class="pay-btn">Pay Now</a>
    </div>
    <div class="content">
        <div class="summary-cards">
            <div class="sum-card"><div class="sum-label">Total Billed</div><div class="sum-value">Rs. <%= String.format("%.0f", totalBilled) %></div></div>
            <div class="sum-card"><div class="sum-label">Total Paid</div><div class="sum-value" style="color:#16a34a;">Rs. <%= String.format("%.0f", totalPaid) %></div></div>
            <div class="sum-card"><div class="sum-label">Outstanding</div><div class="sum-value" style="color:<%= totalDue > 0 ? "#dc2626" : "#16a34a" %>;">Rs. <%= String.format("%.0f", totalDue) %></div></div>
        </div>
        <div class="card">
            <div class="card-header"><div class="card-title">All Bills</div></div>
            <% if (bills.isEmpty()) { %>
                <div class="empty">No bills generated yet.</div>
            <% } else { %>
            <table>
                <thead><tr><th>Month / Year</th><th>Rent</th><th>Food</th><th>Total</th><th>Paid</th><th>Balance</th><th>Status</th><th>Action</th></tr></thead>
                <tbody>
                <% for (Bill b : bills) { double balance = b.getTotalAmount() - b.getPaidAmount(); %>
                    <tr>
                        <td><strong><%= b.getMonth() %> <%= b.getYear() %></strong></td>
                        <td>Rs. <%= String.format("%.0f", b.getRentAmount()) %></td>
                        <td>Rs. <%= String.format("%.0f", b.getFoodAmount()) %></td>
                        <td><strong>Rs. <%= String.format("%.0f", b.getTotalAmount()) %></strong></td>
                        <td style="color:#16a34a;">Rs. <%= String.format("%.0f", b.getPaidAmount()) %></td>
                        <td style="color:<%= balance > 0 ? "#dc2626" : "#16a34a" %>; font-weight:600;">Rs. <%= String.format("%.0f", balance) %></td>
                        <td><% if ("PAID".equals(b.getStatus())) { %><span class="badge badge-green">PAID</span><% } else { %><span class="badge badge-red">UNPAID</span><% } %></td>
                        <td><% if (!"PAID".equals(b.getStatus())) { %><a href="pay-bill" class="pay-link">Pay Now</a><% } %></td>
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
