<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
    int totalDonations = 0;
    double totalAmount = 0.0;
    String latestDonationDate = "-";

    String userName = (String) session.getAttribute("userName");

    if (userName == null || userName.trim().isEmpty()) {
        userName = "Donor";
    }

    String userEmail = (String) session.getAttribute("userEmail");

    boolean filterByUser =
            userEmail != null && !userEmail.trim().isEmpty();


    /* =========================================================
       DONATION SUMMARY
       ========================================================= */

    try {
        Connection con = DBConnection.getConnection();

        if (con != null) {

            String sql;

            if (filterByUser) {

                sql =
                    "SELECT COUNT(*) AS total_donations, " +
                    "COALESCE(SUM(amount),0) AS total_amount, " +
                    "MAX(donation_date) AS latest_date " +
                    "FROM donations WHERE donor_email = ?";

            } else {

                sql =
                    "SELECT COUNT(*) AS total_donations, " +
                    "COALESCE(SUM(amount),0) AS total_amount, " +
                    "MAX(donation_date) AS latest_date " +
                    "FROM donations";
            }

            PreparedStatement ps =
                    con.prepareStatement(sql);

            if (filterByUser) {
                ps.setString(1, userEmail);
            }

            ResultSet rs =
                    ps.executeQuery();

            if (rs.next()) {

                totalDonations =
                        rs.getInt("total_donations");

                totalAmount =
                        rs.getDouble("total_amount");

                if (rs.getDate("latest_date") != null) {

                    latestDonationDate =
                            rs.getDate("latest_date").toString();
                }
            }

            rs.close();
            ps.close();
            con.close();
        }

    } catch (Exception e) {
        e.printStackTrace();
    }


    /* =========================================================
       MONTHLY DONATION DATA
       ========================================================= */

    double[] monthlyAmounts =
            new double[12];

    try {

        Connection con =
                DBConnection.getConnection();

        if (con != null) {

            String monthlySql;

            if (filterByUser) {

                monthlySql =
                    "SELECT MONTH(donation_date) AS month_no, " +
                    "COALESCE(SUM(amount),0) AS monthly_amount " +
                    "FROM donations " +
                    "WHERE donor_email = ? " +
                    "AND YEAR(donation_date) = YEAR(CURDATE()) " +
                    "GROUP BY MONTH(donation_date) " +
                    "ORDER BY MONTH(donation_date)";

            } else {

                monthlySql =
                    "SELECT MONTH(donation_date) AS month_no, " +
                    "COALESCE(SUM(amount),0) AS monthly_amount " +
                    "FROM donations " +
                    "WHERE YEAR(donation_date) = YEAR(CURDATE()) " +
                    "GROUP BY MONTH(donation_date) " +
                    "ORDER BY MONTH(donation_date)";
            }

            PreparedStatement ps =
                    con.prepareStatement(monthlySql);

            if (filterByUser) {
                ps.setString(1, userEmail);
            }

            ResultSet rs =
                    ps.executeQuery();

            while (rs.next()) {

                int monthNumber =
                        rs.getInt("month_no");

                double monthAmount =
                        rs.getDouble("monthly_amount");

                if (monthNumber >= 1 &&
                    monthNumber <= 12) {

                    monthlyAmounts[monthNumber - 1] =
                            monthAmount;
                }
            }

            rs.close();
            ps.close();
            con.close();
        }

    } catch (Exception e) {
        e.printStackTrace();
    }


    /* =========================================================
       CAUSE-WISE DONATION DATA
       ========================================================= */

    List<String> causeLabels =
            new ArrayList<String>();

    List<Double> causeAmounts =
            new ArrayList<Double>();

    try {

        Connection con =
                DBConnection.getConnection();

        if (con != null) {

            String causeSql;

            if (filterByUser) {

                causeSql =
                    "SELECT " +
                    "CASE " +
                    "WHEN purpose IS NULL OR TRIM(purpose) = '' " +
                    "THEN 'General Fund' " +
                    "WHEN INSTR(purpose, ' - ') > 0 " +
                    "THEN TRIM(SUBSTRING_INDEX(purpose, ' - ', 1)) " +
                    "ELSE TRIM(purpose) " +
                    "END AS cause_name, " +
                    "COALESCE(SUM(amount),0) AS cause_amount " +
                    "FROM donations " +
                    "WHERE donor_email = ? " +
                    "GROUP BY cause_name " +
                    "ORDER BY cause_amount DESC";

            } else {

                causeSql =
                    "SELECT " +
                    "CASE " +
                    "WHEN purpose IS NULL OR TRIM(purpose) = '' " +
                    "THEN 'General Fund' " +
                    "WHEN INSTR(purpose, ' - ') > 0 " +
                    "THEN TRIM(SUBSTRING_INDEX(purpose, ' - ', 1)) " +
                    "ELSE TRIM(purpose) " +
                    "END AS cause_name, " +
                    "COALESCE(SUM(amount),0) AS cause_amount " +
                    "FROM donations " +
                    "GROUP BY cause_name " +
                    "ORDER BY cause_amount DESC";
            }

            PreparedStatement ps =
                    con.prepareStatement(causeSql);

            if (filterByUser) {
                ps.setString(1, userEmail);
            }

            ResultSet rs =
                    ps.executeQuery();

            while (rs.next()) {

                String causeName =
                        rs.getString("cause_name");

                double causeAmount =
                        rs.getDouble("cause_amount");

                if (causeName == null ||
                    causeName.trim().isEmpty()) {

                    causeName = "General Fund";
                }

                causeLabels.add(causeName);
                causeAmounts.add(causeAmount);
            }

            rs.close();
            ps.close();
            con.close();
        }

    } catch (Exception e) {
        e.printStackTrace();
    }
%>


<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>
    Donor Dashboard | Sahyog Foundation
</title>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>


<style>

/* =========================================================
   GLOBAL
   ========================================================= */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family:
        Arial,
        Helvetica,
        sans-serif;

    background:
        linear-gradient(
            135deg,
            #F4F8F3,
            #FAF6EC
        );

    color: #26352B;
    min-height: 100vh;
}


/* =========================================================
   HAMBURGER BUTTON
   ========================================================= */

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

    box-shadow:
        0 5px 15px rgba(0,0,0,0.15);

    transition: .2s ease;
}

.menu-btn:hover {
    background: #4E765A;
}


/* =========================================================
   DONOR HEADER
   ========================================================= */

.donor-header {
    width: 100%;
    height: 98px;

    background: #FFFFFF;

    border-bottom:
        1px solid #DCE5DC;

    box-shadow:
        0 2px 10px rgba(53,94,59,0.04);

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

.donor-header-user {
    display: none;
}

.donor-header-user-icon {
    display: none;
}


/* =========================================================
   SIDEBAR
   ========================================================= */

.sidebar {
    position: fixed;

    top: 0;
    left: -280px;

    width: 280px;
    height: 100vh;

    background:
        linear-gradient(
            180deg,
            #355E3B,
            #4E765A
        );

    z-index: 1000;

    padding: 85px 22px 22px;

    box-shadow:
        5px 0 25px rgba(0,0,0,0.18);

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

    background:
        rgba(255,255,255,.75);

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
    background:
        rgba(255,255,255,.13);

    color: #FFFFFF;
}

.sidebar a.active-link {
    background: #E7F1E9;

    color: #355E3B;

    box-shadow: none;
}


/* =========================================================
   SIDEBAR ICONS
   ========================================================= */

.nav-icon {
    width: 25px;
    height: 25px;

    min-width: 25px;

    border-radius: 7px;

    background:
        rgba(255,255,255,0.13);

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

    border-top:
        2px solid rgba(255,255,255,.45);

    border-radius: 0;

    padding-top: 15px;
}

.sidebar a.logout:hover {
    background:
        rgba(255,255,255,.12);

    color: #FFFFFF;

    border-radius: 9px;
}


/* =========================================================
   OVERLAY
   ========================================================= */

.overlay {
    display: none;

    position: fixed;

    inset: 0;

    background:
        rgba(0,0,0,0.35);

    z-index: 999;
}

.overlay.active {
    display: block;
}


/* =========================================================
   MAIN
   ========================================================= */

.main {
    max-width: 1280px;

    margin: auto;

    padding: 30px;
}


/* =========================================================
   TOPBAR
   ========================================================= */

.topbar {
    display: flex;

    justify-content: flex-end;

    margin-bottom: 24px;
}

.profile {
    display: flex;

    align-items: center;

    gap: 11px;

    background: white;

    padding: 8px 15px;

    border-radius: 30px;

    box-shadow:
        0 4px 15px rgba(0,0,0,0.06);

    border:
        1px solid #E8EEE6;
}

.profile-icon {
    width: 38px;
    height: 38px;

    border-radius: 50%;

    background: #DDEBDD;

    color: #355E3B;

    display: flex;

    justify-content: center;
    align-items: center;

    font-weight: bold;
}

.profile-text strong {
    display: block;

    font-size: 14px;
}

.profile-text span {
    color: #59675C;

    font-size: 11px;
}


/* =========================================================
   WELCOME
   ========================================================= */

.welcome {
    background:
        linear-gradient(
            135deg,
            #5F8D6E,
            #355E3B
        );

    border-radius: 22px;

    padding: 34px;

    color: white;

    margin-bottom: 30px;

    box-shadow:
        0 10px 25px rgba(53,94,59,0.16);

    position: relative;

    overflow: hidden;
}

.welcome::after {
    content: "";

    position: absolute;

    width: 220px;
    height: 220px;

    right: -80px;
    top: -100px;

    border-radius: 50%;

    border:
        35px solid rgba(255,255,255,0.08);
}

.welcome h1 {
    font-size: 29px;

    margin-bottom: 9px;

    position: relative;

    z-index: 2;
}

.welcome p {
    font-size: 14px;

    line-height: 1.6;

    opacity: 0.92;

    max-width: 650px;

    position: relative;

    z-index: 2;
}


/* =========================================================
   SECTION HEADING
   ========================================================= */

.section-heading {
    margin: 26px 0 16px;

    padding-left: 16px;

    border-left:
        5px solid #5F8D6E;
}

.section-heading h2 {
    font-size: 22px;

    color: #355E3B;

    font-weight: 800;

    letter-spacing: 0.2px;
}

.section-heading p {
    margin-top: 6px;

    color: #526257;

    font-size: 14px;

    line-height: 1.5;

    font-weight: 500;
}


/* =========================================================
   DONATION OVERVIEW
   ========================================================= */

.overview-section {
    background:
        rgba(255,255,255,0.42);

    border:
        1px solid #E2EADF;

    border-radius: 22px;

    padding:
        6px 20px 22px;

    margin-bottom: 28px;
}


/* =========================================================
   STAT CARDS
   ========================================================= */

.stats {
    display: grid;

    grid-template-columns:
        repeat(3, 1fr);

    gap: 18px;

    margin-top: 3px;
}

.stat-card {
    background: #FFFFFF;

    border-radius: 17px;

    padding: 23px;

    box-shadow:
        0 5px 18px rgba(0,0,0,0.06);

    border:
        1px solid #E8EEE6;

    transition: 0.2s ease;

    position: relative;

    overflow: hidden;
}

.stat-card:hover {
    transform:
        translateY(-3px);

    box-shadow:
        0 10px 24px rgba(0,0,0,0.08);
}

.stat-top {
    display: flex;

    justify-content:
        space-between;

    align-items: center;

    margin-bottom: 15px;
}

.stat-label {
    font-size: 14px;

    color: #354239;

    font-weight: 700;
}

.stat-card h2 {
    color: #355E3B;

    font-size: 27px;

    margin-bottom: 6px;

    font-weight: 800;
}

.stat-card small {
    color: #59675C;

    font-size: 12px;

    font-weight: 500;
}


/* =========================================================
   DONATION ANALYTICS
   ========================================================= */

.analytics-section {
    background:
        rgba(255,255,255,0.42);

    border:
        1px solid #E2EADF;

    border-radius: 22px;

    padding:
        6px 20px 22px;

    margin-bottom: 28px;
}

.chart-grid {
    display: grid;

    grid-template-columns:
        1.15fr 1fr;

    gap: 20px;
}

.chart-card {
    background: #FFFFFF;

    border:
        1px solid #E1E9DF;

    border-radius: 18px;

    padding: 24px;

    box-shadow:
        0 6px 20px rgba(0,0,0,0.055);

    transition: 0.2s ease;
}

.chart-card:hover {
    box-shadow:
        0 9px 24px rgba(53,94,59,0.10);
}

.chart-header {
    display: flex;

    justify-content:
        space-between;

    align-items: flex-start;

    margin-bottom: 20px;
}

.chart-header h2 {
    color: #355E3B;

    font-size: 19px;

    font-weight: 800;
}

.chart-header p {
    color: #59675C;

    font-size: 13px;

    margin-top: 6px;

    line-height: 1.5;

    font-weight: 500;
}

.chart-badge {
    background: #EAF2E8;

    color: #355E3B;

    padding: 7px 10px;

    border-radius: 8px;

    font-size: 10px;

    font-weight: bold;
}

.chart-container {
    position: relative;

    height: 285px;
}


/* =========================================================
   DONATION RECORDS
   ========================================================= */

.lower-section {
    background:
        rgba(255,255,255,0.38);

    border:
        1px solid #E2EADF;

    border-radius: 22px;

    padding:
        6px 20px 22px;

    margin-bottom: 28px;
}

.lower-grid {
    display: grid;

    grid-template-columns:
        1fr 1.35fr;

    gap: 20px;
}

.panel {
    background: #FFFFFF;

    border-radius: 18px;

    padding: 24px;

    box-shadow:
        0 6px 20px rgba(0,0,0,0.055);

    border:
        1px solid #E1E9DF;
}

.panel-header {
    display: flex;

    justify-content:
        space-between;

    align-items: center;

    margin-bottom: 18px;

    padding-bottom: 13px;

    border-bottom:
        1px solid #E7ECE5;
}

.panel-header h2 {
    color: #355E3B;

    font-size: 19px;

    font-weight: 800;
}

.panel-header span {
    color: #4B5A4F;

    font-size: 11px;

    background: #EAF2E8;

    padding: 7px 10px;

    border-radius: 8px;

    font-weight: 700;
}


/* =========================================================
   SUMMARY
   ========================================================= */

.summary-box {
    background: #F5F9F3;

    border:
        1px solid #DFE9DC;

    border-radius: 13px;

    padding: 17px;
}

.summary-row {
    display: flex;

    justify-content:
        space-between;

    align-items: center;

    padding: 14px 4px;

    border-bottom:
        1px solid #DCE6DA;
}

.summary-row:last-child {
    border-bottom: none;
}

.summary-row span {
    color: #33483A;

    font-size: 14px;

    font-weight: 700;
}

.summary-row strong {
    color: #20362A;

    font-size: 14px;

    font-weight: 800;
}


/* =========================================================
   RECENT DONATIONS
   ========================================================= */

.table-wrap {
    overflow-x: auto;
}

table {
    width: 100%;

    border-collapse:
        separate;

    border-spacing: 0;

    overflow: hidden;

    border-radius: 10px;

    border:
        1px solid #DCE5DA;
}

th {
    text-align: left;

    background: #D8E6D8;

    color: #263D2B;

    padding: 13px 12px;

    font-size: 12px;

    font-weight: 800;

    border-bottom:
        2px solid #B9CEB9;
}

td {
    padding: 13px 12px;

    border-bottom:
        1px solid #E4EAE2;

    font-size: 12px;

    color: #354239;

    font-weight: 600;

    background: #FBFCFA;
}

tbody tr:nth-child(even) td {
    background: #F4F8F3;
}

tbody tr:hover td {
    background: #EAF2E8;
}

tbody tr:last-child td {
    border-bottom: none;
}

.amount {
    color: #355E3B;

    font-weight: 800;

    white-space: nowrap;
}

.empty {
    text-align: center;

    padding: 35px 10px;

    color: #59675C;

    font-size: 13px;

    background:
        #FBFCFA !important;
}


/* =========================================================
   QUICK ACCESS
   ========================================================= */

.quick-access {
    background:
        rgba(255,255,255,0.52);

    border:
        1px solid #E0E8DE;

    border-radius: 22px;

    padding: 24px;

    margin-bottom: 24px;

    box-shadow:
        0 5px 18px rgba(0,0,0,0.035);
}

.quick-access-header {
    margin-bottom: 20px;

    padding-bottom: 16px;

    border-bottom:
        1px solid #DCE6DA;
}

.quick-access-header h2 {
    color: #355E3B;

    font-size: 22px;

    font-weight: 800;
}

.quick-access-header p {
    color: #4F5E52;

    font-size: 14px;

    line-height: 1.6;

    margin-top: 7px;

    font-weight: 500;
}

.quick-cards {
    display: grid;

    grid-template-columns:
        repeat(4, 1fr);

    gap: 15px;
}

.quick-card {
    background: #FFFFFF;

    border:
        1px solid #DDE7DB;

    border-radius: 15px;

    padding: 20px;

    text-decoration: none;

    color: #26352B;

    box-shadow:
        0 4px 13px rgba(0,0,0,0.05);

    transition: 0.2s ease;

    position: relative;
}

.quick-card:hover {
    transform:
        translateY(-4px);

    border-color: #91AE95;

    box-shadow:
        0 9px 20px rgba(53,94,59,0.10);
}

.quick-icon {
    width: 42px;
    height: 42px;

    border-radius: 11px;

    background: #EAF2E8;

    color: #355E3B;

    display: flex;

    align-items: center;
    justify-content: center;

    margin-bottom: 14px;
}


/* PROFESSIONAL QUICK ACCESS ICONS */

.quick-card:nth-child(1)
.quick-icon::before {
    content: "✓";

    font-size: 21px;

    font-weight: 800;
}

.quick-card:nth-child(2)
.quick-icon::before {
    content: "₹";

    font-size: 20px;

    font-weight: 800;
}

.quick-card:nth-child(3)
.quick-icon::before {
    content: "▤";

    font-size: 19px;

    font-weight: 800;
}

.quick-card:nth-child(4)
.quick-icon::before {
    content: "●";

    font-size: 17px;

    font-weight: 800;
}

.quick-card h3 {
    color: #355E3B;

    font-size: 15px;

    margin-bottom: 7px;

    font-weight: 800;
}

.quick-card p {
    color: #4F5E52;

    font-size: 13px;

    line-height: 1.6;

    font-weight: 500;

    min-height: 42px;
}

.quick-arrow {
    margin-top: 13px;

    color: #5F8D6E;

    font-size: 19px;

    font-weight: bold;
}


/* =========================================================
   FOOTER
   ========================================================= */

footer {
    width: 100%;

    min-height: 101px;

    background: #FAF8F0;

    border-top:
        1px solid #EEEBDD;

    display: flex;

    align-items: center;

    justify-content: center;

    text-align: center;

    color: #526257;

    font-size: 16px;

    font-weight: 400;

    padding: 20px;
}

.site-footer-separator {
    margin: 0 7px;

    color: #7A837C;
}


/* =========================================================
   RESPONSIVE
   ========================================================= */

@media (max-width: 1050px) {

    .quick-cards {
        grid-template-columns:
            repeat(2, 1fr);
    }
}


@media (max-width: 950px) {

    .stats {
        grid-template-columns: 1fr;
    }

    .chart-grid {
        grid-template-columns: 1fr;
    }

    .lower-grid {
        grid-template-columns: 1fr;
    }
}


@media (max-width: 600px) {

    .main {
        padding: 20px;
        padding-top: 30px;
    }

    .welcome {
        padding: 25px;
    }

    .welcome h1 {
        font-size: 23px;
    }

    .quick-cards {
        grid-template-columns: 1fr;
    }

    .topbar {
        justify-content: center;
    }

    .chart-container {
        height: 240px;
    }

    .overview-section,
    .analytics-section,
    .lower-section {
        padding:
            5px 12px 15px;
    }

    .quick-access {
        padding: 18px;
    }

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
}


@media (max-width: 450px) {

    .sidebar {
        width: 280px;
        left: -280px;
    }

    .menu-btn {
        top: 18px;
        left: 15px;
    }
}

</style>

</head>


<body>


<!-- =========================================================
     DONOR HEADER
     ========================================================= -->

<header class="donor-header">

    <div class="donor-header-brand">

        <div class="donor-header-icon">
            ♥
        </div>

        <div>

            <h2>
                Sahyog
            </h2>

            <span>
                Foundation
            </span>

        </div>

    </div>

</header>


<!-- =========================================================
     MENU BUTTON
     ========================================================= -->

<button class="menu-btn"
        type="button"
        onclick="toggleSidebar()">
    ☰
</button>


<div class="overlay"
     id="overlay"
     onclick="closeSidebar()">
</div>


<!-- =========================================================
     SIDEBAR
     ========================================================= -->

<div class="sidebar"
     id="sidebar">

    <div class="sidebar-title">

        <h2>
            Sahyog Foundation
        </h2>

        <p>
            Donor Management Portal
        </p>

    </div>


    <div class="sidebar-divider"></div>


    <!-- DASHBOARD -->

    <a href="<%= request.getContextPath() %>/donor-dashboard.jsp"
       class="active-link">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <rect x="3"
                      y="3"
                      width="7"
                      height="7">
                </rect>

                <rect x="14"
                      y="3"
                      width="7"
                      height="7">
                </rect>

                <rect x="3"
                      y="14"
                      width="7"
                      height="7">
                </rect>

                <rect x="14"
                      y="14"
                      width="7"
                      height="7">
                </rect>

            </svg>

        </span>

        Dashboard

    </a>


    <!-- MY PROFILE -->

    <a href="<%= request.getContextPath() %>/my-profile.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <circle cx="12"
                        cy="8"
                        r="4">
                </circle>

                <path d="M4 21c0-4 3.5-7 8-7s8 3 8 7">
                </path>

            </svg>

        </span>

        My Profile

    </a>


    <!-- MAKE A DONATION -->

    <a href="<%= request.getContextPath() %>/donation-form.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M12 2v20">
                </path>

                <path d="M17 6H9.5a3.5 3.5 0 0 0 0 7H14a3.5 3.5 0 0 1 0 7H6">
                </path>

            </svg>

        </span>

        Make a Donation

    </a>


    <!-- VERIFIED CAUSES -->

    <a href="<%= request.getContextPath() %>/verified-causes.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M12 3l7 4v5c0 4.5-3 7.8-7 9-4-1.2-7-4.5-7-9V7l7-4z">
                </path>

                <path d="M9 12l2 2 4-4">
                </path>

            </svg>

        </span>

        Verified Causes

    </a>


    <!-- DONATION HISTORY -->

    <a href="<%= request.getContextPath() %>/donation-history.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M3 6h18">
                </path>

                <path d="M5 6l1 15h12l1-15">
                </path>

                <path d="M9 6V3h6v3">
                </path>

                <path d="M9 10v7">
                </path>

                <path d="M15 10v7">
                </path>

            </svg>

        </span>

        Donation History

    </a>

    <!-- DONATION REPORTS -->
      <a href="<%= request.getContextPath() %>/donor-reports.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M4 19V5">
                </path>

                <path d="M4 19h17">
                </path>

                <rect x="7"
                      y="12"
                      width="3"
                      height="5">
                </rect>

                <rect x="12"
                      y="9"
                      width="3"
                      height="8">
                </rect>

                <rect x="17"
                      y="6"
                      width="3"
                      height="11">
                </rect>

            </svg>

        </span>

        Donation Reports

    </a>


    <!-- NOTIFICATIONS -->

    <a href="<%= request.getContextPath() %>/notifications.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9">
                </path>

                <path d="M10 21h4">
                </path>

            </svg>

        </span>

        Notifications

    </a>


    <!-- ACCOUNT SETTINGS -->

    <a href="<%= request.getContextPath() %>/account-settings.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <circle cx="12"
                        cy="12"
                        r="3">
                </circle>

                <path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1-1.8 1.8-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.5V22h-2.6v-.1a1.7 1.7 0 0 0-1-1.5 1.7 1.7 0 0 0-1.9.3l-.1.1-1.8-1.8.1-.1A1.7 1.7 0 0 0 8 17a1.7 1.7 0 0 0-1.5-1H6.4v-2.6h.1a1.7 1.7 0 0 0 1.5-1 1.7 1.7 0 0 0-.3-1.9l-.1-.1 1.8-1.8.1.1a1.7 1.7 0 0 0 1.9.3 1.7 1.7 0 0 0 1-1.5V7H15v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.9-.3l.1-.1 1.8 1.8-.1.1a1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0 1.5 1h.1v2.6h-.1a1.7 1.7 0 0 0-1.5 1z">
                </path>

            </svg>

        </span>

        Account Settings

    </a>


    <!-- LOGOUT -->

    <a href="<%= request.getContextPath() %>/login.jsp"
       class="logout">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M10 17l5-5-5-5">
                </path>

                <path d="M15 12H3">
                </path>

                <path d="M21 3v18">
                </path>

            </svg>

        </span>

        Logout

    </a>

</div>


<!-- =========================================================
     MAIN CONTENT
     ========================================================= -->

<div class="main">


    <!-- PROFILE -->

    <div class="topbar">

        <div class="profile">

            <div class="profile-icon">

                <%= userName.substring(0,1).toUpperCase() %>

            </div>

            <div class="profile-text">

                <strong>
                    <%= userName %>
                </strong>

                <span>
                    Donor Account
                </span>

            </div>

        </div>

    </div>


    <!-- WELCOME -->

    <div class="welcome">

        <h1>
            Welcome back, <%= userName %>
        </h1>

        <p>
            Thank you for being a part of Sahyog Foundation.
            Manage your donations, track your contribution,
            and explore verified causes from your dashboard.
        </p>

    </div>


    <!-- =====================================================
         DONATION OVERVIEW
         ===================================================== -->

    <div class="overview-section">

        <div class="section-heading">

            <h2>
                Donation Overview
            </h2>

            <p>
                A quick summary of your recorded donation activity.
            </p>

        </div>


        <div class="stats">


            <!-- TOTAL DONATIONS -->

            <div class="stat-card">

                <div class="stat-top">

                    <span class="stat-label">
                        Total Donations
                    </span>

                </div>

                <h2>
                    <%= totalDonations %>
                </h2>

                <small>
                    Recorded donation transactions
                </small>

            </div>


            <!-- TOTAL CONTRIBUTION -->

            <div class="stat-card">

                <div class="stat-top">

                    <span class="stat-label">
                        Total Contribution
                    </span>

                </div>

                <h2>
                    ₹<%= String.format("%.2f", totalAmount) %>
                </h2>

                <small>
                    Total recorded contribution
                </small>

            </div>


            <!-- LATEST DONATION -->

            <div class="stat-card">

                <div class="stat-top">

                    <span class="stat-label">
                        Latest Donation
                    </span>

                </div>

                <h2 style="font-size:21px;">
                    <%= latestDonationDate %>
                </h2>

                <small>
                    Most recent recorded donation
                </small>

            </div>

        </div>

    </div>


    <!-- =====================================================
         DONATION ANALYTICS
         ===================================================== -->

    <div class="analytics-section">

        <div class="section-heading">

            <h2>
                Donation Analytics
            </h2>

            <p>
                Visual overview of donation activity and contribution patterns.
            </p>

        </div>


        <div class="chart-grid">


            <!-- MONTHLY DONATION TREND -->

            <div class="chart-card">

                <div class="chart-header">

                    <div>

                        <h2>
                            Monthly Donation Trend
                        </h2>

                        <p>
                            Donation amount recorded by month
                        </p>

                    </div>

                    <span class="chart-badge">
                        ANALYTICS
                    </span>

                </div>


                <div class="chart-container">

                    <canvas id="monthlyDonationChart"></canvas>

                </div>

            </div>


            <!-- DONATION BY CAUSE -->

            <div class="chart-card">

                <div class="chart-header">

                    <div>

                        <h2>
                            Donation by Cause
                        </h2>

                        <p>
                            Contribution amount by cause
                        </p>

                    </div>

                    <span class="chart-badge">
                        CAUSES
                    </span>

                </div>


                <div class="chart-container">

                    <canvas id="causeDonationChart"></canvas>

                </div>

            </div>

        </div>

    </div>


    <!-- =====================================================
         DONATION RECORDS
         ===================================================== -->

    <div class="lower-section">

        <div class="section-heading">

            <h2>
                Donation Records
            </h2>

            <p>
                Summary and latest donation activity.
            </p>

        </div>


        <div class="lower-grid">


            <!-- DONATION SUMMARY -->

            <div class="panel">

                <div class="panel-header">

                    <h2>
                        Donation Summary
                    </h2>

                    <span>
                        Overview
                    </span>

                </div>


                <div class="summary-box">


                    <div class="summary-row">

                        <span>
                            Total Donations
                        </span>

                        <strong>
                            <%= totalDonations %>
                        </strong>

                    </div>


                    <div class="summary-row">

                        <span>
                            Total Amount
                        </span>

                        <strong>
                            ₹<%= String.format("%.2f", totalAmount) %>
                        </strong>

                    </div>


                    <div class="summary-row">

                        <span>
                            Latest Donation
                        </span>

                        <strong>
                            <%= latestDonationDate %>
                        </strong>

                    </div>


                    <div class="summary-row">

                        <span>
                            Account Status
                        </span>

                        <strong>
                            <%= totalDonations > 0
                                ? "Active"
                                : "No Activity" %>
                        </strong>

                    </div>

                </div>

            </div>


            <!-- RECENT DONATIONS -->

            <div class="panel">

                <div class="panel-header">

                    <h2>
                        Recent Donations
                    </h2>

                    <span>
                        Latest Records
                    </span>

                </div>


                <div class="table-wrap">

                    <table>

                        <thead>

                            <tr>

                                <th>
                                    Date
                                </th>

                                <th>
                                    Amount
                                </th>

                                <th>
                                    Purpose
                                </th>

                            </tr>

                        </thead>


                        <tbody>

<%
    boolean hasRecent = false;

    try {

        Connection con2 =
            DBConnection.getConnection();

        if (con2 != null) {

            String recentSql;

            if (filterByUser) {

                recentSql =
                    "SELECT donation_date, amount, purpose " +
                    "FROM donations " +
                    "WHERE donor_email = ? " +
                    "ORDER BY id DESC LIMIT 5";

            } else {

                recentSql =
                    "SELECT donation_date, amount, purpose " +
                    "FROM donations " +
                    "ORDER BY id DESC LIMIT 5";
            }

            PreparedStatement ps2 =
                con2.prepareStatement(recentSql);

            if (filterByUser) {

                ps2.setString(
                    1,
                    userEmail
                );
            }

            ResultSet rs2 =
                ps2.executeQuery();

            while (rs2.next()) {

                hasRecent = true;
%>

                            <tr>

                                <td>
                                    <%= rs2.getDate("donation_date") %>
                                </td>

                                <td class="amount">

                                    ₹<%= String.format(
                                        "%.2f",
                                        rs2.getDouble("amount")
                                    ) %>

                                </td>

                                <td>

                                    <%= rs2.getString("purpose") == null
                                        ? "-"
                                        : rs2.getString("purpose") %>

                                </td>

                            </tr>

<%
            }

            rs2.close();
            ps2.close();
            con2.close();
        }

    } catch (Exception e) {

        e.printStackTrace();
    }


    if (!hasRecent) {
%>

                            <tr>

                                <td colspan="3"
                                    class="empty">

                                    No donation records found.

                                </td>

                            </tr>

<%
    }
%>

                        </tbody>

                    </table>

                </div>

            </div>

        </div>

    </div>


    <!-- =====================================================
         QUICK ACCESS
         ===================================================== -->

    <div class="quick-access">

        <div class="quick-access-header">

            <h2>
                Quick Access
            </h2>

            <p>
                Quickly access your donor activities and services.
            </p>

        </div>


        <div class="quick-cards">


            <!-- VERIFIED CAUSES -->

            <a href="<%= request.getContextPath() %>/verified-causes.jsp"
               class="quick-card">

                <div class="quick-icon"></div>

                <h3>
                    Verified Causes
                </h3>

                <p>
                    Explore verified causes available for donation.
                </p>

                <div class="quick-arrow">
                    →
                </div>

            </a>


            <!-- MAKE DONATION -->

            <a href="<%= request.getContextPath() %>/donation-form.jsp"
               class="quick-card">

                <div class="quick-icon"></div>

                <h3>
                    Make a Donation
                </h3>

                <p>
                    Choose a cause and make your contribution.
                </p>

                <div class="quick-arrow">
                    →
                </div>

            </a>


            <!-- DONATION HISTORY -->

            <a href="<%= request.getContextPath() %>/donation-history.jsp"
               class="quick-card">

                <div class="quick-icon"></div>

                <h3>
                    Donation History
                </h3>

                <p>
                    View your previously recorded donations.
                </p>

                <div class="quick-arrow">
                    →
                </div>

            </a>


            <!-- MY PROFILE -->

            <a href="<%= request.getContextPath() %>/my-profile.jsp"
               class="quick-card">

                <div class="quick-icon"></div>

                <h3>
                    My Profile
                </h3>

                <p>
                    View and manage your donor profile.
                </p>

                <div class="quick-arrow">
                    →
                </div>

            </a>

        </div>

    </div>

</div>


<!-- =========================================================
     FOOTER
     ========================================================= -->

<footer>

    © 2026 Sahyog Foundation. All Rights Reserved.

    <span class="site-footer-separator">
        |
    </span>

    Together, We Create Change.

</footer>


<!-- =========================================================
     JAVASCRIPT
     ========================================================= -->

<script>


/* =========================================================
   SIDEBAR
   ========================================================= */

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


/* =========================================================
   MONTHLY DONATION CHART
   ========================================================= */

const monthlyLabels = [

    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec"

];


const monthlyValues = [

    <%= monthlyAmounts[0] %>,
    <%= monthlyAmounts[1] %>,
    <%= monthlyAmounts[2] %>,
    <%= monthlyAmounts[3] %>,
    <%= monthlyAmounts[4] %>,
    <%= monthlyAmounts[5] %>,
    <%= monthlyAmounts[6] %>,
    <%= monthlyAmounts[7] %>,
    <%= monthlyAmounts[8] %>,
    <%= monthlyAmounts[9] %>,
    <%= monthlyAmounts[10] %>,
    <%= monthlyAmounts[11] %>

];


const monthlyCtx =
    document.getElementById(
        "monthlyDonationChart"
    ).getContext("2d");


new Chart(monthlyCtx, {

    type: "line",

    data: {

        labels: monthlyLabels,

        datasets: [{

            label: "Donation Amount",

            data: monthlyValues,

            borderColor: "#5F8D6E",

            backgroundColor:
                "rgba(95,141,110,0.12)",

            borderWidth: 3,

            fill: true,

            tension: 0.4,

            pointRadius: 4,

            pointHoverRadius: 6,

            pointBackgroundColor:
                "#355E3B",

            pointBorderColor:
                "#FFFFFF",

            pointBorderWidth: 2

        }]

    },


    options: {

        responsive: true,

        maintainAspectRatio: false,

        plugins: {

            legend: {
                display: false
            },

            tooltip: {

                backgroundColor:
                    "#355E3B",

                titleColor:
                    "#FFFFFF",

                bodyColor:
                    "#FFFFFF",

                padding: 12,

                callbacks: {

                    label: function(context) {

                        return " ₹" +

                            Number(
                                context.raw
                            ).toLocaleString(
                                "en-IN",
                                {
                                    minimumFractionDigits: 2
                                }
                            );
                    }

                }

            }

        },


        scales: {

            y: {

                beginAtZero: true,

                ticks: {

                    color: "#4F5E52",

                    font: {

                        size: 11,

                        weight: "600"

                    },

                    callback: function(value) {

                        return "₹" +

                            Number(value)
                                .toLocaleString(
                                    "en-IN"
                                );
                    }

                },

                grid: {

                    color:
                        "#E8EEE6"
                }

            },


            x: {

                ticks: {

                    color:
                        "#4F5E52",

                    font: {

                        size: 11,

                        weight: "600"

                    }

                },

                grid: {

                    display: false
                }

            }

        }

    }

});


/* =========================================================
   DONATION BY CAUSE CHART
   ========================================================= */

const causeLabels = [

<%

    for (int i = 0;
         i < causeLabels.size();
         i++) {

        String label =
            causeLabels.get(i);

        label = label
            .replace("\\", "\\\\")
            .replace("\"", "\\\"")
            .replace("\r", " ")
            .replace("\n", " ");

%>

    "<%= label %>"<%=

        i < causeLabels.size() - 1
        ? ","
        : ""

    %>

<%

    }

    if (causeLabels.size() == 0) {

%>

    "No Donation Data"

<%

    }

%>

];


const causeValues = [

<%

    for (int i = 0;
         i < causeAmounts.size();
         i++) {

%>

    <%= causeAmounts.get(i) %><%=

        i < causeAmounts.size() - 1
        ? ","
        : ""

    %>

<%

    }

    if (causeAmounts.size() == 0) {

%>

    0

<%

    }

%>

];


const causeCtx =
    document.getElementById(
        "causeDonationChart"
    ).getContext("2d");


new Chart(causeCtx, {

    type: "bar",

    data: {

        labels: causeLabels,

        datasets: [{

            label: "Donation Amount",

            data: causeValues,

            backgroundColor: [

                "#5F8D6E",
                "#709B7B",
                "#82A98A",
                "#94B798",
                "#A8C3AA",
                "#BCD0BD",
                "#CBDCCA",
                "#DDEBDD"

            ],

            borderRadius: 7,

            borderWidth: 0

        }]

    },


    options: {

        indexAxis: "y",

        responsive: true,

        maintainAspectRatio: false,

        plugins: {

            legend: {

                display: false

            },


            tooltip: {

                backgroundColor:
                    "#355E3B",

                titleColor:
                    "#FFFFFF",

                bodyColor:
                    "#FFFFFF",

                padding: 12,

                callbacks: {

                    label: function(context) {

                        return " ₹" +

                            Number(
                                context.raw
                            ).toLocaleString(
                                "en-IN",
                                {
                                    minimumFractionDigits: 2
                                }
                            );
                    }

                }

            }

        },


        scales: {

            x: {

                beginAtZero: true,

                ticks: {

                    color:
                        "#4F5E52",

                    font: {

                        size: 10,

                        weight: "600"

                    },

                    callback: function(value) {

                        return "₹" +

                            Number(value)
                                .toLocaleString(
                                    "en-IN"
                                );
                    }

                },

                grid: {

                    color:
                        "#E8EEE6"

                }

            },


            y: {

                grid: {

                    display: false

                },

                ticks: {

                    color:
                        "#354239",

                    font: {

                        size: 11,

                        weight: "700"

                    }

                }

            }

        }

    }

});

</script>


</body>

</html>