<%@ page import="java.sql.*" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>
<%@ page contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1" %>

<%
    String loggedInEmail = (String) session.getAttribute("userEmail");
    String loggedInName = (String) session.getAttribute("userName");

    if (loggedInEmail == null || loggedInEmail.trim().isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }

    int totalNotifications = 0;
    int donationNotifications = 0;
    int causeNotifications = 0;
%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="ISO-8859-1">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Notifications - Sahyog Foundation</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: "Segoe UI", Arial, sans-serif;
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

.main-content {
    max-width: 1180px;
    margin: 0 auto;
    padding: 42px 30px 60px;
}


/* ================= PAGE HEADER ================= */

.page-header {
    background: linear-gradient(135deg, #355E3B, #4E765A);
    border-radius: 16px;
    padding: 28px 32px;
    margin-bottom: 25px;
    box-shadow: 0 8px 24px rgba(53,94,59,0.13);
}

.page-header h1 {
    color: #FFFFFF;
    font-size: 32px;
    margin-bottom: 7px;
    font-weight: 800;
}

.page-header p {
    color: #E4EFE4;
    font-size: 14px;
    line-height: 1.6;
    max-width: 720px;
}


/* ================= SUMMARY ================= */

.notification-summary {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 18px;
    margin-bottom: 25px;
}

.summary-card {
    background: #FFFFFF;
    border: 1px solid #E0E8DF;
    border-radius: 14px;
    padding: 20px;
    display: flex;
    align-items: center;
    gap: 15px;
    box-shadow: 0 5px 18px rgba(53,94,59,0.06);
    transition: .2s ease;
}

.summary-card:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 22px rgba(53,94,59,0.09);
}

.summary-icon {
    width: 46px;
    height: 46px;
    border-radius: 11px;
    background: #EAF3EB;
    color: #355E3B;
    display: flex;
    align-items: center;
    justify-content: center;
}

.summary-icon svg {
    width: 23px;
    height: 23px;
    fill: none;
    stroke: currentColor;
    stroke-width: 1.8;
    stroke-linecap: round;
    stroke-linejoin: round;
}

.summary-card h3 {
    color: #355E3B;
    font-size: 21px;
    margin-bottom: 3px;
}

.summary-card p {
    color: #748078;
    font-size: 12px;
}


/* ================= NOTIFICATION PANEL ================= */

.notification-panel {
    background: #FFFFFF;
    border: 1px solid #E0E8DF;
    border-radius: 16px;
    box-shadow: 0 6px 20px rgba(53,94,59,0.07);
    overflow: hidden;
}

.panel-header {
    padding: 21px 25px;
    border-bottom: 1px solid #E4EAE3;
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.panel-header h2 {
    color: #355E3B;
    font-size: 20px;
    font-weight: 750;
}

.panel-header span {
    color: #78827B;
    font-size: 12px;
}


/* ================= NOTIFICATION ITEM ================= */

.notification-item {
    display: flex;
    gap: 17px;
    padding: 22px 25px;
    border-bottom: 1px solid #EDF1EC;
    transition: .2s ease;
    position: relative;
}

.notification-item:last-child {
    border-bottom: none;
}

.notification-item:hover {
    background: #FAFCF9;
}

.notification-icon {
    width: 46px;
    height: 46px;
    min-width: 46px;
    border-radius: 12px;
    background: #EAF3EB;
    color: #355E3B;
    display: flex;
    justify-content: center;
    align-items: center;
}

.notification-icon svg {
    width: 23px;
    height: 23px;
    fill: none;
    stroke: currentColor;
    stroke-width: 1.8;
    stroke-linecap: round;
    stroke-linejoin: round;
}

.notification-content {
    flex: 1;
}

.notification-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    margin-bottom: 7px;
}

.notification-title {
    color: #2E4935;
    font-size: 15px;
    font-weight: 700;
}

.notification-date {
    color: #8A938C;
    font-size: 11px;
    white-space: nowrap;
}

.notification-message {
    color: #69756D;
    font-size: 13px;
    line-height: 1.65;
    max-width: 850px;
}

.notification-badge {
    display: inline-block;
    margin-top: 10px;
    padding: 5px 10px;
    border-radius: 12px;
    font-size: 10px;
    font-weight: 700;
    background: #EAF3EB;
    color: #355E3B;
}


/* ================= EMPTY STATE ================= */

.empty-state {
    text-align: center;
    padding: 60px 25px;
}

.empty-icon {
    width: 65px;
    height: 65px;
    margin: 0 auto 16px;
    border-radius: 50%;
    background: #EAF3EB;
    color: #5F8D6E;
    display: flex;
    align-items: center;
    justify-content: center;
}

.empty-icon svg {
    width: 28px;
    height: 28px;
    fill: none;
    stroke: currentColor;
    stroke-width: 1.8;
    stroke-linecap: round;
    stroke-linejoin: round;
}

.empty-state h3 {
    color: #355E3B;
    font-size: 19px;
    margin-bottom: 7px;
}

.empty-state p {
    color: #7A847D;
    font-size: 13px;
}


/* ================= FOOTER ================= */

.footer {
    text-align: center;
    padding: 24px 20px 30px;
    color: #78827B;
    font-size: 12px;
}


/* ================= RESPONSIVE ================= */

@media (max-width: 800px) {

    .notification-summary {
        grid-template-columns: 1fr;
    }

    .main-content {
        padding: 30px 18px 50px;
    }

    .page-header h1 {
        font-size: 27px;
    }

    .notification-top {
        align-items: flex-start;
        flex-direction: column;
        gap: 4px;
    }

    .notification-date {
        white-space: normal;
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

    .menu-btn {
        top: 18px;
        left: 16px;
    }

    .page-header {
        padding: 23px 21px;
    }

    .page-header h1 {
        font-size: 24px;
    }

    .panel-header {
        padding: 18px;
    }

    .notification-item {
        padding: 18px;
        gap: 12px;
    }

    .notification-icon {
        width: 40px;
        height: 40px;
        min-width: 40px;
    }

    .notification-icon svg {
        width: 20px;
        height: 20px;
    }

    .notification-title {
        font-size: 14px;
    }

    .notification-message {
        font-size: 12px;
    }

}

</style>

</head>


<body>


<!-- ================= MENU BUTTON ================= -->

<button class="menu-btn" type="button" onclick="toggleSidebar()">
    &#9776;
</button>


<!-- ================= OVERLAY ================= -->

<div class="overlay" id="overlay" onclick="closeSidebar()"></div>


<!-- ================= HEADER ================= -->

<header class="donor-header">

    <div class="donor-header-brand">

        <div class="donor-header-icon">
            &#9829;
        </div>

        <div>

            <h2>Sahyog</h2>

            <span>Foundation</span>

        </div>

    </div>

</header>


<!-- ================= SIDEBAR ================= -->

<div class="sidebar" id="sidebar">

    <div class="sidebar-title">

        <h2>Sahyog Foundation</h2>

        <p>Donor Panel</p>

    </div>

    <div class="sidebar-divider"></div>


    <!-- Dashboard -->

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


    <!-- My Profile -->

    <a href="my-profile.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <circle cx="12" cy="8" r="3.5"></circle>

                <path d="M5 21c.6-4 2.9-6 7-6s6.4 2 7 6"></path>

            </svg>

        </span>

        My Profile

    </a>


    <!-- Make a Donation -->

    <a href="donation-form.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M20.8 8.5c0 5.2-8.8 10.1-8.8 10.1S3.2 13.7 3.2 8.5A4.7 4.7 0 0 1 12 6.1a4.7 4.7 0 0 1 8.8 2.4z"></path>

            </svg>

        </span>

        Make a Donation

    </a>


    <!-- Verified Causes -->

    <a href="verified-causes.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M12 3l2.2 4.5L19 8.2l-3.5 3.4.8 4.8L12 14.2l-4.3 2.2.8-4.8L5 8.2l4.8-.7L12 3z"></path>

            </svg>

        </span>

        Verified Causes

    </a>


    <!-- Donation History -->

    <a href="donation-history.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M4 5h16v14H4z"></path>

                <path d="M8 9h8M8 13h6"></path>

            </svg>

        </span>

        Donation History

    </a>


    <!-- Donation Reports -->

    <a href="donor-reports.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M4 19V5"></path>

                <path d="M4 19h16"></path>

                <rect x="7" y="11" width="2.8" height="5"></rect>

                <rect x="11" y="8" width="2.8" height="8"></rect>

                <rect x="15" y="5" width="2.8" height="11"></rect>

            </svg>

        </span>

        Donation Reports

    </a>


    <!-- Notifications -->

    <a href="notifications.jsp" class="active-link">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M18 9a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"></path>

                <path d="M10 21h4"></path>

            </svg>

        </span>

        Notifications

    </a>


    <!-- Account Settings -->

    <a href="account-settings.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <circle cx="12" cy="12" r="3"></circle>

                <path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1-1.8 1.8-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.5V22h-2.6v-.1a1.7 1.7 0 0 0-1-1.5 1.7 1.7 0 0 0-1.9.3l-.1.1-1.8-1.8.1-.1A1.7 1.7 0 0 0 8 17a1.7 1.7 0 0 0-1.5-1H6.4v-2.6h.1a1.7 1.7 0 0 0 1.5-1 1.7 1.7 0 0 0-.3-1.9l-.1-.1 1.8-1.8.1.1a1.7 1.7 0 0 0 1.5 1 1.7 1.7 0 0 0 1.5-1.5V7h2.6v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.9-.3l.1-.1 1.8 1.8-.1.1a1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0-1.5 1z"></path>

            </svg>

        </span>

        Account Settings

    </a>


    <!-- Logout -->

    <a href="login.jsp" class="logout">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M10 17l5-5-5-5"></path>

                <path d="M15 12H3"></path>

                <path d="M21 3v18"></path>

            </svg>

        </span>

        Logout

    </a>

</div>


<!-- ================= MAIN ================= -->

<main class="main-content">


    <!-- PAGE HEADER -->

    <section class="page-header">

        <h1>
            Notifications
        </h1>

        <p>
            Stay updated with your donations, verified causes,
            and important activities related to your donor account.
        </p>

    </section>


    <!-- ================= REAL SUMMARY ================= -->

    <section class="notification-summary">


        <%

            Connection summaryCon = null;
            PreparedStatement summaryPs = null;
            ResultSet summaryRs = null;

            try {

                summaryCon = DBConnection.getConnection();

                if (summaryCon != null) {

                    String donationCountSql =
                        "SELECT COUNT(*) AS total " +
                        "FROM donations " +
                        "WHERE LOWER(TRIM(donor_email)) = LOWER(TRIM(?))";

                    summaryPs =
                        summaryCon.prepareStatement(donationCountSql);

                    summaryPs.setString(1, loggedInEmail);

                    summaryRs =
                        summaryPs.executeQuery();

                    if (summaryRs.next()) {

                        donationNotifications =
                            summaryRs.getInt("total");

                    }

                    summaryRs.close();
                    summaryPs.close();


                    String causeCountSql =
                        "SELECT COUNT(*) AS total " +
                        "FROM funding_requests fr " +
                        "INNER JOIN users u ON fr.user_id = u.id " +
                        "WHERE UPPER(u.role) = 'NGO' " +
                        "AND UPPER(COALESCE(fr.status, 'PENDING')) = 'APPROVED'";

                    summaryPs =
                        summaryCon.prepareStatement(causeCountSql);

                    summaryRs =
                        summaryPs.executeQuery();

                    if (summaryRs.next()) {

                        causeNotifications =
                            summaryRs.getInt("total");

                    }

                    totalNotifications =
                        donationNotifications + causeNotifications;

                }

            } catch (Exception e) {

                e.printStackTrace();

            } finally {

                try {
                    if (summaryRs != null) summaryRs.close();
                } catch (Exception e) {}

                try {
                    if (summaryPs != null) summaryPs.close();
                } catch (Exception e) {}

                try {
                    if (summaryCon != null) summaryCon.close();
                } catch (Exception e) {}

            }

        %>


        <!-- TOTAL -->

        <div class="summary-card">

            <div class="summary-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"></path>

                    <path d="M10 21h4"></path>

                </svg>

            </div>

            <div>

                <h3>
                    <%= totalNotifications %>
                </h3>

                <p>
                    Available Updates
                </p>

            </div>

        </div>


        <!-- DONATIONS -->

        <div class="summary-card">

            <div class="summary-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M20.8 8.5c0 5.2-8.8 10.1-8.8 10.1S3.2 13.7 3.2 8.5A4.7 4.7 0 0 1 12 6.1a4.7 4.7 0 0 1 8.8 2.4z"></path>

                </svg>

            </div>

            <div>

                <h3>
                    <%= donationNotifications %>
                </h3>

                <p>
                    Donation Updates
                </p>

            </div>

        </div>


        <!-- CAUSES -->

        <div class="summary-card">

            <div class="summary-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M12 3l2.2 4.5L19 8.2l-3.5 3.4.8 4.8L12 14.2l-4.3 2.2.8-4.8L5 8.2l4.8-.7L12 3z"></path>

                </svg>

            </div>

            <div>

                <h3>
                    <%= causeNotifications %>
                </h3>

                <p>
                    Verified Causes
                </p>

            </div>

        </div>


    </section>


    <!-- ================= NOTIFICATION PANEL ================= -->

    <section class="notification-panel">


        <div class="panel-header">

            <h2>
                Recent Notifications
            </h2>

            <span>
                Live database updates
            </span>

        </div>


        <%

            Connection con = null;
            PreparedStatement donationPs = null;
            ResultSet donationRs = null;

            boolean hasNotifications = false;

            try {

                con = DBConnection.getConnection();

                if (con != null) {

                    String donationSql =
                        "SELECT d.id, d.amount, d.donation_date, " +
                        "d.payment_method, d.purpose, " +
                        "fr.ngo_name, fr.cause_name " +
                        "FROM donations d " +
                        "LEFT JOIN funding_requests fr " +
                        "ON d.request_id = fr.id " +
                        "WHERE LOWER(TRIM(d.donor_email)) = LOWER(TRIM(?)) " +
                        "ORDER BY d.id DESC";

                    donationPs =
                        con.prepareStatement(donationSql);

                    donationPs.setString(1, loggedInEmail);

                    donationRs =
                        donationPs.executeQuery();


                    while (donationRs.next()) {

                        hasNotifications = true;

                        int donationId =
                            donationRs.getInt("id");

                        double amount =
                            donationRs.getDouble("amount");

                        String donationDate =
                            donationRs.getString("donation_date");

                        String paymentMethod =
                            donationRs.getString("payment_method");

                        String purpose =
                            donationRs.getString("purpose");

                        String ngoName =
                            donationRs.getString("ngo_name");

                        String causeName =
                            donationRs.getString("cause_name");


                        if (ngoName == null ||
                            ngoName.trim().isEmpty()) {

                            ngoName = "Selected NGO";

                        }

                        if (causeName == null ||
                            causeName.trim().isEmpty()) {

                            causeName = "Selected Cause";

                        }

        %>


        <!-- REAL DONATION NOTIFICATION -->

        <div class="notification-item">

            <div class="notification-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M12 3v18"></path>

                    <path d="M17 7.5c-.7-1-2-1.5-3.8-1.5-2.1 0-3.7 1-3.7 2.7 0 4.2 7.5 1.8 7.5 6 0 1.8-1.7 2.8-4 2.8-1.9 0-3.4-.6-4.3-1.8"></path>

                </svg>

            </div>


            <div class="notification-content">

                <div class="notification-top">

                    <div class="notification-title">

                        Donation Successfully Recorded

                    </div>

                    <div class="notification-date">

                        <%= donationDate %>

                    </div>

                </div>


                <div class="notification-message">

                    Your donation of

                    <strong>
                        Rs. <%= String.format("%.2f", amount) %>
                    </strong>

                    has been successfully recorded.

                    <br>

                    Supported NGO:

                    <strong>
                        <%= ngoName %>
                    </strong>

                    <br>

                    Cause:

                    <strong>
                        <%= causeName %>
                    </strong>

                    <br>

                    Payment Method:

                    <strong>
                        <%= paymentMethod %>
                    </strong>

                    <br>

                    Donation ID:

                    <strong>
                        #DON-<%= donationId %>
                    </strong>

                </div>


                <span class="notification-badge">

                    Donation Confirmation

                </span>

            </div>

        </div>


        <%

                    }

                    donationRs.close();
                    donationPs.close();


                    /*
                     * REAL APPROVED CAUSE NOTIFICATIONS
                     */

                    String causeSql =
                        "SELECT fr.id, fr.ngo_name, fr.cause_name, " +
                        "fr.required_amount, fr.request_date " +
                        "FROM funding_requests fr " +
                        "INNER JOIN users u ON fr.user_id = u.id " +
                        "WHERE UPPER(u.role) = 'NGO' " +
                        "AND UPPER(COALESCE(fr.status, 'PENDING')) = 'APPROVED' " +
                        "ORDER BY fr.id DESC " +
                        "LIMIT 5";


                    PreparedStatement causePs =
                        con.prepareStatement(causeSql);

                    ResultSet causeRs =
                        causePs.executeQuery();


                    while (causeRs.next()) {

                        hasNotifications = true;

                        String ngoName =
                            causeRs.getString("ngo_name");

                        String causeName =
                            causeRs.getString("cause_name");

                        double requiredAmount =
                            causeRs.getDouble("required_amount");

                        String requestDate =
                            causeRs.getString("request_date");


                        if (requestDate == null ||
                            requestDate.trim().isEmpty()) {

                            requestDate = "Recently";

                        }

        %>


        <!-- REAL APPROVED CAUSE NOTIFICATION -->

        <div class="notification-item">

            <div class="notification-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M12 3l2.2 4.5L19 8.2l-3.5 3.4.8 4.8L12 14.2l-4.3 2.2.8-4.8L5 8.2l4.8-.7L12 3z"></path>

                </svg>

            </div>


            <div class="notification-content">

                <div class="notification-top">

                    <div class="notification-title">

                        Verified Cause Available

                    </div>

                    <div class="notification-date">

                        <%= requestDate %>

                    </div>

                </div>


                <div class="notification-message">

                    A verified funding request is available from

                    <strong>
                        <%= ngoName %>
                    </strong>.

                    <br>

                    Cause:

                    <strong>
                        <%= causeName %>
                    </strong>

                    <br>

                    Required Amount:

                    <strong>
                        Rs. <%= String.format("%.2f", requiredAmount) %>
                    </strong>

                    <br>

                    You can review this cause from the
                    Verified Causes section.

                </div>


                <span class="notification-badge">

                    Verified Cause

                </span>

            </div>

        </div>


        <%

                    }

                    causeRs.close();
                    causePs.close();

                }

            } catch (Exception e) {

                e.printStackTrace();

        %>


        <!-- ERROR STATE -->

        <div class="empty-state">

            <div class="empty-icon">

                <svg viewBox="0 0 24 24">

                    <circle cx="12" cy="12" r="9"></circle>

                    <path d="M12 7v6"></path>

                    <path d="M12 16h.01"></path>

                </svg>

            </div>

            <h3>
                Notifications could not be loaded
            </h3>

            <p>
                Please check the database connection and try again.
            </p>

        </div>


        <%

            } finally {

                try {
                    if (donationRs != null) donationRs.close();
                } catch (Exception e) {}

                try {
                    if (donationPs != null) donationPs.close();
                } catch (Exception e) {}

                try {
                    if (con != null) con.close();
                } catch (Exception e) {}

            }


            if (!hasNotifications) {

        %>


        <!-- EMPTY STATE -->

        <div class="empty-state">

            <div class="empty-icon">

                <svg viewBox="0 0 24 24">

                    <circle cx="12" cy="12" r="9"></circle>

                    <path d="M12 10v5"></path>

                    <path d="M12 7h.01"></path>

                </svg>

            </div>

            <h3>
                No notifications yet
            </h3>

            <p>
                Your donation and verified cause updates
                will appear here.
            </p>

        </div>


        <%

            }

        %>


    </section>


</main>


<!-- ================= FOOTER ================= -->

<footer class="footer">

    © 2026 Sahyog Foundation. All Rights Reserved.|Together, We Create Change.

</footer>


<script>

function toggleSidebar() {

    const sidebar =
        document.getElementById("sidebar");

    const overlay =
        document.getElementById("overlay");

    sidebar.classList.toggle("active");

    overlay.classList.toggle("active");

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