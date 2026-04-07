<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>StayEase PG - Premium Paying Guest Accommodation</title>
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        :root {
            --navy: #1e3a5f; --navy2: #2563eb;
            --gold: #f59e0b; --gold2: #fbbf24;
            --light: #f0f4ff; --white: #ffffff;
            --text: #1e293b; --sub: #64748b; --border: #e2e8f0;
        }
        body { font-family: 'Segoe UI', Arial, sans-serif; color: var(--text); background: var(--white); }

        /* NAV */
        nav {
            position: fixed; top: 0; width: 100%; z-index: 100;
            background: rgba(255,255,255,0.97);
            backdrop-filter: blur(10px);
            border-bottom: 1px solid var(--border);
            padding: 0 6%; display: flex; align-items: center;
            justify-content: space-between; height: 64px;
        }
        .nav-logo { font-size: 1.3rem; font-weight: 700; color: var(--navy); text-decoration: none; }
        .nav-logo span { color: var(--gold); }
        .nav-links { display: flex; align-items: center; gap: 24px; }
        .nav-links a { color: var(--sub); text-decoration: none; font-size: 0.9rem; font-weight: 500; transition: color 0.2s; }
        .nav-links a:hover { color: var(--navy); }
        .nav-btn { background: var(--navy) !important; color: var(--white) !important; padding: 8px 20px; border-radius: 6px; font-weight: 700 !important; }
        .nav-btn:hover { background: var(--navy2) !important; }
        .nav-outline { border: 1.5px solid var(--navy); padding: 7px 18px; border-radius: 6px; font-weight: 600 !important; }
        .nav-outline:hover { background: var(--light) !important; }

        /* HERO */
        .hero {
            min-height: 100vh;
            background: linear-gradient(135deg, #f0f4ff 0%, #e8f0fe 50%, #f0f9ff 100%);
            display: flex; align-items: center; padding: 80px 6% 60px;
            position: relative; overflow: hidden;
        }
        .hero::before {
            content: ''; position: absolute; top: -100px; right: -100px;
            width: 500px; height: 500px;
            background: radial-gradient(circle, rgba(37,99,235,0.08) 0%, transparent 70%);
            border-radius: 50%;
        }
        .hero-content { max-width: 580px; position: relative; z-index: 1; }
        .hero-badge {
            display: inline-block; background: rgba(37,99,235,0.1);
            border: 1px solid rgba(37,99,235,0.2); color: var(--navy2);
            font-size: 0.75rem; font-weight: 700; padding: 5px 14px;
            border-radius: 20px; margin-bottom: 24px;
            text-transform: uppercase; letter-spacing: 0.06em;
        }
        .hero h1 { font-size: clamp(2.2rem, 4vw, 3.2rem); color: var(--navy); line-height: 1.15; margin-bottom: 18px; font-weight: 800; }
        .hero h1 span { color: var(--navy2); }
        .hero p { color: var(--sub); font-size: 1rem; line-height: 1.7; margin-bottom: 32px; }
        .hero-btns { display: flex; gap: 14px; flex-wrap: wrap; }
        .btn-primary { background: var(--navy); color: var(--white); padding: 13px 28px; border-radius: 8px; font-weight: 700; font-size: 0.95rem; text-decoration: none; display: inline-block; transition: all 0.2s; }
        .btn-primary:hover { background: var(--navy2); transform: translateY(-2px); box-shadow: 0 8px 20px rgba(37,99,235,0.25); }
        .btn-secondary { background: var(--white); color: var(--navy); border: 1.5px solid var(--border); padding: 13px 28px; border-radius: 8px; font-weight: 600; font-size: 0.95rem; text-decoration: none; display: inline-block; transition: all 0.2s; }
        .btn-secondary:hover { border-color: var(--navy); transform: translateY(-2px); }
        .hero-stats { display: flex; gap: 36px; margin-top: 48px; padding-top: 36px; border-top: 1px solid var(--border); }
        .stat-num { font-size: 1.8rem; font-weight: 800; color: var(--navy); }
        .stat-label { color: var(--sub); font-size: 0.78rem; margin-top: 4px; }

        /* HERO CARD */
        .hero-card-wrap { position: absolute; right: 6%; top: 50%; transform: translateY(-50%); width: 40%; max-width: 440px; z-index: 1; }
        .hero-card { background: var(--white); border-radius: 20px; box-shadow: 0 20px 60px rgba(30,58,95,0.12); padding: 26px; animation: float 5s ease-in-out infinite; }
        @keyframes float { 0%,100%{transform:translateY(0)} 50%{transform:translateY(-10px)} }
        .card-label { font-size: 0.78rem; font-weight: 700; color: var(--sub); text-transform: uppercase; letter-spacing: 0.08em; margin-bottom: 14px; }
        .r-item { display: flex; align-items: center; justify-content: space-between; padding: 13px 0; border-bottom: 1px solid var(--border); }
        .r-item:last-child { border: none; }
        .r-left { display: flex; align-items: center; gap: 12px; }
        .r-icon { width: 38px; height: 38px; border-radius: 9px; display: flex; align-items: center; justify-content: center; font-size: 0.68rem; font-weight: 800; flex-shrink: 0; }
        .r-icon.ac { background: #dbeafe; color: #2563eb; }
        .r-icon.nonac { background: #dcfce7; color: #16a34a; }
        .r-icon.food { background: #fef9c3; color: #ca8a04; }
        .r-name { font-weight: 600; font-size: 0.88rem; color: var(--text); }
        .r-sub { color: var(--sub); font-size: 0.72rem; }
        .r-price { font-size: 0.9rem; font-weight: 700; color: var(--navy); text-align: right; }
        .avail { background: #dcfce7; color: #16a34a; font-size: 0.62rem; font-weight: 700; padding: 2px 7px; border-radius: 10px; margin-top: 3px; display: inline-block; }

        /* SECTIONS */
        section { padding: 86px 6%; }
        .section-label { text-align: center; color: var(--navy2); font-size: 0.72rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.1em; margin-bottom: 10px; }
        .section-title { text-align: center; font-size: clamp(1.6rem, 2.5vw, 2.2rem); color: var(--navy); font-weight: 800; margin-bottom: 10px; }
        .section-sub { text-align: center; color: var(--sub); font-size: 0.93rem; max-width: 500px; margin: 0 auto 48px; }

        /* FEATURES */
        .features-bg { background: var(--light); }
        .feat-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 20px; max-width: 1100px; margin: 0 auto; }
        .feat-card { background: var(--white); border-radius: 14px; padding: 26px; border: 1px solid var(--border); transition: all 0.25s; }
        .feat-card:hover { transform: translateY(-4px); box-shadow: 0 14px 32px rgba(30,58,95,0.1); border-color: var(--navy2); }
        .feat-icon { width: 44px; height: 44px; border-radius: 11px; background: var(--navy); color: var(--white); display: flex; align-items: center; justify-content: center; font-size: 0.68rem; font-weight: 800; margin-bottom: 16px; }
        .feat-card h3 { color: var(--navy); font-size: 0.95rem; margin-bottom: 7px; font-weight: 700; }
        .feat-card p { color: var(--sub); font-size: 0.85rem; line-height: 1.6; }

        /* ROOMS */
        .rooms-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(290px, 1fr)); gap: 22px; max-width: 1100px; margin: 0 auto; }
        .rm-card { border-radius: 16px; overflow: hidden; border: 1px solid var(--border); transition: all 0.25s; }
        .rm-card:hover { transform: translateY(-5px); box-shadow: 0 18px 36px rgba(30,58,95,0.1); }
        .rm-img { height: 130px; display: flex; align-items: center; justify-content: center; font-size: 0.85rem; font-weight: 800; letter-spacing: 0.05em; }
        .rm-img.ac { background: linear-gradient(135deg, #dbeafe, #eff6ff); color: #2563eb; }
        .rm-img.nonac { background: linear-gradient(135deg, #dcfce7, #f0fdf4); color: #16a34a; }
        .rm-img.food { background: linear-gradient(135deg, #fef9c3, #fffbeb); color: #ca8a04; }
        .rm-body { padding: 20px; }
        .rm-body h3 { color: var(--navy); font-size: 1.05rem; margin-bottom: 7px; font-weight: 700; }
        .rm-body p { color: var(--sub); font-size: 0.85rem; line-height: 1.5; }
        .tags { display: flex; flex-wrap: wrap; gap: 6px; margin: 12px 0; }
        .tag { background: var(--light); color: var(--sub); font-size: 0.7rem; padding: 3px 9px; border-radius: 5px; border: 1px solid var(--border); }
        .rm-footer { display: flex; align-items: center; justify-content: space-between; margin-top: 14px; padding-top: 12px; border-top: 1px solid var(--border); }
        .price-big { font-size: 1.35rem; font-weight: 800; color: var(--navy); }
        .price-sm { font-size: 0.75rem; color: var(--sub); }
        .btn-book { background: var(--gold); color: var(--navy); padding: 8px 16px; border-radius: 7px; font-weight: 700; font-size: 0.8rem; text-decoration: none; transition: all 0.2s; }
        .btn-book:hover { background: var(--gold2); }

        /* HOW IT WORKS */
        .how-bg { background: var(--navy); }
        .how-bg .section-title { color: var(--white); }
        .how-bg .section-sub { color: rgba(255,255,255,0.5); }
        .steps { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 28px; max-width: 900px; margin: 0 auto; }
        .step { text-align: center; }
        .step-num { width: 52px; height: 52px; border-radius: 50%; background: rgba(245,158,11,0.15); border: 2px solid var(--gold); display: flex; align-items: center; justify-content: center; font-size: 1.2rem; font-weight: 800; color: var(--gold); margin: 0 auto 14px; }
        .step h4 { color: var(--white); margin-bottom: 8px; font-size: 0.92rem; }
        .step p { color: rgba(255,255,255,0.5); font-size: 0.8rem; line-height: 1.6; }

        /* CTA */
        .cta-bg { background: linear-gradient(135deg, var(--gold) 0%, #f97316 100%); text-align: center; padding: 76px 6%; }
        .cta-bg h2 { font-size: clamp(1.8rem, 3vw, 2.5rem); color: var(--navy); font-weight: 800; margin-bottom: 12px; }
        .cta-bg p { color: rgba(30,58,95,0.7); font-size: 1rem; margin-bottom: 30px; }
        .cta-btns { display: flex; gap: 14px; justify-content: center; flex-wrap: wrap; }
        .btn-dark { background: var(--navy); color: var(--white); padding: 13px 28px; border-radius: 8px; font-weight: 700; font-size: 0.95rem; text-decoration: none; transition: all 0.2s; }
        .btn-dark:hover { background: var(--navy2); transform: translateY(-2px); }
        .btn-white { background: var(--white); color: var(--navy); padding: 13px 28px; border-radius: 8px; font-weight: 700; font-size: 0.95rem; text-decoration: none; transition: all 0.2s; }
        .btn-white:hover { transform: translateY(-2px); box-shadow: 0 8px 20px rgba(0,0,0,0.15); }

        /* FOOTER */
        footer { background: var(--navy); padding: 52px 6% 28px; }
        .footer-top { display: flex; justify-content: space-between; gap: 32px; flex-wrap: wrap; margin-bottom: 32px; }
        .footer-brand { max-width: 250px; }
        .footer-logo { font-size: 1.25rem; font-weight: 700; color: var(--white); margin-bottom: 10px; }
        .footer-logo span { color: var(--gold); }
        .footer-brand p { color: rgba(255,255,255,0.4); font-size: 0.82rem; line-height: 1.6; }
        .footer-col h4 { color: var(--white); font-size: 0.82rem; margin-bottom: 12px; font-weight: 700; }
        .footer-col a { display: block; color: rgba(255,255,255,0.4); font-size: 0.8rem; margin-bottom: 8px; text-decoration: none; transition: color 0.2s; }
        .footer-col a:hover { color: var(--gold); }
        .footer-bottom { border-top: 1px solid rgba(255,255,255,0.08); padding-top: 20px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 10px; }
        .footer-bottom p { color: rgba(255,255,255,0.3); font-size: 0.76rem; }

        @media (max-width: 900px) { .hero-card-wrap { display: none; } .hero-content { max-width: 100%; } .hero { padding-top: 100px; } }
        @media (max-width: 600px) { .nav-links a:not(.nav-btn):not(.nav-outline) { display: none; } .hero-stats { gap: 20px; } section { padding: 60px 5%; } }
    </style>
</head>
<body>

<!-- NAV -->
<nav>
    <a href="index.jsp" class="nav-logo">StayEase <span>PG</span></a>
    <div class="nav-links">
        <a href="#features">Features</a>
        <a href="#rooms">Rooms</a>
        <a href="#how">How It Works</a>
        <a href="login.jsp" class="nav-outline">Login</a>
        <a href="register.jsp" class="nav-btn">Register Free</a>
    </div>
</nav>

<!-- HERO -->
<section class="hero">
    <div class="hero-content">
        <div class="hero-badge">Premium PG Accommodation</div>
        <h1>Your <span>Comfortable</span><br>Home Away From Home</h1>
        <p>Affordable, well-managed paying guest accommodation with smart billing, complaint tracking, and a seamless digital experience for every tenant.</p>
        <div class="hero-btns">
            <a href="register.jsp" class="btn-primary">Get Started Free</a>
            <a href="#rooms" class="btn-secondary">View Rooms</a>
        </div>
        <div class="hero-stats">
            <div class="stat-item"><div class="stat-num">50+</div><div class="stat-label">Happy Tenants</div></div>
            <div class="stat-item"><div class="stat-num">20+</div><div class="stat-label">Rooms Available</div></div>
            <div class="stat-item"><div class="stat-num">24/7</div><div class="stat-label">Support</div></div>
        </div>
    </div>

    <div class="hero-card-wrap">
        <div class="hero-card">
            <div class="card-label">Available Rooms</div>
            <div class="r-item">
                <div class="r-left">
                    <div class="r-icon ac">AC</div>
                    <div><div class="r-name">AC Room</div><div class="r-sub">Air Conditioned</div></div>
                </div>
                <div class="r-price">Rs. 5,500/mo<br><span class="avail">Available</span></div>
            </div>
            <div class="r-item">
                <div class="r-left">
                    <div class="r-icon nonac">NAC</div>
                    <div><div class="r-name">Non-AC Room</div><div class="r-sub">Fan Cooled</div></div>
                </div>
                <div class="r-price">Rs. 4,500/mo<br><span class="avail">Available</span></div>
            </div>
            <div class="r-item">
                <div class="r-left">
                    <div class="r-icon food">Food</div>
                    <div><div class="r-name">Food Plan</div><div class="r-sub">3 meals per day</div></div>
                </div>
                <div class="r-price">Rs. 165/day</div>
            </div>
        </div>
    </div>
</section>

<!-- FEATURES -->
<section class="features-bg" id="features">
    <div class="section-label">Why Choose Us</div>
    <h2 class="section-title">Everything You Need in One Place</h2>
    <p class="section-sub">A fully digital PG management system that makes your stay simple and transparent.</p>
    <div class="feat-grid">
        <div class="feat-card"><div class="feat-icon">Rm</div><h3>Smart Room Management</h3><p>Owners manage all rooms, track occupancy, and handle check-ins from one dashboard.</p></div>
        <div class="feat-card"><div class="feat-icon">Rs</div><h3>Auto Bill Generation</h3><p>Bills are calculated automatically with food charges based on your check-in time.</p></div>
        <div class="feat-card"><div class="feat-icon">Cmp</div><h3>Complaint Management</h3><p>Raise complaints anytime. Owners get notified and respond quickly through the portal.</p></div>
        <div class="feat-card"><div class="feat-icon">Pay</div><h3>Online Payments</h3><p>Pay your monthly bills online and track your complete payment history anytime.</p></div>
        <div class="feat-card"><div class="feat-icon">AI</div><h3>AI Assistant</h3><p>24/7 chatbot answers all queries about rent, food, check-in and check-out.</p></div>
        <div class="feat-card"><div class="feat-icon">OK</div><h3>Request Approvals</h3><p>Check-in and check-out requests handled digitally with instant notifications.</p></div>
    </div>
</section>

<!-- ROOMS -->
<section id="rooms">
    <div class="section-label">Our Rooms</div>
    <h2 class="section-title">Comfortable Rooms for Every Budget</h2>
    <p class="section-sub">Choose from our well-maintained AC and Non-AC rooms with all essential amenities.</p>
    <div class="rooms-grid">
        <div class="rm-card">
            <div class="rm-img ac">AC ROOM</div>
            <div class="rm-body">
                <h3>AC Room</h3>
                <p>Cool and comfortable air-conditioned room with modern furnishings and attached bathroom.</p>
                <div class="tags">
                    <span class="tag">Air Conditioned</span><span class="tag">Attached Bath</span><span class="tag">WiFi</span><span class="tag">Study Table</span>
                </div>
                <div class="rm-footer">
                    <div><div class="price-big">Rs. 5,500</div><div class="price-sm">per month + food</div></div>
                    <a href="register.jsp" class="btn-book">Book Now</a>
                </div>
            </div>
        </div>
        <div class="rm-card">
            <div class="rm-img nonac">NON-AC ROOM</div>
            <div class="rm-body">
                <h3>Non-AC Room</h3>
                <p>Affordable and spacious room with ceiling fan and all essential amenities provided.</p>
                <div class="tags">
                    <span class="tag">Ceiling Fan</span><span class="tag">Common Bath</span><span class="tag">WiFi</span><span class="tag">Wardrobe</span>
                </div>
                <div class="rm-footer">
                    <div><div class="price-big">Rs. 4,500</div><div class="price-sm">per month + food</div></div>
                    <a href="register.jsp" class="btn-book">Book Now</a>
                </div>
            </div>
        </div>
        <div class="rm-card">
            <div class="rm-img food">FOOD PLAN</div>
            <div class="rm-body">
                <h3>Optional Food Plan</h3>
                <p>Fresh home-style meals every day calculated based on your check-in and check-out time.</p>
                <div class="tags">
                    <span class="tag">Breakfast Rs.40</span><span class="tag">Lunch Rs.60</span><span class="tag">Dinner Rs.65</span>
                </div>
                <div class="rm-footer">
                    <div><div class="price-big">Rs. 165</div><div class="price-sm">per day all 3 meals</div></div>
                    <a href="register.jsp" class="btn-book">Register</a>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- HOW IT WORKS -->
<section class="how-bg" id="how">
    <div class="section-label" style="color:rgba(255,255,255,0.45);">Simple Process</div>
    <h2 class="section-title">How It Works</h2>
    <p class="section-sub">Get started in 4 simple steps</p>
    <div class="steps">
        <div class="step"><div class="step-num">1</div><h4>Register</h4><p>Create your free tenant account in just 2 minutes with basic details</p></div>
        <div class="step"><div class="step-num">2</div><h4>Request Room</h4><p>Submit a check-in request with your preferred room and date</p></div>
        <div class="step"><div class="step-num">3</div><h4>Get Approved</h4><p>Owner reviews and approves your request quickly</p></div>
        <div class="step"><div class="step-num">4</div><h4>Move In</h4><p>Move in and manage everything from your personal dashboard</p></div>
    </div>
</section>

<!-- CTA -->
<section class="cta-bg">
    <h2>Ready to Find Your Perfect PG Room?</h2>
    <p>Join our happy tenants today. Register for free and book your room!</p>
    <div class="cta-btns">
        <a href="register.jsp" class="btn-dark">Register as Tenant</a>
        <a href="login.jsp" class="btn-white">Already a Member? Login</a>
    </div>
</section>

<!-- FOOTER -->
<footer>
    <div class="footer-top">
        <div class="footer-brand">
            <div class="footer-logo">StayEase <span>PG</span></div>
            <p>Premium paying guest accommodation with smart management for a comfortable stay experience.</p>
        </div>
        <div class="footer-col">
            <h4>Quick Links</h4>
            <a href="#features">Features</a>
            <a href="#rooms">Rooms</a>
            <a href="#how">How It Works</a>
            <a href="login.jsp">Login</a>
        </div>
        <div class="footer-col">
            <h4>For Tenants</h4>
            <a href="register.jsp">Register Free</a>
            <a href="login.jsp">View My Bills</a>
            <a href="login.jsp">Raise Complaint</a>
            <a href="login.jsp">PG Assistant</a>
        </div>
        <div class="footer-col">
            <h4>Contact</h4>
            <a href="#">Your PG Address Here</a>
            <a href="#">+91 99999 99999</a>
            <a href="#">pg@stayease.com</a>
        </div>
    </div>
    <div class="footer-bottom">
        <p>2025 StayEase PG. All rights reserved.</p>
        <p>Built with Java Servlets</p>
    </div>
</footer>

</body>
</html>
