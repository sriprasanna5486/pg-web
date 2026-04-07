<%@ page import="com.pgmanagement.model.User, java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    if (!"OWNER".equals(user.getRole())) { response.sendRedirect("tenant-dashboard.jsp"); return; }
    List<Object[]> tenants = (List<Object[]>) request.getAttribute("tenants");
    if (tenants == null) tenants = new java.util.ArrayList<>();
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tenants - StayEase PG</title>
    <style>
        *{box-sizing:border-box;margin:0;padding:0;}
        body{font-family:'Segoe UI',Arial,sans-serif;background:#f0f4ff;display:flex;min-height:100vh;}
        .sidebar{width:240px;background:#1e3a5f;min-height:100vh;position:fixed;left:0;top:0;display:flex;flex-direction:column;}
        .sidebar-header{padding:24px 18px;border-bottom:1px solid rgba(255,255,255,0.1);}
        .sidebar-logo{font-size:1.2rem;font-weight:700;color:#fff;}
        .sidebar-logo span{color:#fbbf24;}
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
        .search-bar{display:flex;gap:12px;margin-bottom:20px;}
        .search-input{flex:1;padding:10px 16px;border:1.5px solid #e2e8f0;border-radius:8px;font-size:0.9rem;outline:none;font-family:inherit;}
        .search-input:focus{border-color:#2563eb;}
        .card{background:#fff;border-radius:14px;border:1px solid #e2e8f0;overflow:hidden;}
        .stats-bar{display:grid;grid-template-columns:repeat(3,1fr);gap:16px;margin-bottom:20px;}
        .stat-mini{background:#fff;border-radius:12px;padding:16px 20px;border:1px solid #e2e8f0;display:flex;justify-content:space-between;align-items:center;}
        .stat-mini-label{color:#94a3b8;font-size:0.78rem;}
        .stat-mini-val{font-size:1.3rem;font-weight:700;color:#1e293b;}
        table{width:100%;border-collapse:collapse;}
        th{background:#f8fafc;padding:10px 16px;text-align:left;font-size:0.72rem;font-weight:700;color:#64748b;text-transform:uppercase;}
        td{padding:13px 16px;font-size:0.86rem;color:#1e293b;border-top:1px solid #f1f5f9;vertical-align:middle;}
        tr:hover td{background:#f8fafc;}
        .badge{display:inline-block;padding:3px 10px;border-radius:20px;font-size:0.7rem;font-weight:700;}
        .badge-green{background:#dcfce7;color:#16a34a;}
        .badge-red{background:#fee2e2;color:#dc2626;}
        .badge-yellow{background:#fef9c3;color:#ca8a04;}
        .badge-blue{background:#dbeafe;color:#2563eb;}
        .avatar{width:34px;height:34px;border-radius:50%;background:#dbeafe;color:#2563eb;display:flex;align-items:center;justify-content:center;font-weight:700;font-size:0.82rem;flex-shrink:0;}
        .tenant-info{display:flex;align-items:center;gap:10px;}
        .tenant-name{font-weight:600;font-size:0.88rem;color:#1e293b;}
        .tenant-email{font-size:0.75rem;color:#94a3b8;}
        .empty{text-align:center;padding:48px;color:#94a3b8;}
        .empty-icon{font-size:2rem;margin-bottom:10px;color:#cbd5e1;}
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
        <a href="view-tenants" class="nav-item active">Tenants</a>
        <a href="view-rooms" class="nav-item">Rooms</a>
        <a href="view-requests" class="nav-item">Requests</a>
        <div class="nav-label">Finance</div>
        <a href="view-bills" class="nav-item">Bills</a>
        <a href="view-payments" class="nav-item">Payments</a>
        <div class="nav-label">Support</div>
        <a href="view-complaints" class="nav-item">Complaints</a>
    </nav>
    <div class="sidebar-footer"><a href="logout" class="logout-link">Logout</a></div>
</aside>

<main class="main">
    <div class="topbar">
        <div class="topbar-title">Tenant Management</div>
        <span style="color:#94a3b8;font-size:0.82rem;"><%= tenants.size() %> tenants total</span>
    </div>
    <div class="content">
        <% if (msg != null && !msg.isEmpty()) { %>
            <div class="alert-success"><%= msg %></div>
        <% } %>

        <%
            int approved = 0, pending = 0, checkedOut = 0;
            for (Object[] t : tenants) {
                String status = (String) t[7];
                if ("APPROVED".equals(status)) approved++;
                else if ("PENDING".equals(status)) pending++;
                else checkedOut++;
            }
        %>

        <div class="stats-bar">
            <div class="stat-mini">
                <div><div class="stat-mini-label">Active Tenants</div><div class="stat-mini-val"><%= approved %></div></div>
                <span class="badge badge-green">Approved</span>
            </div>
            <div class="stat-mini">
                <div><div class="stat-mini-label">Pending Approval</div><div class="stat-mini-val"><%= pending %></div></div>
                <span class="badge badge-yellow">Pending</span>
            </div>
            <div class="stat-mini">
                <div><div class="stat-mini-label">Checked Out</div><div class="stat-mini-val"><%= checkedOut %></div></div>
                <span class="badge badge-blue">Others</span>
            </div>
        </div>

        <div class="search-bar">
            <input type="text" class="search-input" id="searchInput" placeholder="Search by name, email or room..." onkeyup="filterTable()">
        </div>

        <div class="card">
            <% if (tenants.isEmpty()) { %>
                <div class="empty">
                    <div class="empty-icon">[ ]</div>
                    <div style="font-size:1rem;font-weight:600;color:#475569;margin-bottom:6px;">No tenants found</div>
                    <div style="font-size:0.85rem;">Tenants will appear here after they register and submit a check-in request.</div>
                </div>
            <% } else { %>
            <table id="tenantTable">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Tenant</th>
                        <th>Phone</th>
                        <th>Room</th>
                        <th>Room Type</th>
                        <th>Check-In Date</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                <% int i = 1; for (Object[] t : tenants) { %>
                    <tr>
                        <td style="color:#94a3b8;"><%= i++ %></td>
                        <td>
                            <div class="tenant-info">
                                <div class="avatar"><%= ((String)t[1]).substring(0,1).toUpperCase() %></div>
                                <div>
                                    <div class="tenant-name"><%= t[1] %></div>
                                    <div class="tenant-email"><%= t[2] %></div>
                                </div>
                            </div>
                        </td>
                        <td style="color:#64748b;"><%= t[3] != null ? t[3] : "--" %></td>
                        <td><strong><%= t[4] != null ? t[4] : "--" %></strong></td>
                        <td>
                            <% String rtype = t[5] != null ? (String)t[5] : "--"; %>
                            <% if ("AC".equals(rtype)) { %>
                                <span class="badge badge-blue">AC</span>
                            <% } else if ("NON-AC".equals(rtype)) { %>
                                <span class="badge badge-green">Non-AC</span>
                            <% } else { %><%= rtype %><% } %>
                        </td>
                        <td style="color:#64748b;font-size:0.82rem;"><%= t[6] != null ? t[6] : "--" %></td>
                        <td>
                            <% String status = (String) t[7]; %>
                            <% if ("APPROVED".equals(status)) { %>
                                <span class="badge badge-green"><%= status %></span>
                            <% } else if ("PENDING".equals(status)) { %>
                                <span class="badge badge-yellow"><%= status %></span>
                            <% } else { %>
                                <span class="badge badge-red"><%= status %></span>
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
<script>
function filterTable() {
    const q = document.getElementById('searchInput').value.toLowerCase();
    const rows = document.querySelectorAll('#tenantTable tbody tr');
    rows.forEach(row => {
        row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
    });
}
</script>
</body>
</html>
