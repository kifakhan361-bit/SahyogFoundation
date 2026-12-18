<%@ page language="java"
    contentType="text/html; charset=ISO-8859-1"
    pageEncoding="ISO-8859-1"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%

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

int ngoId = 0;
String ngoName = "NGO";

double totalAllocated = 0.0;
double totalExpenditure = 0.0;
double remainingFunds = 0.0;

int allocationCount = 0;
int expenditureCount = 0;

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {

    con = DBConnection.getConnection();

    if (con != null) {

        /* =====================================================
           GET NGO DETAILS
        ===================================================== */

        String ngoSql =
            "SELECT ngo_id, ngo_name " +
            "FROM ngos " +
            "WHERE user_id = ?";

        ps = con.prepareStatement(ngoSql);
        ps.setInt(1, userId);
        rs = ps.executeQuery();

        if (rs.next()) {

            ngoId = rs.getInt("ngo_id");

            String dbNgoName =
                rs.getString("ngo_name");

            if (dbNgoName != null
                    && !dbNgoName.trim().isEmpty()) {

                ngoName = dbNgoName;
            }
        }

        rs.close();
        ps.close();


        /* =====================================================
           TOTAL ALLOCATED
           REAL COLUMN: allocated_amount
        ===================================================== */

        if (ngoId > 0) {

            String allocationSql =
                "SELECT " +
                "COALESCE(SUM(allocated_amount),0) AS total_allocated, " +
                "COUNT(*) AS allocation_count " +
                "FROM ngo_fund_allocations " +
                "WHERE ngo_id = ?";

            ps = con.prepareStatement(allocationSql);
            ps.setInt(1, ngoId);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalAllocated =
                    rs.getDouble("total_allocated");

                allocationCount =
                    rs.getInt("allocation_count");
            }

            rs.close();
            ps.close();


            /* =================================================
               TOTAL EXPENDITURE
               REAL COLUMNS: amount, expenditure_id
            ================================================= */

            String expenditureSql =
                "SELECT " +
                "COALESCE(SUM(amount),0) AS total_expenditure, " +
                "COUNT(*) AS expenditure_count " +
                "FROM ngo_expenditures " +
                "WHERE ngo_id = ?";

            ps = con.prepareStatement(expenditureSql);
            ps.setInt(1, ngoId);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalExpenditure =
                    rs.getDouble("total_expenditure");

                expenditureCount =
                    rs.getInt("expenditure_count");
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
    } catch (Exception e) {}

    try {
        if (ps != null) ps.close();
    } catch (Exception e) {}

    try {
        if (con != null) con.close();
    } catch (Exception e) {}
}


/* =========================================================
   CALCULATE REMAINING FUNDS
========================================================= */

remainingFunds =
    totalAllocated - totalExpenditure;

if (remainingFunds < 0) {
    remainingFunds = 0;
}


/* =========================================================
   UTILIZATION
========================================================= */

double utilization = 0;

if (totalAllocated > 0) {

    utilization =
        (totalExpenditure / totalAllocated) * 100;
}

if (utilization > 100) {
    utilization = 100;
}

String formattedAllocated =
    String.format("%,.2f", totalAllocated);

String formattedExpenditure =
    String.format("%,.2f", totalExpenditure);

String formattedRemaining =
    String.format("%,.2f", remainingFunds);

String formattedUtilization =
    String.format("%.1f", utilization);

%>

<!DOCTYPE html>

<html lang="en">

<head>

<meta charset="ISO-8859-1">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>NGO Reports | Sahyog Foundation</title>

<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, Helvetica, sans-serif;
}

body {
    background: #f4f7f4;
    color: #26352a;
    min-height: 100vh;
}

.navbar {
    width: 100%;
    min-height: 98px;
    background: #ffffff;
    display: flex;
    align-items: center;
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
    box-shadow: 0 4px 12px rgba(0,0,0,0.15);
}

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

.logout:hover {
    background: rgba(255,255,255,0.17);
}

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

.main-content {
    max-width: 1400px;
    margin: auto;
    padding: 38px 6%;
}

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
    box-shadow: 0 5px 18px rgba(53,94,59,0.18);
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

.dashboard-section {
    background: #ffffff;
    border: 1px solid #000000;
    border-radius: 16px;
    padding: 25px;
    margin-bottom: 24px;
    box-shadow: 0 3px 14px rgba(0,0,0,0.045);
}

.section-heading {
    display: flex;
    align-items: center;
    gap: 12px;
    background: #e7f1e9;
    border-left: 5px solid #355e3b;
    padding: 13px 16px;
    margin-bottom: 22px;
    border-radius: 9px;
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
}

.summary-grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 18px;
}

.summary-card {
    background: #fafcfb;
    border: 1px solid #d9e1da;
    border-radius: 13px;
    padding: 22px;
    min-height: 150px;
}

.summary-icon {
    width: 42px;
    height: 42px;
    border-radius: 10px;
    background: #e7f1e9;
    color: #355e3b;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 18px;
    margin-bottom: 15px;
}

.summary-value {
    color: #26352a;
    font-size: 23px;
    font-weight: bold;
    margin-bottom: 5px;
}

.summary-label {
    color: #7b847d;
    font-size: 11px;
    font-weight: 600;
}

.utilization-box {
    display: flex;
    flex-direction: column;
    gap: 12px;
}

.utilization-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.utilization-title {
    color: #334037;
    font-size: 13px;
    font-weight: 700;
}

.utilization-percent {
    color: #355e3b;
    font-size: 18px;
    font-weight: bold;
}

.progress-container {
    width: 100%;
    height: 14px;
    background: #e7eee8;
    border-radius: 20px;
    overflow: hidden;
}

.progress-bar {
    height: 100%;
    background: #355e3b;
    border-radius: 20px;
    transition: width 0.4s ease;
}

.utilization-note {
    color: #7b847d;
    font-size: 11px;
    line-height: 1.5;
}

.report-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
}

.report-card {
    background: #fafcfb;
    border: 1px solid #d9e1da;
    border-radius: 13px;
    padding: 22px;
}

.report-card h4 {
    color: #355e3b;
    font-size: 15px;
    margin-bottom: 12px;
}

.report-card p {
    color: #6d776f;
    font-size: 11px;
    line-height: 1.6;
}

.report-number {
    color: #26352a;
    font-size: 25px;
    font-weight: bold;
    margin-top: 12px;
}

.table-wrapper {
    width: 100%;
    overflow-x: auto;
}

.report-table {
    width: 100%;
    border-collapse: collapse;
    min-width: 650px;
}

.report-table th {
    background: #355e3b;
    color: #ffffff;
    text-align: left;
    padding: 13px 14px;
    font-size: 11px;
    font-weight: 700;
}

.report-table td {
    padding: 14px;
    border-bottom: 1px solid #e8ece9;
    color: #47534a;
    font-size: 11px;
}

.report-table tbody tr:hover td {
    background: #f8faf8;
}

.report-table td:first-child {
    color: #355e3b;
    font-weight: 700;
}

.empty-state {
    text-align: center;
    padding: 40px 10px;
    color: #8a928c;
    font-size: 12px;
}

.empty-icon {
    width: 50px;
    height: 50px;
    margin: 0 auto 12px;
    border-radius: 50%;
    background: #edf4ee;
    color: #355e3b;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 19px;
}

.footer {
    text-align: center;
    padding: 25px;
    color: #8a928c;
    font-size: 11px;
}

@media (max-width: 1100px) {

    .summary-grid {
        grid-template-columns: repeat(2, 1fr);
    }
}

@media (max-width: 900px) {

    .report-grid {
        grid-template-columns: 1fr;
    }
}

@media (max-width: 750px) {

    .navbar {
        padding-left: 78px;
    }

    .main-content {
        padding-left: 4%;
        padding-right: 4%;
    }

    .summary-grid {
        grid-template-columns: 1fr;
    }
}

@media (max-width: 600px) {

    .dashboard-section {
        padding: 18px;
    }

    .dashboard-title-box {
        padding: 24px;
    }

    .dashboard-title-box h2 {
        font-size: 23px;
    }
}

</style>

</head>

<body>

<button class="menu-btn"
        onclick="toggleMenu()">
    &#9776;
</button>

<div class="overlay"
     id="overlay"
     onclick="toggleMenu()">
</div>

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
            <span class="menu-icon">&#9632;</span>
            Dashboard
        </a>

        <a href="<%= request.getContextPath() %>/ngo-funding-requests.jsp">
            <span class="menu-icon">&#9993;</span>
            Funding Requests
        </a>

        <a href="<%= request.getContextPath() %>/ngo-fund-allocation.jsp">
            <span class="menu-icon">&#8377;</span>
            Fund Allocation
        </a>

        <a href="<%= request.getContextPath() %>/ngo-expenditure.jsp">
            <span class="menu-icon">&#9998;</span>
            Expenditure
        </a>

        <a href="<%= request.getContextPath() %>/ngo-reports.jsp"
           class="active">
            <span class="menu-icon">&#9776;</span>
            Reports
        </a>

        <a href="<%= request.getContextPath() %>/ngo-profile.jsp">
            <span class="menu-icon">&#9786;</span>
            Profile
        </a>

        <a href="<%= request.getContextPath() %>/ngo-account-settings.jsp">
            <span class="menu-icon">&#9881;</span>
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

<div class="main-content">

    <div class="dashboard-title-box">

        <h2>
            Reports &amp; Analytics
        </h2>

        <p>
            View your NGO's fund allocation, expenditure,
            remaining balance and financial utilization.
        </p>

    </div>


    <!-- =====================================================
         FINANCIAL OVERVIEW
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#8377;
            </div>

            <h3>
                Financial Overview
            </h3>

        </div>

        <div class="summary-grid">

            <div class="summary-card">

                <div class="summary-icon">
                    &#8377;
                </div>

                <div class="summary-value">
                    Rs. <%= formattedAllocated %>
                </div>

                <div class="summary-label">
                    Total Allocated Funds
                </div>

            </div>


            <div class="summary-card">

                <div class="summary-icon">
                    &#9998;
                </div>

                <div class="summary-value">
                    Rs. <%= formattedExpenditure %>
                </div>

                <div class="summary-label">
                    Total Expenditure
                </div>

            </div>


            <div class="summary-card">

                <div class="summary-icon">
                    &#10003;
                </div>

                <div class="summary-value">
                    Rs. <%= formattedRemaining %>
                </div>

                <div class="summary-label">
                    Remaining Funds
                </div>

            </div>


            <div class="summary-card">

                <div class="summary-icon">
                    &#128196;
                </div>

                <div class="summary-value">
                    <%= allocationCount + expenditureCount %>
                </div>

                <div class="summary-label">
                    Total Financial Records
                </div>

            </div>

        </div>

    </section>


    <!-- =====================================================
         FUND UTILIZATION
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#9776;
            </div>

            <h3>
                Fund Utilization
            </h3>

        </div>

        <div class="utilization-box">

            <div class="utilization-top">

                <div class="utilization-title">
                    Expenditure Utilization
                </div>

                <div class="utilization-percent">
                    <%= formattedUtilization %>%
                </div>

            </div>

            <div class="progress-container">

                <div class="progress-bar"
                     style="width:<%= utilization %>%;">
                </div>

            </div>

            <div class="utilization-note">

                Total expenditure of Rs.
                <%= formattedExpenditure %>

                has been recorded against total allocated
                funds of Rs.
                <%= formattedAllocated %>.

            </div>

        </div>

    </section>


    <!-- =====================================================
         REPORT SUMMARY
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#128202;
            </div>

            <h3>
                Report Summary
            </h3>

        </div>

        <div class="report-grid">

            <div class="report-card">

                <h4>
                    Fund Allocation Report
                </h4>

                <p>
                    Number of fund allocation records
                    maintained for this NGO.
                </p>

                <div class="report-number">
                    <%= allocationCount %>
                </div>

            </div>


            <div class="report-card">

                <h4>
                    Expenditure Report
                </h4>

                <p>
                    Number of expenditure records
                    submitted by this NGO.
                </p>

                <div class="report-number">
                    <%= expenditureCount %>
                </div>

            </div>

        </div>

    </section>


    <!-- =====================================================
         FUND ALLOCATION REPORT
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#8377;
            </div>

            <h3>
                Fund Allocation Report
            </h3>

        </div>

        <div class="table-wrapper">

            <table class="report-table">

                <thead>

                    <tr>

                        <th>
                            Allocation ID
                        </th>

                        <th>
                            Amount
                        </th>

                        <th>
                            Allocation Date
                        </th>

                        <th>
                            Remarks
                        </th>

                    </tr>

                </thead>

                <tbody>

<%

Connection allocationCon = null;
PreparedStatement allocationPs = null;
ResultSet allocationRs = null;

boolean hasAllocation = false;

try {

    allocationCon = DBConnection.getConnection();

    if (allocationCon != null && ngoId > 0) {

        /*
         * REAL DATABASE COLUMNS
         * allocation_id
         * allocated_amount
         * allocation_date
         * remarks
         */

        String allocationHistorySql =
            "SELECT allocation_id, " +
            "allocated_amount, " +
            "allocation_date, " +
            "remarks " +
            "FROM ngo_fund_allocations " +
            "WHERE ngo_id = ? " +
            "ORDER BY allocation_id DESC";

        allocationPs =
            allocationCon.prepareStatement(
                allocationHistorySql
            );

        allocationPs.setInt(1, ngoId);

        allocationRs =
            allocationPs.executeQuery();

        while (allocationRs.next()) {

            hasAllocation = true;

            int allocationId =
                allocationRs.getInt(
                    "allocation_id"
                );

            double amount =
                allocationRs.getDouble(
                    "allocated_amount"
                );

            String allocationDate =
                allocationRs.getString(
                    "allocation_date"
                );

            String remarks =
                allocationRs.getString(
                    "remarks"
                );

%>

                    <tr>

                        <td>
                            #<%= allocationId %>
                        </td>

                        <td>
                            Rs.
                            <%= String.format(
                                "%.2f",
                                amount
                            ) %>
                        </td>

                        <td>
                            <%= allocationDate != null
                                ? allocationDate
                                : "-" %>
                        </td>

                        <td>
                            <%= remarks != null
                                && !remarks.trim().isEmpty()
                                ? remarks
                                : "-" %>
                        </td>

                    </tr>

<%

        }

    }

} catch (Exception e) {

    e.printStackTrace();

} finally {

    try {
        if (allocationRs != null)
            allocationRs.close();
    } catch (Exception e) {}

    try {
        if (allocationPs != null)
            allocationPs.close();
    } catch (Exception e) {}

    try {
        if (allocationCon != null)
            allocationCon.close();
    } catch (Exception e) {}
}


if (!hasAllocation) {

%>

                    <tr>

                        <td colspan="4">

                            <div class="empty-state">

                                <div class="empty-icon">
                                    &#8377;
                                </div>

                                No fund allocation records found.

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


    <!-- =====================================================
         EXPENDITURE REPORT
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#9998;
            </div>

            <h3>
                Expenditure Report
            </h3>

        </div>

        <div class="table-wrapper">

            <table class="report-table">

                <thead>

                    <tr>

                        <th>
                            Expense ID
                        </th>

                        <th>
                            Amount
                        </th>

                        <th>
                            Expense Date
                        </th>

                        <th>
                            Description
                        </th>

                    </tr>

                </thead>

                <tbody>

<%

Connection expenditureCon = null;
PreparedStatement expenditurePs = null;
ResultSet expenditureRs = null;

boolean hasExpenditure = false;

try {

    expenditureCon =
        DBConnection.getConnection();

    if (expenditureCon != null
            && ngoId > 0) {

        /*
         * REAL DATABASE COLUMNS
         * expenditure_id
         * amount
         * expenditure_date
         * description
         */

        String expenditureHistorySql =
            "SELECT expenditure_id, " +
            "amount, " +
            "expenditure_date, " +
            "description " +
            "FROM ngo_expenditures " +
            "WHERE ngo_id = ? " +
            "ORDER BY expenditure_id DESC";

        expenditurePs =
            expenditureCon.prepareStatement(
                expenditureHistorySql
            );

        expenditurePs.setInt(1, ngoId);

        expenditureRs =
            expenditurePs.executeQuery();

        while (expenditureRs.next()) {

            hasExpenditure = true;

            int expenseId =
                expenditureRs.getInt(
                    "expenditure_id"
                );

            double amount =
                expenditureRs.getDouble(
                    "amount"
                );

            String expenseDate =
                expenditureRs.getString(
                    "expenditure_date"
                );

            String description =
                expenditureRs.getString(
                    "description"
                );

%>

                    <tr>

                        <td>
                            #<%= expenseId %>
                        </td>

                        <td>
                            Rs.
                            <%= String.format(
                                "%.2f",
                                amount
                            ) %>
                        </td>

                        <td>
                            <%= expenseDate != null
                                ? expenseDate
                                : "-" %>
                        </td>

                        <td>
                            <%= description != null
                                && !description.trim().isEmpty()
                                ? description
                                : "-" %>
                        </td>

                    </tr>

<%

        }

    }

} catch (Exception e) {

    e.printStackTrace();

} finally {

    try {
        if (expenditureRs != null)
            expenditureRs.close();
    } catch (Exception e) {}

    try {
        if (expenditurePs != null)
            expenditurePs.close();
    } catch (Exception e) {}

    try {
        if (expenditureCon != null)
            expenditureCon.close();
    } catch (Exception e) {}
}


if (!hasExpenditure) {

%>

                    <tr>

                        <td colspan="4">

                            <div class="empty-state">

                                <div class="empty-icon">
                                    &#9998;
                                </div>

                                No expenditure records found.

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


<div class="footer">

    © 2026 Sahyog Foundation.
    All Rights Reserved. |
    Together, We Create Change.

</div>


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