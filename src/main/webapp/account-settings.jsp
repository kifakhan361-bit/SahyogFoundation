<%@ page contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1" %>

<%@ page import="java.sql.*" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
    jakarta.servlet.http.HttpSession userSession = request.getSession(false);

    if (userSession == null || userSession.getAttribute("userEmail") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String loggedInEmail = (String) userSession.getAttribute("userEmail");
    String userName = "";
    String userEmail = loggedInEmail;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {

        con = DBConnection.getConnection();

        ps = con.prepareStatement(
            "SELECT name, email FROM users " +
            "WHERE LOWER(TRIM(email)) = LOWER(TRIM(?)) LIMIT 1"
        );

        ps.setString(1, loggedInEmail);

        rs = ps.executeQuery();

        if (rs.next()) {
            userName = rs.getString("name");
            userEmail = rs.getString("email");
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

    if (userName == null || userName.trim().isEmpty()) {
        userName = "Donor";
    }

    if (userEmail == null) {
        userEmail = loggedInEmail;
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>

<head>

<meta charset="ISO-8859-1">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Account Settings - Sahyog Foundation</title>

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

    background: #F4F8F3;

    color: #26352B;

    min-height: 100vh;
}


/* =========================================================
   HEADER
   ========================================================= */

.donor-header {
    width: 100%;

    height: 98px;

    background: #FFFFFF;

    border-bottom: 1px solid #DCE5DC;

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


/* GREEN CIRCLE */

.donor-header-icon {
    width: 60px;

    height: 60px;

    border-radius: 50%;

    background: #EAF3EB;

    display: flex;

    align-items: center;

    justify-content: center;

    flex-shrink: 0;
}


/* HEART */

.donor-header-icon svg {
    width: 25px;

    height: 25px;

    fill: #355E3B;

    display: block;
}


/* SAHYOG */

.donor-header-brand h2 {
    color: #355E3B;

    font-size: 29px;

    font-weight: 800;

    line-height: 1;

    margin: 0;

    letter-spacing: -0.5px;
}


/* FOUNDATION */

.donor-header-brand span {
    display: block;

    color: #5F8D6E;

    font-size: 15px;

    font-weight: 600;

    margin-top: 7px;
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

    background: rgba(0,0,0,0.35);

    z-index: 999;
}


.overlay.active {
    display: block;
}


/* =========================================================
   MAIN
   ========================================================= */

.main-content {
    max-width: 1100px;

    margin: 0 auto;

    padding: 42px 25px 55px;
}


/* =========================================================
   PAGE HEADER
   ========================================================= */

.page-header {
    background:
        linear-gradient(
            135deg,
            #355E3B,
            #5F8D6E
        );

    border-radius: 16px;

    padding: 30px 34px;

    color: #FFFFFF;

    margin-bottom: 28px;

    box-shadow:
        0 8px 22px rgba(53,94,59,0.12);
}


.page-header h1 {
    margin-bottom: 8px;

    font-size: 30px;

    font-weight: 800;
}


.page-header p {
    color: #EAF3EB;

    font-size: 15px;
}


/* =========================================================
   MESSAGE
   ========================================================= */

.message {
    padding: 14px 17px;

    border-radius: 9px;

    margin-bottom: 22px;

    font-size: 14px;

    font-weight: 600;
}


.success-message {
    background: #E7F1E9;

    color: #355E3B;

    border: 1px solid #C9DDCC;
}


.error-message {
    background: #FBECEC;

    color: #9A3D3D;

    border: 1px solid #E9CACA;
}


/* =========================================================
   GRID
   ========================================================= */

.settings-grid {
    display: grid;

    grid-template-columns: 1fr 1fr;

    gap: 24px;
}


/* =========================================================
   SETTINGS CARD
   ========================================================= */

.settings-card {
    background: #FFFFFF;

    border: 1px solid #DCE5DC;

    border-radius: 15px;

    padding: 28px;

    box-shadow:
        0 5px 18px rgba(53,94,59,0.06);
}


.full-width {
    grid-column: 1 / -1;
}


/* =========================================================
   CARD TITLE
   ========================================================= */

.card-title {
    display: flex;

    align-items: center;

    gap: 12px;

    margin-bottom: 24px;
}


.card-icon {
    width: 42px;

    height: 42px;

    min-width: 42px;

    border-radius: 10px;

    background: #EAF3EB;

    color: #355E3B;

    display: flex;

    align-items: center;

    justify-content: center;
}


.card-icon svg {
    width: 21px;

    height: 21px;

    fill: none;

    stroke: currentColor;

    stroke-width: 1.8;

    stroke-linecap: round;

    stroke-linejoin: round;
}


.card-title h2 {
    color: #355E3B;

    font-size: 20px;

    font-weight: 800;
}


.card-title p {
    color: #718073;

    font-size: 13px;

    margin-top: 4px;
}


/* =========================================================
   PROFILE
   ========================================================= */

.profile-grid {
    display: grid;

    grid-template-columns:
        1fr 1fr 1fr;

    gap: 18px;
}


.profile-box {
    background: #F7FAF7;

    border: 1px solid #E0E9E0;

    border-radius: 10px;

    padding: 18px;
}


.profile-label {
    color: #718073;

    font-size: 11px;

    font-weight: 700;

    text-transform: uppercase;

    letter-spacing: .5px;

    margin-bottom: 8px;
}


.profile-value {
    color: #26352B;

    font-size: 15px;

    font-weight: 600;

    word-break: break-word;
}


/* =========================================================
   FORM
   ========================================================= */

.form-group {
    margin-bottom: 18px;
}


.form-group label {
    display: block;

    color: #355E3B;

    font-size: 13px;

    font-weight: 700;

    margin-bottom: 7px;
}


.form-group input {
    width: 100%;

    height: 45px;

    padding: 0 13px;

    border: 1px solid #CBD9CC;

    border-radius: 9px;

    background: #FFFFFF;

    color: #26352B;

    font-family:
        Arial,
        Helvetica,
        sans-serif;

    font-size: 14px;

    outline: none;

    transition: .2s ease;
}


.form-group input:focus {
    border-color: #5F8D6E;

    box-shadow:
        0 0 0 3px
        rgba(95,141,110,0.10);
}


.form-group input[readonly] {
    background: #F4F8F3;

    cursor: not-allowed;
}


.form-note {
    background: #F4F8F3;

    border-left:
        4px solid #5F8D6E;

    padding: 12px 14px;

    border-radius: 7px;

    color: #5B6D5E;

    font-size: 12px;

    line-height: 1.5;

    margin-bottom: 20px;
}


/* =========================================================
   BUTTON
   ========================================================= */

.update-btn {
    border: none;

    background: #355E3B;

    color: #FFFFFF;

    padding: 12px 24px;

    border-radius: 9px;

    font-size: 14px;

    font-weight: 700;

    cursor: pointer;

    transition: .2s ease;
}


.update-btn:hover {
    background: #4E765A;

    transform: translateY(-1px);
}


/* =========================================================
   SECURITY
   ========================================================= */

.security-list {
    display: grid;

    grid-template-columns:
        1fr 1fr 1fr;

    gap: 18px;
}


.security-item {
    display: flex;

    gap: 13px;

    padding: 16px;

    background: #F7FAF7;

    border: 1px solid #E0E9E0;

    border-radius: 10px;
}


.security-item-icon {
    width: 38px;

    height: 38px;

    min-width: 38px;

    border-radius: 9px;

    background: #EAF3EB;

    color: #355E3B;

    display: flex;

    align-items: center;

    justify-content: center;
}


.security-item-icon svg {
    width: 19px;

    height: 19px;

    fill: none;

    stroke: currentColor;

    stroke-width: 1.8;

    stroke-linecap: round;

    stroke-linejoin: round;
}


.security-item h4 {
    color: #355E3B;

    font-size: 14px;

    margin-bottom: 5px;
}


.security-item p {
    color: #718073;

    font-size: 12px;

    line-height: 1.5;
}


/* =========================================================
   FOOTER
   ========================================================= */

.footer {
    width: 100%;
    color: #26352B;
    text-align: center;
    padding: 22px 15px;
    font-size: 13px;
}


.footer p {
    margin: 0;
}


/* =========================================================
   RESPONSIVE
   ========================================================= */

@media (max-width: 900px) {

    .profile-grid {
        grid-template-columns: 1fr;
    }

    .security-list {
        grid-template-columns: 1fr;
    }

}


@media (max-width: 800px) {

    .settings-grid {
        grid-template-columns: 1fr;
    }

    .full-width {
        grid-column: auto;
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
    }

    .donor-header-icon svg {
        width: 21px;

        height: 21px;
    }

    .donor-header-brand h2 {
        font-size: 23px;
    }

    .donor-header-brand span {
        font-size: 12px;

        margin-top: 5px;
    }

    .main-content {
        padding:
            25px
            15px
            40px;
    }

    .page-header {
        padding:
            24px
            22px;
    }

    .page-header h1 {
        font-size: 26px;
    }

    .settings-card {
        padding: 21px;
    }

}

</style>

</head>


<body>


<!-- =========================================================
     MENU BUTTON
     ========================================================= -->

<button
    class="menu-btn"
    type="button"
    onclick="toggleSidebar()"
>
    &#9776;
</button>


<!-- =========================================================
     SIDEBAR
     ========================================================= -->

<div class="sidebar" id="sidebar">

    <div class="sidebar-title">

        <h2>Donor Panel</h2>

        <p>
            Manage your donations and account
        </p>

    </div>


    <div class="sidebar-divider"></div>


    <!-- Dashboard -->

    <a href="donor-dashboard.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <rect
                    x="3"
                    y="3"
                    width="7"
                    height="7">
                </rect>

                <rect
                    x="14"
                    y="3"
                    width="7"
                    height="7">
                </rect>

                <rect
                    x="3"
                    y="14"
                    width="7"
                    height="7">
                </rect>

                <rect
                    x="14"
                    y="14"
                    width="7"
                    height="7">
                </rect>

            </svg>

        </span>

        Dashboard

    </a>


    <!-- My Profile -->

    <a href="my-profile.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <circle
                    cx="12"
                    cy="8"
                    r="4">
                </circle>

                <path
                    d="M4 21c0-4 3.5-7 8-7s8 3 8 7">
                </path>

            </svg>

        </span>

        My Profile

    </a>


    <!-- Make Donation -->

    <a href="donation-form.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path
                    d="M12 21s-7-4.5-9-9.2C1.5 8.2 3.5 5 7 5c2 0 3.5 1.1 5 3 1.5-1.9 3-3 5-3 3.5 0 5.5 3.2 4 6.8C19 16.5 12 21 12 21z">
                </path>

            </svg>

        </span>

        Make a Donation

    </a>


    <!-- Verified Causes -->

    <a href="verified-causes.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path
                    d="M12 3l2.4 5 5.6.8-4 3.9.9 5.5-4.9-2.6-4.9 2.6.9-5.5-4-3.9 5.6-.8L12 3z">
                </path>

            </svg>

        </span>

        Verified Causes

    </a>


    <!-- Donation History -->

    <a href="donation-history.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path
                    d="M3 12a9 9 0 1 0 3-6.7">
                </path>

                <polyline
                    points="3 4 3 10 9 10">
                </polyline>

                <line
                    x1="12"
                    y1="7"
                    x2="12"
                    y2="12">
                </line>

                <line
                    x1="12"
                    y1="12"
                    x2="16"
                    y2="14">
                </line>

            </svg>

        </span>

        Donation History

    </a>


    <!-- Donation Reports -->

    <a href="donor-reports.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <line
                    x1="5"
                    y1="20"
                    x2="5"
                    y2="10">
                </line>

                <line
                    x1="12"
                    y1="20"
                    x2="12"
                    y2="4">
                </line>

                <line
                    x1="19"
                    y1="20"
                    x2="19"
                    y2="7">
                </line>

            </svg>

        </span>

        Donation Reports

    </a>


    <!-- Notifications -->

    <a href="notifications.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path
                    d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9">
                </path>

                <path
                    d="M10 21h4">
                </path>

            </svg>

        </span>

        Notifications

    </a>


    <!-- Account Settings -->

    <a
        href="account-settings.jsp"
        class="active-link"
    >

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <circle
                    cx="12"
                    cy="12"
                    r="3">
                </circle>

                <path
                    d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1-2 2-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.6V20h-3v-.2a1.7 1.7 0 0 0-1-1.6 1.7 1.7 0 0 0-1.9.3l-.1.1-2-2 .1-.1A1.7 1.7 0 0 0 7.2 15a1.7 1.7 0 0 0-1.6-1H5v-3h.6a1.7 1.7 0 0 0 1.6-1 1.7 1.7 0 0 0-.3-1.9l-.1-.1 2-2 .1.1a1.7 1.7 0 0 0 1.9.3 1.7 1.7 0 0 0 1.9-.3l.1-.1 2 2-.1.1a1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0 1.6.6h.6v3h-.6a1.7 1.7 0 0 0-1.6.6z">
                </path>

            </svg>

        </span>

        Account Settings

    </a>


    <!-- Logout -->

    <a
        href="login.jsp"
        class="logout"
    >

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path
                    d="M10 17l5-5-5-5">
                </path>

                <line
                    x1="15"
                    y1="12"
                    x2="3"
                    y2="12">
                </line>

                <path
                    d="M21 19V5a2 2 0 0 0-2-2h-6">
                </path>

            </svg>

        </span>

        Logout

    </a>

</div>


<div
    class="overlay"
    id="overlay"
    onclick="closeSidebar()">
</div>


<!-- =========================================================
     HEADER
     ========================================================= -->

<header class="donor-header">

    <div class="donor-header-brand">

        <div class="donor-header-icon">

            <svg
                viewBox="0 0 24 24"
                aria-hidden="true"
            >

                <path
                    d="M20.8 4.6c-2.2-2.1-5.7-1.9-7.8.4L12 6.1l-1-1.1C8.9 2.7 5.4 2.5 3.2 4.6.9 6.8.8 10.5 3 12.8L12 22l9-9.2c2.2-2.3 2.1-6-.2-8.2z">
                </path>

            </svg>

        </div>


        <div>

            <h2>Sahyog</h2>

            <span>Foundation</span>

        </div>

    </div>

</header>


<!-- =========================================================
     MAIN CONTENT
     ========================================================= -->

<main class="main-content">


    <!-- PAGE HEADER -->

    <div class="page-header">

        <h1>
            Account Settings
        </h1>

        <p>
            Manage your donor profile and account security.
        </p>

    </div>


    <!-- SUCCESS MESSAGE -->

    <% if (success != null && !success.trim().isEmpty()) { %>

        <div class="message success-message">

            <%= success %>

        </div>

    <% } %>


    <!-- ERROR MESSAGE -->

    <% if (error != null && !error.trim().isEmpty()) { %>

        <div class="message error-message">

            <%= error %>

        </div>

    <% } %>


    <div class="settings-grid">


        <!-- =================================================
             PROFILE INFORMATION
             ================================================= -->

        <section class="settings-card full-width">

            <div class="card-title">

                <div class="card-icon">

                    <svg viewBox="0 0 24 24">

                        <circle
                            cx="12"
                            cy="8"
                            r="4">
                        </circle>

                        <path
                            d="M4 21c0-4 3.5-7 8-7s8 3 8 7">
                        </path>

                    </svg>

                </div>


                <div>

                    <h2>
                        Profile Information
                    </h2>

                    <p>
                        Your registered donor account information
                    </p>

                </div>

            </div>


            <div class="profile-grid">


                <div class="profile-box">

                    <div class="profile-label">
                        Full Name
                    </div>

                    <div class="profile-value">
                        <%= userName %>
                    </div>

                </div>


                <div class="profile-box">

                    <div class="profile-label">
                        Email Address
                    </div>

                    <div class="profile-value">
                        <%= userEmail %>
                    </div>

                </div>


                <div class="profile-box">

                    <div class="profile-label">
                        Account Role
                    </div>

                    <div class="profile-value">
                        Donor
                    </div>

                </div>


            </div>

        </section>


        <!-- =================================================
             UPDATE PROFILE
             ================================================= -->

        <section class="settings-card">

            <div class="card-title">

                <div class="card-icon">

                    <svg viewBox="0 0 24 24">

                        <path
                            d="M12 20h9">
                        </path>

                        <path
                            d="M16.5 3.5a2.1 2.1 0 0 1 3 3L8 18l-4 1 1-4L16.5 3.5z">
                        </path>

                    </svg>

                </div>


                <div>

                    <h2>
                        Update Profile
                    </h2>

                    <p>
                        Update your donor name
                    </p>

                </div>

            </div>


            <form
                action="UpdateAccountServlet"
                method="post"
            >

                <input
                    type="hidden"
                    name="action"
                    value="updateProfile"
                >


                <div class="form-group">

                    <label for="fullName">
                        Full Name
                    </label>

                    <input
                        type="text"
                        id="fullName"
                        name="fullName"
                        value="<%= userName %>"
                        maxlength="100"
                        required
                    >

                </div>


                <div class="form-group">

                    <label for="profileEmail">
                        Email Address
                    </label>

                    <input
                        type="email"
                        id="profileEmail"
                        value="<%= userEmail %>"
                        readonly
                    >

                </div>


                <div class="form-note">

                    Your registered email address is used
                    to identify your donor account.

                </div>


                <button
                    type="submit"
                    class="update-btn"
                >
                    Update Profile
                </button>

            </form>

        </section>


        <!-- =================================================
             CHANGE PASSWORD
             ================================================= -->

        <section class="settings-card">

            <div class="card-title">

                <div class="card-icon">

                    <svg viewBox="0 0 24 24">

                        <rect
                            x="5"
                            y="10"
                            width="14"
                            height="10"
                            rx="2">
                        </rect>

                        <path
                            d="M8 10V7a4 4 0 0 1 8 0v3">
                        </path>

                        <circle
                            cx="12"
                            cy="15"
                            r="1">
                        </circle>

                    </svg>

                </div>


                <div>

                    <h2>
                        Change Password
                    </h2>

                    <p>
                        Update your account password
                    </p>

                </div>

            </div>


            <form
                action="UpdateAccountServlet"
                method="post"
                onsubmit="return validatePassword();"
            >

                <input
                    type="hidden"
                    name="action"
                    value="changePassword"
                >


                <div class="form-group">

                    <label for="currentPassword">
                        Current Password
                    </label>

                    <input
                        type="password"
                        id="currentPassword"
                        name="currentPassword"
                        required
                    >

                </div>


                <div class="form-group">

                    <label for="newPassword">
                        New Password
                    </label>

                    <input
                        type="password"
                        id="newPassword"
                        name="newPassword"
                        minlength="6"
                        required
                    >

                </div>


                <div class="form-group">

                    <label for="confirmPassword">
                        Confirm New Password
                    </label>

                    <input
                        type="password"
                        id="confirmPassword"
                        name="confirmPassword"
                        minlength="6"
                        required
                    >

                </div>


                <div class="form-note">

                    New password must contain at least
                    6 characters.

                </div>


                <button
                    type="submit"
                    class="update-btn"
                >
                    Change Password
                </button>

            </form>

        </section>


        <!-- =================================================
             SECURITY
             ================================================= -->

        <section class="settings-card full-width">

            <div class="card-title">

                <div class="card-icon">

                    <svg viewBox="0 0 24 24">

                        <path
                            d="M12 3l8 4v5c0 5-3.5 8-8 9-4.5-1-8-4-8-9V7z">
                        </path>

                        <path
                            d="M9 12l2 2 4-4">
                        </path>

                    </svg>

                </div>


                <div>

                    <h2>
                        Security &amp; Privacy
                    </h2>

                    <p>
                        Your donor account protection
                    </p>

                </div>

            </div>


            <div class="security-list">


                <div class="security-item">

                    <div class="security-item-icon">

                        <svg viewBox="0 0 24 24">

                            <path
                                d="M12 3l8 4v5c0 5-3.5 8-8 9-4.5-1-8-4-8-9V7z">
                            </path>

                            <path
                                d="M9 12l2 2 4-4">
                            </path>

                        </svg>

                    </div>


                    <div>

                        <h4>
                            Account Protection
                        </h4>

                        <p>
                            Your donor account is protected
                            through authenticated login and
                            session management.
                        </p>

                    </div>

                </div>


                <div class="security-item">

                    <div class="security-item-icon">

                        <svg viewBox="0 0 24 24">

                            <rect
                                x="4"
                                y="5"
                                width="16"
                                height="14"
                                rx="2">
                            </rect>

                            <path d="M8 9h8">
                            </path>

                            <path d="M8 13h5">
                            </path>

                            <path d="M8 16h3">
                            </path>

                        </svg>

                    </div>


                    <div>

                        <h4>
                            Email Verification
                        </h4>

                        <p>
                            Your registered email is used
                            for account-related communication
                            and donation records.
                        </p>

                    </div>

                </div>


                <div class="security-item">

                    <div class="security-item-icon">

                        <svg viewBox="0 0 24 24">

                            <path d="M12 3v18">
                            </path>

                            <path d="M5 8h14">
                            </path>

                            <path d="M5 16h14">
                            </path>

                        </svg>

                    </div>


                    <div>

                        <h4>
                            Privacy
                        </h4>

                        <p>
                            Donation information is associated
                            with your registered donor account
                            for secure record management.
                        </p>

                    </div>

                </div>


            </div>

        </section>


    </div>

</main>


<!-- =========================================================
     FOOTER
     ========================================================= -->

<footer class="footer">

    <p>
        &#169; 2026 Sahyog Foundation.
        All Rights Reserved. |
        Together, We Create Change.
    </p>

</footer>


<!-- =========================================================
     JAVASCRIPT
     ========================================================= -->

<script>

function toggleSidebar() {

    document
        .getElementById("sidebar")
        .classList
        .toggle("active");

    document
        .getElementById("overlay")
        .classList
        .toggle("active");
}


function closeSidebar() {

    document
        .getElementById("sidebar")
        .classList
        .remove("active");

    document
        .getElementById("overlay")
        .classList
        .remove("active");
}


function validatePassword() {

    var currentPassword =
        document.getElementById("currentPassword").value;

    var newPassword =
        document.getElementById("newPassword").value;

    var confirmPassword =
        document.getElementById("confirmPassword").value;


    if (currentPassword.length === 0) {

        alert(
            "Please enter your current password."
        );

        return false;
    }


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


    if (currentPassword === newPassword) {

        alert(
            "New password must be different from your current password."
        );

        return false;
    }


    return true;
}

</script>


</body>

</html>