<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%

String userRole = (String) session.getAttribute("userRole");

Integer userIdObj =
    (Integer) session.getAttribute("userId");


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

String ngoName = "";
String registrationNumber = "";
String phone = "";
String address = "";
String city = "";
String state = "";
String ngoEmail = "";

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;


try {

    con = DBConnection.getConnection();

    if (con != null) {


        /* =====================================================
           USER ACCOUNT INFORMATION
        ====================================================== */

        String userSql =
            "SELECT name, email " +
            "FROM users " +
            "WHERE id = ?";


        ps = con.prepareStatement(userSql);

        ps.setInt(1, userId);

        rs = ps.executeQuery();


        if (rs.next()) {

            userName =
                rs.getString("name");

            userEmail =
                rs.getString("email");
        }


        rs.close();
        ps.close();


        /* =====================================================
           REAL NGO INFORMATION
        ====================================================== */

        String ngoSql =
            "SELECT ngo_name, registration_number, " +
            "email, phone, address, city, state " +
            "FROM ngos " +
            "WHERE user_id = ?";


        ps = con.prepareStatement(ngoSql);

        ps.setInt(1, userId);

        rs = ps.executeQuery();


        if (rs.next()) {

            ngoName =
                rs.getString("ngo_name");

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
        }
    }

}
catch (Exception e) {

    e.printStackTrace();

}
finally {

    try {

        if (rs != null)
            rs.close();

    }
    catch (Exception e) {}


    try {

        if (ps != null)
            ps.close();

    }
    catch (Exception e) {}


    try {

        if (con != null)
            con.close();

    }
    catch (Exception e) {}
}


/* =====================================================
   FALLBACK DATA
====================================================== */

if (ngoEmail == null
        || ngoEmail.trim().isEmpty()) {

    ngoEmail = userEmail;
}


if (userName == null
        || userName.trim().isEmpty()) {

    userName = "Not Available";
}


if (ngoName == null
        || ngoName.trim().isEmpty()) {

    ngoName = "NGO";
}


/* =====================================================
   LOCATION
====================================================== */

String location = "";


if (city != null
        && !city.trim().isEmpty()) {

    location = city.trim();
}


if (state != null
        && !state.trim().isEmpty()) {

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

<title>
    Account Settings | Sahyog Foundation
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
   ACCOUNT SECTION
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


.section-heading h2 {
    color: #26452c;
    font-size: 16px;
    font-weight: 700;
}


.section-heading p {
    color: #68766c;
    font-size: 13px;
    margin-top: 5px;
}


/* =========================================================
   SECTION CONTENT
========================================================= */

.section-content {
    padding: 0;
}


/* =========================================================
   INFORMATION GRID
========================================================= */

.info-grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 18px;
}


.info-card {
    border: 1px solid #dfe7e1;

    border-radius: 11px;

    padding: 18px;

    background: #fbfdfb;
}


.info-label {
    font-size: 12px;

    color: #718077;

    margin-bottom: 7px;

    text-transform: uppercase;

    letter-spacing: 0.4px;

    font-weight: bold;
}


.info-value {
    font-size: 15px;

    color: #26352B;

    font-weight: 600;

    word-break: break-word;
}


.info-card.full {
    grid-column: 1 / -1;
}


/* =========================================================
   ACCOUNT STATUS
========================================================= */

.account-status-box {
    display: flex;

    align-items: center;

    justify-content: space-between;

    gap: 20px;

    padding: 20px;

    border: 1px solid #dce8de;

    background: #f7fbf7;

    border-radius: 11px;
}


.status-left {
    display: flex;

    align-items: center;

    gap: 15px;
}


.status-icon {
    width: 48px;
    height: 48px;

    border-radius: 50%;

    background: #e7f1e9;

    color: #355e3b;

    display: flex;

    align-items: center;

    justify-content: center;

    font-size: 22px;

    font-weight: bold;
}


.status-title {
    margin: 0 0 5px;

    font-size: 16px;

    color: #26352B;
}


.status-text {
    margin: 0;

    font-size: 13px;

    color: #718077;
}


.status-badge {
    background: #e4f2e6;

    color: #2f7040;

    border: 1px solid #bcd8c2;

    padding: 8px 15px;

    border-radius: 20px;

    font-size: 12px;

    font-weight: bold;
}


/* =========================================================
   PASSWORD & SECURITY
========================================================= */

.security-box {
    display: grid;

    grid-template-columns: 1fr 1fr;

    gap: 25px;
}


.security-info {
    padding: 20px;

    border: 1px solid #dfe7e1;

    border-radius: 11px;

    background: #fbfdfb;
}


.security-info h3 {
    margin: 0 0 8px;

    color: #355e3b;

    font-size: 17px;
}


.security-info p {
    margin: 0;

    color: #6f7d73;

    font-size: 13px;

    line-height: 1.6;
}


.password-form {
    padding: 20px;

    border: 1px solid #dfe7e1;

    border-radius: 11px;

    background: #ffffff;
}


.password-form h3 {
    margin: 0 0 18px;

    color: #355e3b;

    font-size: 17px;
}


.form-group {
    margin-bottom: 15px;
}


.form-group label {
    display: block;

    margin-bottom: 7px;

    font-size: 13px;

    font-weight: bold;

    color: #405148;
}


.form-group input {
    width: 100%;

    padding: 11px 13px;

    border: 1px solid #ccd8ce;

    border-radius: 8px;

    font-size: 14px;

    outline: none;

    background: #ffffff;
}


.form-group input:focus {
    border-color: #5f8d6e;

    box-shadow:
        0 0 0 3px rgba(95,141,110,0.10);
}


.password-btn {
    border: none;

    background: #355e3b;

    color: #ffffff;

    padding: 11px 20px;

    border-radius: 8px;

    font-size: 13px;

    font-weight: bold;

    cursor: pointer;
}


.password-btn:hover {
    background: #294d31;
}


.password-note {
    margin-top: 10px;

    font-size: 11px;

    color: #7b877f;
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

    .info-grid,
    .security-box {

        grid-template-columns: 1fr;
    }


    .account-status-box {

        align-items: flex-start;

        flex-direction: column;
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


    .info-grid {
        grid-template-columns: 1fr;
    }


    .info-card.full {
        grid-column: auto;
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


        <a href="<%= request.getContextPath() %>/ngo-profile.jsp">

            <span class="menu-icon">
                &#9786;
            </span>

            Profile

        </a>


        <a href="<%= request.getContextPath() %>/ngo-account-settings.jsp"
           class="active">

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
            Account Settings
        </h2>

        <p>
            Manage your NGO account information and password security.
        </p>

    </div>


    <!-- =====================================================
         PERSONAL INFORMATION
    ====================================================== -->

    <div class="dashboard-section">

        <div class="section-heading">

            <div>

                <h2>
                    Personal Information
                </h2>

                <p>
                    Your registered account and contact information
                </p>

            </div>

        </div>


        <div class="section-content">

            <div class="info-grid">


                <div class="info-card">

                    <div class="info-label">
                        Full Name
                    </div>

                    <div class="info-value">

                        <%= userName != null
                            && !userName.trim().isEmpty()
                            ? userName
                            : "Not Available" %>

                    </div>

                </div>


                <div class="info-card">

                    <div class="info-label">
                        Email Address
                    </div>

                    <div class="info-value">

                        <%= userEmail != null
                            && !userEmail.trim().isEmpty()
                            ? userEmail
                            : "Not Available" %>

                    </div>

                </div>


                <div class="info-card">

                    <div class="info-label">
                        Contact Person
                    </div>

                    <div class="info-value">

                        <%= userName != null
                            && !userName.trim().isEmpty()
                            ? userName
                            : "Not Available" %>

                    </div>

                </div>


                <div class="info-card">

                    <div class="info-label">
                        Mobile Number
                    </div>

                    <div class="info-value">

                        <%= phone != null
                            && !phone.trim().isEmpty()
                            ? phone
                            : "Not Available" %>

                    </div>

                </div>


            </div>

        </div>

    </div>


    <!-- =====================================================
         ORGANIZATION INFORMATION
    ====================================================== -->

    <div class="dashboard-section">

        <div class="section-heading">

            <div>

                <h2>
                    Organization Information
                </h2>

                <p>
                    Registered information associated with your NGO
                </p>

            </div>

        </div>


        <div class="section-content">

            <div class="info-grid">


                <div class="info-card">

                    <div class="info-label">
                        NGO Name
                    </div>

                    <div class="info-value">

                        <%= ngoName != null
                            && !ngoName.trim().isEmpty()
                            ? ngoName
                            : "Not Available" %>

                    </div>

                </div>


                <div class="info-card">

                    <div class="info-label">
                        Registration Number
                    </div>

                    <div class="info-value">

                        <%= registrationNumber != null
                            && !registrationNumber.trim().isEmpty()
                            ? registrationNumber
                            : "Not Available" %>

                    </div>

                </div>


                <div class="info-card">

                    <div class="info-label">
                        NGO Email
                    </div>

                    <div class="info-value">

                        <%= ngoEmail != null
                            && !ngoEmail.trim().isEmpty()
                            ? ngoEmail
                            : "Not Available" %>

                    </div>

                </div>


                <div class="info-card">

                    <div class="info-label">
                        Location
                    </div>

                    <div class="info-value">

                        <%= location != null
                            && !location.trim().isEmpty()
                            ? location
                            : "Not Available" %>

                    </div>

                </div>


                <div class="info-card full">

                    <div class="info-label">
                        Registered Address
                    </div>

                    <div class="info-value">

                        <%= address != null
                            && !address.trim().isEmpty()
                            ? address
                            : "Not Available" %>

                    </div>

                </div>


            </div>

        </div>

    </div>


    <!-- =====================================================
         ACCOUNT INFORMATION
    ====================================================== -->

    <div class="dashboard-section">

        <div class="section-heading">

            <div>

                <h2>
                    Account Information
                </h2>

                <p>
                    Current status of your Sahyog Foundation account
                </p>

            </div>

        </div>


        <div class="section-content">

            <div class="account-status-box">


                <div class="status-left">

                    <div class="status-icon">
                        &#10003;
                    </div>


                    <div>

                        <h3 class="status-title">
                            NGO Account
                        </h3>

                        <p class="status-text">
                            Your account is registered as an NGO member
                            on the Sahyog Foundation portal.
                        </p>

                    </div>

                </div>


                <div class="status-badge">
                    ACTIVE
                </div>


            </div>

        </div>

    </div>


    <!-- =====================================================
         PASSWORD & SECURITY
    ====================================================== -->

    <div class="dashboard-section">

        <div class="section-heading">

            <div>

                <h2>
                    Password &amp; Security
                </h2>

                <p>
                    Keep your account protected with a secure password
                </p>

            </div>

        </div>


        <div class="section-content">

            <div class="security-box">


                <div class="security-info">

                    <h3>
                        Account Security
                    </h3>

                    <p>
                        Your account password helps protect your NGO
                        information and portal access. For better security,
                        use a strong password and avoid sharing it with others.
                    </p>

                    <br>

                    <p>
                        If you believe that your password is no longer secure,
                        you can change it using the password form.
                    </p>

                </div>


                <div class="password-form">

                    <h3>
                        Change Password
                    </h3>


                    <form action="#"
                          method="post"
                          onsubmit="return validatePassword();">


                        <div class="form-group">

                            <label for="currentPassword">
                                Current Password
                            </label>

                            <input type="password"
                                   id="currentPassword"
                                   name="currentPassword"
                                   placeholder="Enter current password"
                                   required>

                        </div>


                        <div class="form-group">

                            <label for="newPassword">
                                New Password
                            </label>

                            <input type="password"
                                   id="newPassword"
                                   name="newPassword"
                                   placeholder="Enter new password"
                                   minlength="6"
                                   required>

                        </div>


                        <div class="form-group">

                            <label for="confirmPassword">
                                Confirm New Password
                            </label>

                            <input type="password"
                                   id="confirmPassword"
                                   name="confirmPassword"
                                   placeholder="Confirm new password"
                                   minlength="6"
                                   required>

                        </div>


                        <button type="submit"
                                class="password-btn">

                            Update Password

                        </button>


                        <div class="password-note">

                            Use at least 6 characters for your new password.

                        </div>


                    </form>

                </div>


            </div>

        </div>

    </div>


</div>


<!-- =========================================================
     FOOTER
========================================================= -->

<div class="footer">

    © 2026 Sahyog Foundation.
    All Rights Reserved.
    |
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


function validatePassword() {

    var newPassword =
        document.getElementById("newPassword").value;

    var confirmPassword =
        document.getElementById("confirmPassword").value;


    if (newPassword.length < 6) {

        alert(
            "New password must contain at least 6 characters."
        );

        return false;
    }


    if (newPassword !== confirmPassword) {

        alert(
            "New password and confirm password do not match."
        );

        return false;
    }


    return true;
}

</script>


</body>

</html>