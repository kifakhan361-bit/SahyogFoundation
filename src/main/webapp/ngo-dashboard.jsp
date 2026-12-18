<%@ page language="java"
    contentType="text/html; charset=ISO-8859-1"
    pageEncoding="ISO-8859-1"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
/* =========================================================
   SESSION CHECK
========================================================= */

String userRole = (String) session.getAttribute("userRole");
String userName = (String) session.getAttribute("userName");
String userEmail = (String) session.getAttribute("userEmail");
Integer userIdObj = (Integer) session.getAttribute("userId");

if (userRole == null
        || !"NGO".equalsIgnoreCase(userRole)
        || userIdObj == null) {

    response.sendRedirect(
        request.getContextPath() + "/login.jsp"
    );

    return;
}

int userId = userIdObj;
System.out.println("NGO DASHBOARD USER ID = " + userId);


/* =========================================================
   VARIABLES
========================================================= */

int ngoId = 0;
String ngoName = userName;
String ngoEmail = userEmail;

String verificationStatus = "PENDING";

int totalRequests = 0;
int pendingRequests = 0;
int approvedRequests = 0;
int rejectedRequests = 0;

double totalAllocated = 0.0;
double totalExpenditure = 0.0;
double remainingFunds = 0.0;
double utilization = 0.0;


/* =========================================================
   DATABASE CONNECTION
========================================================= */

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {

    con = DBConnection.getConnection();

    if (con != null) {

        /* =================================================
           NGO PROFILE
        ================================================= */

        		String ngoSql =
        	    "SELECT n.ngo_id, "
        	    + "u.name AS ngo_name, "
        	    + "u.email, "
        	    + "u.verification_status "
        	    + "FROM users u "
        	    + "LEFT JOIN ngos n ON n.user_id = u.id "
        	    + "WHERE u.id = ? "
        	    + "AND UPPER(u.role) = 'NGO'";

        ps = con.prepareStatement(ngoSql);
        ps.setInt(1, userId);
        rs = ps.executeQuery();

        if (rs.next()) {

            ngoId = rs.getInt("ngo_id");

            String dbNgoName =
                rs.getString("ngo_name");

            String dbNgoEmail =
                rs.getString("email");

            String dbStatus =
                rs.getString("verification_status");

            if (dbNgoName != null
                    && !dbNgoName.trim().isEmpty()) {

                ngoName = dbNgoName;
            }

            if (dbNgoEmail != null
                    && !dbNgoEmail.trim().isEmpty()) {

                ngoEmail = dbNgoEmail;
            }

            if (dbStatus != null
                    && !dbStatus.trim().isEmpty()) {

                verificationStatus = dbStatus;
            }
        }

        rs.close();
        ps.close();


        /* =================================================
           FUNDING REQUEST OVERVIEW
        ================================================= */

        if (ngoId > 0) {

            String requestSql =
                "SELECT "
                + "COUNT(*) AS total_requests, "
                + "COALESCE(SUM(CASE "
                + "WHEN UPPER(status) = 'PENDING' THEN 1 "
                + "ELSE 0 END),0) AS pending_requests, "
                + "COALESCE(SUM(CASE "
                + "WHEN UPPER(status) = 'APPROVED' THEN 1 "
                + "ELSE 0 END),0) AS approved_requests, "
                + "COALESCE(SUM(CASE "
                + "WHEN UPPER(status) = 'REJECTED' THEN 1 "
                + "ELSE 0 END),0) AS rejected_requests "
                + "FROM ngo_funding_requests "
                + "WHERE ngo_id = ?";

            ps = con.prepareStatement(requestSql);
            ps.setInt(1, ngoId);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalRequests =
                    rs.getInt("total_requests");

                pendingRequests =
                    rs.getInt("pending_requests");

                approvedRequests =
                    rs.getInt("approved_requests");

                rejectedRequests =
                    rs.getInt("rejected_requests");
            }

            rs.close();
            ps.close();


            /* =================================================
               TOTAL ALLOCATED FUNDS
            ================================================= */

            String allocationSql =
                "SELECT COALESCE(SUM(amount),0) AS total_allocated "
                + "FROM ngo_fund_allocations "
                + "WHERE ngo_id = ?";

            ps = con.prepareStatement(allocationSql);
            ps.setInt(1, ngoId);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalAllocated =
                    rs.getDouble("total_allocated");
            }

            rs.close();
            ps.close();


            /* =================================================
               TOTAL EXPENDITURE
            ================================================= */

            String expenditureSql =
                "SELECT COALESCE(SUM(amount),0) AS total_expenditure "
                + "FROM ngo_expenditures "
                + "WHERE ngo_id = ?";

            ps = con.prepareStatement(expenditureSql);
            ps.setInt(1, ngoId);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalExpenditure =
                    rs.getDouble("total_expenditure");
            }

            rs.close();
            ps.close();


            /* =================================================
               REMAINING FUNDS
            ================================================= */

            remainingFunds =
                totalAllocated - totalExpenditure;

            if (remainingFunds < 0) {
                remainingFunds = 0;
            }


            /* =================================================
               UTILIZATION
            ================================================= */

            if (totalAllocated > 0) {

                utilization =
                    (totalExpenditure / totalAllocated) * 100;
            }

            if (utilization > 100) {
                utilization = 100;
            }
        }
    }

} catch (Exception e) {

    e.printStackTrace();

} finally {

    try {
        if (rs != null) rs.close();
    } catch (Exception e) {
    }

    try {
        if (ps != null) ps.close();
    } catch (Exception e) {
    }

    try {
        if (con != null) con.close();
    } catch (Exception e) {
    }
}


if (verificationStatus == null
        || verificationStatus.trim().isEmpty()) {

    verificationStatus = "PENDING";
}

verificationStatus =
    verificationStatus.toUpperCase();

%>


<!DOCTYPE html>

<html>

<head>

<meta charset="ISO-8859-1">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>
    NGO Dashboard | Sahyog Foundation
</title>


<style>

/* =========================================================
   RESET
========================================================= */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, Helvetica, sans-serif;
}

body {
    background: #f4f7f4;
    color: #26352a;
}


/* =========================================================
   NAVBAR
========================================================= */

.navbar {
    width: 100%;
    min-height: 98px;
    background: #ffffff;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 16px 6%;
    border-bottom: 1px solid #e1e6e2;
    box-shadow: 0 2px 10px rgba(0,0,0,0.05);
}

.brand {
    display: flex;
    align-items: center;
    gap: 12px;
}

.brand-icon {
    width: 60px;
    height: 60px;
    border-radius: 50%;
    background: #e7f1e9;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #355e3b;
    font-size: 28px;
}

.brand-text h1 {
    color: #355e3b;
    font-size: 25px;
}

.brand-text p {
    color: #7b837d;
    font-size: 12px;
    margin-top: 4px;
}

.nav-links {
    display: flex;
    gap: 28px;
}

.nav-links a {
    text-decoration: none;
    color: #355e3b;
    font-size: 14px;
    font-weight: 600;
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
    background: #355e3b;
    color: white;
    font-size: 23px;
    cursor: pointer;
    z-index: 1001;
    box-shadow: 0 4px 12px rgba(0,0,0,0.15);
}


/* =========================================================
   SIDEBAR
========================================================= */

.sidebar {
    position: fixed;
    left: -280px;
    top: 0;
    width: 280px;
    height: 100vh;

    background: linear-gradient(
        180deg,
        #355e3b 0%,
        #294d31 55%,
        #203e27 100%
    );

    padding: 85px 22px 22px;
    z-index: 1000;
    transition: 0.3s;
    box-shadow: 5px 0 20px rgba(0,0,0,0.18);
}

.sidebar.active {
    left: 0;
}

.sidebar h2 {
    color: #ffffff;
    font-size: 21px;
}

.sidebar > p {
    color: #dce8de;
    font-size: 12px;
    margin-top: 6px;
}

.sidebar-divider {
    width: 100%;
    height: 1px;
    background: rgba(255,255,255,0.22);
    margin: 19px 0;
}

.sidebar-menu {
    max-height: calc(100vh - 210px);
    overflow-y: auto;
}

.sidebar-menu a {
    display: flex;
    align-items: center;
    width: 100%;
    padding: 13px 15px;
    margin: 4px 0;
    border-radius: 9px;
    color: #f2f7f2;
    text-decoration: none;
    font-size: 14px;
    font-weight: 600;
    transition: 0.2s;
}

.sidebar-menu a:hover {
    background: rgba(255,255,255,0.11);
}

.sidebar-menu a.active {
    background: #e7f1e9;
    color: #355e3b;
}

.menu-icon {
    width: 27px;
    margin-right: 9px;
    text-align: center;
}

.logout-wrapper {
    position: absolute;
    bottom: 22px;
    left: 22px;
    right: 22px;
}

.logout {
    display: flex;
    align-items: center;
    padding: 13px 15px;
    border-radius: 9px;
    color: #ffffff;
    background: rgba(255,255,255,0.10);
    text-decoration: none;
    font-size: 14px;
    font-weight: 600;
}


/* =========================================================
   OVERLAY
========================================================= */

.overlay {
    position: fixed;
    inset: 0;
    background: rgba(0,0,0,0.45);
    display: none;
    z-index: 999;
}

.overlay.active {
    display: block;
}


/* =========================================================
   MAIN CONTENT
========================================================= */

.main-content {
    max-width: 1400px;
    margin: auto;
    padding: 38px 6%;
}


/* =========================================================
   DASHBOARD TITLE BOX
========================================================= */

.dashboard-title-box {
    background: linear-gradient(
        135deg,
        #355e3b,
        #477a4f
    );

    color: #ffffff;
    border-radius: 16px;
    padding: 28px 30px;
    margin-bottom: 24px;
    box-shadow: 0 5px 18px rgba(53, 94, 59, 0.18);
}

.dashboard-title-box h2 {
    color: #ffffff;
    font-size: 27px;
    margin-bottom: 8px;
}

.dashboard-title-box p {
    color: #e8f1e9;
    font-size: 13px;
    line-height: 1.6;
}


/* =========================================================
   COMMON SECTION
   BLACK BORDER
========================================================= */

.dashboard-section {
    background: #ffffff;
    border: 1px solid #000000;
    border-radius: 16px;
    padding: 25px;
    margin-bottom: 24px;
    box-shadow: 0 3px 14px rgba(0,0,0,0.045);
}


/* =========================================================
   HIGHLIGHTED SECTION HEADING
========================================================= */

.section-heading {
    display: flex;
    align-items: center;
    gap: 12px;
    background: #e7f1e9;
    border-left: 5px solid #355e3b;
    padding: 13px 16px;
    margin-bottom: 22px;
    border-radius: 9px;
    box-shadow: 0 2px 7px rgba(53, 94, 59, 0.08);
}

.section-heading-icon {
    width: 36px;
    height: 36px;
    flex-shrink: 0;
    border-radius: 9px;
    background: #355e3b;
    color: #ffffff;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 16px;
}

.section-heading h3 {
    color: #26452c;
    font-size: 16px;
    font-weight: 700;
    letter-spacing: 0.2px;
}


/* =========================================================
   WELCOME
========================================================= */

.welcome-box {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 25px;
}

.welcome-text h2 {
    font-size: 23px;
    color: #26352a;
    margin-bottom: 8px;
}

.welcome-text p {
    color: #78817b;
    font-size: 13px;
    line-height: 1.6;
}

.status-box {
    min-width: 150px;
    text-align: center;
    padding: 15px;
    border-radius: 12px;
    background: #fff6d8;
    border: 1px solid #f0df9d;
}

.status-box span {
    display: block;
    color: #8a7000;
    font-size: 10px;
    font-weight: bold;
    margin-bottom: 7px;
}

.status-box strong {
    color: #735e00;
    font-size: 13px;
}


/* =========================================================
   REQUEST GRID
========================================================= */

.request-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 15px;
}

.request-card {
    padding: 20px;
    border: 1px solid #e5eae6;
    border-radius: 12px;
    background: #fafcfb;
    min-height: 145px;
}

.request-icon {
    width: 40px;
    height: 40px;
    border-radius: 10px;
    background: #e7f1e9;
    color: #355e3b;
    display: flex;
    align-items: center;
    justify-content: center;
    margin-bottom: 16px;
    font-size: 17px;
}

.request-card .number {
    font-size: 26px;
    font-weight: bold;
    color: #26352a;
    margin-bottom: 5px;
}

.request-card .label {
    color: #7b847d;
    font-size: 11px;
}


/* =========================================================
   FUND SUMMARY
========================================================= */

.fund-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 18px;
}

.fund-card {
    border: 1px solid #e4e9e5;
    border-radius: 13px;
    padding: 22px;
    background: #fafcfb;
}

.fund-card-title {
    color: #78817b;
    font-size: 12px;
    margin-bottom: 13px;
}

.fund-card-amount {
    color: #355e3b;
    font-size: 25px;
    font-weight: bold;
    margin-bottom: 8px;
}

.fund-card-description {
    color: #8a928c;
    font-size: 10px;
}


/* =========================================================
   UTILIZATION
========================================================= */

.utilization-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 12px;
}

.utilization-top span {
    color: #68716b;
    font-size: 12px;
}

.utilization-percent {
    color: #355e3b !important;
    font-size: 18px !important;
    font-weight: bold;
}

.progress-bar {
    width: 100%;
    height: 13px;
    background: #e7ede8;
    border-radius: 20px;
    overflow: hidden;
}

.progress-fill {
    width: <%= String.format("%.2f", utilization) %>%;
    height: 100%;
    background: #355e3b;
    border-radius: 20px;
}

.utilization-details {
    display: grid;
    grid-template-columns: 1fr 1fr 1fr;
    gap: 12px;
    margin-top: 20px;
}

.utilization-detail {
    padding: 14px;
    background: #f7faf7;
    border-radius: 10px;
    border: 1px solid #e6ebe7;
}

.utilization-detail span {
    display: block;
    color: #8a928c;
    font-size: 10px;
    margin-bottom: 6px;
}

.utilization-detail strong {
    color: #355e3b;
    font-size: 14px;
}


/* =========================================================
   RECENT REQUESTS
========================================================= */

.recent-request {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: 15px;
    padding: 15px 0;
    border-bottom: 1px solid #edf0ed;
}

.recent-request:last-child {
    border-bottom: none;
}

.request-info h4 {
    color: #334037;
    font-size: 13px;
    margin-bottom: 6px;
}

.request-info p {
    color: #8a928c;
    font-size: 10px;
}

.request-status {
    padding: 7px 12px;
    border-radius: 20px;
    background: #eaf3eb;
    color: #355e3b;
    font-size: 9px;
    font-weight: bold;
    white-space: nowrap;
}

.view-all {
    display: inline-block;
    margin-top: 17px;
    color: #355e3b;
    font-size: 11px;
    font-weight: bold;
    text-decoration: none;
}


/* =========================================================
   PROFILE
========================================================= */

.profile-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 14px;
}

.profile-item {
    padding: 15px;
    border: 1px solid #e6ebe7;
    border-radius: 10px;
    background: #fafcfb;
}

.profile-item label {
    display: block;
    color: #8a928c;
    font-size: 10px;
    margin-bottom: 7px;
}

.profile-item strong {
    color: #334037;
    font-size: 12px;
    word-break: break-word;
}


/* =========================================================
   QUICK ACTIONS
========================================================= */

.action-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 14px;
}

.action-card {
    text-decoration: none;
    border: 1px solid #e1e8e2;
    background: #f8faf8;
    border-radius: 12px;
    padding: 19px;
    color: #355e3b;
    transition: 0.2s;
}

.action-card:hover {
    background: #eaf2eb;
    transform: translateY(-2px);
}

.action-card-icon {
    width: 38px;
    height: 38px;
    background: #e7f1e9;
    border-radius: 9px;
    display: flex;
    align-items: center;
    justify-content: center;
    margin-bottom: 12px;
}

.action-card strong {
    display: block;
    font-size: 12px;
    margin-bottom: 5px;
}

.action-card span {
    color: #8a928c;
    font-size: 10px;
}


/* =========================================================
   EMPTY STATE
========================================================= */

.empty-state {
    text-align: center;
    padding: 30px 10px;
    color: #8a928c;
    font-size: 12px;
}

.empty-icon {
    width: 45px;
    height: 45px;
    margin: 0 auto 10px;
    border-radius: 50%;
    background: #edf4ee;
    color: #355e3b;
    display: flex;
    align-items: center;
    justify-content: center;
}


/* =========================================================
   FOOTER
========================================================= */

.footer {
    text-align: center;
    padding: 25px;
    color: #8a928c;
    font-size: 11px;
}


/* =========================================================
   RESPONSIVE
========================================================= */

@media (max-width: 1100px) {

    .request-grid {
        grid-template-columns: repeat(2, 1fr);
    }

    .action-grid {
        grid-template-columns: repeat(2, 1fr);
    }
}


@media (max-width: 800px) {

    .fund-grid {
        grid-template-columns: 1fr;
    }

    .utilization-details {
        grid-template-columns: 1fr;
    }

    .profile-grid {
        grid-template-columns: 1fr;
    }

    .welcome-box {
        flex-direction: column;
        align-items: flex-start;
    }

    .status-box {
        width: 100%;
    }
}


@media (max-width: 600px) {

    .navbar {
        padding-left: 78px;
    }

    .nav-links {
        display: none;
    }

    .main-content {
        padding: 25px 4%;
    }

    .dashboard-section {
        padding: 18px;
    }

    .request-grid {
        grid-template-columns: 1fr;
    }

    .action-grid {
        grid-template-columns: 1fr;
    }

    .dashboard-title-box h2 {
        font-size: 23px;
    }

    .section-heading {
        padding: 12px 13px;
    }

    .section-heading h3 {
        font-size: 14px;
    }
}

</style>

</head>


<body>


<!-- =========================================================
     MENU BUTTON
========================================================= -->

<button class="menu-btn"
        onclick="toggleMenu()">

    &#9776;

</button>


<!-- =========================================================
     OVERLAY
========================================================= -->

<div class="overlay"
     id="overlay"
     onclick="toggleMenu()">
</div>


<!-- =========================================================
     SIDEBAR
========================================================= -->

<div class="sidebar"
     id="sidebar">

    <h2>
        Sahyog Foundation
    </h2>

    <p>
        NGO Management Portal
    </p>

    <div class="sidebar-divider"></div>


    <div class="sidebar-menu">

        <a href="<%= request.getContextPath() %>/ngo-dashboard.jsp"
           class="active">

            <span class="menu-icon">
                &#9632;
            </span>

            Dashboard

        </a>


        <a href="<%= request.getContextPath() %>/ngo-funding-requests.jsp">

            <span class="menu-icon">
                &#9993;
            </span>

            Funding Requests

        </a>


        <a href="<%= request.getContextPath() %>/ngo-fund-allocation.jsp">

            <span class="menu-icon">
                &#8377;
            </span>

            Fund Allocation

        </a>


        <a href="<%= request.getContextPath() %>/ngo-expenditure.jsp">

            <span class="menu-icon">
                &#9998;
            </span>

            Expenditure

        </a>


        <a href="<%= request.getContextPath() %>/ngo-reports.jsp">

            <span class="menu-icon">
                &#9776;
            </span>

            Reports

        </a>


        <a href="<%= request.getContextPath() %>/ngo-profile.jsp">

            <span class="menu-icon">
                &#9786;
            </span>

            Profile

        </a>


        <a href="<%= request.getContextPath() %>/ngo-account-settings.jsp">

            <span class="menu-icon">
                &#9881;
            </span>

            Account Settings

        </a>

    </div>


    <div class="logout-wrapper">

        <a href=<%= request.getContextPath() %>/LogoutServlet
           class="logout">

            <span class="menu-icon">
                &#10140;
            </span>

            Logout

        </a>

    </div>

</div>


<!-- =========================================================
     NAVBAR
========================================================= -->

<nav class="navbar">

    <div class="brand">

        <div class="brand-icon">
            &#9829;
        </div>

        <div class="brand-text">

            <h1>
                Sahyog
            </h1>

            <p>
                Foundation
            </p>

        </div>

    </div>


    <div class="nav-links">

        <a href="<%= request.getContextPath() %>/index.jsp">
            Home
        </a>

        <a href="<%= request.getContextPath() %>/login.jsp">
            Logout
        </a>

    </div>

</nav>


<!-- =========================================================
     MAIN CONTENT
========================================================= -->

<div class="main-content">


    <!-- =====================================================
         DASHBOARD TITLE
    ===================================================== -->

    <div class="dashboard-title-box">

        <h2>
            NGO Dashboard
        </h2>

        <p>
            Manage your NGO activities, funding and financial records.
        </p>

    </div>


    <!-- =====================================================
         SECTION 1 : WELCOME
    ===================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#9786;
            </div>

            <h3>
                Welcome
            </h3>

        </div>


        <div class="welcome-box">

            <div class="welcome-text">

                <h2>
                    Welcome Back, <%= ngoName %>
                </h2>

                <p>
                    From this dashboard you can manage funding requests,
                    view allocated funds, record expenditure and access
                    your NGO reports.
                </p>

            </div>


            <div class="status-box">

                <span>
                    VERIFICATION STATUS
                </span>

                <strong>
                    <%= verificationStatus %>
                </strong>

            </div>

        </div>

    </section>


    <!-- =====================================================
         SECTION 2 : FUNDING REQUEST OVERVIEW
    ===================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#9993;
            </div>

            <h3>
                Funding Request Overview
            </h3>

        </div>


        <div class="request-grid">


            <div class="request-card">

                <div class="request-icon">
                    &#9993;
                </div>

                <div class="number">
                    <%= totalRequests %>
                </div>

                <div class="label">
                    Total Requests
                </div>

            </div>


            <div class="request-card">

                <div class="request-icon">
                    &#8987;
                </div>

                <div class="number">
                    <%= pendingRequests %>
                </div>

                <div class="label">
                    Pending Requests
                </div>

            </div>


            <div class="request-card">

                <div class="request-icon">
                    &#10003;
                </div>

                <div class="number">
                    <%= approvedRequests %>
                </div>

                <div class="label">
                    Approved Requests
                </div>

            </div>


            <div class="request-card">

                <div class="request-icon">
                    &#10007;
                </div>

                <div class="number">
                    <%= rejectedRequests %>
                </div>

                <div class="label">
                    Rejected Requests
                </div>

            </div>

        </div>

    </section>


    <!-- =====================================================
         SECTION 3 : FUND SUMMARY
    ===================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#8377;
            </div>

            <h3>
                Fund Summary
            </h3>

        </div>


        <div class="fund-grid">


            <div class="fund-card">

                <div class="fund-card-title">
                    TOTAL ALLOCATED FUNDS
                </div>

                <div class="fund-card-amount">

                    Rs.
                    <%= String.format("%.2f", totalAllocated) %>

                </div>

                <div class="fund-card-description">
                    Total amount allocated to this NGO.
                </div>

            </div>


            <div class="fund-card">

                <div class="fund-card-title">
                    TOTAL EXPENDITURE
                </div>

                <div class="fund-card-amount">

                    Rs.
                    <%= String.format("%.2f", totalExpenditure) %>

                </div>

                <div class="fund-card-description">
                    Total expenditure recorded for this NGO.
                </div>

            </div>


            <div class="fund-card">

                <div class="fund-card-title">
                    REMAINING FUNDS
                </div>

                <div class="fund-card-amount">

                    Rs.
                    <%= String.format("%.2f", remainingFunds) %>

                </div>

                <div class="fund-card-description">
                    Allocated funds remaining after expenditure.
                </div>

            </div>

        </div>

    </section>


    <!-- =====================================================
         SECTION 4 : FUND UTILIZATION
    ===================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#9733;
            </div>

            <h3>
                Fund Utilization
            </h3>

        </div>


        <div class="utilization-top">

            <span>
                Expenditure against allocated funds
            </span>

            <span class="utilization-percent">
                <%= String.format("%.1f", utilization) %>%
            </span>

        </div>


        <div class="progress-bar">

            <div class="progress-fill">
            </div>

        </div>


        <div class="utilization-details">


            <div class="utilization-detail">

                <span>
                    Allocated
                </span>

                <strong>

                    Rs.
                    <%= String.format("%.2f", totalAllocated) %>

                </strong>

            </div>


            <div class="utilization-detail">

                <span>
                    Utilized
                </span>

                <strong>

                    Rs.
                    <%= String.format("%.2f", totalExpenditure) %>

                </strong>

            </div>


            <div class="utilization-detail">

                <span>
                    Remaining
                </span>

                <strong>

                    Rs.
                    <%= String.format("%.2f", remainingFunds) %>

                </strong>

            </div>

        </div>

    </section>


    <!-- =====================================================
         SECTION 5 : RECENT FUNDING REQUESTS
    ===================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#128196;
            </div>

            <h3>
                Recent Funding Requests
            </h3>

        </div>


        <%

        Connection requestCon = null;
        PreparedStatement requestPs = null;
        ResultSet requestRs = null;

        boolean hasRequests = false;


        try {

            requestCon =
                DBConnection.getConnection();


            if (requestCon != null && ngoId > 0) {


                String recentSql =
                    "SELECT request_id, purpose, amount, status, request_date "
                    + "FROM ngo_funding_requests "
                    + "WHERE ngo_id = ? "
                    + "ORDER BY request_id DESC "
                    + "LIMIT 5";


                requestPs =
                    requestCon.prepareStatement(recentSql);


                requestPs.setInt(1, ngoId);


                requestRs =
                    requestPs.executeQuery();


                while (requestRs.next()) {

                    hasRequests = true;


                    String purpose =
                        requestRs.getString("purpose");


                    String status =
                        requestRs.getString("status");


                    double amount =
                        requestRs.getDouble("amount");


                    String requestDate =
                        requestRs.getString("request_date");

        %>


        <div class="recent-request">


            <div class="request-info">

                <h4>

                    <%

                    if (purpose != null
                            && !purpose.trim().isEmpty()) {

                    %>

                        <%= purpose %>

                    <%

                    } else {

                    %>

                        Funding Request

                    <%

                    }

                    %>

                </h4>


                <p>

                    Amount:
                    Rs.
                    <%= String.format("%.2f", amount) %>

                    &nbsp;&nbsp;|&nbsp;&nbsp;

                    Date:
                    <%= requestDate %>

                </p>

            </div>


            <div class="request-status">

                <%

                if (status != null
                        && !status.trim().isEmpty()) {

                %>

                    <%= status.toUpperCase() %>

                <%

                } else {

                %>

                    PENDING

                <%

                }

                %>

            </div>

        </div>


        <%

                }

            }

        } catch (Exception e) {

            e.printStackTrace();

        } finally {


            try {

                if (requestRs != null)
                    requestRs.close();

            } catch (Exception e) {
            }


            try {

                if (requestPs != null)
                    requestPs.close();

            } catch (Exception e) {
            }


            try {

                if (requestCon != null)
                    requestCon.close();

            } catch (Exception e) {
            }

        }


        if (!hasRequests) {

        %>


        <div class="empty-state">

            <div class="empty-icon">
                &#9993;
            </div>

            No funding requests found.

        </div>


        <%

        }

        %>


        <a class="view-all"
           href="<%= request.getContextPath() %>/ngo-funding-requests.jsp">

            View All Funding Requests &rarr;

        </a>


    </section>


    <!-- =====================================================
         SECTION 6 : NGO PROFILE
    ===================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#9786;
            </div>

            <h3>
                NGO Profile
            </h3>

        </div>


        <div class="profile-grid">


            <div class="profile-item">

                <label>
                    NGO Name
                </label>

                <strong>
                    <%= ngoName %>
                </strong>

            </div>


            <div class="profile-item">

                <label>
                    Email
                </label>

                <strong>
                    <%= ngoEmail %>
                </strong>

            </div>


            <div class="profile-item">

                <label>
                    NGO ID
                </label>

                <strong>
                    <%= ngoId %>
                </strong>

            </div>


            <div class="profile-item">

                <label>
                    Verification Status
                </label>

                <strong>
                    <%= verificationStatus %>
                </strong>

            </div>

        </div>

    </section>


    <!-- =====================================================
         SECTION 7 : QUICK ACTIONS
         LAST
    ===================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#9881;
            </div>

            <h3>
                Quick Actions
            </h3>

        </div>


        <div class="action-grid">


            <a class="action-card"
               href="<%= request.getContextPath() %>/ngo-funding-requests.jsp">

                <div class="action-card-icon">
                    &#9993;
                </div>

                <strong>
                    Funding Requests
                </strong>

                <span>
                    Submit and manage requests
                </span>

            </a>


            <a class="action-card"
               href="<%= request.getContextPath() %>/ngo-fund-allocation.jsp">

                <div class="action-card-icon">
                    &#8377;
                </div>

                <strong>
                    Fund Allocation
                </strong>

                <span>
                    View allocated funds
                </span>

            </a>


            <a class="action-card"
               href="<%= request.getContextPath() %>/ngo-expenditure.jsp">

                <div class="action-card-icon">
                    &#9998;
                </div>

                <strong>
                    Expenditure
                </strong>

                <span>
                    Manage expenditure records
                </span>

            </a>


            <a class="action-card"
               href="<%= request.getContextPath() %>/ngo-reports.jsp">

                <div class="action-card-icon">
                    &#9776;
                </div>

                <strong>
                    Reports
                </strong>

                <span>
                    View NGO financial reports
                </span>

            </a>

        </div>

    </section>


</div>


<!-- =========================================================
     FOOTER
========================================================= -->

<div class="footer">

     © 2026 Sahyog Foundation. All Rights Reserved. |
     Together, We Create Change.

</div>


<!-- =========================================================
     JAVASCRIPT
========================================================= -->

<script>

function toggleMenu() {

    var sidebar =
        document.getElementById("sidebar");

    var overlay =
        document.getElementById("overlay");

    sidebar.classList.toggle("active");

    overlay.classList.toggle("active");

}

</script>


</body>

</html>
