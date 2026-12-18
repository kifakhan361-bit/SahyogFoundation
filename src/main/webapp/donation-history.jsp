<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>

<%
    /*
     * Logged-in donor ka email session se liya ja raha hai.
     * LoginServlet already userEmail session mein store karta hai.
     */
    String loggedInEmail = (String) session.getAttribute("userEmail");

    int totalDonations = 0;
    double totalAmount = 0.0;
    String latestDate = "-";
    boolean hasDonations = false;

    /*
     * Agar donor login nahi hai to login page par bhej do.
     */
    if (loggedInEmail == null || loggedInEmail.trim().isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }


    /* =========================================================
       DONOR-SPECIFIC SUMMARY
       ========================================================= */

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {

        con = com.sahyogcontroller.DBConnection.getConnection();

        if (con != null) {

            String summarySql =
                    "SELECT COUNT(*) AS total_donations, " +
                    "COALESCE(SUM(amount), 0) AS total_amount, " +
                    "MAX(donation_date) AS latest_date " +
                    "FROM donations " +
                    "WHERE LOWER(TRIM(donor_email)) = LOWER(TRIM(?))";

            ps = con.prepareStatement(summarySql);

            ps.setString(1, loggedInEmail);

            rs = ps.executeQuery();

            if (rs.next()) {

                totalDonations =
                        rs.getInt("total_donations");

                totalAmount =
                        rs.getDouble("total_amount");

                Date date =
                        rs.getDate("latest_date");

                if (date != null) {

                    latestDate =
                            new SimpleDateFormat("dd MMM yyyy")
                                    .format(date);
                }
            }

            hasDonations = totalDonations > 0;
        }

    } catch (Exception e) {

        e.printStackTrace();

    } finally {

        try {
            if (rs != null) rs.close();
        } catch (SQLException e) {
        }

        try {
            if (ps != null) ps.close();
        } catch (SQLException e) {
        }

        try {
            if (con != null) con.close();
        } catch (SQLException e) {
        }
    }
%>


<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Donation History - Sahyog Foundation</title>


    <style>

        /* =========================================================
           RESET
           ========================================================= */

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }


        /* =========================================================
           BODY
           ========================================================= */

        body {
            font-family: Arial, Helvetica, sans-serif;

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
           MENU BUTTON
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
           NAV ICON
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


        /* =========================================================
           LOGOUT
           ========================================================= */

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


        /* =========================================================
           MAIN
           ========================================================= */

        .main {
            min-height: 100vh;

            padding:
                42px 6% 40px;

            max-width: 1400px;

            margin: auto;
        }


        /* =========================================================
           GREEN PAGE HEADER
           ========================================================= */

        .header {
            margin-bottom: 28px;

            background:
                linear-gradient(
                    135deg,
                    #355E3B,
                    #4E765A
                );

            padding: 24px 28px;

            border-radius: 15px;

            box-shadow:
                0 7px 22px rgba(53,94,59,0.12);
        }

        .header-tag {
            display: inline-block;

            background:
                rgba(255,255,255,0.18);

            color: #FFFFFF;

            padding: 7px 13px;

            border-radius: 20px;

            font-size: 11px;

            font-weight: bold;

            text-transform: uppercase;

            letter-spacing: 0.6px;

            margin-bottom: 10px;
        }

        .header h1 {
            color: #FFFFFF;

            font-size: 32px;

            margin-bottom: 7px;
        }

        .header p {
            color: #E4EFE4;

            font-size: 14px;

            line-height: 1.5;
        }


        /* =========================================================
           SUMMARY GRID
           ========================================================= */

        .summary-grid {
            display: grid;

            grid-template-columns:
                repeat(3, 1fr);

            gap: 18px;

            margin-bottom: 28px;
        }

        .summary-card {
            background:
                rgba(255,255,255,0.96);

            border:
                1px solid #E1E9E2;

            border-radius: 15px;

            padding: 21px;

            box-shadow:
                0 6px 20px rgba(53,94,59,0.07);

            display: flex;

            align-items: center;

            gap: 16px;

            transition: 0.2s;
        }

        .summary-card:hover {
            transform: translateY(-2px);

            box-shadow:
                0 9px 24px rgba(53,94,59,0.10);
        }


        /* =========================================================
           CARD ICON
           ========================================================= */

        .card-icon {
            width: 48px;
            height: 48px;

            border-radius: 12px;

            background: #EAF2E9;

            color: #355E3B;

            display: flex;

            align-items: center;

            justify-content: center;

            font-size: 21px;

            font-weight: bold;

            flex-shrink: 0;
        }

        .card-label {
            color: #7A857D;

            font-size: 12px;

            margin-bottom: 6px;
        }

        .card-value {
            color: #355E3B;

            font-size: 22px;

            font-weight: 800;
        }


        /* =========================================================
           HISTORY CARD
           ========================================================= */

        .history-card {
            background: white;

            border:
                1px solid #E0E8E1;

            border-radius: 17px;

            box-shadow:
                0 8px 28px rgba(53,94,59,0.08);

            overflow: hidden;
        }


        /* =========================================================
           HISTORY HEADER
           ========================================================= */

        .history-header {
            padding: 22px 25px;

            background:
                linear-gradient(
                    135deg,
                    #F1F7F1,
                    #FAF8F0
                );

            border-bottom:
                1px solid #E1E9E2;

            display: flex;

            justify-content: space-between;

            align-items: center;

            gap: 15px;
        }

        .history-title {
            color: #355E3B;

            font-size: 18px;

            font-weight: 800;
        }

        .history-subtitle {
            color: #7A857D;

            font-size: 12px;

            margin-top: 4px;
        }

        .record-count {
            background: #E7F1E9;

            color: #355E3B;

            border-radius: 20px;

            padding: 7px 12px;

            font-size: 12px;

            font-weight: bold;

            white-space: nowrap;
        }


        /* =========================================================
           TABLE
           ========================================================= */

        .table-wrapper {
            width: 100%;

            overflow-x: auto;
        }

        table {
            width: 100%;

            border-collapse: collapse;

            min-width: 780px;
        }

        th {
            background: #F7F9F6;

            color: #526057;

            font-size: 11px;

            text-transform: uppercase;

            letter-spacing: 0.5px;

            text-align: left;

            padding: 14px 18px;

            border-bottom:
                1px solid #E3EAE4;
        }

        td {
            padding: 16px 18px;

            border-bottom:
                1px solid #EEF2EE;

            color: #66736B;

            font-size: 13px;

            vertical-align: middle;
        }

        tbody tr {
            transition: 0.2s;
        }

        tbody tr:hover {
            background: #FAFCF9;
        }

        tbody tr:last-child td {
            border-bottom: none;
        }


        /* =========================================================
           DONATION ID
           ========================================================= */

        .donation-id {
            color: #355E3B;

            font-weight: bold;

            font-size: 12px;
        }


        /* =========================================================
           CAUSE
           ========================================================= */

        .cause-cell {
            color: #355E3B;

            font-weight: 700;
        }

        .purpose-text {
            display: block;

            color: #89938C;

            font-size: 11px;

            margin-top: 4px;
        }


        /* =========================================================
           AMOUNT
           ========================================================= */

        .amount-cell {
            color: #355E3B;

            font-size: 15px;

            font-weight: 800;

            white-space: nowrap;
        }


        /* =========================================================
           PAYMENT
           ========================================================= */

        .payment-badge {
            display: inline-block;

            background: #F1F6F1;

            color: #4D6B54;

            border:
                1px solid #DDE8DE;

            padding: 6px 10px;

            border-radius: 7px;

            font-size: 11px;

            font-weight: 700;
        }


        /* =========================================================
           DATE
           ========================================================= */

        .date-cell {
            white-space: nowrap;

            color: #68746C;
        }


        /* =========================================================
           STATUS
           ========================================================= */

        .status-badge {
            display: inline-block;

            background: #EAF5EC;

            color: #477451;

            border:
                1px solid #D6E8D9;

            padding: 6px 10px;

            border-radius: 20px;

            font-size: 11px;

            font-weight: 700;
        }


        /* =========================================================
           EMPTY STATE
           ========================================================= */

        .empty {
            text-align: center;

            padding: 65px 20px;
        }

        .empty-icon {
            width: 65px;
            height: 65px;

            margin:
                0 auto 17px;

            border-radius: 50%;

            background: #EEF5EE;

            color: #5F8D6E;

            display: flex;

            align-items: center;

            justify-content: center;

            font-size: 28px;

            font-weight: bold;
        }

        .empty h3 {
            color: #355E3B;

            font-size: 18px;

            margin-bottom: 8px;
        }

        .empty p {
            color: #7A877F;

            font-size: 13px;

            max-width: 450px;

            margin: auto;

            line-height: 1.5;
        }

        .empty-button {
            display: inline-block;

            margin-top: 20px;

            padding: 11px 18px;

            background: #5F8D6E;

            color: white;

            text-decoration: none;

            border-radius: 8px;

            font-size: 13px;

            font-weight: bold;

            transition: 0.2s;
        }

        .empty-button:hover {
            background: #4E765A;
        }


        /* =========================================================
           FOOTER
           ========================================================= */

        footer {
            text-align: center;

            padding: 20px;

            color: #7A877F;

            font-size: 12px;
        }


        /* =========================================================
           RESPONSIVE
           ========================================================= */

        @media (max-width: 900px) {

            .summary-grid {
                grid-template-columns: 1fr;
            }

            .main {
                padding:
                    42px 4% 35px;
            }
        }


        @media (max-width: 600px) {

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
                padding:
                    35px 4% 30px;
            }

            .header {
                padding: 21px 20px;
            }

            .header h1 {
                font-size: 27px;
            }

            .history-header {
                align-items: flex-start;

                flex-direction: column;
            }

            .summary-card {
                padding: 18px;
            }

            .history-card {
                border-radius: 13px;
            }
        }

    </style>

</head>


<body>


    <!-- =========================================================
         HEADER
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


    <!-- =========================================================
         OVERLAY
         ========================================================= -->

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
                Donor Panel
            </p>

        </div>


        <div class="sidebar-divider"></div>


        <!-- DASHBOARD -->

        <a href="<%= request.getContextPath() %>/donor-dashboard.jsp">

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


        <!-- DONATION HISTORY ACTIVE -->

        <a href="<%= request.getContextPath() %>/donation-history.jsp"
           class="active-link">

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
                          y="11"
                          width="2.5"
                          height="5">
                    </rect>

                    <rect x="11"
                          y="8"
                          width="2.5"
                          height="8">
                    </rect>

                    <rect x="15"
                          y="5"
                          width="2.5"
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

                    <path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1-1.8 1.8-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.5V22h-2.6v-.1a1.7 1.7 0 0 0-1-1.5 1.7 1.7 0 0 0-1.9.3l-.1.1-1.8-1.8.1-.1A1.7 1.7 0 0 0 8 17a1.7 1.7 0 0 0-1.5-1H6.4v-2.6h.1a1.7 1.7 0 0 0 1.5-1 1.7 1.7 0 0 0-.3-1.9l-.1-.1 1.8-1.8.1.1a1.7 1.7 0 0 0 1.9-.3 1.7 1.7 0 0 0 1-1.5V7H15v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.9-.3l.1-.1 1.8 1.8-.1.1a1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0 1.5 1h.1v2.6h-.1a1.7 1.7 0 0 0-1.5 1z">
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
         MAIN
         ========================================================= -->

    <main class="main">


        <!-- =====================================================
             PAGE HEADER
             ===================================================== -->

        <div class="header">

            <span class="header-tag">
                Donor Records
            </span>

            <h1>
                Donation History
            </h1>

            <p>
                View your previous donations and contribution records
                in one place.
            </p>

        </div>


        <!-- =====================================================
             SUMMARY CARDS
             ===================================================== -->

        <div class="summary-grid">


            <!-- TOTAL DONATIONS -->

            <div class="summary-card">

                <div class="card-icon">
                    #
                </div>

                <div>

                    <div class="card-label">
                        Total Donations
                    </div>

                    <div class="card-value">
                        <%= totalDonations %>
                    </div>

                </div>

            </div>


            <!-- TOTAL AMOUNT -->

            <div class="summary-card">

                <div class="card-icon">
                    ₹
                </div>

                <div>

                    <div class="card-label">
                        Total Amount Donated
                    </div>

                    <div class="card-value">
                        ₹<%= String.format("%.2f", totalAmount) %>
                    </div>

                </div>

            </div>


            <!-- LATEST DONATION -->

            <div class="summary-card">

                <div class="card-icon">
                    ✓
                </div>

                <div>

                    <div class="card-label">
                        Latest Donation
                    </div>

                    <div class="card-value"
                         style="font-size:18px;">

                        <%= latestDate %>

                    </div>

                </div>

            </div>

        </div>


        <!-- =====================================================
             DONATION HISTORY CARD
             ===================================================== -->

        <div class="history-card">


            <div class="history-header">

                <div>

                    <div class="history-title">
                        Your Contribution Records
                    </div>

                    <div class="history-subtitle">
                        A complete record of your donations
                    </div>

                </div>

                <div class="record-count">
                    <%= totalDonations %> Records
                </div>

            </div>


            <% if (hasDonations) { %>


            <!-- =================================================
                 DONATION TABLE
                 ================================================= -->

            <div class="table-wrapper">

                <table>

                    <thead>

                        <tr>

                            <th>
                                Donation ID
                            </th>

                            <th>
                                Cause / Purpose
                            </th>

                            <th>
                                Amount
                            </th>

                            <th>
                                Payment Method
                            </th>

                            <th>
                                Donation Date
                            </th>

                            <th>
                                Status
                            </th>

                        </tr>

                    </thead>


                    <tbody>

                    <%

                        Connection tableCon = null;

                        PreparedStatement tablePs = null;

                        ResultSet tableRs = null;


                        try {

                            tableCon =
                                com.sahyogcontroller.DBConnection
                                    .getConnection();


                            if (tableCon != null) {


                                /*
                                 * IMPORTANT:
                                 * Sirf currently logged-in donor
                                 * ke records fetch honge.
                                 */

                                String historySql =
                                    "SELECT id, donor_name, donor_email, " +
                                    "amount, donation_date, " +
                                    "payment_method, purpose " +
                                    "FROM donations " +
                                    "WHERE LOWER(TRIM(donor_email)) = " +
                                    "LOWER(TRIM(?)) " +
                                    "ORDER BY id DESC";


                                tablePs =
                                    tableCon.prepareStatement(
                                        historySql
                                    );


                                tablePs.setString(
                                    1,
                                    loggedInEmail
                                );


                                tableRs =
                                    tablePs.executeQuery();


                                while (tableRs.next()) {


                                    int id =
                                        tableRs.getInt("id");


                                    String purpose =
                                        tableRs.getString("purpose");


                                    double amount =
                                        tableRs.getDouble("amount");


                                    String payment =
                                        tableRs.getString(
                                            "payment_method"
                                        );


                                    Date donationDate =
                                        tableRs.getDate(
                                            "donation_date"
                                        );


                                    String formattedDate =
                                        donationDate != null
                                        ?
                                        new SimpleDateFormat(
                                            "dd MMM yyyy"
                                        ).format(
                                            donationDate
                                        )
                                        :
                                        "-";


                                    String causeDisplay =
                                        purpose;


                                    String purposeDisplay =
                                        "";


                                    if (
                                        purpose != null
                                        &&
                                        purpose.contains(" - ")
                                    ) {

                                        String[] parts =
                                            purpose.split(
                                                " - ",
                                                2
                                            );


                                        causeDisplay =
                                            parts[0];


                                        purposeDisplay =
                                            parts[1];
                                    }

                    %>


                    <tr>


                        <!-- DONATION ID -->

                        <td>

                            <span class="donation-id">

                                #DON-<%= id %>

                            </span>

                        </td>


                        <!-- CAUSE -->

                        <td>

                            <div class="cause-cell">

                                <%= causeDisplay != null
                                    ? causeDisplay
                                    : "-" %>

                            </div>


                            <% if (!purposeDisplay.isEmpty()) { %>

                                <span class="purpose-text">

                                    <%= purposeDisplay %>

                                </span>

                            <% } %>

                        </td>


                        <!-- AMOUNT -->

                        <td>

                            <span class="amount-cell">

                                ₹<%= String.format(
                                    "%.2f",
                                    amount
                                ) %>

                            </span>

                        </td>


                        <!-- PAYMENT METHOD -->

                        <td>

                            <span class="payment-badge">

                                <%= payment != null
                                    ? payment
                                    : "-" %>

                            </span>

                        </td>


                        <!-- DONATION DATE -->

                        <td>

                            <span class="date-cell">

                                <%= formattedDate %>

                            </span>

                        </td>


                        <!-- STATUS -->

                        <td>

                            <span class="status-badge">

                                Successful

                            </span>

                        </td>


                    </tr>


                    <%

                                }

                            }


                        } catch (Exception e) {

                            e.printStackTrace();

                        } finally {


                            try {

                                if (tableRs != null)
                                    tableRs.close();

                            } catch (SQLException e) {
                            }


                            try {

                                if (tablePs != null)
                                    tablePs.close();

                            } catch (SQLException e) {
                            }


                            try {

                                if (tableCon != null)
                                    tableCon.close();

                            } catch (SQLException e) {
                            }

                        }

                    %>

                    </tbody>

                </table>

            </div>


            <% } else { %>


            <!-- =================================================
                 EMPTY STATE
                 ================================================= -->

            <div class="empty">

                <div class="empty-icon">
                    ₹
                </div>

                <h3>
                    No Donations Yet
                </h3>

                <p>
                    Your donation history will appear here after
                    you make your first donation.
                </p>

                <a href="donation-form.jsp"
                   class="empty-button">

                    Make Your First Donation

                </a>

            </div>


            <% } %>


        </div>


    </main>


    <!-- =========================================================
         FOOTER
         ========================================================= -->

    <footer>
     © 2026 Sahyog Foundation. All Rights Reserved.|Together, We Create Change.
    </footer>


    <!-- =========================================================
         JAVASCRIPT
         ========================================================= -->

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