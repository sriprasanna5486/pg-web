<%@ page import="com.pgmanagement.model.User" %>
<%
    User existing = (User) session.getAttribute("user");
    if (existing != null) {
        if ("OWNER".equals(existing.getRole())) {
            response.sendRedirect("owner-dashboard.jsp");
        } else {
            response.sendRedirect("tenant-dashboard.jsp");
        }
        return;
    }
    String err = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - StayEase PG</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: #f0f4ff;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .login-wrapper {
            display: flex;
            width: 900px;
            max-width: 96%;
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.10);
            overflow: hidden;
        }
        .left-panel {
            width: 42%;
            background: linear-gradient(135deg, #1e3a5f, #2563eb);
            padding: 50px 36px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            color: #fff;
        }
        .brand { font-size: 1.6rem; font-weight: 700; margin-bottom: 10px; }
        .brand span { color: #fbbf24; }
        .tagline { font-size: 0.95rem; opacity: 0.7; margin-bottom: 36px; }
        .feature { display: flex; align-items: center; gap: 10px; margin-bottom: 14px; font-size: 0.9rem; opacity: 0.85; }
        .dot { width: 8px; height: 8px; background: #fbbf24; border-radius: 50%; flex-shrink: 0; }
        .right-panel {
            flex: 1;
            padding: 50px 40px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        h2 { font-size: 1.7rem; color: #1e293b; margin-bottom: 6px; }
        .sub { color: #64748b; font-size: 0.9rem; margin-bottom: 28px; }
        label { display: block; font-size: 0.78rem; font-weight: 700; color: #374151; text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 6px; }
        input {
            width: 100%; padding: 11px 14px;
            border: 1.5px solid #e2e8f0; border-radius: 8px;
            font-size: 0.9rem; color: #1e293b; outline: none;
            margin-bottom: 16px; transition: border 0.2s;
        }
        input:focus { border-color: #2563eb; }
        .btn {
            width: 100%; padding: 12px;
            background: #1e3a5f; color: #fff;
            border: none; border-radius: 8px;
            font-size: 0.95rem; font-weight: 700;
            cursor: pointer; margin-top: 4px;
            transition: background 0.2s;
        }
        .btn:hover { background: #2563eb; }
        .error { background: #fef2f2; border: 1px solid #fecaca; color: #dc2626; padding: 10px 14px; border-radius: 8px; font-size: 0.85rem; margin-bottom: 14px; }
        .register-link { text-align: center; margin-top: 20px; color: #64748b; font-size: 0.88rem; }
        .register-link a { color: #2563eb; font-weight: 600; text-decoration: none; }
        .hint { text-align: center; color: #94a3b8; font-size: 0.78rem; margin-top: 10px; }
        @media (max-width: 640px) {
            .left-panel { display: none; }
            .right-panel { padding: 36px 24px; }
        }
    </style>
</head>
<body>
<div class="login-wrapper">
    <div class="left-panel">
        <div class="brand">StayEase <span>PG</span></div>
        <div class="tagline">Your Home Away From Home</div>
        <div class="feature"><div class="dot"></div> Smart room management</div>
        <div class="feature"><div class="dot"></div> Auto bill generation</div>
        <div class="feature"><div class="dot"></div> Food charge calculator</div>
        <div class="feature"><div class="dot"></div> Complaint management</div>
        <div class="feature"><div class="dot"></div> Check-in and check-out</div>
    </div>
    <div class="right-panel">
        <h2>Welcome Back</h2>
        <p class="sub">Sign in to your account to continue</p>

        <% if (err != null) { %>
            <div class="error"><%= err %></div>
        <% } %>

        <form action="login" method="post">
            <label>Email Address</label>
            <input type="email" name="email" placeholder="Enter your email" required>
            <label>Password</label>
            <input type="password" name="password" placeholder="Enter your password" required>
            <button type="submit" class="btn">Sign In</button>
        </form>

        <div class="register-link">
            Don't have an account? <a href="register.jsp">Register here</a>
        </div>
        <div class="hint">Owner: owner@pg.com / admin123</div>
    </div>
</div>
</body>
</html>
