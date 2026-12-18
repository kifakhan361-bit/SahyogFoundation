<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
double totalFunds = 0;
double allocatedFunds = 0;
double availableFunds = 0;
int allocationCount = 0;

/* =====================================================
   REAL DATABASE SUMMARY
   ===================================================== */

try {

    Connection con = DBConnection.getConnection();

    if (con != null) {

        /* Total real donations */
        PreparedStatement ps1 = con.prepareStatement(
            "SELECT COALESCE(SUM(amount), 0) FROM donations"
        );

        ResultSet rs1 = ps1.executeQuery();

        if (rs1.next()) {
            totalFunds = rs1.getDouble(1);
        }

        rs1.close();
        ps1.close();


        /* Total real NGO allocations */
        PreparedStatement ps2 = con.prepareStatement(
            "SELECT COALESCE(SUM(allocated_amount), 0) " +
            "FROM ngo_fund_allocations"
        );

        ResultSet rs2 = ps2.executeQuery();

        if (rs2.next()) {
            allocatedFunds = rs2.getDouble(1);
        }

        rs2.close();
        ps2.close();


        /* Total real allocation records */
        PreparedStatement ps3 = con.prepareStatement(
            "SELECT COUNT(*) " +
            "FROM ngo_fund_allocations"
        );

        ResultSet rs3 = ps3.executeQuery();

        if (rs3.next()) {
            allocationCount = rs3.getInt(1);
        }

        rs3.close();
        ps3.close();

        con.close();
    }

} catch (Exception e) {
    e.printStackTrace();
}

availableFunds = totalFunds - allocatedFunds;

if (availableFunds < 0) {
    availableFunds = 0;
}
%>

<!DOCTYPE html>

<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Sahyog Foundation | Fund Allocation</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: "Segoe UI", Arial, sans-serif;
    color: #26352B;
    background: linear-gradient(
        120deg,
        #F4F8F3 0%,
        #FAF6EC 100%
    );
    min-height: 100vh;
}

.hamburger {
    position: fixed;
    top: 20px;
    left: 20px;
    width: 46px;
    height: 46px;
    border: none;
    border-radius: 10px;
    background: #355E3B;
    cursor: pointer;
    z-index: 3000;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 5px;
    box-shadow:
        0 6px 18px rgba(53, 94, 59, 0.20);
}

.hamburger span {
    width: 19px;
    height: 2.5px;
    background: #FFFFFF;
    border-radius: 5px;
}

.sidebar {
    position: fixed;
    top: 0;
    left: -280px;
    width: 280px;
    height: 100vh;
    background: linear-gradient(
        180deg,
        #355E3B 0%,
        #4E765A 100%
    );
    z-index: 2500;
    padding: 85px 22px 22px;
    transition: left 0.3s ease;
    box-shadow:
        8px 0 25px rgba(25, 55, 32, 0.18);
    display: flex;
    flex-direction: column;
}

.sidebar.active {
    left: 0;
}

.sidebar-header h2 {
    color: #FFFFFF;
    font-size: 23px;
    line-height: 1.2;
    font-weight: 800;
}

.sidebar-header p {
    color: #DDE9DF;
    font-size: 13px;
    margin-top: 4px;
    font-weight: 500;
}

.sidebar-divider {
    height: 2px;
    background: rgba(255,255,255,0.55);
    border-radius: 5px;
    margin: 13px 0 14px;
}

.sidebar-menu {
    flex: 1;
    overflow-y: auto;
    padding-right: 2px;
}

.sidebar-menu::-webkit-scrollbar {
    width: 4px;
}

.sidebar-menu::-webkit-scrollbar-track {
    background: rgba(255,255,255,0.06);
    border-radius: 10px;
}

.sidebar-menu::-webkit-scrollbar-thumb {
    background: rgba(255,255,255,0.35);
    border-radius: 10px;
}

.sidebar-link {
    display: flex;
    align-items: center;
    gap: 13px;
    padding: 13px 15px;
    margin-bottom: 3px;
    border-radius: 8px;
    color: #FFFFFF;
    text-decoration: none;
    font-size: 14px;
    font-weight: 600;
    transition: all 0.2s ease;
}

.sidebar-link:hover {
    background: rgba(255,255,255,0.10);
}

.sidebar-link.active {
    background: #E9F1E9;
    color: #355E3B;
}

.side-icon {
    width: 21px;
    height: 21px;
    flex-shrink: 0;
    position: relative;
    display: flex;
    align-items: center;
    justify-content: center;
}

.dashboard-icon {
    border: 2px solid currentColor;
    border-radius: 5px;
}

.dashboard-icon::before {
    content: "";
    width: 5px;
    height: 5px;
    border: 2px solid currentColor;
    border-radius: 2px;
}

.users-icon {
    border: 2px solid currentColor;
    border-radius: 50%;
}

.users-icon::before {
    content: "";
    width: 5px;
    height: 5px;
    border: 2px solid currentColor;
    border-radius: 50%;
    position: absolute;
    top: 2px;
}

.users-icon::after {
    content: "";
    width: 9px;
    height: 5px;
    border: 2px solid currentColor;
    border-radius: 8px 8px 0 0;
    position: absolute;
    bottom: 1px;
}

.verification-icon {
    border: 2px solid currentColor;
    border-radius: 50%;
}

.verification-icon::before {
    content: "";
    width: 7px;
    height: 4px;
    border-left: 2px solid currentColor;
    border-bottom: 2px solid currentColor;
    transform: rotate(-45deg);
    margin-top: -2px;
}

.cause-icon {
    border: 2px solid currentColor;
    border-radius: 5px;
}

.cause-icon::before {
    content: "";
    width: 9px;
    height: 2px;
    background: currentColor;
    position: absolute;
}

.cause-icon::after {
    content: "";
    width: 2px;
    height: 9px;
    background: currentColor;
    position: absolute;
}

.donation-icon {
    border: 2px solid currentColor;
    border-radius: 50%;
}

.donation-icon::before {
    content: "";
    width: 10px;
    height: 5px;
    border: 2px solid currentColor;
    border-radius: 50%;
    position: absolute;
    top: 3px;
}

.donation-icon::after {
    content: "";
    width: 6px;
    height: 4px;
    border-bottom: 2px solid currentColor;
    position: absolute;
    bottom: 1px;
}

.wallet-icon {
    border: 2px solid currentColor;
    border-radius: 4px;
}

.wallet-icon::before {
    content: "";
    width: 8px;
    height: 5px;
    border: 2px solid currentColor;
    border-radius: 2px;
    position: absolute;
    right: -2px;
    top: 7px;
}

.wallet-icon::after {
    content: "";
    width: 3px;
    height: 3px;
    background: currentColor;
    border-radius: 50%;
    position: absolute;
    right: 1px;
    top: 8px;
}

.expenditure-icon {
    border: 2px solid currentColor;
    border-radius: 3px;
}

.expenditure-icon::before {
    content: "";
    width: 8px;
    height: 2px;
    background: currentColor;
    position: absolute;
    top: 5px;
}

.expenditure-icon::after {
    content: "";
    width: 8px;
    height: 2px;
    background: currentColor;
    position: absolute;
    top: 11px;
}

.report-icon {
    border: 2px solid currentColor;
    border-radius: 4px;
    align-items: flex-end;
    padding-bottom: 3px;
    gap: 2px;
}

.report-icon::before {
    content: "";
    width: 3px;
    height: 6px;
    background: currentColor;
    box-shadow:
        5px -3px 0 currentColor,
        10px -7px 0 currentColor;
}

.activity-icon {
    position: relative;
}

.activity-icon::before {
    content: "";
    width: 13px;
    height: 7px;
    border-bottom: 1.5px solid currentColor;
    position: absolute;
    transform: skewY(-25deg);
}

.activity-icon::after {
    content: "";
    width: 5px;
    height: 5px;
    border-radius: 50%;
    background: currentColor;
}

.logout-icon::before {
    content: "";
    width: 9px;
    height: 13px;
    border: 2px solid currentColor;
    border-right: none;
    border-radius: 4px 0 0 4px;
    position: absolute;
    left: 2px;
}

.logout-icon::after {
    content: "";
    width: 10px;
    height: 2px;
    background: currentColor;
    position: absolute;
    right: 1px;
}

.sidebar-bottom {
    border-top: 2px solid rgba(255,255,255,0.42);
    padding-top: 12px;
    margin-top: 10px;
}

.overlay {
    position: fixed;
    inset: 0;
    background: rgba(25,40,28,0.38);
    z-index: 2000;
    display: none;
}

.overlay.active {
    display: block;
}

.navbar {
    width: 100%;
    min-height: 98px;
    background: rgba(255,255,255,0.88);
    border-bottom: 1px solid #DCE6DA;
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 16px 6%;
    position: sticky;
    top: 0;
    z-index: 1000;
    backdrop-filter: blur(10px);
}

.logo {
    display: flex;
    align-items: center;
    gap: 12px;
}

.logo-icon {
    width: 60px;
    height: 60px;
    border-radius: 50%;
    background: #E8F2EA;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #355E3B;
    font-size: 28px;
}

.logo-text h2 {
    color: #355E3B;
    font-size: 29px;
    line-height: 1;
}

.logo-text span {
    display: block;
    font-size: 15px;
    color: #5F8D6E;
    font-weight: 600;
    margin-top: 5px;
}

.nav-links {
    display: flex;
    align-items: center;
}

.logout {
    color: #355E3B;
    text-decoration: none;
    font-size: 14px;
    font-weight: 700;
}

.main {
    width: 86%;
    max-width: 1400px;
    margin: 0 auto;
    padding: 38px 0 55px;
}

.page-header {
    background: linear-gradient(
        135deg,
        #355E3B 0%,
        #4E765A 100%
    );
    border-radius: 16px;
    padding: 30px 34px 27px;
    margin: 15px 0 23px;
    color: #FFFFFF;
    box-shadow:
        0 8px 24px rgba(53, 94, 59, 0.16);
    position: relative;
    overflow: hidden;
}

.page-header::before {
    content: none;
}

.page-header h1 {
    color: #FFFFFF;
    font-size: 36px;
    font-weight: 800;
    line-height: 1.2;
    margin-bottom: 8px;
}

.page-header p {
    color: #E5EFE7;
    font-size: 16px;
    line-height: 1.6;
    max-width: 900px;
}

.page-header-line {
    height: 3px;
    background: rgba(255,255,255,0.75);
    border-radius: 5px;
    margin-top: 15px;
    width: 100%;
}

.error-box {
    margin-bottom: 22px;
    padding: 14px 17px;
    border-radius: 10px;
    background: #F8ECE9;
    border: 1px solid #E8CBC4;
    color: #7A4036;
    font-size: 13px;
}

.summary-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 18px;
    margin-bottom: 25px;
}

.summary-card {
    background: rgba(255,255,255,0.82);
    border: 1px solid #DDE5D8;
    border-radius: 16px;
    padding: 23px;
    box-shadow:
        0 6px 20px rgba(53,94,59,0.05);
}

.summary-card:nth-child(1) {
    background: #F0F5ED;
}

.summary-card:nth-child(2) {
    background: #F5F1E7;
}

.summary-card:nth-child(3) {
    background: #EAF2EB;
}

.summary-card:nth-child(4) {
    background: #F4F1EA;
}

.summary-label {
    color: #59675E;
    font-size: 13px;
    font-weight: 700;
    margin-bottom: 10px;
}

.summary-value {
    color: #355E3B;
    font-size: 27px;
    font-weight: 800;
}

.summary-note {
    color: #718078;
    font-size: 11px;
    margin-top: 7px;
}

.section-box {
    background: rgba(255,255,255,0.80);
    border: 1px solid rgba(95,141,110,0.25);
    border-radius: 18px;
    padding: 27px;
    margin-bottom: 24px;
    box-shadow:
        0 7px 22px rgba(53,94,59,0.04);
}

.section-heading {
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    gap: 4px;
    margin-bottom: 22px;
    padding-left: 15px;
    border-left: 5px solid #5F8D6E;
}

.section-heading h2 {
    color: #355E3B;
    font-size: 22px;
    font-weight: 800;
}

.section-heading p {
    color: #4F5F54;
    font-size: 14px;
    line-height: 1.6;
}

.table-wrap {
    overflow-x: auto;
    border: 1px solid #DCE5D9;
    border-radius: 12px;
}

table {
    width: 100%;
    border-collapse: collapse;
    min-width: 950px;
}

th {
    background: #355E3B;
    color: #FFFFFF;
    padding: 14px;
    text-align: left;
    font-size: 12px;
    white-space: nowrap;
}

td {
    padding: 14px;
    border-bottom: 1px solid #E6ECE3;
    color: #46534A;
    font-size: 13px;
    vertical-align: middle;
}

tbody tr:nth-child(even) {
    background: #F7F9F4;
}

tbody tr:hover {
    background: #EEF5EB;
}

tbody tr:last-child td {
    border-bottom: none;
}

.request-id {
    color: #355E3B;
    font-weight: 800;
}

.ngo-name,
.cause-name {
    color: #34463A;
    font-weight: 700;
}

.amount {
    color: #355E3B;
    font-weight: 800;
    white-space: nowrap;
}

.empty-row {
    text-align: center;
    padding: 35px !important;
    color: #77827A !important;
}

.status-approved,
.status-allocated {
    display: inline-block;
    padding: 6px 11px;
    border-radius: 20px;
    background: #E4F0E5;
    color: #355E3B;
    font-size: 11px;
    font-weight: 800;
}

.form-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 18px;
}

.form-group {
    margin-bottom: 5px;
}

.full {
    grid-column: 1 / -1;
}

label {
    display: block;
    color: #34463A;
    font-size: 13px;
    font-weight: 700;
    margin-bottom: 7px;
}

input,
select,
textarea {
    width: 100%;
    border: 1px solid #C8D8C7;
    border-radius: 9px;
    padding: 11px 12px;
    font-family:
        "Segoe UI",
        Arial,
        sans-serif;
    font-size: 13px;
    color: #26352B;
    background: #FFFFFF;
    outline: none;
}

input:focus,
select:focus,
textarea:focus {
    border-color: #5F8D6E;
    box-shadow:
        0 0 0 3px rgba(95,141,110,0.10);
}

textarea {
    min-height: 95px;
    resize: vertical;
}

.help {
    color: #718078;
    font-size: 11px;
    margin-top: 6px;
    line-height: 1.5;
}

.request-details {
    display: none;
    margin-top: 18px;
    background: #F3F7F1;
    border: 1px solid #DCE7DA;
    border-radius: 10px;
    padding: 16px;
}

.request-details.active {
    display: block;
}

.detail-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 15px;
}

.detail-item {
    background: #FFFFFF;
    border: 1px solid #E0E9DD;
    border-radius: 9px;
    padding: 12px;
}

.detail-label {
    display: block;
    color: #718078;
    font-size: 11px;
    margin-bottom: 5px;
}

.detail-value {
    color: #355E3B;
    font-size: 15px;
    font-weight: 800;
}

.allocation-info {
    margin-top: 20px;
    padding: 16px 18px;
    border-radius: 10px;
    background: #EDF4EA;
    border: 1px solid #D5E5D5;
    color: #46534A;
    font-size: 13px;
    line-height: 1.6;
}

.allocation-info strong {
    color: #355E3B;
}

.allocate-btn {
    margin-top: 20px;
    padding: 12px 25px;
    border: none;
    border-radius: 9px;
    background: #5F8D6E;
    color: #FFFFFF;
    font-size: 13px;
    font-weight: 700;
    cursor: pointer;
    transition: 0.2s ease;
}

.allocate-btn:hover {
    background: #355E3B;
    transform: translateY(-1px);
}

.history-info {
    margin-top: 18px;
    color: #59675E;
    font-size: 13px;
}

.history-info strong {
    color: #355E3B;
}

@media (max-width: 1100px) {

    .summary-grid {
        grid-template-columns: repeat(2, 1fr);
    }
}

@media (max-width: 800px) {

    .sidebar {
        width: 280px;
        left: -280px;
    }

    .navbar {
        padding: 16px 5%;
    }

    .form-grid {
        grid-template-columns: 1fr;
    }

    .full {
        grid-column: auto;
    }

    .detail-grid {
        grid-template-columns: 1fr;
    }

    .main {
        width: 90%;
    }
}

@media (max-width: 550px) {

    .sidebar {
        width: 100%;
        left: -100%;
    }

    .sidebar.active {
        left: 0;
    }

    .hamburger {
        top: 22px;
        left: 18px;
        width: 50px;
        height: 46px;
    }

    .summary-grid {
        grid-template-columns: 1fr;
    }

    .page-header h1 {
        font-size: 24px;
    }

    .section-box {
        padding: 19px;
    }
}

</style>

</head>

<body>

<button class="hamburger"
        type="button"
        onclick="toggleMenu()">

    <span></span>
    <span></span>
    <span></span>

</button>

<div class="overlay"
     id="overlay"
     onclick="toggleMenu()">
</div>

<aside class="sidebar"
       id="sidebar">

    <div class="sidebar-header">

        <h2>Sahyog<br>Foundation</h2>

        <p>Admin Management Portal</p>

    </div>

    <div class="sidebar-divider"></div>

    <div class="sidebar-menu">

        <a href="<%= request.getContextPath() %>/admin-dashboard.jsp"
           class="sidebar-link">

            <span class="side-icon dashboard-icon"></span>
            <span>Dashboard</span>

        </a>

        <a href="<%= request.getContextPath() %>/user-management.jsp"
           class="sidebar-link">

            <span class="side-icon users-icon"></span>
            <span>User Management</span>

        </a>

        <a href="<%= request.getContextPath() %>/ngo-verification.jsp"
           class="sidebar-link">

            <span class="side-icon verification-icon"></span>
            <span>NGO Verification</span>

        </a>

        <a href="<%= request.getContextPath() %>/admin-cause-requests.jsp"
           class="sidebar-link">

            <span class="side-icon cause-icon"></span>
            <span>Cause Requests</span>

        </a>

        <a href="<%= request.getContextPath() %>/admin-donation-history.jsp"
           class="sidebar-link">

            <span class="side-icon donation-icon"></span>
            <span>Donations</span>

        </a>

        <a href="<%= request.getContextPath() %>/admin-fund-allocation.jsp"
           class="sidebar-link active">

            <span class="side-icon wallet-icon"></span>
            <span>Fund Allocation</span>

        </a>

        <a href="<%= request.getContextPath() %>/expenditure.jsp"
           class="sidebar-link">

            <span class="side-icon expenditure-icon"></span>
            <span>Expenditure</span>

        </a>

        <a href="<%= request.getContextPath() %>/reports.jsp"
           class="sidebar-link">

            <span class="side-icon report-icon"></span>
            <span>Reports</span>

        </a>

        <a href="<%= request.getContextPath() %>/activities.jsp"
           class="sidebar-link">

            <span class="side-icon activity-icon"></span>
            <span>Activities</span>

        </a>

    </div>

    <div class="sidebar-bottom">

        <a href="<%= request.getContextPath() %>/login.jsp"
           class="sidebar-link">

            <span class="side-icon logout-icon"></span>
            <span>Logout</span>

        </a>

    </div>

</aside>

<nav class="navbar">

    <div class="logo">

        <div class="logo-icon">
            &#9829;
        </div>

        <div class="logo-text">

            <h2>Sahyog</h2>
            <span>Foundation</span>

        </div>

    </div>

    <div class="nav-links">

        <a href="login.jsp"
           class="logout">

            Logout

        </a>

    </div>

</nav>

<main class="main">

    <div class="page-header">

        <h1>Fund Allocation</h1>

        <p>
            Manage donation funds allocated to approved NGO funding
            requests. Review approved requests, record fund assignments,
            and maintain a transparent allocation history.
        </p>

        <div class="page-header-line"></div>

    </div>

    <% if (request.getParameter("error") != null) { %>

        <div class="error-box">

            Fund allocation could not be completed.
            Please check the details and try again.

        </div>

    <% } %>


    <!-- =====================================================
         SUMMARY
         ===================================================== -->

    <section class="summary-grid">

        <div class="summary-card">

            <div class="summary-label">
                Total Funds Received
            </div>

            <div class="summary-value">

                Rs.
                <%= String.format("%,.0f", totalFunds) %>

            </div>

            <div class="summary-note">
                Total donations recorded
            </div>

        </div>


        <div class="summary-card">

            <div class="summary-label">
                Allocated Funds
            </div>

            <div class="summary-value">

                Rs.
                <%= String.format("%,.0f", allocatedFunds) %>

            </div>

            <div class="summary-note">
                Funds assigned to approved causes
            </div>

        </div>


        <div class="summary-card">

            <div class="summary-label">
                Available Funds
            </div>

            <div class="summary-value">

                Rs.
                <%= String.format("%,.0f", availableFunds) %>

            </div>

            <div class="summary-note">
                Funds still available
            </div>

        </div>


        <div class="summary-card">

            <div class="summary-label">
                Allocation Records
            </div>

            <div class="summary-value">

                <%= allocationCount %>

            </div>

            <div class="summary-note">
                Completed allocation entries
            </div>

        </div>

    </section>


    <!-- =====================================================
         APPROVED NGO FUNDING REQUESTS
         REAL TABLES:
         ngo_funding_requests + ngos + ngo_fund_allocations
         ===================================================== -->

    <section class="section-box">

        <div class="section-heading">

            <h2>Approved Funding Requests</h2>

            <p>
                These NGO requests have been approved by the administrator
                and can receive fund allocation.
            </p>

        </div>


        <div class="table-wrap">

            <table>

                <thead>

                    <tr>

                        <th>Request ID</th>
                        <th>Organization</th>
                        <th>Cause</th>
                        <th>Required Amount</th>
                        <th>Already Allocated</th>
                        <th>Remaining</th>
                        <th>Request Date</th>
                        <th>Status</th>

                    </tr>

                </thead>


                <tbody>

                <%

                boolean approvedFound = false;

                try {

                    Connection con1 =
                        DBConnection.getConnection();

                    if (con1 != null) {

                        String sql1 =
                            "SELECT " +
                            "fr.request_id, " +
                            "fr.ngo_id, " +
                            "n.ngo_name, " +
                            "fr.cause_title, " +
                            "fr.requested_amount, " +
                            "fr.request_date, " +
                            "COALESCE((" +
                            "SELECT SUM(fa.allocated_amount) " +
                            "FROM ngo_fund_allocations fa " +
                            "WHERE fa.request_id = fr.request_id" +
                            "), 0) AS allocated " +
                            "FROM ngo_funding_requests fr " +
                            "INNER JOIN ngos n " +
                            "ON fr.ngo_id = n.ngo_id " +
                            "WHERE UPPER(fr.status) = 'APPROVED' " +
                            "ORDER BY fr.request_id DESC";

                        PreparedStatement ps1 =
                            con1.prepareStatement(sql1);

                        ResultSet rs1 =
                            ps1.executeQuery();


                        while (rs1.next()) {

                            approvedFound = true;

                            int requestId =
                                rs1.getInt("request_id");

                            String ngoName =
                                rs1.getString("ngo_name");

                            String causeTitle =
                                rs1.getString("cause_title");

                            double requestedAmount =
                                rs1.getDouble("requested_amount");

                            double alreadyAllocated =
                                rs1.getDouble("allocated");

                            double remainingAmount =
                                requestedAmount -
                                alreadyAllocated;

                            if (remainingAmount < 0) {
                                remainingAmount = 0;
                            }

                            String requestDate =
                                rs1.getString("request_date");

                %>

                    <tr>

                        <td>

                            <span class="request-id">

                                #REQ-<%= requestId %>

                            </span>

                        </td>


                        <td>

                            <span class="ngo-name">

                                <%= ngoName != null
                                    ? ngoName
                                    : "Not Available" %>

                            </span>

                        </td>


                        <td>

                            <span class="cause-name">

                                <%= causeTitle != null
                                    ? causeTitle
                                    : "Not Available" %>

                            </span>

                        </td>


                        <td>

                            <span class="amount">

                                Rs.

                                <%= String.format(
                                    "%,.0f",
                                    requestedAmount
                                ) %>

                            </span>

                        </td>


                        <td>

                            Rs.

                            <%= String.format(
                                "%,.0f",
                                alreadyAllocated
                            ) %>

                        </td>


                        <td>

                            <span class="amount">

                                Rs.

                                <%= String.format(
                                    "%,.0f",
                                    remainingAmount
                                ) %>

                            </span>

                        </td>


                        <td>

                            <%= requestDate != null
                                ? requestDate
                                : "Not Available" %>

                        </td>


                        <td>

                            <span class="status-approved">

                                APPROVED

                            </span>

                        </td>

                    </tr>

                <%

                        }

                        rs1.close();
                        ps1.close();
                        con1.close();

                    }

                } catch (Exception e) {

                    e.printStackTrace();

                }


                if (!approvedFound) {

                %>

                    <tr>

                        <td colspan="8"
                            class="empty-row">

                            No approved NGO funding requests
                            available for allocation.

                        </td>

                    </tr>

                <%

                }

                %>

                </tbody>

            </table>

        </div>

    </section>


    <!-- =====================================================
         ALLOCATE FUNDS
         ===================================================== -->

    <section class="section-box">

        <div class="section-heading">

            <h2>Allocate Funds</h2>

            <p>
                Select an approved NGO request and record the amount
                that will be assigned to that cause or project.
            </p>

        </div>


        <form action="FundAllocationServlet"
              method="post"
              onsubmit="return validateAllocation();">


            <div class="form-grid">


                <div class="form-group full">

                    <label for="requestId">

                        Approved Request *

                    </label>


                    <select id="requestId"
                            name="requestId"
                            required
                            onchange="showRequestDetails();">

                        <option value="">

                            Select Approved Request

                        </option>


                        <%

                        try {

                            Connection con2 =
                                DBConnection.getConnection();

                            if (con2 != null) {


                                String sql2 =
                                    "SELECT " +
                                    "fr.request_id, " +
                                    "n.ngo_name, " +
                                    "fr.cause_title, " +
                                    "fr.requested_amount, " +
                                    "COALESCE((" +
                                    "SELECT SUM(fa.allocated_amount) " +
                                    "FROM ngo_fund_allocations fa " +
                                    "WHERE fa.request_id = fr.request_id" +
                                    "), 0) AS allocated " +
                                    "FROM ngo_funding_requests fr " +
                                    "INNER JOIN ngos n " +
                                    "ON fr.ngo_id = n.ngo_id " +
                                    "WHERE UPPER(fr.status) = 'APPROVED' " +
                                    "ORDER BY fr.request_id DESC";


                                PreparedStatement ps2 =
                                    con2.prepareStatement(sql2);

                                ResultSet rs2 =
                                    ps2.executeQuery();


                                while (rs2.next()) {

                                    int requestId =
                                        rs2.getInt("request_id");

                                    String ngoName =
                                        rs2.getString("ngo_name");

                                    String causeTitle =
                                        rs2.getString("cause_title");

                                    double requestedAmount =
                                        rs2.getDouble("requested_amount");

                                    double allocatedAmount =
                                        rs2.getDouble("allocated");

                                    double remainingAmount =
                                        requestedAmount -
                                        allocatedAmount;

                                    if (remainingAmount <= 0) {
                                        continue;
                                    }

                        %>

                            <option
                                value="<%= requestId %>"
                                data-required="<%= requestedAmount %>"
                                data-allocated="<%= allocatedAmount %>"
                                data-remaining="<%= remainingAmount %>">

                                #REQ-<%= requestId %> -

                                <%= ngoName != null
                                    ? ngoName
                                    : "NGO" %>

                                -

                                <%= causeTitle != null
                                    ? causeTitle
                                    : "Cause" %>

                                -

                                Remaining Rs.

                                <%= String.format(
                                    "%,.0f",
                                    remainingAmount
                                ) %>

                            </option>

                        <%

                                }

                                rs2.close();
                                ps2.close();
                                con2.close();

                            }

                        } catch (Exception e) {

                            e.printStackTrace();

                        }

                        %>

                    </select>

                </div>


                <div class="form-group">

                    <label for="allocationAmount">

                        Allocation Amount *

                    </label>

                    <input type="number"
                           id="allocationAmount"
                           name="allocationAmount"
                           min="1"
                           step="0.01"
                           required
                           placeholder="Enter amount">

                    <div class="help">

                        Amount cannot exceed available funds
                        or remaining request amount.

                    </div>

                </div>


                <div class="form-group">

                    <label for="purpose">

                        Allocation Purpose *

                    </label>

                    <input type="text"
                           id="purpose"
                           name="purpose"
                           maxlength="500"
                           required
                           placeholder="Example: Education materials">

                </div>


                <div class="form-group full">

                    <label for="notes">

                        Additional Notes

                    </label>

                    <textarea id="notes"
                              name="notes"
                              maxlength="1000"
                              placeholder="Enter additional allocation notes"></textarea>

                </div>

            </div>


            <div id="requestDetails"
                 class="request-details">


                <div class="detail-grid">


                    <div class="detail-item">

                        <span class="detail-label">

                            Required Amount

                        </span>

                        <span id="requiredAmount"
                              class="detail-value">

                            Rs. 0

                        </span>

                    </div>


                    <div class="detail-item">

                        <span class="detail-label">

                            Already Allocated

                        </span>

                        <span id="allocatedAmount"
                              class="detail-value">

                            Rs. 0

                        </span>

                    </div>


                    <div class="detail-item">

                        <span class="detail-label">

                            Remaining Amount

                        </span>

                        <span id="remainingAmount"
                              class="detail-value">

                            Rs. 0

                        </span>

                    </div>

                </div>

            </div>


            <div class="allocation-info">

                <strong>Allocation Rules:</strong>

                Allocation can only be made for approved funding requests.
                The allocation amount must not exceed the remaining request
                amount or the currently available donation funds.

            </div>


            <button type="submit"
                    class="allocate-btn">

                Allocate Funds

            </button>


        </form>

    </section>


    <!-- =====================================================
         REAL ALLOCATION HISTORY
         ngo_fund_allocations + ngos + ngo_funding_requests
         ===================================================== -->

    <section class="section-box">

        <div class="section-heading">

            <h2>Allocation History</h2>

            <p>
                Review previously recorded fund allocation entries.
            </p>

        </div>


        <%
        int historyCount = 0;
        %>


        <div class="table-wrap">

            <table>

                <thead>

                    <tr>

                        <th>Allocation ID</th>
                        <th>Request ID</th>
                        <th>Organization</th>
                        <th>Cause</th>
                        <th>Amount</th>
                        <th>Date</th>
                        <th>Remarks</th>

                    </tr>

                </thead>


                <tbody>

                <%

                try {

                    Connection con3 =
                        DBConnection.getConnection();

                    if (con3 != null) {


                        String sql3 =
                            "SELECT " +
                            "fa.allocation_id, " +
                            "fa.request_id, " +
                            "fa.ngo_id, " +
                            "n.ngo_name, " +
                            "fr.cause_title, " +
                            "fa.allocated_amount, " +
                            "fa.allocation_date, " +
                            "fa.remarks " +
                            "FROM ngo_fund_allocations fa " +
                            "INNER JOIN ngos n " +
                            "ON fa.ngo_id = n.ngo_id " +
                            "INNER JOIN ngo_funding_requests fr " +
                            "ON fa.request_id = fr.request_id " +
                            "ORDER BY fa.allocation_id DESC";


                        PreparedStatement ps3 =
                            con3.prepareStatement(sql3);

                        ResultSet rs3 =
                            ps3.executeQuery();


                        while (rs3.next()) {

                            historyCount++;


                            int allocationId =
                                rs3.getInt("allocation_id");


                            int requestId =
                                rs3.getInt("request_id");


                            String ngoName =
                                rs3.getString("ngo_name");


                            String causeTitle =
                                rs3.getString("cause_title");


                            double amount =
                                rs3.getDouble("allocated_amount");


                            String allocationDate =
                                rs3.getString("allocation_date");


                            String remarks =
                                rs3.getString("remarks");

                %>

                    <tr>


                        <td>

                            #ALC-<%= allocationId %>

                        </td>


                        <td>

                            #REQ-<%= requestId %>

                        </td>


                        <td>

                            <span class="ngo-name">

                                <%= ngoName != null
                                    ? ngoName
                                    : "Not Available" %>

                            </span>

                        </td>


                        <td>

                            <span class="cause-name">

                                <%= causeTitle != null
                                    ? causeTitle
                                    : "Not Available" %>

                            </span>

                        </td>


                        <td>

                            <span class="amount">

                                Rs.

                                <%= String.format(
                                    "%,.0f",
                                    amount
                                ) %>

                            </span>

                        </td>


                        <td>

                            <%= allocationDate != null
                                ? allocationDate
                                : "Not Available" %>

                        </td>


                        <td>

                            <%= remarks != null
                                ? remarks
                                : "" %>

                        </td>


                    </tr>

                <%

                        }

                        rs3.close();
                        ps3.close();
                        con3.close();

                    }

                } catch (Exception e) {

                    e.printStackTrace();

                }


                if (historyCount == 0) {

                %>

                    <tr>

                        <td colspan="7"
                            class="empty-row">

                            No fund allocation records
                            available yet.

                        </td>

                    </tr>

                <%

                }

                %>

                </tbody>

            </table>

        </div>


        <div class="history-info">

            Total allocation records:

            <strong>

                <%= historyCount %>

            </strong>

        </div>


    </section>

</main>


<script>

function toggleMenu() {

    document.getElementById("sidebar")
        .classList.toggle("active");

    document.getElementById("overlay")
        .classList.toggle("active");

}


function showRequestDetails() {

    var select =
        document.getElementById("requestId");

    var details =
        document.getElementById("requestDetails");

    var requiredText =
        document.getElementById("requiredAmount");

    var allocatedText =
        document.getElementById("allocatedAmount");

    var remainingText =
        document.getElementById("remainingAmount");


    if (select.selectedIndex <= 0) {

        details.classList.remove("active");

        requiredText.innerHTML = "Rs. 0";

        allocatedText.innerHTML = "Rs. 0";

        remainingText.innerHTML = "Rs. 0";

        return;
    }


    var option =
        select.options[select.selectedIndex];


    var required =
        parseFloat(
            option.getAttribute("data-required")
        ) || 0;


    var allocated =
        parseFloat(
            option.getAttribute("data-allocated")
        ) || 0;


    var remaining =
        parseFloat(
            option.getAttribute("data-remaining")
        ) || 0;


    requiredText.innerHTML =
        "Rs. " + formatNumber(required);


    allocatedText.innerHTML =
        "Rs. " + formatNumber(allocated);


    remainingText.innerHTML =
        "Rs. " + formatNumber(remaining);


    details.classList.add("active");

}


function validateAllocation() {

    var select =
        document.getElementById("requestId");

    var amountInput =
        document.getElementById("allocationAmount");


    if (select.selectedIndex <= 0) {

        alert(
            "Please select an approved funding request."
        );

        return false;
    }


    var option =
        select.options[select.selectedIndex];


    var remaining =
        parseFloat(
            option.getAttribute("data-remaining")
        ) || 0;


    var amount =
        parseFloat(amountInput.value) || 0;


    var available =
        <%= availableFunds %>;


    if (amount <= 0) {

        alert(
            "Please enter a valid allocation amount."
        );

        return false;
    }


    if (amount > remaining) {

        alert(
            "Allocation amount cannot exceed the remaining request amount."
        );

        return false;
    }


    if (amount > available) {

        alert(
            "Allocation amount cannot exceed available funds."
        );

        return false;
    }


    return true;

}


function formatNumber(value) {

    return Number(value).toLocaleString(
        "en-IN",
        {
            maximumFractionDigits: 0
        }
    );

}

</script>

</body>

</html>