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
    <title>Check-In / Check-Out - StayEase PG</title>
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
        .content { padding: 28px; max-width: 760px; }
        .tabs { display: flex; background: #f1f5f9; border-radius: 10px; padding: 4px; gap: 4px; margin-bottom: 24px; }
        .tab-btn { flex: 1; padding: 10px; border: none; border-radius: 7px; font-family: inherit; font-size: 0.88rem; font-weight: 600; cursor: pointer; background: transparent; color: #64748b; transition: all 0.2s; }
        .tab-btn.active { background: #fff; color: #1e293b; box-shadow: 0 2px 8px rgba(0,0,0,0.1); }
        .tab-panel { display: none; }
        .tab-panel.active { display: block; }
        .info-box { border-radius: 10px; padding: 14px 16px; margin-bottom: 16px; }
        .info-box.blue { background: #eff6ff; border: 1px solid #bfdbfe; }
        .info-box.orange { background: #fff7ed; border: 1px solid #fed7aa; }
        .info-title { font-size: 0.85rem; font-weight: 700; margin-bottom: 8px; }
        .info-box.blue .info-title { color: #1d4ed8; }
        .info-box.orange .info-title { color: #c2410c; }
        .info-box li { font-size: 0.82rem; line-height: 1.8; list-style: none; }
        .info-box.blue li { color: #1e40af; }
        .info-box.orange li { color: #9a3412; }
        .card { background: #fff; border-radius: 14px; border: 1px solid #e2e8f0; padding: 24px; }
        label { display: block; font-size: 0.75rem; font-weight: 700; color: #374151; text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 5px; }
        input, select, textarea { width: 100%; padding: 10px 14px; border: 1.5px solid #e2e8f0; border-radius: 8px; font-size: 0.9rem; color: #1e293b; outline: none; margin-bottom: 14px; font-family: inherit; }
        input:focus, select:focus, textarea:focus { border-color: #2563eb; }
        textarea { min-height: 80px; resize: vertical; }
        .row { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
        .btn-checkin { width: 100%; padding: 12px; background: #16a34a; color: #fff; border: none; border-radius: 8px; font-size: 0.9rem; font-weight: 700; cursor: pointer; }
        .btn-checkout { width: 100%; padding: 12px; background: #dc2626; color: #fff; border: none; border-radius: 8px; font-size: 0.9rem; font-weight: 700; cursor: pointer; }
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
        <a href="request-check.jsp" class="nav-item active">Check-In / Out</a>
        <div class="nav-label">Support</div>
        <a href="raise-complaint.jsp" class="nav-item">Raise Complaint</a>
        <a href="chatbot.jsp" class="nav-item">PG Assistant</a>
    </nav>
    <div class="sidebar-footer"><a href="logout" class="logout-link">Logout</a></div>
</aside>
<main class="main">
    <div class="topbar"><div class="topbar-title">Check-In / Check-Out Request</div></div>
    <div class="content">
        <% if (err != null) { %><div class="error"><%= err %></div><% } %>
        <% if (suc != null) { %><div class="success"><%= suc %></div><% } %>

        <div class="tabs">
            <button class="tab-btn active" onclick="showTab('checkin', this)">Check-In Request</button>
            <button class="tab-btn" onclick="showTab('checkout', this)">Check-Out Request</button>
        </div>

        <div id="checkin" class="tab-panel active">
            <div class="info-box blue">
                <div class="info-title">Food Charge Info - Check-In</div>
                <li>Before 10:00 AM - All 3 meals counted (Rs. 165)</li>
                <li>Before 2:00 PM - Lunch + Dinner (Rs. 125)</li>
                <li>Before 10:00 PM - Only Dinner (Rs. 65)</li>
            </div>
            <div class="card">
                <form action="request-check" method="post">
                    <input type="hidden" name="requestType" value="CHECKIN">
                    <label>Preferred Room</label>
                    <select name="roomId" required>
                        <option value="">-- Select a room --</option>
                        <option value="1">Room 101 - Non-AC (Rs. 4,500 / month)</option>
                        <option value="2">Room 102 - Non-AC (Rs. 4,500 / month)</option>
                        <option value="3">Room 103 - AC (Rs. 5,500 / month)</option>
                        <option value="4">Room 104 - AC (Rs. 5,500 / month)</option>
                        <option value="5">Room 201 - Non-AC (Rs. 4,500 / month)</option>
                        <option value="6">Room 202 - AC (Rs. 5,500 / month)</option>
                        <option value="7">Room 203 - Non-AC (Rs. 4,500 / month)</option>
                        <option value="8">Room 204 - AC (Rs. 5,500 / month)</option>
                    </select>
                    <div class="row">
                        <div>
                            <label>Check-In Date</label>
                            <input type="date" name="requestDate" required min="<%= java.time.LocalDate.now() %>">
                        </div>
                        <div>
                            <label>Check-In Time</label>
                            <input type="time" name="requestTime" required>
                        </div>
                    </div>
                    <label>Notes (Optional)</label>
                    <textarea name="reason" placeholder="Any special requirements..."></textarea>
                    <button type="submit" class="btn-checkin">Submit Check-In Request</button>
                </form>
            </div>
        </div>

        <div id="checkout" class="tab-panel">
            <div class="info-box orange">
                <div class="info-title">Food Deduction Info - Check-Out</div>
                <li>Before 10:00 AM - No meal deduction</li>
                <li>Before 2:00 PM - Breakfast deducted (Rs. 40)</li>
                <li>Before 10:00 PM - Breakfast + Lunch (Rs. 100)</li>
                <li>After 10:00 PM - All meals deducted (Rs. 165)</li>
            </div>
            <div class="card">
                <form action="request-check" method="post">
                    <input type="hidden" name="requestType" value="CHECKOUT">
                    <div class="row">
                        <div>
                            <label>Check-Out Date</label>
                            <input type="date" name="requestDate" required min="<%= java.time.LocalDate.now() %>">
                        </div>
                        <div>
                            <label>Check-Out Time</label>
                            <input type="time" name="requestTime" required>
                        </div>
                    </div>
                    <label>Reason for Leaving</label>
                    <textarea name="reason" placeholder="Reason for check-out..." required></textarea>
                    <button type="submit" class="btn-checkout">Submit Check-Out Request</button>
                </form>
            </div>
        </div>
    </div>
</main>
<script>
function showTab(id, btn) {
    document.querySelectorAll('.tab-panel').forEach(p => p.classList.remove('active'));
    document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
    document.getElementById(id).classList.add('active');
    btn.classList.add('active');
}
</script>
</body>
</html>
