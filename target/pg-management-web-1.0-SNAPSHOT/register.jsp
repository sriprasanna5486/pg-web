<%@ page import="com.pgmanagement.model.User" %>
<%
    String err = (String) request.getAttribute("error");
    String suc = (String) request.getAttribute("success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - StayEase PG</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: #f0f4ff;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        .card {
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.10);
            padding: 44px 40px;
            width: 100%;
            max-width: 480px;
        }
        .brand { font-size: 1.3rem; font-weight: 700; color: #1e3a5f; margin-bottom: 6px; }
        .brand span { color: #f59e0b; }
        h2 { font-size: 1.5rem; color: #1e293b; margin: 20px 0 4px; }
        .sub { color: #64748b; font-size: 0.88rem; margin-bottom: 24px; }
        .row { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
        label { display: block; font-size: 0.75rem; font-weight: 700; color: #374151; text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 5px; }
        input {
            width: 100%; padding: 11px 14px;
            border: 1.5px solid #e2e8f0; border-radius: 8px;
            font-size: 0.9rem; color: #1e293b; outline: none;
            margin-bottom: 14px; transition: border 0.2s;
        }
        input:focus { border-color: #2563eb; }
        .btn {
            width: 100%; padding: 12px;
            background: #f59e0b; color: #1e293b;
            border: none; border-radius: 8px;
            font-size: 0.95rem; font-weight: 700;
            cursor: pointer; margin-top: 6px;
            transition: background 0.2s;
        }
        .btn:hover { background: #fbbf24; }
        .error { background: #fef2f2; border: 1px solid #fecaca; color: #dc2626; padding: 10px 14px; border-radius: 8px; font-size: 0.85rem; margin-bottom: 14px; }
        .success { background: #f0fdf4; border: 1px solid #bbf7d0; color: #16a34a; padding: 10px 14px; border-radius: 8px; font-size: 0.85rem; margin-bottom: 14px; }
        .pricing { background: #f0f9ff; border: 1px solid #bae6fd; border-radius: 10px; padding: 14px; margin-bottom: 20px; }
        .pricing-title { font-size: 0.75rem; font-weight: 700; color: #0369a1; text-transform: uppercase; margin-bottom: 8px; }
        .pricing-row { display: flex; justify-content: space-between; font-size: 0.85rem; padding: 4px 0; color: #0c4a6e; border-bottom: 1px solid #e0f2fe; }
        .pricing-row:last-child { border: none; font-weight: 700; }
        .login-link { text-align: center; margin-top: 18px; color: #64748b; font-size: 0.88rem; }
        .login-link a { color: #2563eb; font-weight: 600; text-decoration: none; }
        @media (max-width: 480px) { .row { grid-template-columns: 1fr; } .card { padding: 28px 20px; } }
    </style>
</head>
<body>
<div class="card">
    <div class="brand">StayEase <span>PG</span></div>
    <h2>Create Account</h2>
    <p class="sub">Fill in your details to get started as a tenant</p>

    <% if (err != null) { %><div class="error"><%= err %></div><% } %>
    <% if (suc != null) { %>
        <div class="success"><%= suc %> <a href="login.jsp">Login now</a></div>
    <% } %>

    <div class="pricing">
        <div class="pricing-title">Room Pricing</div>
        <div class="pricing-row"><span>AC Room</span><span>Rs. 5,500 / month</span></div>
        <div class="pricing-row"><span>Non-AC Room</span><span>Rs. 4,500 / month</span></div>
        <div class="pricing-row"><span>Breakfast</span><span>Rs. 40 / day</span></div>
        <div class="pricing-row"><span>Lunch</span><span>Rs. 60 / day</span></div>
        <div class="pricing-row"><span>Dinner</span><span>Rs. 65 / day</span></div>
    </div>

    <form action="register" method="post">
        <div class="row">
            <div>
                <label>Full Name</label>
                <input type="text" name="name" placeholder="Your full name" required>
            </div>
            <div>
                <label>Phone</label>
                <input type="text" name="phone" placeholder="+91 99999 99999">
            </div>
        </div>
        <label>Email Address</label>
        <input type="email" name="email" placeholder="Enter your email" required>
        <label>Password</label>
        <input type="password" name="password" placeholder="Create a password" required>
        <button type="submit" class="btn">Create My Account</button>
    </form>

    <div class="login-link">Already have an account? <a href="login.jsp">Sign in</a></div>
</div>
</body>
</html>
