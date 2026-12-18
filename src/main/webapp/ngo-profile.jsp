<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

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

String userName = "";
String userEmail = "";

int ngoId = 0;
String ngoName = "";
String registrationNumber = "";
String phone = "";
String address = "";
String city = "";
String state = "";
String ngoEmail = "";
String description = "";

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {

    con = DBConnection.getConnection();

    if (con != null) {

        /*
         * GET USER DETAILS
         */
        String userSql =
            "SELECT name, email " +
            "FROM users " +
            "WHERE id = ?";

        ps = con.prepareStatement(userSql);
        ps.setInt(1, userId);

        rs = ps.executeQuery();

        if (rs.next()) {

            userName = rs.getString("name");
            userEmail = rs.getString("email");
        }

        rs.close();
        ps.close();


        /*
         * GET REAL NGO DETAILS
         * FROM ngos TABLE
         */
        String ngoSql =
            "SELECT ngo_id, ngo_name, registration_number, " +
            "email, phone, address, city, state, description " +
            "FROM ngos " +
            "WHERE user_id = ?";

        ps = con.prepareStatement(ngoSql);
        ps.setInt(1, userId);

        rs = ps.executeQuery();

        if (rs.next()) {

            ngoId = rs.getInt("ngo_id");

            ngoName = rs.getString("ngo_name");

            registrationNumber =
                rs.getString("registration_number");

            ngoEmail =
                rs.getString("email");

            phone =
                rs.getString("phone");

            address =
                rs.getString("address");

            city =
                rs.getString("city");

            state =
                rs.getString("state");

            description =
                rs.getString("description");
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


/*
 * FALLBACK DATA
 */

if (ngoEmail == null || ngoEmail.trim().isEmpty()) {
    ngoEmail = userEmail;
}

if (userName == null || userName.trim().isEmpty()) {
    userName = "-";
}

if (ngoName == null || ngoName.trim().isEmpty()) {
    ngoName = "NGO";
}

String location = "";

if (city != null && !city.trim().isEmpty()) {
    location = city.trim();
}

if (state != null && !state.trim().isEmpty()) {

    if (!location.isEmpty()) {
        location += ", ";
    }

    location += state.trim();
}
%>


<!DOCTYPE html>

<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>NGO Profile | Sahyog Foundation</title>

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
   PROFILE SECTION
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
   PROFILE GRID
========================================================= */

.profile-grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 18px;
}


/* =========================================================
   PROFILE CARD
========================================================= */

.profile-card {
    background: #fafcfb;
    border: 1px solid #d9e1da;
    border-radius: 13px;
    padding: 20px;
    min-height: 95px;
}

.profile-label {
    color: #7b847d;
    font-size: 11px;
    font-weight: 700;
    margin-bottom: 8px;
    text-transform: uppercase;
}

.profile-value {
    color: #26352a;
    font-size: 14px;
    font-weight: 600;
    line-height: 1.5;
    word-break: break-word;
}

.profile-card.full-width {
    grid-column: 1 / -1;
}


/* =========================================================
   PROFILE HEADER
========================================================= */

.profile-header {
    display: flex;
    align-items: center;
    gap: 20px;

    padding: 22px;
    margin-bottom: 24px;

    background: #f8faf8;
    border: 1px solid #d9e1da;
    border-radius: 13px;
}

.profile-avatar {
    width: 72px;
    height: 72px;
    border-radius: 50%;

    background: #e7f1e9;
    color: #355e3b;

    display: flex;
    align-items: center;
    justify-content: center;

    font-size: 30px;
    font-weight: bold;
}

.profile-header-text h3 {
    color: #355e3b;
    font-size: 21px;
    margin-bottom: 6px;
}

.profile-header-text p {
    color: #7b837d;
    font-size: 12px;
}


/* =========================================================
   STATUS
========================================================= */

.status-box {
    display: inline-block;

    padding: 7px 13px;
    border-radius: 20px;

    background: #e7f1e9;
    color: #355e3b;

    font-size: 11px;
    font-weight: 700;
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

@media (max-width: 750px) {

    .navbar {
        padding-left: 78px;
    }

    .main-content {
        padding-left: 4%;
        padding-right: 4%;
    }

    .profile-grid {
        grid-template-columns: 1fr;
    }

    .profile-card.full-width {
        grid-column: auto;
    }

    .profile-header {
        align-items: flex-start;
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

    .profile-header {
        flex-direction: column;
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


        <a href="<%= request.getContextPath() %>/ngo-profile.jsp"
           class="active">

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
            NGO Profile
        </h2>

        <p>
            View your registered NGO information and account details.
        </p>

    </div>


    <!-- =====================================================
         PROFILE HEADER
    ====================================================== -->

    <section class="dashboard-section">

        <div class="profile-header">

            <div class="profile-avatar">
                &#9786;
            </div>

            <div class="profile-header-text">

                <h3>
                    <%= ngoName %>
                </h3>

                <p>
                    NGO Management Portal
                </p>

                <br>

                <span class="status-box">
                    NGO ACCOUNT
                </span>

            </div>

        </div>


        <!-- =================================================
             NGO INFORMATION
        ================================================== -->

        <div class="section-heading">

            <div class="section-heading-icon">
                &#128196;
            </div>

            <h3>
                NGO Information
            </h3>

        </div>


        <div class="profile-grid">


            <div class="profile-card">

                <div class="profile-label">
                    NGO Name
                </div>

                <div class="profile-value">

                    <%= ngoName != null
                        && !ngoName.trim().isEmpty()
                        ? ngoName
                        : "-" %>

                </div>

            </div>


            <div class="profile-card">

                <div class="profile-label">
                    Registration Number
                </div>

                <div class="profile-value">

                    <%= registrationNumber != null
                        && !registrationNumber.trim().isEmpty()
                        ? registrationNumber
                        : "-" %>

                </div>

            </div>


            <div class="profile-card">

                <div class="profile-label">
                    Contact Person
                </div>

                <div class="profile-value">

                    <%= userName != null
                        && !userName.trim().isEmpty()
                        ? userName
                        : "-" %>

                </div>

            </div>


            <div class="profile-card">

                <div class="profile-label">
                    Email
                </div>

                <div class="profile-value">

                    <%= ngoEmail != null
                        && !ngoEmail.trim().isEmpty()
                        ? ngoEmail
                        : "-" %>

                </div>

            </div>


            <div class="profile-card">

                <div class="profile-label">
                    Mobile Number
                </div>

                <div class="profile-value">

                    <%= phone != null
                        && !phone.trim().isEmpty()
                        ? phone
                        : "-" %>

                </div>

            </div>


            <div class="profile-card">

                <div class="profile-label">
                    Location
                </div>

                <div class="profile-value">

                    <%= location != null
                        && !location.trim().isEmpty()
                        ? location
                        : "-" %>

                </div>

            </div>


            <div class="profile-card full-width">

                <div class="profile-label">
                    Address
                </div>

                <div class="profile-value">

                    <%= address != null
                        && !address.trim().isEmpty()
                        ? address
                        : "-" %>

                </div>

            </div>


            <div class="profile-card full-width">

                <div class="profile-label">
                    Description
                </div>

                <div class="profile-value">

                    <%= description != null
                        && !description.trim().isEmpty()
                        ? description
                        : "-" %>

                </div>

            </div>

        </div>

    </section>


    <!-- =====================================================
         ACCOUNT INFORMATION
    ====================================================== -->

    <section class="dashboard-section">

        <div class="section-heading">

            <div class="section-heading-icon">
                &#9786;
            </div>

            <h3>
                Account Information
            </h3>

        </div>


        <div class="profile-grid">


            <div class="profile-card">

                <div class="profile-label">
                    Account Name
                </div>

                <div class="profile-value">

                    <%= userName != null
                        && !userName.trim().isEmpty()
                        ? userName
                        : "-" %>

                </div>

            </div>


            <div class="profile-card">

                <div class="profile-label">
                    Login Email
                </div>

                <div class="profile-value">

                    <%= userEmail != null
                        && !userEmail.trim().isEmpty()
                        ? userEmail
                        : "-" %>

                </div>

            </div>


            <div class="profile-card">

                <div class="profile-label">
                    User Role
                </div>

                <div class="profile-value">
                    NGO
                </div>

            </div>


            <div class="profile-card">

                <div class="profile-label">
                    Account Status
                </div>

                <div class="profile-value">

                    <span class="status-box">
                        ACTIVE
                    </span>

                </div>

            </div>

        </div>

    </section>


</div>


<!-- =========================================================
     FOOTER
========================================================= -->

<div class="footer">

    Sahyog Foundation &copy; 2026
    |
    NGO Management Portal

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

</html>