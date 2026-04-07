<%@ page import="com.pgmanagement.model.User, com.pgmanagement.model.Room, java.util.List" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    if (!"OWNER".equals(user.getRole())) { response.sendRedirect("tenant-dashboard.jsp"); return; }
    List<Room> rooms = (List<Room>) request.getAttribute("rooms");
    if (rooms == null) rooms = new java.util.ArrayList<>();
    String msg = request.getParameter("msg");
    String err = request.getParameter("error");
    int totalRooms = rooms.size();
    int occupied = (int) rooms.stream().filter(r -> !r.isAvailable()).count();
    int available = totalRooms - occupied;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Rooms - StayEase PG</title>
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
        .btn-add{padding:8px 18px;background:#1e3a5f;color:#fff;border:none;border-radius:8px;font-size:0.85rem;font-weight:600;cursor:pointer;font-family:inherit;}
        .btn-add:hover{background:#2563eb;}
        .content{padding:28px;}
        .alert-success{background:#f0fdf4;border:1px solid #bbf7d0;color:#16a34a;padding:12px 16px;border-radius:10px;margin-bottom:20px;font-size:0.88rem;}
        .alert-error{background:#fef2f2;border:1px solid #fecaca;color:#dc2626;padding:12px 16px;border-radius:10px;margin-bottom:20px;font-size:0.88rem;}
        .stats-bar{display:grid;grid-template-columns:repeat(3,1fr);gap:16px;margin-bottom:20px;}
        .stat-mini{background:#fff;border-radius:12px;padding:16px 20px;border:1px solid #e2e8f0;display:flex;justify-content:space-between;align-items:center;}
        .stat-mini-label{color:#94a3b8;font-size:0.78rem;}
        .stat-mini-val{font-size:1.4rem;font-weight:700;color:#1e293b;}
        .grid-layout{display:grid;grid-template-columns:1fr 340px;gap:20px;}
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
        .badge-blue{background:#dbeafe;color:#2563eb;}
        .form-card{padding:22px;}
        .form-title{font-size:0.95rem;font-weight:700;color:#1e293b;margin-bottom:18px;}
        label{display:block;font-size:0.72rem;font-weight:700;color:#374151;text-transform:uppercase;letter-spacing:0.04em;margin-bottom:5px;}
        input,select{width:100%;padding:10px 12px;border:1.5px solid #e2e8f0;border-radius:8px;font-size:0.88rem;color:#1e293b;outline:none;margin-bottom:14px;font-family:inherit;}
        input:focus,select:focus{border-color:#2563eb;}
        .btn-submit{width:100%;padding:11px;background:#f59e0b;color:#1e293b;border:none;border-radius:8px;font-size:0.9rem;font-weight:700;cursor:pointer;font-family:inherit;}
        .btn-submit:hover{background:#fbbf24;}
        .progress-bar{background:#e2e8f0;border-radius:20px;height:8px;margin-top:6px;overflow:hidden;}
        .progress-fill{background:#2563eb;height:100%;border-radius:20px;transition:width 0.3s;}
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
        <a href="view-rooms" class="nav-item active">Rooms</a>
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
        <div class="topbar-title">Room Management</div>
        <span style="color:#94a3b8;font-size:0.82rem;"><%= totalRooms %> rooms total</span>
    </div>
    <div class="content">
        <% if (msg != null && !msg.isEmpty()) { %><div class="alert-success"><%= msg %></div><% } %>
        <% if (err != null && !err.isEmpty()) { %><div class="alert-error"><%= err %></div><% } %>

        <div class="stats-bar">
            <div class="stat-mini">
                <div><div class="stat-mini-label">Total Rooms</div><div class="stat-mini-val"><%= totalRooms %></div></div>
                <span style="color:#64748b;font-size:0.8rem;font-weight:600;">All</span>
            </div>
            <div class="stat-mini">
                <div><div class="stat-mini-label">Occupied</div><div class="stat-mini-val"><%= occupied %></div></div>
                <span class="badge badge-red">Full</span>
            </div>
            <div class="stat-mini">
                <div><div class="stat-mini-label">Available</div><div class="stat-mini-val"><%= available %></div></div>
                <span class="badge badge-green">Free</span>
            </div>
        </div>

        <% if (totalRooms > 0) { %>
        <div style="background:#fff;border-radius:12px;padding:16px 20px;border:1px solid #e2e8f0;margin-bottom:20px;">
            <div style="display:flex;justify-content:space-between;margin-bottom:8px;">
                <span style="font-size:0.82rem;color:#64748b;">Occupancy Rate</span>
                <span style="font-size:0.82rem;font-weight:700;color:#1e293b;"><%= String.format("%.0f", (occupied * 100.0 / totalRooms)) %>%</span>
            </div>
            <div class="progress-bar">
                <div class="progress-fill" style="width:<%= String.format("%.0f", (occupied * 100.0 / totalRooms)) %>%;"></div>
            </div>
        </div>
        <% } %>

        <div class="grid-layout">
            <!-- ROOMS TABLE -->
            <div class="card">
                <div class="card-header">
                    <div class="card-title">All Rooms</div>
                </div>
                <% if (rooms.isEmpty()) { %>
                    <div class="empty">No rooms added yet. Add your first room!</div>
                <% } else { %>
                <table>
                    <thead>
                        <tr><th>Room No.</th><th>Type</th><th>Rent</th><th>Capacity</th><th>Occupied</th><th>Status</th></tr>
                    </thead>
                    <tbody>
                    <% for (Room r : rooms) { %>
                        <tr>
                            <td><strong>Room <%= r.getRoomNumber() %></strong></td>
                            <td>
                                <% if (r.isAc()) { %>
                                    <span class="badge badge-blue">AC</span>
                                <% } else { %>
                                    <span class="badge badge-green">Non-AC</span>
                                <% } %>
                            </td>
                            <td style="font-weight:600;">Rs. <%= String.format("%.0f", r.getRent()) %></td>
                            <td style="text-align:center;"><%= r.getCapacity() %></td>
                            <td style="text-align:center;"><%= r.getOccupied() %></td>
                            <td>
                                <% if (r.isAvailable()) { %>
                                    <span class="badge badge-green">Available</span>
                                <% } else { %>
                                    <span class="badge badge-red">Full</span>
                                <% } %>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
                <% } %>
            </div>

            <!-- ADD ROOM FORM -->
            <div class="card">
                <div class="form-card">
                    <div class="form-title">Add New Room</div>
                    <form action="view-rooms" method="post">
                        <label>Room Number</label>
                        <input type="text" name="roomNumber" placeholder="e.g. 301" required>
                        <label>Room Type</label>
                        <select name="roomType" required>
                            <option value="NON-AC">Non-AC (Rs. 4,500/month)</option>
                            <option value="AC">AC (Rs. 5,500/month)</option>
                        </select>
                        <label>Capacity (persons)</label>
                        <input type="number" name="capacity" value="1" min="1" max="4" required>
                        <div style="background:#f0f9ff;border:1px solid #bae6fd;border-radius:8px;padding:12px;margin-bottom:16px;font-size:0.8rem;color:#0369a1;">
                            Rent is auto-set based on room type.<br>
                            AC = Rs. 5,500/month<br>
                            Non-AC = Rs. 4,500/month
                        </div>
                        <button type="submit" class="btn-submit">Add Room</button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</main>
</body>
</html>
