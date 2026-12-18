<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">

<title>Verified Causes - Sahyog Foundation</title>

<style>

* {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
    font-family: Arial, sans-serif;
}

body {
    background: linear-gradient(135deg, #F4F8F3, #FAF6EC);
    color: #26352B;
    min-height: 100vh;
}

/* ================= MENU BUTTON ================= */

.menu-btn {
    position: fixed;
    top: 20px;
    left: 20px;
    width: 46px;
    height: 46px;
    border: none;
    border-radius: 10px;
    background: #355E3B;
    color: #FFFFFF;
    font-size: 23px;
    cursor: pointer;
    z-index: 1002;
    box-shadow: 0 5px 15px rgba(0,0,0,0.15);
    transition: .2s ease;
}

.menu-btn:hover {
    background: #4E765A;
}

/* ================= HEADER ================= */

.donor-header {
    width: 100%;
    height: 98px;
    background: #FFFFFF;
    border-bottom: 1px solid #DCE5DC;
    box-shadow: 0 2px 10px rgba(53,94,59,0.04);
    display: flex;
    align-items: center;
    padding-left: 90px;
}

.donor-header-brand {
    display: flex;
    align-items: center;
    gap: 16px;
}

.donor-header-icon {
    width: 60px;
    height: 60px;
    border-radius: 50%;
    background: #EAF3EB;
    color: #355E3B;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 32px;
    font-weight: 700;
}

.donor-header-brand h2 {
    color: #355E3B;
    font-size: 29px;
    font-weight: 800;
    line-height: 1;
    margin: 0;
}

.donor-header-brand span {
    display: block;
    color: #5F8D6E;
    font-size: 15px;
    font-weight: 600;
    margin-top: 7px;
}

/* ================= SIDEBAR ================= */

.sidebar {
    position: fixed;
    top: 0;
    left: -280px;
    width: 280px;
    height: 100vh;
    background: linear-gradient(180deg,#355E3B,#4E765A);
    z-index: 1000;
    padding: 85px 22px 22px;
    box-shadow: 5px 0 25px rgba(0,0,0,0.18);
    transition: .3s ease;
    display: flex;
    flex-direction: column;
}

.sidebar.active {
    left: 0;
}

.sidebar-title {
    text-align: left;
    margin-bottom: 7px;
}

.sidebar-title h2 {
    color: #FFFFFF;
    margin-bottom: 7px;
    font-size: 23px;
    font-weight: 800;
    line-height: 1.25;
}

.sidebar-title p {
    color: #E4EFE4;
    margin-bottom: 17px;
    font-size: 13px;
    font-weight: 500;
}

.sidebar-divider {
    width: 100%;
    height: 2px;
    background: rgba(255,255,255,.75);
    margin: 0 0 17px;
    border-radius: 4px;
    flex-shrink: 0;
}

.sidebar a {
    display: flex;
    align-items: center;
    gap: 13px;
    text-decoration: none;
    color: #F2F7F2;
    padding: 13px 15px;
    margin: 4px 0;
    border-radius: 9px;
    font-size: 14px;
    font-weight: 600;
    transition: .2s ease;
}

.sidebar a:hover {
    background: rgba(255,255,255,.13);
    color: #FFFFFF;
}

.sidebar a.active-link {
    background: #E7F1E9;
    color: #355E3B;
    box-shadow: none;
}

.nav-icon {
    width: 25px;
    height: 25px;
    min-width: 25px;
    border-radius: 7px;
    background: rgba(255,255,255,0.13);
    display: flex;
    justify-content: center;
    align-items: center;
}

.nav-icon svg {
    width: 16px;
    height: 16px;
    fill: none;
    stroke: currentColor;
    stroke-width: 1.8;
    stroke-linecap: round;
    stroke-linejoin: round;
}

.sidebar a.logout {
    margin-top: auto;
    border-top: 2px solid rgba(255,255,255,.45);
    border-radius: 0;
    padding-top: 15px;
}

.sidebar a.logout:hover {
    background: rgba(255,255,255,.12);
    color: #FFFFFF;
    border-radius: 9px;
}

/* ================= OVERLAY ================= */

.overlay {
    display: none;
    position: fixed;
    inset: 0;
    background: rgba(0,0,0,0.35);
    z-index: 999;
}

.overlay.active {
    display: block;
}

/* ================= MAIN ================= */

.main {
    padding: 25px 5% 45px;
}

/* ================= PAGE HEADER ================= */

.header {
    text-align: center;
    margin: 10px auto 25px;
    max-width: 900px;
}

.header h1 {
    color: #234C31;
    font-size: 38px;
    font-weight: 800;
    margin-bottom: 8px;
}

.header h1::after {
    content: "";
    display: block;
    width: 55px;
    height: 3px;
    margin: 10px auto 0;
    background: #5F8D6E;
    border-radius: 10px;
}

.header p {
    margin: 12px auto 0;
    color: #68736B;
    font-size: 15px;
    line-height: 1.6;
    max-width: 680px;
}

/* ================= SEARCH + CATEGORY ================= */

.controls {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 28px;
    width: 100%;
    margin: 0 auto 32px;
}

.search-box {
    grid-column: 1 / 4;
    width: 100%;
    height: 48px;
    padding: 0 17px;
    border: 1px solid #D5E2D5;
    border-radius: 10px;
    background: #ffffff;
    color: #26352B;
    font-size: 15px;
    outline: none;
    box-shadow: 0 3px 10px rgba(53,94,59,0.06);
}

.search-box:focus {
    border-color: #5F8D6E;
}

.category-box {
    grid-column: 4 / 5;
    width: 100%;
    height: 48px;
    padding: 0 14px;
    border: 1px solid #D5E2D5;
    border-radius: 10px;
    background: #ffffff;
    color: #355E3B;
    font-size: 15px;
    font-weight: 600;
    outline: none;
    cursor: pointer;
}

/* ================= CAUSES ================= */

.causes {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 28px;
    align-items: stretch;
}

/* ================= CARD ================= */

.cause-card {
    background: white;
    border-radius: 16px;
    padding: 22px;
    box-shadow: 0 5px 18px rgba(53,94,59,0.10);
    border: 1px solid #E3EADF;
    transition: 0.25s;
    display: flex;
    flex-direction: column;
    min-height: 395px;
}

.cause-card:hover {
    transform: translateY(-4px);
    box-shadow: 0 9px 24px rgba(53,94,59,0.16);
}

/* ================= CARD TOP ================= */

.card-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 13px;
}

.category {
    display: inline-block;
    width: fit-content;
    background: #EAF2E9;
    color: #4E765A;
    padding: 5px 10px;
    border-radius: 20px;
    font-size: 12px;
    font-weight: bold;
}

.verified {
    background: #EDF7EE;
    color: #3F7548;
    border: 1px solid #CFE5D1;
    padding: 5px 8px;
    border-radius: 20px;
    font-size: 11px;
    font-weight: bold;
}

/* ================= TITLE ================= */

.cause-card h2 {
    color: #355E3B;
    margin-bottom: 10px;
    font-size: 21px;
}

/* ================= DESCRIPTION ================= */

.cause-card p {
    color: #657067;
    line-height: 1.6;
    margin-bottom: 15px;
    flex-grow: 1;
}

/* ================= INFO ================= */

.info-row {
    display: flex;
    justify-content: space-between;
    gap: 10px;
    margin-bottom: 12px;
    color: #657067;
    font-size: 13px;
}

.info-item {
    white-space: nowrap;
}

/* ================= FUND DETAILS ================= */

.fund-details {
    margin-top: 5px;
    margin-bottom: 14px;
}

.fund-row {
    display: flex;
    justify-content: space-between;
    font-size: 13px;
    margin-bottom: 7px;
    color: #526158;
}

.fund-row strong {
    color: #355E3B;
}

/* ================= PROGRESS BAR ================= */

.progress-container {
    width: 100%;
    height: 8px;
    background: #E8EEE7;
    border-radius: 20px;
    overflow: hidden;
    margin-top: 4px;
}

.progress-bar {
    height: 100%;
    background: #5F8D6E;
    border-radius: 20px;
}

/* ================= BUTTONS ================= */

.button-row {
    display: flex;
    align-items: center;
    gap: 7px;
    margin-top: auto;
    flex-shrink: 0;
}

.donate-btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    text-decoration: none;
    padding: 10px 13px;
    border-radius: 8px;
    font-weight: bold;
    white-space: nowrap;
    font-size: 13px;
    background: #5F8D6E;
    color: white;
}

.donate-btn:hover {
    background: #4E765A;
}

/* ================= NO RESULT ================= */

.no-result {
    display: none;
    text-align: center;
    padding: 35px;
    color: #777;
    grid-column: 1 / -1;
}

/* ================= TABLET ================= */

@media(max-width:1100px) {

    .controls {
        grid-template-columns: repeat(2, 1fr);
    }

    .search-box {
        grid-column: 1 / 2;
    }

    .category-box {
        grid-column: 2 / 3;
    }

    .causes {
        grid-template-columns: repeat(2, 1fr);
    }

}

/* ================= MOBILE ================= */

@media(max-width:600px) {

    .donor-header {
        height: 88px;
        padding-left: 78px;
    }

    .donor-header-icon {
        width: 48px;
        height: 48px;
        font-size: 26px;
    }

    .donor-header-brand h2 {
        font-size: 23px;
    }

    .donor-header-brand span {
        font-size: 12px;
        margin-top: 5px;
    }

    .main {
        padding: 20px 5% 35px;
    }

    .header h1 {
        font-size: 30px;
    }

    .controls {
        grid-template-columns: 1fr;
        gap: 10px;
    }

    .search-box,
    .category-box {
        grid-column: 1 / 2;
        width: 100%;
    }

    .causes {
        grid-template-columns: 1fr;
        gap: 20px;
    }

    .info-row {
        flex-direction: column;
        gap: 5px;
    }

}

</style>
</head>

<body>

<!-- MENU BUTTON -->

<button class="menu-btn" type="button" onclick="toggleMenu()">☰</button>

<div class="overlay" id="overlay" onclick="toggleMenu()"></div>


<!-- HEADER -->

<header class="donor-header">

    <div class="donor-header-brand">

        <div class="donor-header-icon">♥</div>

        <div>

            <h2>Sahyog</h2>

            <span>Foundation</span>

        </div>

    </div>

</header>


<!-- SIDEBAR -->

<div class="sidebar" id="sidebar">

    <div class="sidebar-title">

        <h2>Sahyog Foundation</h2>

        <p>Donor Panel</p>

    </div>

    <div class="sidebar-divider"></div>


    <a href="donor-dashboard.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M3 10.5L12 3l9 7.5"></path>
                <path d="M5 9.5V21h14V9.5"></path>
                <path d="M9 21v-6h6v6"></path>

            </svg>

        </span>

        Dashboard

    </a>


    <a href="my-profile.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <circle cx="12" cy="8" r="3.2"></circle>
                <path d="M5.5 20c.8-3.2 3.1-5 6.5-5s5.7 1.8 6.5 5"></path>

            </svg>

        </span>

        My Profile

    </a>


    <a href="donation-form.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M12 20s-7-4.5-7-10.2A4.2 4.2 0 0 1 12 7a4.2 4.2 0 0 1 7 2.8C19 15.5 12 20 12 20z"></path>

            </svg>

        </span>

        Make a Donation

    </a>


    <a href="verified-causes.jsp" class="active-link">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M12 21c4.5-3.2 7-7.1 7-11.4C19 5.7 16.1 3 12 3S5 5.7 5 9.6C5 13.9 7.5 17.8 12 21z"></path>
                <path d="M12 18V7"></path>
                <path d="M12 12c-2.3 0-4-1.1-5-3"></path>
                <path d="M12 15c2.2 0 4-1.1 5-3"></path>

            </svg>

        </span>

        Verified Causes

    </a>


    <a href="donation-history.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M5 4h14v16H5z"></path>
                <path d="M8 8h8"></path>
                <path d="M8 12h8"></path>
                <path d="M8 16h5"></path>

            </svg>

        </span>

        Donation History

    </a>


    <a href="reports.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M5 20V10"></path>
                <path d="M12 20V5"></path>
                <path d="M19 20v-7"></path>

            </svg>

        </span>

        Donation Reports

    </a>


    <a href="notifications.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M18 9a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"></path>
                <path d="M10 21h4"></path>

            </svg>

        </span>

        Notifications

    </a>


    <a href="account-settings.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <circle cx="12" cy="12" r="3"></circle>

                <path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1-1.8 1.8-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.5V22h-2.6v-.1a1.7 1.7 0 0 0-1-1.5 1.7 1.7 0 0 0-1.9.3l-.1.1-1.8-1.8.1-.1A1.7 1.7 0 0 0 8 17a1.7 1.7 0 0 0-1.5-1H6.4v-2.6h.1a1.7 1.7 0 0 0 1.5-1 1.7 1.7 0 0 0-.3-1.9l-.1-.1 1.8-1.8.1.1a1.7 1.7 0 0 0 1.9-.3 1.7 1.7 0 0 0 1-1.5V7H15v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.9-.3l.1-.1 1.8 1.8-.1.1a1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0 1.5 1h.1v2.6h-.1a1.7 1.7 0 0 0-1.5 1z"></path>

            </svg>

        </span>

        Account Settings

    </a>


    <a href="login.jsp" class="logout">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M10 17l5-5-5-5"></path>
                <path d="M15 12H3"></path>
                <path d="M20 4v16"></path>

            </svg>

        </span>

        Logout

    </a>

</div>


<!-- MAIN -->

<div class="main">

    <div class="header">

        <h1>Verified Causes</h1>

        <p>
            Support verified causes and make a meaningful contribution
            to communities in need.
        </p>

    </div>


    <!-- SEARCH + CATEGORY -->

    <div class="controls">

        <input
            type="text"
            id="searchInput"
            class="search-box"
            placeholder="Search causes..."
            onkeyup="filterCauses()"
        >

        <select
            id="categoryFilter"
            class="category-box"
            onchange="filterCauses()"
        >

            <option value="all">All Categories</option>
            <option value="education">Education</option>
            <option value="healthcare">Healthcare</option>
            <option value="community">Community</option>
            <option value="food">Food & Nutrition</option>

        </select>

    </div>


    <!-- CAUSES -->

    <div class="causes" id="causesContainer">


        <!-- 1 -->

        <div class="cause-card"
             data-category="education"
             data-search="education students school learning education support">

            <div class="card-top">

                <span class="category">Education</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Education Support</h2>

            <p>
                Help provide educational resources, learning materials
                and opportunities to students in need.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Pune, Maharashtra</span>
                <span class="info-item">👥 120</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹1,00,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹65,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:65%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=education"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 2 -->

        <div class="cause-card"
             data-category="healthcare"
             data-search="healthcare medical health treatment healthcare assistance">

            <div class="card-top">

                <span class="category">Healthcare</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Healthcare Assistance</h2>

            <p>
                Support access to essential healthcare services,
                medical assistance and wellness programs.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Mumbai, Maharashtra</span>
                <span class="info-item">👥 85</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹1,50,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹90,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:60%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=healthcare"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 3 -->

        <div class="cause-card"
             data-category="community"
             data-search="community development village infrastructure community support">

            <div class="card-top">

                <span class="category">Community</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Community Development</h2>

            <p>
                Support community development activities and initiatives
                that improve local living conditions.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Nashik, Maharashtra</span>
                <span class="info-item">👥 150</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹2,00,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹1,20,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:60%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=community"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 4 -->

        <div class="cause-card"
             data-category="food"
             data-search="food nutrition meals food support hunger nutrition">

            <div class="card-top">

                <span class="category">Food & Nutrition</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Food Support Program</h2>

            <p>
                Help provide nutritious food and essential support
                to families and communities facing food insecurity.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Nagpur, Maharashtra</span>
                <span class="info-item">👥 200</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹1,20,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹84,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:70%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=food"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 5 -->

        <div class="cause-card"
             data-category="education"
             data-search="digital learning computer technology education digital students">

            <div class="card-top">

                <span class="category">Education</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Digital Learning Project</h2>

            <p>
                Support digital learning opportunities by providing
                access to technology and educational resources.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Aurangabad, Maharashtra</span>
                <span class="info-item">👥 100</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹1,80,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹1,08,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:60%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=digital"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 6 -->

        <div class="cause-card"
             data-category="community"
             data-search="women empowerment skills training community women support">

            <div class="card-top">

                <span class="category">Community</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Women Empowerment</h2>

            <p>
                Support skill development, educational opportunities
                and community programs for women.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Kolhapur, Maharashtra</span>
                <span class="info-item">👥 75</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹1,00,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹72,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:72%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=women"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 7 -->

        <div class="cause-card"
             data-category="food"
             data-search="child nutrition food children meals nutrition support">

            <div class="card-top">

                <span class="category">Food & Nutrition</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Child Nutrition Support</h2>

            <p>
                Help provide nutritious meals and essential nutrition
                support to children in communities that need it most.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Solapur, Maharashtra</span>
                <span class="info-item">👥 180</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹1,40,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹98,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:70%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=child-nutrition"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 8 -->

        <div class="cause-card"
             data-category="community"
             data-search="clean water drinking water community sanitation">

            <div class="card-top">

                <span class="category">Community</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Clean Water Initiative</h2>

            <p>
                Support access to clean drinking water and better
                sanitation facilities for communities in need.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Satara, Maharashtra</span>
                <span class="info-item">👥 250</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹2,50,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹1,50,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:60%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=clean-water"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 9 -->

        <div class="cause-card"
             data-category="education"
             data-search="school scholarship education students scholarship support">

            <div class="card-top">

                <span class="category">Education</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Student Scholarship</h2>

            <p>
                Support scholarships and educational opportunities
                for students who need financial assistance.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Thane, Maharashtra</span>
                <span class="info-item">👥 60</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹1,50,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹1,05,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:70%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=scholarship"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 10 -->

        <div class="cause-card"
             data-category="healthcare"
             data-search="medical medicine healthcare treatment health support">

            <div class="card-top">

                <span class="category">Healthcare</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Medical Care Support</h2>

            <p>
                Help support essential medical care, medicines
                and healthcare assistance for communities in need.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Pune, Maharashtra</span>
                <span class="info-item">👥 95</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹2,00,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹1,30,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:65%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=medical-care"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 11 -->

        <div class="cause-card"
             data-category="food"
             data-search="food family meals nutrition family support food">

            <div class="card-top">

                <span class="category">Food & Nutrition</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Family Food Assistance</h2>

            <p>
                Support nutritious food assistance programs for
                families and communities facing food insecurity.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Amravati, Maharashtra</span>
                <span class="info-item">👥 140</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹1,30,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹78,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:60%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=family-food"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- 12 -->

        <div class="cause-card"
             data-category="community"
             data-search="rural development village community infrastructure support">

            <div class="card-top">

                <span class="category">Community</span>
                <span class="verified">✓ Verified</span>

            </div>

            <h2>Rural Development</h2>

            <p>
                Support development initiatives that improve
                infrastructure and living conditions in rural communities.
            </p>

            <div class="info-row">

                <span class="info-item">📍 Ahmednagar, Maharashtra</span>
                <span class="info-item">👥 175</span>

            </div>

            <div class="fund-details">

                <div class="fund-row">
                    <span>Target</span>
                    <strong>₹2,20,000</strong>
                </div>

                <div class="fund-row">
                    <span>Raised</span>
                    <strong>₹1,32,000</strong>
                </div>

                <div class="progress-container">
                    <div class="progress-bar" style="width:60%;"></div>
                </div>

            </div>

            <div class="button-row">

                <a href="donation-form.jsp?cause=rural-development"
                   class="donate-btn">
                    Donate
                </a>

            </div>

        </div>


        <!-- NO RESULT -->

        <div class="no-result" id="noResult">

            No causes found matching your search.

        </div>

    </div>

</div>


<script>

function toggleMenu() {

    document.getElementById("sidebar").classList.toggle("active");

    document.getElementById("overlay").classList.toggle("active");

}


function filterCauses() {

    let search =
        document.getElementById("searchInput").value.toLowerCase();

    let category =
        document.getElementById("categoryFilter").value;

    let cards =
        document.querySelectorAll(".cause-card");

    let found = 0;


    cards.forEach(function(card) {

        let text =
            card.getAttribute("data-search").toLowerCase();

        let cardCategory =
            card.getAttribute("data-category");

        let matchesSearch =
            text.includes(search);

        let matchesCategory =
            category === "all" ||
            cardCategory === category;


        if (matchesSearch && matchesCategory) {

            card.style.display = "flex";

            found++;

        } else {

            card.style.display = "none";

        }

    });


    document.getElementById("noResult").style.display =
        found === 0 ? "block" : "none";

}

</script>

</body>
</html>