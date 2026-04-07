<%@ page import="com.pgmanagement.model.User" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PG Assistant - StayEase PG</title>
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
        .main { margin-left: 240px; flex: 1; display: flex; flex-direction: column; }
        .chat-header { background: #1e3a5f; padding: 16px 28px; display: flex; align-items: center; gap: 14px; }
        .bot-icon { width: 44px; height: 44px; border-radius: 50%; background: rgba(251,191,36,0.2); border: 2px solid rgba(251,191,36,0.4); display: flex; align-items: center; justify-content: center; font-size: 1.2rem; color: #fbbf24; font-weight: 700; }
        .bot-name { color: #fff; font-weight: 600; font-size: 0.95rem; }
        .bot-status { color: #4ade80; font-size: 0.75rem; }
        .chat-area { flex: 1; overflow-y: auto; padding: 20px 28px; background: #f5f7ff; display: flex; flex-direction: column; gap: 14px; min-height: calc(100vh - 200px); }
        .msg { display: flex; gap: 10px; max-width: 70%; }
        .msg.bot { align-self: flex-start; }
        .msg.user { align-self: flex-end; flex-direction: row-reverse; }
        .bubble { padding: 12px 16px; border-radius: 12px; font-size: 0.88rem; line-height: 1.6; white-space: pre-line; }
        .msg.bot .bubble { background: #fff; color: #1e293b; border-radius: 4px 12px 12px 12px; box-shadow: 0 2px 8px rgba(0,0,0,0.06); }
        .msg.user .bubble { background: #2563eb; color: #fff; border-radius: 12px 4px 12px 12px; }
        .chat-footer { background: #fff; border-top: 1px solid #e2e8f0; padding: 12px 28px; }
        .chips { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 10px; }
        .chip { padding: 5px 14px; border-radius: 20px; background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; font-size: 0.78rem; font-weight: 600; cursor: pointer; font-family: inherit; }
        .chip:hover { background: #dbeafe; }
        .input-row { display: flex; gap: 10px; }
        .chat-input { flex: 1; padding: 11px 16px; border: 1.5px solid #e2e8f0; border-radius: 24px; font-size: 0.9rem; outline: none; font-family: inherit; }
        .chat-input:focus { border-color: #2563eb; }
        .send-btn { padding: 11px 22px; background: #1e3a5f; color: #fff; border: none; border-radius: 24px; font-family: inherit; font-size: 0.88rem; font-weight: 600; cursor: pointer; }
        .send-btn:hover { background: #2563eb; }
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
        <a href="request-check.jsp" class="nav-item">Check-In / Out</a>
        <div class="nav-label">Support</div>
        <a href="raise-complaint.jsp" class="nav-item">Raise Complaint</a>
        <a href="chatbot.jsp" class="nav-item active">PG Assistant</a>
    </nav>
    <div class="sidebar-footer"><a href="logout" class="logout-link">Logout</a></div>
</aside>
<div class="main">
    <div class="chat-header">
        <div class="bot-icon">AI</div>
        <div>
            <div class="bot-name">PG Assistant</div>
            <div class="bot-status">Online - Always here to help</div>
        </div>
    </div>
    <div class="chat-area" id="chatArea">
        <div class="msg bot"><div class="bubble">Hello <%= user.getName() %>! I am your PG Assistant.

I can help you with:
- Rent information
- Food charges
- Bill queries
- Complaints process
- Check-in and check-out
- PG timings and rules

What would you like to know?</div></div>
    </div>
    <div class="chat-footer">
        <div class="chips">
            <button class="chip" onclick="sendChip('What is the monthly rent?')">Rent Info</button>
            <button class="chip" onclick="sendChip('How are food charges calculated?')">Food Charges</button>
            <button class="chip" onclick="sendChip('How do I raise a complaint?')">Complaint</button>
            <button class="chip" onclick="sendChip('How do I check out?')">Check-Out</button>
            <button class="chip" onclick="sendChip('What are the PG timings?')">Timings</button>
        </div>
        <div class="input-row">
            <input type="text" id="chatInput" class="chat-input" placeholder="Ask me anything about your stay...">
            <button class="send-btn" onclick="sendMessage()">Send</button>
        </div>
    </div>
</div>
<script>
const responses = {
    rent: "Rent Information:\n\nAC Room: Rs. 5,500 per month\nNon-AC Room: Rs. 4,500 per month\n\nRent is fixed and does not change!",
    food: "Food Charges:\n\nBreakfast: Rs. 40 per day\nLunch: Rs. 60 per day\nDinner: Rs. 65 per day\nDaily Total: Rs. 165 per day\n\nFood is calculated based on your check-in time.",
    bill: "Bill Information:\n\nYour monthly bill = Rent + Food Charges\n\nGo to My Bills section to view and pay your bills.",
    complaint: "How to Raise a Complaint:\n\n1. Click Raise Complaint in sidebar\n2. Enter a clear title\n3. Describe your issue\n4. Select category and priority\n5. Click Submit!\n\nThe owner will respond soon.",
    checkout: "Check-Out Process:\n\n1. Go to Check-In/Out section\n2. Click Check-Out tab\n3. Enter your checkout date and time\n4. Add reason\n5. Submit request\n\nWait for owner approval!",
    checkin: "Check-In Process:\n\n1. Register on the website\n2. Go to Check-In/Out section\n3. Select your room\n4. Enter preferred date and time\n5. Submit request to owner",
    timing: "PG Timings:\n\nGate Open: 6:00 AM\nGate Close: 11:00 PM\nBreakfast: 7:00 - 9:00 AM\nLunch: 12:00 - 2:00 PM\nDinner: 7:00 - 9:00 PM",
    wifi: "WiFi Issues:\n\nRaise a complaint with category WiFi/Internet.\nWe respond within 24 hours!",
    payment: "Payment Methods:\n\nUPI, Debit/Credit Card, Cash\n\nGo to My Bills to make payment!",
};
function getResponse(msg) {
    msg = msg.toLowerCase();
    if (msg.includes('rent') || msg.includes('room charge')) return responses.rent;
    if (msg.includes('food') || msg.includes('meal') || msg.includes('breakfast') || msg.includes('lunch') || msg.includes('dinner')) return responses.food;
    if (msg.includes('bill') || msg.includes('due') || msg.includes('amount')) return responses.bill;
    if (msg.includes('complaint') || msg.includes('issue') || msg.includes('problem')) return responses.complaint;
    if (msg.includes('check out') || msg.includes('checkout') || msg.includes('leave')) return responses.checkout;
    if (msg.includes('check in') || msg.includes('checkin') || msg.includes('move in')) return responses.checkin;
    if (msg.includes('timing') || msg.includes('time') || msg.includes('gate')) return responses.timing;
    if (msg.includes('wifi') || msg.includes('internet')) return responses.wifi;
    if (msg.includes('pay') || msg.includes('upi')) return responses.payment;
    if (msg.includes('thank')) return "You are welcome! Feel free to ask anything anytime!";
    if (msg.includes('hi') || msg.includes('hello')) return "Hello! How can I help you today?";
    return "I am not sure about that.\n\nTry asking about:\n- Rent or food charges\n- How to check in or check out\n- How to raise a complaint\n- PG timings and rules";
}
function getTime() { return new Date().toLocaleTimeString('en-US', {hour:'2-digit',minute:'2-digit'}); }
function addMsg(text, type) {
    const area = document.getElementById('chatArea');
    const div = document.createElement('div');
    div.className = 'msg ' + type;
    div.innerHTML = '<div class="bubble">' + text.replace(/\n/g,'<br>') + '</div>';
    area.appendChild(div);
    area.scrollTop = area.scrollHeight;
}
function sendMessage() {
    const input = document.getElementById('chatInput');
    const msg = input.value.trim();
    if (!msg) return;
    addMsg(msg, 'user');
    input.value = '';
    setTimeout(() => addMsg(getResponse(msg), 'bot'), 600);
}
function sendChip(text) { document.getElementById('chatInput').value = text; sendMessage(); }
document.getElementById('chatInput').addEventListener('keydown', e => { if (e.key === 'Enter') sendMessage(); });
</script>
</body>
</html>
