<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<!DOCTYPE html>

<html>

<head>

<meta charset="UTF-8">

<title>Cause Requests - Sahyog Foundation</title>

<style>

* {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
}

body {
    font-family: Arial, sans-serif;
    background: linear-gradient(135deg, #F4F8F3, #FAF6EC);
    color: #26352B;
    min-height: 100vh;
    display: flex;
    flex-direction: column;
}

/* ================= SIDEBAR BUTTON ================= */

.menu-btn {
    position: fixed;
    top: 20px;
    left: 20px;
    width: 46px;
    height: 46px;
    border: none;
    border-radius: 10px;
    background: #355E3B;
    color: white;
    font-size: 23px;
    cursor: pointer;
    z-index: 1001;
    box-shadow: 0 5px 15px rgba(0,0,0,0.15);
}

.menu-btn:hover {
    background: #4E765A;
}

/* ================= SIDEBAR ================= */

.sidebar {
    position: fixed;
    top: 0;
    left: -280px;
    width: 280px;
    height: 100vh;
    background: linear-gradient(180deg, #355E3B, #4E765A);
    padding: 85px 22px 22px;
    z-index: 1000;
    box-shadow: 5px 0 25px rgba(0,0,0,0.18);
    transition: 0.3s ease;
    display: flex;
    flex-direction: column;
}

.sidebar.active {
    left: 0;
}

.sidebar h2 {
    color: #FFFFFF;
    font-size: 23px;
    font-weight: 800;
    margin-bottom: 7px;
}

.sidebar p {
    color: #E4EFE4;
    font-size: 13px;
    font-weight: 500;
    margin-bottom: 17px;
}

.sidebar-divider {
    width: 100%;
    height: 2px;
    background: rgba(255,255,255,0.75);
    margin-bottom: 17px;
    border-radius: 4px;
}

.sidebar-menu {
    flex: 1;
    overflow-y: auto;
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
    transition: 0.2s;
}

.sidebar a:hover {
    background: rgba(255,255,255,0.13);
    color: #FFFFFF;
}

.sidebar a.active {
    background: #E7F1E9;
    color: #355E3B;
}

/* ================= ICONS ================= */

.menu-icon {
    width: 21px;
    height: 21px;
    border: 1.8px solid currentColor;
    border-radius: 5px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
}

.dashboard-icon::before {
    content: "";
    width: 7px;
    height: 7px;
    border: 1.5px solid currentColor;
    border-radius: 2px;
}

.users-icon {
    border-radius: 50%;
}

.users-icon::before {
    content: "";
    width: 7px;
    height: 7px;
    border: 1.5px solid currentColor;
    border-radius: 50%;
}

.verification-icon {
    border-radius: 50%;
}

.verification-icon::before {
    content: "✓";
    font-size: 13px;
    font-weight: bold;
}

.cause-icon::before {
    content: "≡";
    font-size: 16px;
    font-weight: bold;
}

.donation-icon {
    border-radius: 50%;
}

.donation-icon::before {
    content: "₹";
    font-size: 12px;
    font-weight: bold;
}

.wallet-icon::before {
    content: "₹";
    font-size: 12px;
    font-weight: bold;
}

.expenditure-icon::before {
    content: "▤";
    font-size: 13px;
}

.report-icon::before {
    content: "▥";
    font-size: 13px;
}

.activity-icon::before {
    content: "↗";
    font-size: 14px;
    font-weight: bold;
}

/* ================= LOGOUT ================= */

.logout-wrapper {
    margin-top: 10px;
    padding-top: 15px;
    border-top: 2px solid rgba(255,255,255,0.45);
}

.logout-icon {
    border: none;
}

.logout-icon::before {
    content: "↪";
    font-size: 18px;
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

/* ================= NAVBAR ================= */

nav {
    width: 100%;
    min-height: 98px;
    background: #FFFFFF;
    padding: 16px 6%;
    display: flex;
    justify-content: space-between;
    align-items: center;
    border-bottom: 1px solid #DCE5DC;
    box-shadow: 0 2px 12px rgba(53,94,59,0.06);
}

.brand {
    display: flex;
    align-items: center;
    gap: 16px;
    text-decoration: none;
}

.brand-icon {
    width: 60px;
    height: 60px;
    border-radius: 50%;
    background: #E8F2E8;
    display: flex;
    align-items: center;
    justify-content: center;
}

.brand-heart {
    width: 18px;
    height: 18px;
    background: #355E3B;
    position: relative;
    transform: rotate(-45deg);
    border-radius: 3px;
}

.brand-heart::before {
    content: "";
    position: absolute;
    width: 18px;
    height: 18px;
    background: #355E3B;
    border-radius: 50%;
    top: -9px;
    left: 0;
}

.brand-heart::after {
    content: "";
    position: absolute;
    width: 18px;
    height: 18px;
    background: #355E3B;
    border-radius: 50%;
    top: 0;
    left: 9px;
}

.brand-text {
    display: flex;
    flex-direction: column;
}

.brand-name {
    color: #355E3B;
    font-size: 29px;
    font-weight: 800;
    line-height: 1;
}

.brand-subtitle {
    color: #5F8D6E;
    font-size: 15px;
    font-weight: 600;
    margin-top: 6px;
}

.nav-links {
    display: flex;
    align-items: center;
    gap: 25px;
}

.nav-links a {
    text-decoration: none;
    color: #355E3B;
    font-weight: 600;
    font-size: 14px;
}

.logout {
    background: #EEF4EE;
    padding: 9px 15px;
    border-radius: 8px;
    border: 1px solid #D9E5D9;
}

/* ================= MAIN ================= */

.container {
    width: 88%;
    max-width: 1250px;
    margin: 40px auto;
    flex: 1;
}

/* ================= HEADER ================= */

.welcome {
    position: relative;
    background: linear-gradient(
        135deg,
        #355E3B,
        #4F7D5A,
        #5F8D6E
    );
    border-radius: 20px;
    padding: 30px 34px 27px;
    margin-bottom: 32px;
    overflow: hidden;
    box-shadow: 0 10px 28px rgba(53,94,59,0.18);
}

.welcome::before {
    content: "";
    position: absolute;
    width: 6px;
    height: calc(100% - 42px);
    left: 0;
    top: 21px;
    background: #DCEBDD;
    border-radius: 0 5px 5px 0;
}

.welcome-content {
    position: relative;
    z-index: 2;
}

.welcome h1 {
    color: white;
    font-size: 36px;
    font-weight: 800;
    margin-bottom: 10px;
}

.welcome p {
    color: #EDF5ED;
    font-size: 16px;
    line-height: 1.7;
}

.welcome-line {
    height: 2px;
    width: 100%;
    background: rgba(255,255,255,0.40);
    margin-top: 21px;
}

/* ================= CARD ================= */

.table-card {
    background: #FFFFFF;
    border: 1px solid #D8E1D8;
    border-radius: 18px;
    padding: 24px;
    box-shadow: 0 8px 25px rgba(53,94,59,0.07);
    overflow: hidden;
}

.table-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 20px;
    gap: 20px;
}

.table-title-area {
    display: flex;
    flex-direction: column;
    gap: 5px;
}

.table-title {
    color: #355E3B;
    font-size: 21px;
    font-weight: 800;
}

.table-subtitle {
    color: #7A857D;
    font-size: 12px;
}

.request-badge {
    background: #EEF5EE;
    color: #355E3B;
    border: 1px solid #D8E5D8;
    padding: 7px 13px;
    border-radius: 20px;
    font-size: 11px;
    font-weight: 700;
}

/* ================= TABLE ================= */

.table-wrapper {
    width: 100%;
    overflow-x: auto;
    border: 1px solid #D5DED5;
    border-radius: 13px;
}

table {
    width: 100%;
    border-collapse: separate;
    border-spacing: 0;
    min-width: 1050px;
}

thead {
    background: #355E3B;
    color: #FFFFFF;
}

th {
    padding: 15px 13px;
    text-align: left;
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
    white-space: nowrap;
    border-right: 1px solid rgba(255,255,255,0.22);
}

th:last-child {
    border-right: none;
}

td {
    padding: 15px 13px;
    font-size: 13px;
    color: #4A564D;
    vertical-align: middle;
    line-height: 1.45;
    border-right: 1px solid #DDE5DD;
    border-bottom: 1px solid #E1E7E1;
}

td:last-child {
    border-right: none;
}

tbody tr:nth-child(even) {
    background: #FAFCF9;
}

tbody tr:hover {
    background: #F1F7F1;
}

/* ================= REQUEST ID ================= */

.request-id {
    display: inline-flex;
    background: #F0F5F0;
    color: #355E3B;
    border: 1px solid #DCE7DC;
    border-radius: 7px;
    padding: 6px 9px;
    font-size: 11px;
    font-weight: 800;
}

/* ================= NGO ================= */

.organization-name {
    color: #26352B;
    font-size: 13px;
    font-weight: 700;
    margin-bottom: 3px;
}

.organization-type {
    color: #7B867D;
    font-size: 10px;
    font-weight: 600;
    text-transform: uppercase;
}

/* ================= CAUSE ================= */

.cause-name {
    color: #355E3B;
    font-weight: 700;
    font-size: 13px;
    max-width: 180px;
}

.description {
    color: #59665D;
    font-size: 12px;
    max-width: 220px;
}

/* ================= AMOUNT ================= */

.amount {
    color: #355E3B;
    font-size: 13px;
    font-weight: 800;
    white-space: nowrap;
}

/* ================= DATE ================= */

.date {
    color: #657168;
    font-size: 12px;
    white-space: nowrap;
}

/* ================= STATUS ================= */

.status {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 6px 10px;
    border-radius: 20px;
    font-size: 10px;
    font-weight: 800;
    text-transform: uppercase;
    white-space: nowrap;
}

.status::before {
    content: "";
    width: 6px;
    height: 6px;
    border-radius: 50%;
    background: currentColor;
}

.status-pending {
    background: #FFF4D6;
    color: #856404;
    border: 1px solid #F0DEAA;
}

.status-approved {
    background: #E0F1E3;
    color: #2F6338;
    border: 1px solid #C9E2CD;
}

.status-rejected {
    background: #F8E2E2;
    color: #8A3D3D;
    border: 1px solid #EACACA;
}

/* ================= ACTION BUTTONS ================= */

.actions {
    display: flex;
    align-items: center;
    gap: 7px;
    flex-wrap: wrap;
    min-width: 190px;
}

.action-btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    text-decoration: none;
    border-radius: 7px;
    padding: 9px 12px;
    font-size: 10px;
    font-weight: 800;
    cursor: pointer;
    transition: 0.2s ease;
    white-space: nowrap;
}

/* APPROVE */

.approve-btn {
    background: #355E3B;
    color: #FFFFFF !important;
    border: 1px solid #355E3B;
}

.approve-btn:hover {
    background: #294A2E;
    transform: translateY(-1px);
}

/* REJECT */

.reject-btn {
    background: #F7E9E9;
    color: #8A3D3D !important;
    border: 1px solid #E9D2D2;
}

.reject-btn:hover {
    background: #F0DADA;
    transform: translateY(-1px);
}

/* ================= EMPTY ================= */

.empty-box {
    text-align: center;
    padding: 60px 20px;
    color: #69756C;
}

.empty-icon {
    width: 52px;
    height: 52px;
    margin: 0 auto 15px;
    border-radius: 50%;
    background: #EEF4EE;
    border: 1px solid #D9E5D9;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #5F8D6E;
    font-size: 25px;
}

.empty-icon::before {
    content: "✓";
}

.empty-box h3 {
    color: #355E3B;
    font-size: 19px;
    margin-bottom: 8px;
}

.empty-box p {
    font-size: 13px;
    color: #7A857D;
}

/* ================= FOOTER ================= */

.footer {
    width: 100%;
    text-align: center;
    padding: 20px 20px 24px;
    color: #78837A;
    font-size: 12px;
    margin-top: auto;
}

/* ================= RESPONSIVE ================= */

@media (max-width: 700px) {

    nav {
        padding: 18px 20px;
    }

    .brand-icon {
        width: 50px;
        height: 50px;
    }

    .brand-name {
        font-size: 24px;
    }

    .brand-subtitle {
        font-size: 13px;
    }

    .container {
        width: 92%;
        margin: 25px auto;
    }

    .welcome {
        padding: 25px 22px;
    }

    .welcome h1 {
        font-size: 27px;
    }

    .welcome p {
        font-size: 14px;
    }

    .table-card {
        padding: 17px;
    }

}

</style>

</head>

<body>

<!-- ================= MENU BUTTON ================= -->

<button class="menu-btn" onclick="toggleMenu()">☰</button>

<div class="overlay" id="overlay" onclick="toggleMenu()"></div>


<!-- ================= SIDEBAR ================= -->

<div class="sidebar" id="sidebar">

    <h2>Sahyog Foundation</h2>

    <p>Admin Management Portal</p>

    <div class="sidebar-divider"></div>

    <div class="sidebar-menu">

        <a href="admin-dashboard.jsp">

            <span class="menu-icon dashboard-icon"></span>

            Dashboard

        </a>

        <a href="user-management.jsp">

            <span class="menu-icon users-icon"></span>

            User Management

        </a>

        <a href="ngo-verification.jsp">

            <span class="menu-icon verification-icon"></span>

            NGO Verification

        </a>

        <a href="cause-requests.jsp" class="active">

            <span class="menu-icon cause-icon"></span>

            Cause Requests

        </a>

        <a href="admin-donation-history.jsp">

            <span class="menu-icon donation-icon"></span>

            Donations

        </a>

        <a href="admin-fund-allocation.jsp">

            <span class="menu-icon wallet-icon"></span>

            Fund Allocation

        </a>

        <a href="expenditure.jsp">

            <span class="menu-icon expenditure-icon"></span>

            Expenditure

        </a>

        <a href="reports.jsp">

            <span class="menu-icon report-icon"></span>

            Reports

        </a>

        <a href="activities.jsp">

            <span class="menu-icon activity-icon"></span>

            Activities

        </a>

    </div>

    <div class="logout-wrapper">

        <a href="login.jsp">

            <span class="menu-icon logout-icon"></span>

            Logout

        </a>

    </div>

</div>


<!-- ================= NAVBAR ================= -->

<nav>

    <a href="index.jsp" class="brand">

        <div class="brand-icon">

            <div class="brand-heart"></div>

        </div>

        <div class="brand-text">

            <div class="brand-name">

                Sahyog

            </div>

            <div class="brand-subtitle">

                Foundation

            </div>

        </div>

    </a>

    <div class="nav-links">

        <a href="login.jsp" class="logout">

            Logout

        </a>

    </div>

</nav>


<!-- ================= MAIN ================= -->

<div class="container">

    <div class="welcome">

        <div class="welcome-content">

            <h1>

                Cause Requests

            </h1>

            <p>

                Review and manage funding requests submitted by NGOs.

            </p>

        </div>

        <div class="welcome-line"></div>

    </div>


    <section class="table-card">

        <div class="table-top">

            <div class="table-title-area">

                <div class="table-title">

                    NGO Funding Requests

                </div>

                <div class="table-subtitle">

                    Review submitted NGO funding requests and update their status.

                </div>

            </div>

            <div class="request-badge">

                NGO Requests

            </div>

        </div>


<%

Connection con = null;

PreparedStatement ps = null;

ResultSet rs = null;

boolean hasRecords = false;

try {

    con = DBConnection.getConnection();

    if (con == null) {

        throw new Exception("Database connection failed.");

    }

    String sql =

        "SELECT " +

        "fr.request_id, " +

        "fr.ngo_id, " +

        "n.ngo_name, " +

        "fr.cause_title, " +

        "fr.cause_description, " +

        "fr.requested_amount, " +

        "fr.request_date, " +

        "fr.status " +

        "FROM ngo_funding_requests fr " +

        "INNER JOIN ngos n ON fr.ngo_id = n.ngo_id " +

        "ORDER BY fr.request_id DESC";

    ps = con.prepareStatement(sql);

    rs = ps.executeQuery();

%>


        <div class="table-wrapper">

            <table>

                <thead>

                    <tr>

                        <th>Request ID</th>

                        <th>NGO Name</th>

                        <th>Cause</th>

                        <th>Description</th>

                        <th>Amount</th>

                        <th>Request Date</th>

                        <th>Status</th>

                        <th>Action</th>

                    </tr>

                </thead>

                <tbody>

<%

while (rs.next()) {

    hasRecords = true;

    int requestId = rs.getInt("request_id");

    String ngoName = rs.getString("ngo_name");

    String causeTitle = rs.getString("cause_title");

    String causeDescription = rs.getString("cause_description");

    double requestedAmount = rs.getDouble("requested_amount");

    String requestDate = rs.getString("request_date");

    String status = rs.getString("status");

    if (status == null || status.trim().isEmpty()) {

        status = "PENDING";

    }

    String statusClass = "status-pending";

    if ("APPROVED".equalsIgnoreCase(status)) {

        statusClass = "status-approved";

    } else if ("REJECTED".equalsIgnoreCase(status)) {

        statusClass = "status-rejected";

    }

%>

                    <tr>

                        <!-- REQUEST ID -->

                        <td>

                            <span class="request-id">

                                #REQ-<%= requestId %>

                            </span>

                        </td>


                        <!-- NGO -->

                        <td>

                            <div class="organization-name">

                                <%= ngoName != null ? ngoName : "-" %>

                            </div>

                            <div class="organization-type">

                                NGO

                            </div>

                        </td>


                        <!-- CAUSE -->

                        <td>

                            <div class="cause-name">

                                <%= causeTitle != null ? causeTitle : "-" %>

                            </div>

                        </td>


                        <!-- DESCRIPTION -->

                        <td>

                            <div class="description">

                                <%= causeDescription != null ? causeDescription : "-" %>

                            </div>

                        </td>


                        <!-- AMOUNT -->

                        <td>

                            <span class="amount">

                                ₹ <%= String.format("%.2f", requestedAmount) %>

                            </span>

                        </td>


                        <!-- DATE -->

                        <td>

                            <span class="date">

                                <%= requestDate != null ? requestDate : "-" %>

                            </span>

                        </td>


                        <!-- STATUS -->

                        <td>

                            <span class="status <%= statusClass %>">

                                <%= status %>

                            </span>

                        </td>


                        <!-- ACTION -->

                        <td>

                            <div class="actions">

<%

if ("PENDING".equalsIgnoreCase(status)) {

%>

                                <!-- APPROVE -->

                                <a

                                    href="<%= request.getContextPath() %>/ApproveNGOFundingRequestServlet?id=<%= requestId %>"

                                    class="action-btn approve-btn"

                                    onclick="return confirm('Are you sure you want to approve this funding request?');">

                                    Approve

                                </a>


                                <!-- REJECT -->

                                <a

                                    href="<%= request.getContextPath() %>/RejectNGOFundingRequestServlet?id=<%= requestId %>"

                                    class="action-btn reject-btn"

                                    onclick="return confirm('Are you sure you want to reject this funding request?');">

                                    Reject

                                </a>

<%

} else {

%>

                                <span style="font-size:11px;color:#7A857D;font-weight:600;">

                                    Reviewed

                                </span>

<%

}

%>

                            </div>

                        </td>

                    </tr>

<%

}

if (!hasRecords) {

%>

                    <tr>

                        <td colspan="8">

                            <div class="empty-box">

                                <div class="empty-icon"></div>

                                <h3>

                                    No Funding Requests

                                </h3>

                                <p>

                                    No NGO funding requests have been submitted yet.

                                </p>

                            </div>

                        </td>

                    </tr>

<%

}

} catch (Exception e) {

    e.printStackTrace();

%>

                    <tr>

                        <td colspan="8">

                            <div class="empty-box">

                                <div class="empty-icon">!</div>

                                <h3>

                                    Unable to Load Requests

                                </h3>

                                <p>

                                    Please check the database connection.

                                </p>

                            </div>

                        </td>

                    </tr>

<%

} finally {

    try {

        if (rs != null) {

            rs.close();

        }

    } catch (Exception e) {

    }

    try {

        if (ps != null) {

            ps.close();

        }

    } catch (Exception e) {

    }

    try {

        if (con != null) {

            con.close();

        }

    } catch (Exception e) {

    }

}

%>

                </tbody>

            </table>

        </div>

    </section>

</div>


<!-- ================= FOOTER ================= -->

<footer class="footer">

    © 2026 Sahyog Foundation. All Rights Reserved.

    | Together, We Create Change.

</footer>


<script>

function toggleMenu() {

    document.getElementById("sidebar")
        .classList.toggle("active");

    document.getElementById("overlay")
        .classList.toggle("active");

}

</script>

</body>

</html>