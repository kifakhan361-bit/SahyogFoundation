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
Integer userIdObj = (Integer) session.getAttribute("userId");

if (userRole == null
        || !"NGO".equalsIgnoreCase(userRole)
        || userIdObj == null) {

    response.sendRedirect(
        request.getContextPath() + "/ngo-login.jsp"
    );

    return;
}

int userId = userIdObj;


/* =========================================================
   VARIABLES
========================================================= */

int ngoId = 0;
String ngoName = "";

int totalRequests = 0;
int pendingRequests = 0;
int approvedRequests = 0;
int rejectedRequests = 0;


/* =========================================================
   GET NGO DETAILS + REQUEST COUNTS
========================================================= */

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {

    con = DBConnection.getConnection();

    if (con != null) {

        /* NGO DETAILS */

        String ngoSql =
            "SELECT ngo_id, ngo_name " +
            "FROM ngos " +
            "WHERE user_id = ?";

        ps = con.prepareStatement(ngoSql);
        ps.setInt(1, userId);

        rs = ps.executeQuery();

        if (rs.next()) {

            ngoId = rs.getInt("ngo_id");
            ngoName = rs.getString("ngo_name");

        }

        rs.close();
        ps.close();


        /* REQUEST COUNTS */

        if (ngoId > 0) {

            String countSql =
                "SELECT " +
                "COUNT(*) AS total_requests, " +

                "COALESCE(SUM(CASE " +
                "WHEN UPPER(status) = 'PENDING' THEN 1 " +
                "ELSE 0 END),0) AS pending_requests, " +

                "COALESCE(SUM(CASE " +
                "WHEN UPPER(status) = 'APPROVED' THEN 1 " +
                "ELSE 0 END),0) AS approved_requests, " +

                "COALESCE(SUM(CASE " +
                "WHEN UPPER(status) = 'REJECTED' THEN 1 " +
                "ELSE 0 END),0) AS rejected_requests " +

                "FROM ngo_funding_requests " +
                "WHERE ngo_id = ?";

            ps = con.prepareStatement(countSql);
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

%>


<!DOCTYPE html>

<html lang="en">

<head>

    <meta charset="ISO-8859-1">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Funding Requests | Sahyog Foundation</title>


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


        /* =========================================================
           BODY
        ========================================================= */

        body {
            background: #f4f7f4;
            color: #26352a;
            min-height: 100vh;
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

            box-shadow:
                0 2px 10px rgba(0,0,0,0.05);
        }


        /* =========================================================
           BRAND
        ========================================================= */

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


        /* =========================================================
           NAVIGATION
        ========================================================= */

        .nav-links {
            display: flex;
            gap: 28px;
        }

        .nav-links a {
            text-decoration: none;
            color: #355e3b;
            font-size: 14px;
            font-weight: 600;
            transition: 0.2s;
        }

        .nav-links a:hover {
            color: #5f8d6e;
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
            color: #ffffff;

            font-size: 23px;

            cursor: pointer;

            z-index: 1001;

            box-shadow:
                0 4px 12px rgba(0,0,0,0.15);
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

            background:
                linear-gradient(
                    180deg,
                    #355e3b 0%,
                    #294d31 55%,
                    #203e27 100%
                );

            padding: 85px 22px 22px;

            z-index: 1000;

            transition: 0.3s;

            box-shadow:
                5px 0 20px rgba(0,0,0,0.18);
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

        .logout:hover {
            background: rgba(255,255,255,0.17);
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
           PAGE TITLE
        ========================================================= */

        .dashboard-title-box {
            background:
                linear-gradient(
                    135deg,
                    #355e3b,
                    #477a4f
                );

            color: #ffffff;

            border-radius: 16px;

            padding: 28px 30px;

            margin-bottom: 24px;

            box-shadow:
                0 5px 18px rgba(53,94,59,0.18);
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
           DASHBOARD SECTION
        ========================================================= */

        .dashboard-section {
            background: #ffffff;

            border: 1px solid #000000;

            border-radius: 16px;

            padding: 25px;

            margin-bottom: 24px;

            box-shadow:
                0 3px 14px rgba(0,0,0,0.045);
        }


        /* =========================================================
           SECTION HEADING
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

            box-shadow:
                0 2px 7px rgba(53,94,59,0.08);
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
           REQUEST SUMMARY
        ========================================================= */

        .request-grid {
            display: grid;

            grid-template-columns:
                repeat(4, 1fr);

            gap: 15px;
        }

        .request-card {
            padding: 20px;

            border: 1px solid #d9e1da;

            border-radius: 12px;

            background: #fafcfb;

            min-height: 145px;

            transition: 0.2s;
        }

        .request-card:hover {
            transform: translateY(-2px);

            border-color: #9eb5a0;

            box-shadow:
                0 5px 15px rgba(53,94,59,0.08);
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

        .request-number {
            font-size: 26px;

            font-weight: bold;

            color: #26352a;

            margin-bottom: 5px;
        }

        .request-label {
            color: #7b847d;

            font-size: 11px;

            font-weight: 600;
        }


        /* =========================================================
           NEW REQUEST FORM
        ========================================================= */

        .form-grid {
            display: grid;

            grid-template-columns:
                1fr 1fr;

            gap: 20px;
        }

        .form-group {
            display: flex;

            flex-direction: column;
        }

        .form-group.full-width {
            grid-column: 1 / -1;
        }

        .form-group label {
            color: #334037;

            font-size: 12px;

            font-weight: 700;

            margin-bottom: 8px;
        }

        .form-group input,
        .form-group textarea,
        .form-group select {

            width: 100%;

            padding: 12px 13px;

            border: 1px solid #cfd8d1;

            border-radius: 9px;

            background: #ffffff;

            color: #26352a;

            font-size: 12px;

            outline: none;

            transition: 0.2s;
        }

        .form-group input:focus,
        .form-group textarea:focus,
        .form-group select:focus {

            border-color: #355e3b;

            box-shadow:
                0 0 0 3px rgba(53,94,59,0.08);
        }

        .form-group textarea {

            min-height: 120px;

            resize: vertical;
        }

        .form-note {

            color: #8a928c;

            font-size: 10px;

            margin-top: 6px;
        }

        .submit-row {

            margin-top: 22px;

            display: flex;

            justify-content: flex-end;
        }

        .submit-btn {

            border: none;

            border-radius: 9px;

            padding: 12px 22px;

            background: #355e3b;

            color: #ffffff;

            font-size: 12px;

            font-weight: 700;

            cursor: pointer;

            transition: 0.2s;
        }

        .submit-btn:hover {

            background: #294d31;

            transform: translateY(-1px);
        }


        /* =========================================================
           REQUEST TABLE
        ========================================================= */

        .table-wrapper {

            width: 100%;

            overflow-x: auto;
        }

        .request-table {

            width: 100%;

            border-collapse: collapse;

            min-width: 750px;
        }

        .request-table th {

            background: #355e3b;

            color: #ffffff;

            text-align: left;

            padding: 13px 14px;

            font-size: 11px;

            font-weight: 700;
        }

        .request-table th:first-child {

            border-radius: 8px 0 0 0;
        }

        .request-table th:last-child {

            border-radius: 0 8px 0 0;
        }

        .request-table td {

            padding: 14px;

            border-bottom: 1px solid #e8ece9;

            color: #47534a;

            font-size: 11px;
        }

        .request-table tbody tr:hover td {

            background: #f8faf8;
        }

        .request-table td:first-child {

            color: #355e3b;

            font-weight: 700;
        }


        /* =========================================================
           STATUS BADGES
        ========================================================= */

        .status-badge {

            display: inline-block;

            padding: 6px 11px;

            border-radius: 20px;

            font-size: 9px;

            font-weight: bold;

            text-transform: uppercase;

            letter-spacing: 0.3px;
        }

        .status-pending {

            background: #fff6d8;

            color: #806b00;
        }

        .status-approved {

            background: #e5f3e7;

            color: #2e6a38;
        }

        .status-rejected {

            background: #f9e5e5;

            color: #9a3a3a;
        }

        .status-other {

            background: #edf0ed;

            color: #56605a;
        }


        /* =========================================================
           EMPTY STATE
        ========================================================= */

        .empty-state {

            text-align: center;

            padding: 35px 10px;

            color: #8a928c;

            font-size: 12px;
        }

        .empty-icon {

            width: 48px;
            height: 48px;

            margin: 0 auto 11px;

            border-radius: 50%;

            background: #edf4ee;

            color: #355e3b;

            display: flex;

            align-items: center;
            justify-content: center;

            font-size: 18px;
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

        @media (max-width: 1000px) {

            .request-grid {

                grid-template-columns:
                    repeat(2, 1fr);
            }
        }


        @media (max-width: 750px) {

            .form-grid {

                grid-template-columns: 1fr;
            }

            .form-group.full-width {

                grid-column: auto;
            }

            .nav-links {

                display: none;
            }

            .navbar {

                padding-left: 78px;
            }

            .main-content {

                padding-left: 4%;

                padding-right: 4%;
            }
        }


        @media (max-width: 600px) {

            .request-grid {

                grid-template-columns: 1fr;
            }

            .dashboard-section {

                padding: 18px;
            }

            .dashboard-title-box {

                padding: 24px;
            }

            .dashboard-title-box h2 {

                font-size: 23px;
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

        <a href="<%= request.getContextPath() %>/ngo-dashboard.jsp">

            <span class="menu-icon">
                &#9632;
            </span>

            Dashboard

        </a>


        <a href="<%= request.getContextPath() %>/ngo-funding-requests.jsp"
           class="active">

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

        <a href="<%= request.getContextPath() %>/ngo-login.jsp"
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

</nav>


<!-- =========================================================
     MAIN CONTENT
========================================================= -->

<div class="main-content">


    <!-- =====================================================
         PAGE TITLE
    ====================================================== -->

    <div class="dashboard-title-box">

        <h2>
            Funding Requests
        </h2>

        <p>
            Submit new funding requests and track the status
            of requests submitted by your NGO.
        </p>

    </div>


    <!-- =====================================================
         SECTION 1 : REQUEST OVERVIEW
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#9993;
            </div>

            <h3>
                Request Overview
            </h3>

        </div>


        <div class="request-grid">


            <!-- TOTAL -->

            <div class="request-card">

                <div class="request-icon">
                    &#9993;
                </div>

                <div class="request-number">
                    <%= totalRequests %>
                </div>

                <div class="request-label">
                    Total Requests
                </div>

            </div>


            <!-- PENDING -->

            <div class="request-card">

                <div class="request-icon">
                    &#8987;
                </div>

                <div class="request-number">
                    <%= pendingRequests %>
                </div>

                <div class="request-label">
                    Pending Requests
                </div>

            </div>


            <!-- APPROVED -->

            <div class="request-card">

                <div class="request-icon">
                    &#10003;
                </div>

                <div class="request-number">
                    <%= approvedRequests %>
                </div>

                <div class="request-label">
                    Approved Requests
                </div>

            </div>


            <!-- REJECTED -->

            <div class="request-card">

                <div class="request-icon">
                    &#10007;
                </div>

                <div class="request-number">
                    <%= rejectedRequests %>
                </div>

                <div class="request-label">
                    Rejected Requests
                </div>

            </div>

        </div>

    </section>


    <!-- =====================================================
         SECTION 2 : NEW FUNDING REQUEST
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#43;
            </div>

            <h3>
                Submit New Funding Request
            </h3>

        </div>


        <form action="<%= request.getContextPath() %>/NGOFundingRequestServlet"
              method="post">


            <input type="hidden"
                   name="ngoId"
                   value="<%= ngoId %>">


            <div class="form-grid">


                <!-- PURPOSE -->

                <div class="form-group">

                    <label>
                        Funding Purpose *
                    </label>

                    <input type="text"
                           name="purpose"
                           placeholder="Enter purpose of funding"
                           maxlength="150"
                           required>

                    <span class="form-note">
                        Example: Education, Healthcare, Food Distribution
                    </span>

                </div>


                <!-- AMOUNT -->

                <div class="form-group">

                    <label>
                        Requested Amount (Rs.) *
                    </label>

                    <input type="number"
                           name="amount"
                           min="1"
                           step="0.01"
                           placeholder="Enter required amount"
                           required>

                </div>


                <!-- DESCRIPTION -->

                <div class="form-group full-width">

                    <label>
                        Request Description *
                    </label>

                    <textarea name="description"
                              placeholder="Explain why the funding is required and how it will be used."
                              maxlength="1000"
                              required></textarea>

                    <span class="form-note">
                        Provide clear details about the requirement and proposed use of funds.
                    </span>

                </div>

            </div>


            <div class="submit-row">

                <button type="submit"
                        class="submit-btn">

                    Submit Funding Request

                </button>

            </div>

        </form>

    </section>


    <!-- =====================================================
         SECTION 3 : REQUEST HISTORY
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#128196;
            </div>

            <h3>
                Funding Request History
            </h3>

        </div>


        <div class="table-wrapper">

            <table class="request-table">

                <thead>

                    <tr>

                        <th>
                            Request ID
                        </th>

                        <th>
                            Purpose
                        </th>

                        <th>
                            Amount
                        </th>

                        <th>
                            Request Date
                        </th>

                        <th>
                            Status
                        </th>

                    </tr>

                </thead>


                <tbody>

                <%

                Connection historyCon = null;
                PreparedStatement historyPs = null;
                ResultSet historyRs = null;

                boolean hasHistory = false;


                try {

                    historyCon =
                        DBConnection.getConnection();


                    if (historyCon != null && ngoId > 0) {


                        /*
                         * ACTUAL DATABASE COLUMNS
                         *
                         * request_id
                         * ngo_id
                         * cause_title
                         * cause_description
                         * requested_amount
                         * request_date
                         * status
                         * admin_remark
                         * reviewed_date
                         */

                        String historySql =

                            "SELECT request_id, " +
                            "cause_title, " +
                            "requested_amount, " +
                            "request_date, " +
                            "status " +

                            "FROM ngo_funding_requests " +

                            "WHERE ngo_id = ? " +

                            "ORDER BY request_id DESC";


                        historyPs =
                            historyCon.prepareStatement(
                                historySql
                            );


                        historyPs.setInt(1, ngoId);


                        historyRs =
                            historyPs.executeQuery();


                        while (historyRs.next()) {

                            hasHistory = true;


                            int requestId =
                                historyRs.getInt(
                                    "request_id"
                                );


                            String purpose =
                                historyRs.getString(
                                    "cause_title"
                                );


                            double amount =
                                historyRs.getDouble(
                                    "requested_amount"
                                );


                            String status =
                                historyRs.getString(
                                    "status"
                                );


                            String requestDate =
                                historyRs.getString(
                                    "request_date"
                                );


                            String statusClass =
                                "status-other";


                            if (status != null) {

                                if (status.equalsIgnoreCase(
                                    "PENDING")) {

                                    statusClass =
                                        "status-pending";

                                } else if (
                                    status.equalsIgnoreCase(
                                        "APPROVED")) {

                                    statusClass =
                                        "status-approved";

                                } else if (
                                    status.equalsIgnoreCase(
                                        "REJECTED")) {

                                    statusClass =
                                        "status-rejected";
                                }

                            }

                %>


                    <tr>

                        <td>

                            #<%= requestId %>

                        </td>


                        <td>

                            <%= purpose != null
                                ? purpose
                                : "Funding Request" %>

                        </td>


                        <td>

                            Rs.

                            <%= String.format(
                                "%.2f",
                                amount
                            ) %>

                        </td>


                        <td>

                            <%= requestDate != null
                                ? requestDate
                                : "-" %>

                        </td>


                        <td>

                            <span class="status-badge <%= statusClass %>">

                                <%= status != null
                                    ? status.toUpperCase()
                                    : "PENDING" %>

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

                        if (historyRs != null)
                            historyRs.close();

                    } catch (Exception e) {
                    }


                    try {

                        if (historyPs != null)
                            historyPs.close();

                    } catch (Exception e) {
                    }


                    try {

                        if (historyCon != null)
                            historyCon.close();

                    } catch (Exception e) {
                    }

                }


                if (!hasHistory) {

                %>


                    <tr>

                        <td colspan="5">

                            <div class="empty-state">

                                <div class="empty-icon">
                                    &#9993;
                                </div>

                                No funding requests found.

                            </div>

                        </td>

                    </tr>


                <%

                }

                %>


                </tbody>

            </table>

        </div>

    </section>


</div>


<!-- =========================================================
     FOOTER
========================================================= -->

<div class="footer">

    © 2026 Sahyog Foundation. All Rights Reserved.
    | Together, We Create Change.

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