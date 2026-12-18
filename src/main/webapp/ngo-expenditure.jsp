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
        request.getContextPath() + "/login.jsp"
    );
    return;
}

int userId = userIdObj;
int ngoId = 0;
String ngoName = "";

double totalAllocated = 0.0;
double totalExpenditure = 0.0;
double remainingFunds = 0.0;

/* =========================================================
   GET NGO DETAILS + FINANCIAL DETAILS
========================================================= */

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {

    con = DBConnection.getConnection();

    if (con != null) {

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

        if (ngoId > 0) {

            /* TOTAL ALLOCATED */

            String allocationSql =
                "SELECT COALESCE(SUM(allocated_amount),0) AS total_allocated " +
                "FROM ngo_fund_allocations " +
                "WHERE ngo_id = ?";

            ps = con.prepareStatement(allocationSql);
            ps.setInt(1, ngoId);
            rs = ps.executeQuery();

            if (rs.next()) {
                totalAllocated =
                    rs.getDouble("total_allocated");
            }

            rs.close();
            ps.close();


            /* TOTAL EXPENDITURE */

            String expenditureSql =
                "SELECT COALESCE(SUM(amount),0) AS total_expenditure " +
                "FROM ngo_expenditures " +
                "WHERE ngo_id = ?";

            ps = con.prepareStatement(expenditureSql);
            ps.setInt(1, ngoId);
            rs = ps.executeQuery();

            if (rs.next()) {
                totalExpenditure =
                    rs.getDouble("total_expenditure");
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

remainingFunds = totalAllocated - totalExpenditure;

if (remainingFunds < 0) {
    remainingFunds = 0;
}
%>

<!DOCTYPE html>

<html lang="en">

<head>

<meta charset="ISO-8859-1">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Expenditure | Sahyog Foundation</title>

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
    padding: 16px 6%;
    border-bottom: 1px solid #e1e6e2;
    box-shadow: 0 2px 10px rgba(0,0,0,0.05);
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
   TITLE BOX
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
   SECTION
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

/* =========================================================
   SUMMARY
========================================================= */

.summary-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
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
    font-size: 25px;
    font-weight: bold;
    margin-bottom: 5px;
}

.summary-label {
    color: #7b847d;
    font-size: 11px;
    font-weight: 600;
}

/* =========================================================
   FORM
========================================================= */

.form-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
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
   TABLE
========================================================= */

.table-wrapper {
    width: 100%;
    overflow-x: auto;
}

.expenditure-table {
    width: 100%;
    border-collapse: collapse;
    min-width: 750px;
}

.expenditure-table th {
    background: #355e3b;
    color: #ffffff;
    text-align: left;
    padding: 13px 14px;
    font-size: 11px;
    font-weight: 700;
}

.expenditure-table td {
    padding: 14px;
    border-bottom: 1px solid #e8ece9;
    color: #47534a;
    font-size: 11px;
}

.expenditure-table tbody tr:hover td {
    background: #f8faf8;
}

.expenditure-table td:first-child {
    color: #355e3b;
    font-weight: 700;
}

/* =========================================================
   EMPTY
========================================================= */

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

@media (max-width: 900px) {

    .summary-grid {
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

    .form-grid {
        grid-template-columns: 1fr;
    }

    .form-group.full-width {
        grid-column: auto;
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

        <a href="<%= request.getContextPath() %>/ngo-expenditure.jsp"
           class="active">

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

        <a href="<%= request.getContextPath() %>/login.jsp"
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
         TITLE
    ====================================================== -->

    <div class="dashboard-title-box">

        <h2>
            Expenditure Management
        </h2>

        <p>
            Record NGO expenses and monitor how allocated
            funds are being utilized.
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

                    Rs.
                    <%= String.format(
                        "%.2f",
                        totalAllocated
                    ) %>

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

                    Rs.
                    <%= String.format(
                        "%.2f",
                        totalExpenditure
                    ) %>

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

                    Rs.
                    <%= String.format(
                        "%.2f",
                        remainingFunds
                    ) %>

                </div>

                <div class="summary-label">
                    Remaining Funds
                </div>

            </div>

        </div>

    </section>

    <!-- =====================================================
         ADD EXPENDITURE
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#43;
            </div>

            <h3>
                Record New Expenditure
            </h3>

        </div>

        <form action="<%= request.getContextPath() %>/NGOExpenditureServlet"
              method="post"
              onsubmit="return validateExpenditure();">

            <input type="hidden"
                   name="ngoId"
                   value="<%= ngoId %>">

            <div class="form-grid">

                <!-- ALLOCATION ID -->

                <div class="form-group">

                    <label>
                        Allocation ID *
                    </label>

                    <select name="allocationId"
                            id="allocationId"
                            required>

                        <option value="">
                            Select Fund Allocation
                        </option>

<%
Connection allocationCon = null;
PreparedStatement allocationPs = null;
ResultSet allocationRs = null;

boolean hasAvailableAllocation = false;

try {

    allocationCon = DBConnection.getConnection();

    if (allocationCon != null && ngoId > 0) {

        /*
         * Only show allocations having remaining money.
         *
         * allocated_amount - already spent amount > 0
         */

         String allocationHistorySql =
         "SELECT fa.allocation_id, " +
         "       fa.allocated_amount, " +
         "       fr.cause_title, " +
         "       COALESCE(SUM(e.amount), 0) AS used_amount, " +
         "       (fa.allocated_amount - COALESCE(SUM(e.amount), 0)) AS remaining_amount " +
         "FROM ngo_fund_allocations fa " +
         "INNER JOIN ngo_funding_requests fr " +
         "ON fa.request_id = fr.request_id " +
         "LEFT JOIN ngo_expenditures e " +
         "ON fa.allocation_id = e.allocation_id " +
         "WHERE fa.ngo_id = ? " +
         "AND UPPER(fr.status) = 'APPROVED' " +
         "GROUP BY fa.allocation_id, " +
         "         fa.allocated_amount, " +
         "         fr.cause_title " +
         "HAVING (fa.allocated_amount - COALESCE(SUM(e.amount), 0)) > 0 " +
         "ORDER BY fa.allocation_id DESC";

        allocationPs =
            allocationCon.prepareStatement(
                allocationHistorySql
            );

        allocationPs.setInt(1, ngoId);

        allocationRs =
            allocationPs.executeQuery();

        while (allocationRs.next()) {

            hasAvailableAllocation = true;

            int allocationId =
                allocationRs.getInt("allocation_id");

            double allocationAmount =
                allocationRs.getDouble("allocated_amount");

            double usedAmount =
                allocationRs.getDouble("used_amount");

            double remainingAmount =
                allocationRs.getDouble("remaining_amount");
%>

                        <option value="<%= allocationId %>"
                                data-remaining="<%= remainingAmount %>">

                            Allocation #<%= allocationId %>
-
<%= allocationRs.getString("cause_title") %>
-
Rs. <%= String.format(
    "%.2f",
    allocationAmount
) %>
-
Remaining Rs. <%= String.format(
    "%.2f",
    remainingAmount
) %>

                        </option>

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

if (!hasAvailableAllocation) {
%>

                        <option value="">
                            No fund allocation available
                        </option>

<%
}
%>

                    </select>

                    <span class="form-note">
                        Only allocations with remaining funds are shown.
                    </span>

                </div>


                <!-- AMOUNT -->

                <div class="form-group">

                    <label>
                        Expenditure Amount (Rs.) *
                    </label>

                    <input type="number"
                           name="amount"
                           id="amount"
                           min="0.01"
                           step="0.01"
                           placeholder="Enter expenditure amount"
                           required>

                    <span class="form-note"
                          id="remainingNote">
                    </span>

                </div>


                <!-- DATE -->

                <div class="form-group">

                    <label>
                        Expenditure Date *
                    </label>

                    <input type="date"
                           name="expenseDate"
                           required>

                </div>


                <!-- DESCRIPTION -->

                <div class="form-group full-width">

                    <label>
                        Expenditure Description *
                    </label>

                    <textarea name="description"
                              maxlength="1000"
                              placeholder="Describe where the funds were used."
                              required></textarea>

                    <span class="form-note">
                        Enter a clear description of the expense and its purpose.
                    </span>

                </div>

            </div>

            <div class="submit-row">

                <button type="submit"
                        class="submit-btn">

                    Record Expenditure

                </button>

            </div>

        </form>

    </section>

    <!-- =====================================================
         EXPENDITURE HISTORY
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#128196;
            </div>

            <h3>
                Expenditure History
            </h3>

        </div>

        <div class="table-wrapper">

            <table class="expenditure-table">

                <thead>

                    <tr>

                        <th>
                            Expense ID
                        </th>

                        <th>
                            Allocation ID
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

        String historySql =
            "SELECT expenditure_id, " +
            "       allocation_id, " +
            "       amount, " +
            "       expenditure_date, " +
            "       description " +
            "FROM ngo_expenditures " +
            "WHERE ngo_id = ? " +
            "ORDER BY expenditure_id DESC";

        expenditurePs =
            expenditureCon.prepareStatement(
                historySql
            );

        expenditurePs.setInt(1, ngoId);

        expenditureRs =
            expenditurePs.executeQuery();

        while (expenditureRs.next()) {

            hasExpenditure = true;

            int expenditureId =
                expenditureRs.getInt(
                    "expenditure_id"
                );

            int allocationId =
                expenditureRs.getInt(
                    "allocation_id"
                );

            double amount =
                expenditureRs.getDouble(
                    "amount"
                );

            String expenditureDate =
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
                            #<%= expenditureId %>
                        </td>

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
                            <%= expenditureDate != null
                                ? expenditureDate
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

                        <td colspan="5">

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

<!-- =========================================================
     FOOTER
========================================================= -->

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


/*
 * Show remaining amount for selected allocation
 */

document.getElementById("allocationId")
    .addEventListener("change", function() {

        var selectedOption =
            this.options[this.selectedIndex];

        var remaining =
            selectedOption.getAttribute("data-remaining");

        var note =
            document.getElementById("remainingNote");

        if (remaining) {

            note.innerHTML =
                "Remaining amount available: Rs. "
                + parseFloat(remaining).toFixed(2);

            document.getElementById("amount").max =
                parseFloat(remaining);

        } else {

            note.innerHTML = "";

            document.getElementById("amount").removeAttribute("max");
        }

    });


/*
 * Prevent amount greater than remaining allocation
 */

function validateExpenditure() {

    var allocationSelect =
        document.getElementById("allocationId");

    var amountInput =
        document.getElementById("amount");

    var selectedOption =
        allocationSelect.options[
            allocationSelect.selectedIndex
        ];

    if (!selectedOption) {
        return false;
    }

    var remaining =
        parseFloat(
            selectedOption.getAttribute("data-remaining")
        );

    var amount =
        parseFloat(amountInput.value);

    if (!isNaN(remaining)
            && !isNaN(amount)
            && amount > remaining) {

        alert(
            "Expenditure amount cannot be greater than the remaining allocation amount of Rs. "
            + remaining.toFixed(2)
        );

        return false;
    }

    return true;
}

</script>

</body>

</html>