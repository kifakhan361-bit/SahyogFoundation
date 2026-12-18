<%@ page language="java"
         contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
    // =========================================================
    // LOGIN USER
    // =========================================================

    String sessionEmail = (String) session.getAttribute("userEmail");

    if (sessionEmail == null || sessionEmail.trim().isEmpty()) {
        response.sendRedirect("login.jsp");
        return;
    }

    String donorName = "";
    String donorEmail = sessionEmail;

    Connection userConn = null;
    PreparedStatement userPs = null;
    ResultSet userRs = null;

    try {
        userConn = DBConnection.getConnection();

        if (userConn != null) {

            userPs = userConn.prepareStatement(
                "SELECT name, email FROM users WHERE email = ? LIMIT 1"
            );

            userPs.setString(1, sessionEmail);

            userRs = userPs.executeQuery();

            if (userRs.next()) {

                donorName = userRs.getString("name");
                donorEmail = userRs.getString("email");

                if (donorName == null) {
                    donorName = "";
                }

                if (donorEmail == null ||
                    donorEmail.trim().isEmpty()) {

                    donorEmail = sessionEmail;
                }
            }
        }

    } catch (Exception e) {

        e.printStackTrace();

    } finally {

        try {
            if (userRs != null) userRs.close();
        } catch (Exception ignored) {}

        try {
            if (userPs != null) userPs.close();
        } catch (Exception ignored) {}

        try {
            if (userConn != null) userConn.close();
        } catch (Exception ignored) {}
    }


    // =========================================================
    // SELECTED CAUSE
    // =========================================================

    String cause = request.getParameter("cause");

    if (cause == null || cause.trim().isEmpty()) {
        cause = "general";
    }

    String causeName = "General Fund";

    if ("education".equals(cause)) {

        causeName = "Education Support";

    } else if ("healthcare".equals(cause)) {

        causeName = "Healthcare Assistance";

    } else if ("community".equals(cause)) {

        causeName = "Community Development";

    } else if ("food".equals(cause)) {

        causeName = "Food Support Program";

    } else if ("digital".equals(cause)) {

        causeName = "Digital Learning Project";

    } else if ("women".equals(cause)) {

        causeName = "Women Empowerment";

    } else if ("child-nutrition".equals(cause)) {

        causeName = "Child Nutrition Support";

    } else if ("clean-water".equals(cause)) {

        causeName = "Clean Water Initiative";

    } else if ("scholarship".equals(cause)) {

        causeName = "Student Scholarship";

    } else if ("medical-care".equals(cause)) {

        causeName = "Medical Care Support";

    } else if ("family-food".equals(cause)) {

        causeName = "Family Food Assistance";

    } else if ("rural-development".equals(cause)) {

        causeName = "Rural Development";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Make a Donation - Sahyog Foundation</title>


    <style>

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: Arial, Helvetica, sans-serif;
            background: linear-gradient(
                135deg,
                #F4F8F3,
                #FAF6EC
            );
            color: #26352B;
            min-height: 100vh;
        }


        /* =====================================================
           HEADER
           ===================================================== */

        .donor-header {
            width: 100%;
            height: 82px;
            background: #FFFFFF;
            border-bottom: 1px solid #DCE5DC;
            display: flex;
            align-items: center;
            padding-left: 80px;
            box-shadow: 0 2px 10px rgba(53, 94, 59, 0.05);
        }

        .donor-header-brand {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .donor-header-icon {
            width: 48px;
            height: 48px;
            border-radius: 50%;
            background: #EAF3EB;
            color: #355E3B;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 25px;
            font-weight: 700;
        }

        .donor-header-brand h2 {
            color: #355E3B;
            font-size: 24px;
            font-weight: 800;
        }

        .donor-header-brand span {
            display: block;
            color: #5F8D6E;
            font-size: 12px;
            font-weight: 600;
            margin-top: 3px;
        }


        /* =====================================================
           MENU
           ===================================================== */

        .menu-btn {
            position: fixed;
            top: 18px;
            left: 18px;
            width: 44px;
            height: 44px;
            border: none;
            border-radius: 9px;
            background: #355E3B;
            color: #FFFFFF;
            font-size: 21px;
            cursor: pointer;
            z-index: 1002;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.15);
        }

        .menu-btn:hover {
            background: #4E765A;
        }


        /* =====================================================
           SIDEBAR
           ===================================================== */

        .sidebar {
            position: fixed;
            top: 0;
            left: -280px;
            width: 280px;
            height: 100vh;
            background: linear-gradient(
                180deg,
                #355E3B,
                #4E765A
            );
            z-index: 1000;
            padding: 75px 20px 20px;
            box-shadow: 5px 0 25px rgba(0, 0, 0, 0.18);
            transition: 0.3s ease;
            display: flex;
            flex-direction: column;
        }

        .sidebar.active {
            left: 0;
        }

        .sidebar-title h2 {
            color: #FFFFFF;
            font-size: 21px;
            margin-bottom: 5px;
        }

        .sidebar-title p {
            color: #E4EFE4;
            font-size: 12px;
        }

        .sidebar-divider {
            width: 100%;
            height: 1px;
            background: rgba(255, 255, 255, 0.6);
            margin: 15px 0;
        }

        .sidebar a {
            display: flex;
            align-items: center;
            gap: 11px;
            text-decoration: none;
            color: #F2F7F2;
            padding: 11px 13px;
            margin: 3px 0;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
        }

        .sidebar a:hover {
            background: rgba(255, 255, 255, 0.13);
        }

        .sidebar a.active-link {
            background: #E7F1E9;
            color: #355E3B;
        }

        .nav-icon {
            width: 24px;
            height: 24px;
            min-width: 24px;
            border-radius: 6px;
            background: rgba(255, 255, 255, 0.13);
            display: flex;
            justify-content: center;
            align-items: center;
        }

        .nav-icon svg {
            width: 15px;
            height: 15px;
            fill: none;
            stroke: currentColor;
            stroke-width: 1.8;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

        .sidebar a.logout {
            margin-top: auto;
            border-top: 1px solid rgba(255, 255, 255, 0.45);
            border-radius: 0;
            padding-top: 14px;
        }


        /* =====================================================
           OVERLAY
           ===================================================== */

        .overlay {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(0, 0, 0, 0.35);
            z-index: 999;
        }

        .overlay.active {
            display: block;
        }


        /* =====================================================
           MAIN
           ===================================================== */

        .main {
            max-width: 900px;
            margin: auto;
            padding: 24px;
        }


        /* =====================================================
           PAGE HEADER
           ===================================================== */

        .page-header {
            background: linear-gradient(
                135deg,
                #5F8D6E,
                #355E3B
            );
            border-radius: 15px;
            padding: 20px 23px;
            color: #FFFFFF;
            margin-bottom: 15px;
            box-shadow: 0 8px 20px rgba(53, 94, 59, 0.14);
        }

        .page-header .tag {
            display: inline-block;
            background: rgba(255, 255, 255, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.25);
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 10px;
            font-weight: 700;
            margin-bottom: 7px;
        }

        .page-header h1 {
            font-size: 24px;
            margin-bottom: 4px;
        }

        .page-header p {
            font-size: 12px;
            line-height: 1.5;
            opacity: 0.93;
        }


        /* =====================================================
           FORM CONTAINER
           ===================================================== */

        .form-container {
            background: rgba(255, 255, 255, 0.92);
            border: 1px solid #E1E9DF;
            border-radius: 15px;
            padding: 17px;
            box-shadow: 0 6px 20px rgba(0, 0, 0, 0.05);
        }


        /* =====================================================
           CAUSE
           ===================================================== */

        .cause-box {
            background: #F1F7F1;
            border: 1px solid #D8E6D8;
            border-radius: 11px;
            padding: 12px 14px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
            margin-bottom: 12px;
        }

        .cause-label {
            color: #59675C;
            font-size: 10px;
            font-weight: 700;
            margin-bottom: 4px;
        }

        .cause-name {
            color: #355E3B;
            font-size: 16px;
            font-weight: 800;
        }

        .verified {
            background: #DDEBDD;
            color: #355E3B;
            padding: 6px 10px;
            border-radius: 20px;
            font-size: 10px;
            font-weight: 800;
            white-space: nowrap;
        }


        /* =====================================================
           INFO
           ===================================================== */

        .info-box {
            background: #F8FAF8;
            border-left: 4px solid #5F8D6E;
            border-radius: 7px;
            padding: 9px 12px;
            margin-bottom: 13px;
            color: #536057;
            font-size: 11px;
            line-height: 1.5;
        }


        /* =====================================================
           FORM SECTION
           ===================================================== */

        .form-section {
            background: #FFFFFF;
            border: 1px solid #D9E2D7;
            border-radius: 11px;
            margin-bottom: 13px;
            overflow: hidden;
        }

        .form-section h2 {
            background: linear-gradient(
                90deg,
                #EAF3EB,
                #F5F8F2
            );
            color: #355E3B;
            font-size: 13px;
            font-weight: 800;
            padding: 9px 13px;
            border-bottom: 1px solid #DCE5D9;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .section-number {
            width: 22px;
            height: 22px;
            min-width: 22px;
            border-radius: 50%;
            background: #355E3B;
            color: #FFFFFF;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 10px;
        }

        .section-content {
            padding: 13px;
        }


        /* =====================================================
           GRID
           ===================================================== */

        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 11px;
        }

        .form-group {
            display: flex;
            flex-direction: column;
        }

        .form-group.full {
            grid-column: 1 / -1;
        }

        .form-group label {
            color: #354239;
            font-size: 11px;
            font-weight: 700;
            margin-bottom: 5px;
        }

        .form-group input,
        .form-group select {
            width: 100%;
            border: 1px solid #D7E1D5;
            background: #FFFFFF;
            color: #26352B;
            border-radius: 8px;
            padding: 9px 10px;
            font-size: 12px;
            outline: none;
        }

        .form-group input:focus,
        .form-group select:focus {
            border-color: #5F8D6E;
            box-shadow: 0 0 0 3px rgba(95, 141, 110, 0.09);
        }


        /* =====================================================
           AUTO FILLED
           ===================================================== */

        .auto-filled {
            background: #F3F7F2 !important;
            color: #355E3B !important;
            font-weight: 600;
            cursor: not-allowed;
        }

        .auto-note {
            color: #78907D;
            font-size: 9px;
            margin-top: 4px;
        }


        /* =====================================================
           AMOUNT
           ===================================================== */

        .amount-wrapper {
            display: flex;
            flex-direction: column;
            gap: 7px;
        }

        .amount-options {
            display: flex;
            flex-wrap: wrap;
            gap: 6px;
        }

        .amount-option {
            border: 1px solid #C9D9C8;
            background: #F7FAF6;
            color: #355E3B;
            border-radius: 7px;
            padding: 6px 10px;
            font-size: 10px;
            font-weight: 700;
            cursor: pointer;
        }

        .amount-option:hover {
            background: #EAF2E8;
            border-color: #91AE95;
        }


        /* =====================================================
           SUMMARY
           ===================================================== */

        .summary-section {
            background: #FFFFFF;
            border: 1px solid #D9E2D7;
            border-radius: 11px;
            overflow: hidden;
            margin-bottom: 13px;
        }

        .summary-section h2 {
            background: linear-gradient(
                90deg,
                #EAF3EB,
                #F5F8F2
            );
            color: #355E3B;
            font-size: 13px;
            font-weight: 800;
            padding: 9px 13px;
            border-bottom: 1px solid #DCE5D9;
        }

        .summary-content {
            padding: 3px 13px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 10px;
            padding: 8px 2px;
            border-bottom: 1px solid #E4EBE2;
        }

        .summary-row:last-child {
            border-bottom: none;
        }

        .summary-row span {
            color: #405044;
            font-size: 11px;
            font-weight: 600;
        }

        .summary-row strong {
            color: #20362A;
            font-size: 11px;
            font-weight: 800;
            text-align: right;
        }


        /* =====================================================
           CONFIRMATION
           ===================================================== */

        .confirmation {
            background: #FFFFFF;
            border: 1px solid #D9E2D7;
            border-radius: 11px;
            padding: 12px 13px;
            margin-bottom: 13px;
        }

        .confirmation-title {
            color: #355E3B;
            font-size: 13px;
            font-weight: 800;
            margin-bottom: 7px;
        }

        .confirmation label {
            display: flex;
            align-items: flex-start;
            gap: 8px;
            color: #405044;
            font-size: 10px;
            line-height: 1.4;
            font-weight: 600;
        }

        .confirmation input {
            margin-top: 2px;
            accent-color: #355E3B;
        }


        /* =====================================================
           BUTTONS
           ===================================================== */

        .submit-area {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 10px;
        }

        .back-link {
            text-decoration: none;
            color: #355E3B;
            font-size: 11px;
            font-weight: 700;
            padding: 10px 13px;
            border-radius: 8px;
        }

        .back-link:hover {
            background: #EAF2E8;
        }

        .submit-btn {
            border: none;
            background: linear-gradient(
                135deg,
                #5F8D6E,
                #355E3B
            );
            color: #FFFFFF;
            padding: 10px 20px;
            border-radius: 8px;
            font-size: 11px;
            font-weight: 800;
            cursor: pointer;
            box-shadow: 0 5px 13px rgba(53, 94, 59, 0.17);
        }

        .submit-btn:hover {
            transform: translateY(-1px);
        }


        /* =====================================================
           FOOTER
           ===================================================== */

        footer {
            width: 100%;
            min-height: 70px;
            background: #FAF8F0;
            border-top: 1px solid #EEEBDD;
            display: flex;
            align-items: center;
            justify-content: center;
            text-align: center;
            color: #526257;
            font-size: 12px;
            padding: 15px;
        }

        .site-footer-separator {
            margin: 0 6px;
            color: #7A837C;
        }


        /* =====================================================
           RESPONSIVE
           ===================================================== */

        @media (max-width: 700px) {

            .form-grid {
                grid-template-columns: 1fr;
            }

            .form-group.full {
                grid-column: auto;
            }

            .cause-box {
                flex-direction: column;
                align-items: flex-start;
            }

            .submit-area {
                flex-direction: column-reverse;
                align-items: stretch;
            }

            .submit-btn,
            .back-link {
                width: 100%;
                text-align: center;
            }

            .main {
                padding: 15px;
            }

            .page-header {
                padding: 18px;
            }

            .page-header h1 {
                font-size: 21px;
            }

            .donor-header {
                height: 75px;
                padding-left: 70px;
            }

            .donor-header-icon {
                width: 42px;
                height: 42px;
                font-size: 22px;
            }

            .donor-header-brand h2 {
                font-size: 20px;
            }

            .donor-header-brand span {
                font-size: 10px;
            }
        }

    </style>

</head>


<body>


    <!-- =====================================================
         HEADER
         ===================================================== -->

    <header class="donor-header">

        <div class="donor-header-brand">

            <div class="donor-header-icon">
                ♥
            </div>

            <div>

                <h2>Sahyog</h2>

                <span>Foundation</span>

            </div>

        </div>

    </header>


    <!-- =====================================================
         MENU
         ===================================================== -->

    <button class="menu-btn"
            type="button"
            onclick="toggleSidebar()">

        ☰

    </button>


    <div class="overlay"
         id="overlay"
         onclick="closeSidebar()">
    </div>


    <!-- =====================================================
         SIDEBAR
         ===================================================== -->

    <div class="sidebar"
         id="sidebar">


        <div class="sidebar-title">

            <h2>Sahyog Foundation</h2>

            <p>Donor Management Portal</p>

        </div>


        <div class="sidebar-divider"></div>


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


        <a href="<%= request.getContextPath() %>/my-profile.jsp">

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


        <a href="<%= request.getContextPath() %>/donation-form.jsp"
           class="active-link">

            <span class="nav-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M12 2v20"></path>

                    <path d="M17 6H9.5a3.5 3.5 0 0 0 0 7H14a3.5 3.5 0 0 1 0 7H6">
                    </path>

                </svg>

            </span>

            Make a Donation

        </a>


        <a href="<%= request.getContextPath() %>/verified-causes.jsp">

            <span class="nav-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M12 3l7 4v5c0 4.5-3 7.8-7 9-4-1.2-7-4.5-7-9V7l7-4z">
                    </path>

                    <path d="M9 12l2 2 4-4"></path>

                </svg>

            </span>

            Verified Causes

        </a>


        <a href="<%= request.getContextPath() %>/donation-history.jsp">

            <span class="nav-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M3 6h18"></path>

                    <path d="M5 6l1 15h12l1-15"></path>

                    <path d="M9 6V3h6v3"></path>

                    <path d="M9 10v7"></path>

                    <path d="M15 10v7"></path>

                </svg>

            </span>

            Donation History

        </a>


        <a href="<%= request.getContextPath() %>/donor-reports.jsp">

            <span class="nav-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M4 19V5"></path>

                    <path d="M4 19h17"></path>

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


        <a href="<%= request.getContextPath() %>/notifications.jsp">

            <span class="nav-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9">
                    </path>

                    <path d="M10 21h4"></path>

                </svg>

            </span>

            Notifications

        </a>


        <a href="<%= request.getContextPath() %>/account-settings.jsp">

            <span class="nav-icon">

                <svg viewBox="0 0 24 24">

                    <circle cx="12"
                            cy="12"
                            r="3">
                    </circle>

                    <path d="M19.4 15a1.7 1.7 0 0 0 .3 1.9l.1.1-1.8 1.8-.1-.1a1.7 1.7 0 0 0-1.9-.3 1.7 1.7 0 0 0-1 1.5V22h-2.6v-.1a1.7 1.7 0 0 0-1-1.5 1.7 1.7 0 0 0-1.9.3l-.1.1-1.8-1.8.1-.1A1.7 1.7 0 0 0 8 17a1.7 1.7 0 0 0-1.5-1H6.4v-2.6h.1a1.7 1.7 0 0 0 1.5-1 1.7 1.7 0 0 0-.3-1.9l-.1-.1 1.8-1.8.1.1a1.7 1.7 0 0 0 1.9.3 1.7 1.7 0 0 0 1.9-.3l.1-.1 1.8 1.8-.1.1a1.7 1.7 0 0 0-.3 1.9 1.7 1.7 0 0 0 1.5 1h.1v2.6h-.1a1.7 1.7 0 0 0-1.5 1z">
                    </path>

                </svg>

            </span>

            Account Settings

        </a>


        <a href="<%= request.getContextPath() %>/login.jsp"
           class="logout">

            <span class="nav-icon">

                <svg viewBox="0 0 24 24">

                    <path d="M10 17l5-5-5-5"></path>

                    <path d="M15 12H3"></path>

                    <path d="M21 3v18"></path>

                </svg>

            </span>

            Logout

        </a>

    </div>


    <!-- =====================================================
         MAIN
         ===================================================== -->

    <div class="main">


        <div class="page-header">

            <span class="tag">
                SECURE DONATION
            </span>

            <h1>
                Make a Donation
            </h1>

            <p>
                Support this verified cause through Sahyog Foundation.
                Your registered details are filled automatically.
            </p>

        </div>


        <div class="form-container">


            <!-- SELECTED CAUSE -->

            <div class="cause-box">

                <div>

                    <div class="cause-label">
                        SELECTED VERIFIED CAUSE
                    </div>

                    <div class="cause-name">
                        <%= causeName %>
                    </div>

                </div>

                <div class="verified">
                    ✓ Verified Cause
                </div>

            </div>


            <!-- INFORMATION -->

            <div class="info-box">

                Your name and email are automatically taken from
                your registered account. Enter the donation amount,
                select payment method and purpose.

            </div>


            <!-- =================================================
                 FORM
                 ================================================= -->

            <form action="<%= request.getContextPath() %>/DonationServlet"
                  method="post">


                <!-- Hidden cause -->

                <input type="hidden"
                       name="cause"
                       value="<%= cause %>">

                <input type="hidden"
                       name="causeName"
                       value="<%= causeName %>">


                <!-- =================================================
                     USER INFORMATION
                     ================================================= -->

                <div class="form-section">

                    <h2>

                        <span class="section-number">
                            1
                        </span>

                        Your Information

                    </h2>


                    <div class="section-content">

                        <div class="form-grid">


                            <!-- NAME -->

                            <div class="form-group">

                                <label for="donorName">
                                    Full Name
                                </label>

                                <input type="text"
                                       id="donorName"
                                       name="donorName"
                                       value="<%= donorName %>"
                                       class="auto-filled"
                                       readonly
                                       required>

                                <span class="auto-note">
                                    Automatically filled from your account
                                </span>

                            </div>


                            <!-- EMAIL -->

                            <div class="form-group">

                                <label for="email">
                                    Email Address
                                </label>

                                <input type="email"
                                       id="email"
                                       name="email"
                                       value="<%= donorEmail %>"
                                       class="auto-filled"
                                       readonly
                                       required>

                                <span class="auto-note">
                                    Automatically filled from your account
                                </span>

                            </div>

                        </div>

                    </div>

                </div>


                <!-- =================================================
                     DONATION DETAILS
                     ================================================= -->

                <div class="form-section">

                    <h2>

                        <span class="section-number">
                            2
                        </span>

                        Donation Details

                    </h2>


                    <div class="section-content">

                        <div class="form-grid">


                            <!-- AMOUNT -->

                            <div class="form-group">

                                <label for="amount">
                                    Donation Amount
                                </label>


                                <div class="amount-wrapper">

                                    <input type="number"
                                           id="amount"
                                           name="amount"
                                           min="1"
                                           step="0.01"
                                           placeholder="Enter amount"
                                           required>


                                    <div class="amount-options">

                                        <button type="button"
                                                class="amount-option"
                                                onclick="setAmount(500)">
                                            ₹500
                                        </button>

                                        <button type="button"
                                                class="amount-option"
                                                onclick="setAmount(1000)">
                                            ₹1,000
                                        </button>

                                        <button type="button"
                                                class="amount-option"
                                                onclick="setAmount(2500)">
                                            ₹2,500
                                        </button>

                                        <button type="button"
                                                class="amount-option"
                                                onclick="setAmount(5000)">
                                            ₹5,000
                                        </button>

                                    </div>

                                </div>

                            </div>


                            <!-- PAYMENT -->

                            <div class="form-group">

                                <label for="paymentMethod">
                                    Payment Method
                                </label>

                                <select id="paymentMethod"
                                        name="paymentMethod"
                                        required>

                                    <option value="">
                                        -- Select --
                                    </option>

                                    <option value="UPI">
                                        UPI
                                    </option>

                                    <option value="Net Banking">
                                        Net Banking
                                    </option>

                                    <option value="Card">
                                        Card
                                    </option>

                                </select>

                            </div>


                            <!-- PURPOSE -->

                            <div class="form-group full">

                                <label for="purpose">
                                    Donation Purpose
                                </label>

                                <select id="purpose"
                                        name="purpose"
                                        required>

                                    <option value="">
                                        -- Select purpose --
                                    </option>

                                    <option value="General Support">
                                        General Support
                                    </option>

                                    <option value="Educational Assistance">
                                        Educational Assistance
                                    </option>

                                    <option value="Medical Assistance">
                                        Medical Assistance
                                    </option>

                                    <option value="Food and Nutrition">
                                        Food and Nutrition
                                    </option>

                                    <option value="Community Welfare">
                                        Community Welfare
                                    </option>

                                    <option value="Emergency Support">
                                        Emergency Support
                                    </option>

                                </select>

                            </div>

                        </div>

                    </div>

                </div>


                <!-- =================================================
                     SUMMARY
                     ================================================= -->

                <div class="summary-section">

                    <h2>
                        Donation Summary
                    </h2>


                    <div class="summary-content">


                        <div class="summary-row">

                            <span>
                                Cause
                            </span>

                            <strong>
                                <%= causeName %>
                            </strong>

                        </div>


                        <div class="summary-row">

                            <span>
                                Amount
                            </span>

                            <strong id="summaryAmount">
                                ₹0
                            </strong>

                        </div>


                        <div class="summary-row">

                            <span>
                                Payment Method
                            </span>

                            <strong id="summaryPayment">
                                Not selected
                            </strong>

                        </div>

                    </div>

                </div>


                <!-- =================================================
                     CONFIRMATION
                     ================================================= -->

                <div class="confirmation">

                    <div class="confirmation-title">
                        Final Confirmation
                    </div>


                    <label>

                        <input type="checkbox"
                               id="confirmation"
                               name="confirmation"
                               value="Yes"
                               required>

                        <span>
                            I confirm that the information provided
                            above is correct and authorize Sahyog
                            Foundation to record this donation.
                        </span>

                    </label>

                </div>


                <!-- =================================================
                     BUTTONS
                     ================================================= -->

                <div class="submit-area">


                    <a href="<%= request.getContextPath() %>/verified-causes.jsp"
                       class="back-link">

                        ← Back to Causes

                    </a>


                    <button type="submit"
                            class="submit-btn">

                        💝 Donate Now

                    </button>

                </div>


            </form>

        </div>

    </div>


    <!-- =====================================================
         FOOTER
         ===================================================== -->

    <footer>

        © 2026 Sahyog Foundation. All Rights Reserved.

        <span class="site-footer-separator">
            |
        </span>

        Together, We Create Change.

    </footer>


    <!-- =====================================================
         JAVASCRIPT
         ===================================================== -->

    <script>

        // =====================================================
        // SIDEBAR
        // =====================================================

        function toggleSidebar() {

            document
                .getElementById("sidebar")
                .classList.toggle("active");

            document
                .getElementById("overlay")
                .classList.toggle("active");
        }


        function closeSidebar() {

            document
                .getElementById("sidebar")
                .classList.remove("active");

            document
                .getElementById("overlay")
                .classList.remove("active");
        }


        // =====================================================
        // QUICK AMOUNT
        // =====================================================

        function setAmount(value) {

            document.getElementById("amount").value = value;

            updateSummary();
        }


        // =====================================================
        // SUMMARY
        // =====================================================

        function updateSummary() {

            const amount =
                document.getElementById("amount").value;

            const payment =
                document.getElementById("paymentMethod").value;


            document.getElementById("summaryAmount").textContent =
                amount ? "₹" + amount : "₹0";


            document.getElementById("summaryPayment").textContent =
                payment ? payment : "Not selected";
        }


        // =====================================================
        // EVENTS
        // =====================================================

        document.addEventListener(
            "DOMContentLoaded",
            function () {

                document
                    .getElementById("amount")
                    .addEventListener(
                        "input",
                        updateSummary
                    );


                document
                    .getElementById("paymentMethod")
                    .addEventListener(
                        "change",
                        updateSummary
                    );


                updateSummary();
            }
        );

    </script>


</body>

</html>