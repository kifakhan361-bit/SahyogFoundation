<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.Calendar" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
String loggedInEmail = (String) session.getAttribute("userEmail");
String loggedInName = (String) session.getAttribute("userName");

if (loggedInEmail == null || loggedInEmail.trim().isEmpty()) {
    response.sendRedirect("login.jsp");
    return;
}

int totalDonations = 0;
double totalAmount = 0.0;
double averageDonation = 0.0;
double highestDonation = 0.0;

int currentMonthDonations = 0;
double currentMonthAmount = 0.0;

String latestDonation = "No donation yet";

int onlinePayments = 0;
int otherPayments = 0;

double currentYearAmount = 0.0;

Connection con = null;

try {

    con = DBConnection.getConnection();

    if (con == null) {
        throw new Exception("Database connection failed.");
    }

    String reportSql =
        "SELECT " +
        "COUNT(*) AS total_donations, " +
        "COALESCE(SUM(amount),0) AS total_amount, " +
        "COALESCE(AVG(amount),0) AS average_amount, " +
        "COALESCE(MAX(amount),0) AS highest_amount, " +
        "MAX(donation_date) AS latest_date, " +
        "COALESCE(SUM(CASE WHEN MONTH(donation_date)=MONTH(CURRENT_DATE()) " +
        "AND YEAR(donation_date)=YEAR(CURRENT_DATE()) THEN amount ELSE 0 END),0) AS month_amount, " +
        "SUM(CASE WHEN MONTH(donation_date)=MONTH(CURRENT_DATE()) " +
        "AND YEAR(donation_date)=YEAR(CURRENT_DATE()) THEN 1 ELSE 0 END) AS month_donations, " +
        "COALESCE(SUM(CASE WHEN YEAR(donation_date)=YEAR(CURRENT_DATE()) THEN amount ELSE 0 END),0) AS year_amount, " +
        "SUM(CASE WHEN LOWER(payment_method) LIKE '%online%' " +
        "OR LOWER(payment_method) LIKE '%upi%' " +
        "OR LOWER(payment_method) LIKE '%card%' THEN 1 ELSE 0 END) AS online_payments, " +
        "SUM(CASE WHEN NOT (LOWER(payment_method) LIKE '%online%' " +
        "OR LOWER(payment_method) LIKE '%upi%' " +
        "OR LOWER(payment_method) LIKE '%card%') THEN 1 ELSE 0 END) AS other_payments " +
        "FROM donations " +
        "WHERE LOWER(TRIM(donor_email)) = LOWER(TRIM(?))";

    PreparedStatement ps = con.prepareStatement(reportSql);
    ps.setString(1, loggedInEmail);

    ResultSet rs = ps.executeQuery();

    if (rs.next()) {

        totalDonations = rs.getInt("total_donations");
        totalAmount = rs.getDouble("total_amount");
        averageDonation = rs.getDouble("average_amount");
        highestDonation = rs.getDouble("highest_amount");

        currentMonthAmount = rs.getDouble("month_amount");
        currentMonthDonations = rs.getInt("month_donations");

        currentYearAmount = rs.getDouble("year_amount");

        onlinePayments = rs.getInt("online_payments");
        otherPayments = rs.getInt("other_payments");

        Date latestDate = rs.getDate("latest_date");

        if (latestDate != null) {
            latestDonation =
                new SimpleDateFormat("dd MMM yyyy").format(latestDate);
        }
    }

    rs.close();
    ps.close();

} catch (Exception e) {

    e.printStackTrace();

} finally {

    try {
        if (con != null) {
            con.close();
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
}

double monthlyPercentage = 0.0;

if (totalAmount > 0) {
    monthlyPercentage = (currentMonthAmount / totalAmount) * 100;
}

double yearlyPercentage = 0.0;

if (totalAmount > 0) {
    yearlyPercentage = (currentYearAmount / totalAmount) * 100;
}

String currentMonthName =
    new SimpleDateFormat("MMMM yyyy").format(new Date());

%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Donation Reports - Sahyog Foundation</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: Arial, Helvetica, sans-serif;
    background: linear-gradient(135deg, #F4F8F3, #FAF6EC);
    color: #26352B;
    min-height: 100vh;
}

/* =========================
   MENU BUTTON
========================= */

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

/* =========================
   HEADER
========================= */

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

/* =========================
   SIDEBAR
========================= */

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

/* =========================
   MAIN
========================= */

.main-container {
    width: 92%;
    max-width: 1250px;
    margin: 35px auto 50px;
}

/* =========================
   REPORT HERO
========================= */

.report-hero {
    background: linear-gradient(135deg, #355E3B, #4E765A);
    border-radius: 18px;
    padding: 30px;
    margin-bottom: 25px;
    box-shadow: 0 8px 25px rgba(53,94,59,0.14);
    position: relative;
    overflow: hidden;
}

.report-hero:after {
    content: "";
    position: absolute;
    width: 220px;
    height: 220px;
    border-radius: 50%;
    background: rgba(255,255,255,0.06);
    right: -70px;
    top: -80px;
}

.report-tag {
    display: inline-block;
    background: rgba(255,255,255,0.16);
    color: #FFFFFF;
    padding: 7px 13px;
    border-radius: 20px;
    font-size: 11px;
    font-weight: 700;
    letter-spacing: .7px;
    text-transform: uppercase;
    margin-bottom: 12px;
}

.report-hero h1 {
    color: #FFFFFF;
    font-size: 32px;
    margin-bottom: 8px;
}

.report-hero p {
    color: #E5F0E6;
    font-size: 14px;
    line-height: 1.6;
    max-width: 720px;
}

/* =========================
   DONOR BAR
========================= */

.donor-bar {
    background: #FFFFFF;
    border: 1px solid #DCE5DC;
    border-radius: 14px;
    padding: 17px 21px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 25px;
    box-shadow: 0 5px 18px rgba(53,94,59,0.05);
}

.donor-details {
    display: flex;
    align-items: center;
    gap: 13px;
}

.donor-avatar {
    width: 44px;
    height: 44px;
    border-radius: 50%;
    background: #EAF3EB;
    color: #355E3B;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 19px;
    font-weight: 800;
}

.donor-name {
    color: #355E3B;
    font-size: 16px;
    font-weight: 800;
}

.donor-email {
    color: #78877B;
    font-size: 12px;
    margin-top: 3px;
}

.report-date {
    color: #6C7D70;
    font-size: 12px;
    text-align: right;
}

.report-date strong {
    display: block;
    color: #355E3B;
    margin-top: 4px;
}

/* =========================
   SECTION TITLE
========================= */

.section-heading {
    margin: 5px 0 15px;
}

.section-heading h2 {
    color: #355E3B;
    font-size: 21px;
    font-weight: 800;
}

.section-heading p {
    color: #718073;
    font-size: 12px;
    margin-top: 4px;
}

/* =========================
   STAT CARDS
========================= */

.stats-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 18px;
    margin-bottom: 30px;
}

.stat-card {
    background: #FFFFFF;
    border: 1px solid #DCE5DC;
    border-radius: 15px;
    padding: 21px;
    box-shadow: 0 5px 18px rgba(53,94,59,0.05);
    transition: .2s ease;
}

.stat-card:hover {
    transform: translateY(-3px);
    box-shadow: 0 8px 22px rgba(53,94,59,0.09);
}

.stat-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.stat-icon {
    width: 42px;
    height: 42px;
    border-radius: 10px;
    background: #EAF3EB;
    color: #355E3B;
    display: flex;
    justify-content: center;
    align-items: center;
    font-size: 20px;
}

.stat-label {
    color: #748278;
    font-size: 12px;
    font-weight: 600;
    margin-top: 15px;
}

.stat-value {
    color: #355E3B;
    font-size: 24px;
    font-weight: 800;
    margin-top: 6px;
}

.stat-small {
    color: #839086;
    font-size: 11px;
    margin-top: 5px;
}

/* =========================
   ANALYTICS GRID
========================= */

.analytics-grid {
    display: grid;
    grid-template-columns: 1.35fr .65fr;
    gap: 20px;
    margin-bottom: 25px;
}

.panel {
    background: #FFFFFF;
    border: 1px solid #DCE5DC;
    border-radius: 15px;
    padding: 23px;
    box-shadow: 0 5px 18px rgba(53,94,59,0.05);
}

.panel-title {
    color: #355E3B;
    font-size: 18px;
    font-weight: 800;
    margin-bottom: 5px;
}

.panel-subtitle {
    color: #77857A;
    font-size: 12px;
    margin-bottom: 22px;
}

/* =========================
   MONTHLY REPORT
========================= */

.month-card {
    border: 1px solid #E0E8E0;
    border-radius: 12px;
    padding: 17px;
    background: #FBFDFB;
}

.month-head {
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.month-name {
    color: #355E3B;
    font-size: 14px;
    font-weight: 800;
}

.month-count {
    color: #6E7D71;
    font-size: 11px;
}

.progress-area {
    margin-top: 17px;
}

.progress-label {
    display: flex;
    justify-content: space-between;
    color: #728077;
    font-size: 11px;
    margin-bottom: 7px;
}

.progress-track {
    width: 100%;
    height: 9px;
    background: #E7EEE8;
    border-radius: 20px;
    overflow: hidden;
}

.progress-fill {
    height: 100%;
    width: <%= Math.min(monthlyPercentage, 100) %>%;
    background: linear-gradient(90deg, #355E3B, #6A9274);
    border-radius: 20px;
}

.month-amount {
    color: #355E3B;
    font-size: 23px;
    font-weight: 800;
    margin-top: 14px;
}

/* =========================
   PAYMENT BREAKDOWN
========================= */

.payment-box {
    margin-bottom: 18px;
}

.payment-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 12px 0;
    border-bottom: 1px solid #EDF1ED;
}

.payment-row:last-child {
    border-bottom: none;
}

.payment-left {
    display: flex;
    align-items: center;
    gap: 10px;
}

.payment-dot {
    width: 10px;
    height: 10px;
    border-radius: 50%;
    background: #5F8D6E;
}

.payment-name {
    color: #536258;
    font-size: 13px;
    font-weight: 600;
}

.payment-number {
    color: #355E3B;
    font-size: 15px;
    font-weight: 800;
}

/* =========================
   INSIGHTS
========================= */

.insights-panel {
    margin-bottom: 25px;
}

.insights-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 16px;
}

.insight-card {
    background: #F7FAF7;
    border: 1px solid #E1E9E1;
    border-radius: 12px;
    padding: 18px;
}

.insight-icon {
    width: 38px;
    height: 38px;
    border-radius: 9px;
    background: #EAF3EB;
    color: #355E3B;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 17px;
    margin-bottom: 12px;
}

.insight-title {
    color: #355E3B;
    font-size: 13px;
    font-weight: 800;
    margin-bottom: 5px;
}

.insight-text {
    color: #718077;
    font-size: 11px;
    line-height: 1.55;
}

/* =========================
   YEARLY OVERVIEW
========================= */

.year-card {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 18px;
    margin-bottom: 25px;
}

.year-box {
    background: #FFFFFF;
    border: 1px solid #DCE5DC;
    border-radius: 15px;
    padding: 22px;
    box-shadow: 0 5px 18px rgba(53,94,59,0.05);
}

.year-label {
    color: #718077;
    font-size: 12px;
    font-weight: 600;
}

.year-value {
    color: #355E3B;
    font-size: 27px;
    font-weight: 800;
    margin-top: 7px;
}

.year-info {
    color: #7A887E;
    font-size: 11px;
    margin-top: 6px;
}

/* =========================
   EMPTY / NO DATA
========================= */

.no-data {
    text-align: center;
    background: #FFFFFF;
    border: 1px solid #DCE5DC;
    border-radius: 15px;
    padding: 45px 20px;
    margin-bottom: 25px;
}

.no-data-icon {
    width: 60px;
    height: 60px;
    border-radius: 50%;
    background: #EAF3EB;
    color: #355E3B;
    display: flex;
    justify-content: center;
    align-items: center;
    margin: 0 auto 14px;
    font-size: 25px;
}

.no-data h3 {
    color: #355E3B;
    font-size: 18px;
    margin-bottom: 7px;
}

.no-data p {
    color: #758278;
    font-size: 12px;
}

/* =========================
   FOOTER
========================= */

.footer {
    text-align: center;
    color: #708073;
    font-size: 12px;
    margin-top: 35px;
    padding-bottom: 25px;
}

/* =========================
   MOBILE
========================= */

@media (max-width: 1000px) {

    .stats-grid {
        grid-template-columns: repeat(2, 1fr);
    }

    .analytics-grid {
        grid-template-columns: 1fr;
    }

    .insights-grid {
        grid-template-columns: 1fr;
    }
}

@media (max-width: 700px) {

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

    .main-container {
        width: 94%;
    }

    .report-hero {
        padding: 22px;
    }

    .report-hero h1 {
        font-size: 26px;
    }

    .donor-bar {
        align-items: flex-start;
        gap: 15px;
        flex-direction: column;
    }

    .report-date {
        text-align: left;
    }

    .stats-grid {
        grid-template-columns: 1fr;
    }

    .year-card {
        grid-template-columns: 1fr;
    }
}

</style>

</head>

<body>

<!-- MENU -->

<button class="menu-btn"
        type="button"
        onclick="toggleSidebar()">☰</button>

<div class="overlay"
     id="overlay"
     onclick="closeSidebar()"></div>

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
                <rect x="3" y="3" width="7" height="7"></rect>
                <rect x="14" y="3" width="7" height="7"></rect>
                <rect x="3" y="14" width="7" height="7"></rect>
                <rect x="14" y="14" width="7" height="7"></rect>
            </svg>
        </span>

        Dashboard

    </a>

    <a href="my-profile.jsp">

        <span class="nav-icon">
            <svg viewBox="0 0 24 24">
                <circle cx="12" cy="8" r="3"></circle>
                <path d="M5 21c0-4 3-6 7-6s7 2 7 6"></path>
            </svg>
        </span>

        My Profile

    </a>

    <a href="donation-form.jsp">

        <span class="nav-icon">
            <svg viewBox="0 0 24 24">
                <path d="M20.8 8.8c0 5.2-8.8 10.2-8.8 10.2S3.2 14 3.2 8.8A4.8 4.8 0 0 1 12 6.3a4.8 4.8 0 0 1 8.8 2.5z"></path>
            </svg>
        </span>

        Make a Donation

    </a>

    <a href="verified-causes.jsp">

        <span class="nav-icon">
            <svg viewBox="0 0 24 24">
                <path d="M12 3l7 3v5c0 4.5-3 7.8-7 10-4-2.2-7-5.5-7-10V6l7-3z"></path>
                <path d="M9 12l2 2 4-4"></path>
            </svg>
        </span>

        Verified Causes

    </a>

    <a href="donation-history.jsp">

        <span class="nav-icon">
            <svg viewBox="0 0 24 24">
                <path d="M3 12a9 9 0 1 0 3-6.7"></path>
                <path d="M3 4v6h6"></path>
                <path d="M12 7v5l3 2"></path>
            </svg>
        </span>

        Donation History

    </a>

    <a href="donor-reports.jsp" class="active-link">

        <span class="nav-icon">
            <svg viewBox="0 0 24 24">
                <path d="M4 19V5"></path>
                <path d="M4 19h16"></path>
                <rect x="7" y="11" width="3" height="5"></rect>
                <rect x="12" y="8" width="3" height="8"></rect>
                <rect x="17" y="5" width="3" height="11"></rect>
            </svg>
        </span>

        Donation Reports

    </a>

    <a href="notifications.jsp">

        <span class="nav-icon">
            <svg viewBox="0 0 24 24">
                <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"></path>
                <path d="M10 21h4"></path>
            </svg>
        </span>

        Notifications

    </a>

    <a href="account-settings.jsp">

        <span class="nav-icon">
            <svg viewBox="0 0 24 24">
                <circle cx="12" cy="12" r="3"></circle>
                <path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1-1.8 1.8-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.5V22h-2.6v-.1a1.7 1.7 0 0 0-1-1.5 1.7 1.7 0 0 0-1.9.3l-.1.1-1.8-1.8.1-.1A1.7 1.7 0 0 0 8 17a1.7 1.7 0 0 0-1.5-1H6.4v-2.6h.1a1.7 1.7 0 0 0 1.5-1 1.7 1.7 0 0 0-.3-1.9l-.1-.1 1.8-1.8.1.1a1.7 1.7 0 0 0 1.9-.3 1.7 1.7 0 0 0 1.9 1.5V7H15v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.9-.3l.1-.1 1.8 1.8-.1.1a1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0-1.5 1h.1v2.6h-.1a1.7 1.7 0 0 0-1.5 1z"></path>
            </svg>
        </span>

        Account Settings

    </a>

    <a href="login.jsp" class="logout">

        <span class="nav-icon">
            <svg viewBox="0 0 24 24">
                <path d="M10 17l5-5-5-5"></path>
                <path d="M15 12H3"></path>
                <path d="M13 5V3h8v18h-8v-2"></path>
            </svg>
        </span>

        Logout

    </a>

</div>

<!-- MAIN CONTENT -->

<div class="main-container">

    <!-- REPORT HERO -->

    <div class="report-hero">

        <span class="report-tag">
            Donor Analytics
        </span>

        <h1>
            Donation Reports
        </h1>

        <p>
            Get a clear overview of your contribution activity,
            donation patterns and overall impact through your
            Sahyog Foundation donor account.
        </p>

    </div>

    <!-- DONOR BAR -->

    <div class="donor-bar">

        <div class="donor-details">

            <div class="donor-avatar">
                ♥
            </div>

            <div>

                <div class="donor-name">
                    <%= loggedInName != null ? loggedInName : "Donor" %>
                </div>

                <div class="donor-email">
                    <%= loggedInEmail %>
                </div>

            </div>

        </div>

        <div class="report-date">

            Report Period

            <strong>
                Current Account Overview
            </strong>

        </div>

    </div>

    <!-- CONTRIBUTION OVERVIEW -->

    <div class="section-heading">

        <h2>
            Contribution Overview
        </h2>

        <p>
            Your complete donation statistics
        </p>

    </div>

    <div class="stats-grid">

        <div class="stat-card">

            <div class="stat-top">

                <div class="stat-icon">
                    ♡
                </div>

            </div>

            <div class="stat-label">
                Total Donations
            </div>

            <div class="stat-value">
                <%= totalDonations %>
            </div>

            <div class="stat-small">
                Lifetime donation count
            </div>

        </div>

        <div class="stat-card">

            <div class="stat-top">

                <div class="stat-icon">
                    ₹
                </div>

            </div>

            <div class="stat-label">
                Total Contribution
            </div>

            <div class="stat-value">
                ₹<%= String.format("%,.2f", totalAmount) %>
            </div>

            <div class="stat-small">
                Total amount donated
            </div>

        </div>

        <div class="stat-card">

            <div class="stat-top">

                <div class="stat-icon">
                    ↗
                </div>

            </div>

            <div class="stat-label">
                Average Donation
            </div>

            <div class="stat-value">
                ₹<%= String.format("%,.2f", averageDonation) %>
            </div>

            <div class="stat-small">
                Average per donation
            </div>

        </div>

        <div class="stat-card">

            <div class="stat-top">

                <div class="stat-icon">
                    ★
                </div>

            </div>

            <div class="stat-label">
                Highest Donation
            </div>

            <div class="stat-value">
                ₹<%= String.format("%,.2f", highestDonation) %>
            </div>

            <div class="stat-small">
                Largest single contribution
            </div>

        </div>

    </div>

    <!-- MONTH + PAYMENT ANALYTICS -->

    <div class="analytics-grid">

        <!-- MONTHLY -->

        <div class="panel">

            <div class="panel-title">
                Monthly Contribution
            </div>

            <div class="panel-subtitle">
                Donation activity during <%= currentMonthName %>
            </div>

            <div class="month-card">

                <div class="month-head">

                    <div class="month-name">
                        <%= currentMonthName %>
                    </div>

                    <div class="month-count">
                        <%= currentMonthDonations %> donation(s)
                    </div>

                </div>

                <div class="progress-area">

                    <div class="progress-label">

                        <span>
                            Share of lifetime contribution
                        </span>

                        <span>
                            <%= String.format("%.1f", monthlyPercentage) %>%
                        </span>

                    </div>

                    <div class="progress-track">

                        <div class="progress-fill"></div>

                    </div>

                </div>

                <div class="month-amount">

                    ₹<%= String.format("%,.2f", currentMonthAmount) %>

                </div>

            </div>

        </div>

        <!-- PAYMENT -->

        <div class="panel">

            <div class="panel-title">
                Payment Overview
            </div>

            <div class="panel-subtitle">
                Donation count by payment category
            </div>

            <div class="payment-box">

                <div class="payment-row">

                    <div class="payment-left">

                        <span class="payment-dot"></span>

                        <span class="payment-name">
                            Online / UPI / Card
                        </span>

                    </div>

                    <span class="payment-number">
                        <%= onlinePayments %>
                    </span>

                </div>

                <div class="payment-row">

                    <div class="payment-left">

                        <span class="payment-dot"></span>

                        <span class="payment-name">
                            Other Methods
                        </span>

                    </div>

                    <span class="payment-number">
                        <%= otherPayments %>
                    </span>

                </div>

            </div>

        </div>

    </div>

    <!-- YEARLY OVERVIEW -->

    <div class="section-heading">

        <h2>
            Yearly Overview
        </h2>

        <p>
            Contribution made during the current calendar year
        </p>

    </div>

    <div class="year-card">

        <div class="year-box">

            <div class="year-label">
                Current Year Contribution
            </div>

            <div class="year-value">
                ₹<%= String.format("%,.2f", currentYearAmount) %>
            </div>

            <div class="year-info">
                <%= String.format("%.1f", yearlyPercentage) %>%
                of your lifetime contribution
            </div>

        </div>

        <div class="year-box">

            <div class="year-label">
                Latest Donation
            </div>

            <div class="year-value">
                <%= latestDonation %>
            </div>

            <div class="year-info">
                Most recent contribution recorded
            </div>

        </div>

    </div>

   
    <!-- NO DATA MESSAGE -->

    <%
    if (totalDonations == 0) {
    %>

    <div class="no-data">

        <div class="no-data-icon">
            ♡
        </div>

        <h3>
            No Donation Data Available
        </h3>

        <p>
            Once you make your first donation, your contribution
            analytics will appear here.
        </p>

    </div>

    <%
    }
    %>

    <!-- FOOTER -->

    <div class="footer">

        © 2026 Sahyog Foundation.
        All Rights Reserved.
        | Together, We Create Change.

    </div>

</div>

<script>

function toggleSidebar() {

    document.getElementById("sidebar")
        .classList.toggle("active");

    document.getElementById("overlay")
        .classList.toggle("active");
}

function closeSidebar() {

    document.getElementById("sidebar")
        .classList.remove("active");

    document.getElementById("overlay")
        .classList.remove("active");
}

</script>

</body>

</html>