<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");

    if (userName == null || userName.trim().isEmpty()) {
        userName = "Donor";
    }

    if (userEmail == null || userEmail.trim().isEmpty()) {
        userEmail = "Not Available";
    }

    String userRole = "DONOR";
    int userId = 0;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        con = DBConnection.getConnection();

        if (con != null && !"Not Available".equals(userEmail)) {

            String sql =
                "SELECT id, name, email, role " +
                "FROM users " +
                "WHERE email = ? " +
                "LIMIT 1";

            ps = con.prepareStatement(sql);
            ps.setString(1, userEmail.trim());

            rs = ps.executeQuery();

            if (rs.next()) {

                userId = rs.getInt("id");

                if (rs.getString("name") != null &&
                    !rs.getString("name").trim().isEmpty()) {

                    userName = rs.getString("name");
                }

                if (rs.getString("email") != null &&
                    !rs.getString("email").trim().isEmpty()) {

                    userEmail = rs.getString("email");
                }

                if (rs.getString("role") != null &&
                    !rs.getString("role").trim().isEmpty()) {

                    userRole = rs.getString("role").toUpperCase();
                }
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

    String firstLetter = "D";

    if (userName != null && !userName.trim().isEmpty()) {
        firstLetter = userName.trim()
                .substring(0, 1)
                .toUpperCase();
    }
%>


<!DOCTYPE html>

<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>
    My Profile | Sahyog Foundation
</title>


<style>

/* =========================================================
   GLOBAL
   ========================================================= */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {

    font-family:
        Arial,
        Helvetica,
        sans-serif;

    background:
        linear-gradient(
            135deg,
            #F4F8F3,
            #FAF6EC
        );

    color: #26352B;

    min-height: 100vh;
}


/* =========================================================
   HAMBURGER BUTTON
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
   DONOR HEADER
   ========================================================= */

.donor-header {

    width: 100%;

    height: 98px;

    background: #FFFFFF;

    border-bottom:
        1px solid #DCE5DC;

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

.donor-header-user {

    display: none;
}

.donor-header-user-icon {

    display: none;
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

    background:
        rgba(255,255,255,.75);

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

    background:
        rgba(255,255,255,.13);

    color: #FFFFFF;
}

.sidebar a.active-link {

    background: #E7F1E9;

    color: #355E3B;

    box-shadow: none;
}


/* =========================================================
   SIDEBAR ICONS
   ========================================================= */

.nav-icon {

    width: 25px;

    height: 25px;

    min-width: 25px;

    border-radius: 7px;

    background:
        rgba(255,255,255,0.13);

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

    background:
        rgba(0,0,0,0.35);

    z-index: 999;
}

.overlay.active {

    display: block;
}


/* =========================================================
   MAIN PROFILE
   ========================================================= */

.main {

    max-width: 1100px;

    margin: auto;

    padding: 40px 30px 45px;
}


/* =========================================================
   PROFILE PAGE HEADING
   ========================================================= */

.page-heading {

    margin-bottom: 25px;
}

.page-heading h1 {

    color: #355E3B;

    font-size: 29px;

    font-weight: 800;

    margin-bottom: 8px;
}

.page-heading p {

    color: #59675C;

    font-size: 14px;

    line-height: 1.5;

    font-weight: 500;
}


/* =========================================================
   PROFILE MAIN CARD
   ========================================================= */

.profile-card {

    background: #FFFFFF;

    border:
        1px solid #E1E9DF;

    border-radius: 20px;

    box-shadow:
        0 8px 25px rgba(0,0,0,0.06);

    overflow: hidden;

    margin-bottom: 25px;
}


/* =========================================================
   PROFILE HEADER
   ========================================================= */

.profile-header {

    background:
        linear-gradient(
            135deg,
            #5F8D6E,
            #355E3B
        );

    padding: 30px 35px;

    color: #FFFFFF;

    display: flex;

    align-items: center;

    gap: 20px;

    position: relative;

    overflow: hidden;
}

.profile-header::after {

    content: "";

    position: absolute;

    width: 190px;

    height: 190px;

    right: -70px;

    top: -100px;

    border-radius: 50%;

    border:
        32px solid rgba(255,255,255,0.08);
}


/* =========================================================
   PROFILE AVATAR
   ========================================================= */

.profile-avatar {

    width: 78px;

    height: 78px;

    min-width: 78px;

    border-radius: 50%;

    background:
        rgba(255,255,255,0.18);

    border:
        2px solid rgba(255,255,255,0.45);

    display: flex;

    align-items: center;

    justify-content: center;

    color: #FFFFFF;

    font-size: 29px;

    font-weight: 800;

    position: relative;

    z-index: 2;
}


/* =========================================================
   PROFILE HEADER INFO
   ========================================================= */

.profile-header-info {

    position: relative;

    z-index: 2;
}

.profile-header-info h2 {

    font-size: 25px;

    font-weight: 800;

    margin-bottom: 7px;
}

.profile-header-info p {

    font-size: 14px;

    color: #EAF3EB;

    margin-bottom: 12px;
}


/* =========================================================
   BADGES
   ========================================================= */

.profile-badges {

    display: flex;

    align-items: center;

    gap: 8px;

    flex-wrap: wrap;
}

.profile-badge {

    display: inline-block;

    padding: 6px 12px;

    border-radius: 20px;

    font-size: 10px;

    font-weight: 800;

    letter-spacing: .2px;
}

.profile-badge.role {

    background: #E7F1E9;

    color: #355E3B;
}

.profile-badge.active {

    background:
        rgba(255,255,255,0.16);

    color: #FFFFFF;

    border:
        1px solid rgba(255,255,255,0.28);
}


/* =========================================================
   PROFILE CONTENT
   ========================================================= */

.profile-content {

    padding: 30px 35px;
}


/* =========================================================
   SECTION TITLE
   ========================================================= */

.section-title {

    color: #355E3B;

    font-size: 20px;

    font-weight: 800;

    margin-bottom: 19px;
}


/* =========================================================
   INFORMATION GRID
   ========================================================= */

.info-grid {

    display: grid;

    grid-template-columns:
        repeat(2, 1fr);

    gap: 17px;
}

.info-box {

    background: #F7FAF6;

    border:
        1px solid #E2EADF;

    border-radius: 13px;

    padding: 18px 19px;

    transition: .2s ease;
}

.info-box:hover {

    border-color: #BFD2C1;

    background: #F3F8F2;
}

.info-label {

    display: block;

    color: #7A877F;

    font-size: 10px;

    font-weight: 700;

    text-transform: uppercase;

    letter-spacing: .5px;

    margin-bottom: 8px;
}

.info-value {

    display: block;

    color: #355E3B;

    font-size: 14px;

    font-weight: 700;

    word-break: break-word;
}


/* =========================================================
   ACCOUNT SECURITY
   ========================================================= */

.security-section {

    margin-top: 30px;

    padding-top: 28px;

    border-top:
        1px solid #E4EAE2;
}

.security-box {

    background: #F5F9F3;

    border:
        1px solid #DFE9DC;

    border-radius: 13px;

    padding: 19px 20px;

    display: flex;

    align-items: center;

    gap: 15px;
}

.security-icon {

    width: 43px;

    height: 43px;

    min-width: 43px;

    border-radius: 10px;

    background: #E2EFE4;

    color: #355E3B;

    display: flex;

    align-items: center;

    justify-content: center;

    font-size: 19px;
}

.security-text strong {

    display: block;

    color: #355E3B;

    font-size: 14px;

    font-weight: 800;

    margin-bottom: 5px;
}

.security-text span {

    color: #59675C;

    font-size: 12px;

    font-weight: 500;

    line-height: 1.5;
}


/* =========================================================
   FOOTER
   ========================================================= */

footer {

    width: 100%;

    min-height: 82px;

    background: #FAF8F0;

    border-top:
        1px solid #EEEBDD;

    display: flex;

    align-items: center;

    justify-content: center;

    text-align: center;

    color: #526257;

    font-size: 13px;

    font-weight: 400;

    padding: 18px 20px;
}

.site-footer-separator {

    margin: 0 7px;

    color: #7A837C;
}


/* =========================================================
   RESPONSIVE
   ========================================================= */

@media (max-width: 800px) {

    .info-grid {

        grid-template-columns: 1fr;
    }

    .main {

        padding:
            35px 20px 35px;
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

    .main {

        padding:
            30px 18px 30px;
    }

    .page-heading h1 {

        font-size: 25px;
    }

    .profile-header {

        padding:
            25px 22px;
    }

    .profile-content {

        padding:
            25px 22px;
    }

    .profile-avatar {

        width: 65px;

        height: 65px;

        min-width: 65px;

        font-size: 23px;
    }

    .profile-header-info h2 {

        font-size: 21px;
    }

}


@media (max-width: 450px) {

    .sidebar {

        width: 280px;

        left: -280px;
    }

    .menu-btn {

        top: 18px;

        left: 15px;
    }

    .profile-header {

        flex-direction: column;

        align-items: flex-start;
    }

    .security-box {

        align-items: flex-start;
    }

}

</style>

</head>


<body>


<!-- =========================================================
     DONOR HEADER
     COPIED FROM DONOR DASHBOARD
     ========================================================= -->

<header class="donor-header">

    <div class="donor-header-brand">

        <div class="donor-header-icon">

            ♥

        </div>

        <div>

            <h2>
                Sahyog
            </h2>

            <span>
                Foundation
            </span>

        </div>

    </div>

</header>


<!-- =========================================================
     MENU BUTTON
     ========================================================= -->

<button class="menu-btn"
        type="button"
        onclick="toggleSidebar()">

    ☰

</button>


<div class="overlay"
     id="overlay"
     onclick="closeSidebar()">

</div>


<!-- =========================================================
     SIDEBAR
     COPIED FROM DONOR DASHBOARD
     ========================================================= -->

<div class="sidebar"
     id="sidebar">


    <div class="sidebar-title">

        <h2>
            Sahyog Foundation
        </h2>

        <p>
            Donor Management Portal
        </p>

    </div>


    <div class="sidebar-divider"></div>


    <!-- DASHBOARD -->

    <a href="<%= request.getContextPath() %>/donor-dashboard.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <rect x="3"
                      y="3"
                      width="7"
                      height="7">
                </rect>

                <rect x="14"
                      y="3"
                      width="7"
                      height="7">
                </rect>

                <rect x="3"
                      y="14"
                      width="7"
                      height="7">
                </rect>

                <rect x="14"
                      y="14"
                      width="7"
                      height="7">
                </rect>

            </svg>

        </span>

        Dashboard

    </a>


    <!-- MY PROFILE -->

    <a href="<%= request.getContextPath() %>/my-profile.jsp"
       class="active-link">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <circle cx="12"
                        cy="8"
                        r="4">
                </circle>

                <path d="M4 21c0-4 3.5-7 8-7s8 3 8 7">
                </path>

            </svg>

        </span>

        My Profile

    </a>


    <!-- MAKE A DONATION -->

    <a href="<%= request.getContextPath() %>/donation-form.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M12 2v20">
                </path>

                <path d="M17 6H9.5a3.5 3.5 0 0 0 0 7H14a3.5 3.5 0 0 1 0 7H6">
                </path>

            </svg>

        </span>

        Make a Donation

    </a>


    <!-- VERIFIED CAUSES -->

    <a href="<%= request.getContextPath() %>/verified-causes.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M12 3l7 4v5c0 4.5-3 7.8-7 9-4-1.2-7-4.5-7-9V7l7-4z">
                </path>

                <path d="M9 12l2 2 4-4">
                </path>

            </svg>

        </span>

        Verified Causes

    </a>


    <!-- DONATION HISTORY -->

    <a href="<%= request.getContextPath() %>/donation-history.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M3 6h18">
                </path>

                <path d="M5 6l1 15h12l1-15">
                </path>

                <path d="M9 6V3h6v3">
                </path>

                <path d="M9 10v7">
                </path>

                <path d="M15 10v7">
                </path>

            </svg>

        </span>

        Donation History

    </a>


    <!-- DONATION REPORTS -->

    <a href="<%= request.getContextPath() %>/reports.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M4 19V5">
                </path>

                <path d="M4 19h17">
                </path>

                <rect x="7"
                      y="12"
                      width="3"
                      height="5">
                </rect>

                <rect x="12"
                      y="9"
                      width="3"
                      height="8">
                </rect>

                <rect x="17"
                      y="6"
                      width="3"
                      height="11">
                </rect>

            </svg>

        </span>

        Donation Reports

    </a>


    <!-- NOTIFICATIONS -->

    <a href="<%= request.getContextPath() %>/notifications.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9">
                </path>

                <path d="M10 21h4">
                </path>

            </svg>

        </span>

        Notifications

    </a>


    <!-- ACCOUNT SETTINGS -->

    <a href="<%= request.getContextPath() %>/account-settings.jsp">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <circle cx="12"
                        cy="12"
                        r="3">
                </circle>

                <path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1-1.8 1.8-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.5V22h-2.6v-.1a1.7 1.7 0 0 0-1-1.5 1.7 1.7 0 0 0-1.9.3l-.1.1-1.8-1.8.1-.1A1.7 1.7 0 0 0 8 17a1.7 1.7 0 0 0-1.5-1H6.4v-2.6h.1a1.7 1.7 0 0 0 1.5-1 1.7 1.7 0 0 0-.3-1.9l-.1-.1 1.8-1.8.1.1a1.7 1.7 0 0 0 1.9.3 1.7 1.7 0 0 0 1-1.5V7H15v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.9-.3l.1-.1 1.8 1.8-.1.1a1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0 1.5 1h.1v2.6h-.1a1.7 1.7 0 0 0-1.5 1z">
                </path>

            </svg>

        </span>

        Account Settings

    </a>


    <!-- LOGOUT -->

    <a href="<%= request.getContextPath() %>/login.jsp"
       class="logout">

        <span class="nav-icon">

            <svg viewBox="0 0 24 24">

                <path d="M10 17l5-5-5-5">
                </path>

                <path d="M15 12H3">
                </path>

                <path d="M21 3v18">
                </path>

            </svg>

        </span>

        Logout

    </a>


</div>


<!-- =========================================================
     MAIN PROFILE CONTENT
     ========================================================= -->

<div class="main">


    <!-- PAGE HEADING -->

    <div class="page-heading">

        <h1>
            My Profile
        </h1>

        <p>
            View your personal information and donor account details.
        </p>

    </div>


    <!-- PROFILE CARD -->

    <div class="profile-card">


        <!-- PROFILE HEADER -->

        <div class="profile-header">


            <div class="profile-avatar">

                <%= firstLetter %>

            </div>


            <div class="profile-header-info">

                <h2>
                    <%= userName %>
                </h2>

                <p>
                    <%= userEmail %>
                </p>


                <div class="profile-badges">

                    <span class="profile-badge role">

                        <%= userRole %>

                    </span>


                    <span class="profile-badge active">

                        ● Active Account

                    </span>

                </div>

            </div>


        </div>


        <!-- PROFILE CONTENT -->

        <div class="profile-content">


            <!-- PERSONAL INFORMATION -->

            <h2 class="section-title">

                Personal Information

            </h2>


            <div class="info-grid">


                <!-- FULL NAME -->

                <div class="info-box">

                    <span class="info-label">

                        Full Name

                    </span>

                    <span class="info-value">

                        <%= userName %>

                    </span>

                </div>


                <!-- EMAIL -->

                <div class="info-box">

                    <span class="info-label">

                        Email Address

                    </span>

                    <span class="info-value">

                        <%= userEmail %>

                    </span>

                </div>


                <!-- ACCOUNT ID -->

                <div class="info-box">

                    <span class="info-label">

                        Account ID

                    </span>

                    <span class="info-value">

                        <% if (userId > 0) { %>

                            #USR-<%= userId %>

                        <% } else { %>

                            Not Available

                        <% } %>

                    </span>

                </div>


                <!-- ROLE -->

                <div class="info-box">

                    <span class="info-label">

                        Account Role

                    </span>

                    <span class="info-value">

                        <%= userRole %>

                    </span>

                </div>


            </div>


            <!-- ACCOUNT SECURITY -->

            <div class="security-section">


                <h2 class="section-title">

                    Account Security

                </h2>


                <div class="security-box">


                    <div class="security-icon">

                        🔒

                    </div>


                    <div class="security-text">

                        <strong>

                            Account is secure

                        </strong>

                        <span>

                            Your donor account is currently active and protected.

                        </span>

                    </div>


                </div>


            </div>


        </div>


    </div>


</div>


<!-- =========================================================
     FOOTER
     ========================================================= -->

<footer>

    © 2026 Sahyog Foundation. All Rights Reserved.|Together, We Create Change.
    <span class="site-footer-separator">
    </span>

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

</script>


</body>

</html>