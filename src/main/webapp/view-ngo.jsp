<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    Object ngoIdObj = request.getAttribute("ngoId");
    Object ngoNameObj = request.getAttribute("ngoName");
    Object registrationIdObj = request.getAttribute("registrationId");
    Object contactPersonObj = request.getAttribute("contactPerson");
    Object emailObj = request.getAttribute("email");
    Object mobileObj = request.getAttribute("mobile");
    Object addressObj = request.getAttribute("address");
    Object locationObj = request.getAttribute("location");
    Object causeNameObj = request.getAttribute("causeName");
    Object fundingCategoryObj = request.getAttribute("fundingCategory");
    Object requiredAmountObj = request.getAttribute("requiredAmount");
    Object beneficiariesObj = request.getAttribute("beneficiaries");
    Object purposeObj = request.getAttribute("purpose");
    Object descriptionObj = request.getAttribute("description");
    Object fundsUsageObj = request.getAttribute("fundsUsage");
    Object expectedImpactObj = request.getAttribute("expectedImpact");
    Object previousFundingObj = request.getAttribute("previousFunding");
    Object priorityObj = request.getAttribute("priority");
    Object additionalNotesObj = request.getAttribute("additionalNotes");
    Object statusObj = request.getAttribute("status");

    String ngoId = ngoIdObj != null ? ngoIdObj.toString() : "";
    String ngoName = ngoNameObj != null ? ngoNameObj.toString() : "";
    String registrationId = registrationIdObj != null ? registrationIdObj.toString() : "";
    String contactPerson = contactPersonObj != null ? contactPersonObj.toString() : "";
    String email = emailObj != null ? emailObj.toString() : "";
    String mobile = mobileObj != null ? mobileObj.toString() : "";
    String address = addressObj != null ? addressObj.toString() : "";
    String location = locationObj != null ? locationObj.toString() : "";
    String causeName = causeNameObj != null ? causeNameObj.toString() : "";
    String fundingCategory = fundingCategoryObj != null ? fundingCategoryObj.toString() : "";
    String requiredAmount = requiredAmountObj != null ? requiredAmountObj.toString() : "";
    String beneficiaries = beneficiariesObj != null ? beneficiariesObj.toString() : "";
    String purpose = purposeObj != null ? purposeObj.toString() : "";
    String description = descriptionObj != null ? descriptionObj.toString() : "";
    String fundsUsage = fundsUsageObj != null ? fundsUsageObj.toString() : "";
    String expectedImpact = expectedImpactObj != null ? expectedImpactObj.toString() : "";
    String previousFunding = previousFundingObj != null ? previousFundingObj.toString() : "";
    String priority = priorityObj != null ? priorityObj.toString() : "";
    String additionalNotes = additionalNotesObj != null ? additionalNotesObj.toString() : "";
    String status = statusObj != null ? statusObj.toString() : "Pending";

    String statusUpper = status.toUpperCase();
    String statusClass = "pending";

    if ("APPROVED".equals(statusUpper)) {
        statusClass = "approved";
    } else if ("REJECTED".equals(statusUpper)) {
        statusClass = "rejected";
    }
%>

<!DOCTYPE html>
<html>
<head>

    <meta charset="UTF-8">

    <title>View NGO - Sahyog Foundation</title>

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
        }

        /* =========================
           MENU BUTTON
           ========================= */

        .menu-btn {
            position: fixed;
            top: 20px;
            left: 20px;
            z-index: 1001;
            width: 46px;
            height: 46px;
            border: none;
            border-radius: 10px;
            background: #355E3B;
            cursor: pointer;
            box-shadow: 0 5px 15px rgba(0,0,0,0.15);
            transition: 0.2s;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 5px;
        }

        .menu-btn span {
            width: 22px;
            height: 2px;
            background: #FFFFFF;
            border-radius: 2px;
            display: block;
        }

        .menu-btn:hover {
            background: #4E765A;
        }

        /* =========================
           SIDEBAR
           ========================= */

        .sidebar {
            position: fixed;
            top: 0;
            left: -280px;
            width: 280px;
            height: 100vh;
            background: linear-gradient(180deg, #355E3B, #4E765A);
            z-index: 1000;
            padding: 85px 22px 22px;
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
            margin-bottom: 7px;
            font-size: 23px;
            font-weight: 800;
        }

        .sidebar p {
            color: #E4EFE4;
            margin-bottom: 17px;
            font-size: 13px;
            font-weight: 500;
        }

        .sidebar-divider {
            width: 100%;
            height: 2px;
            background: rgba(255,255,255,0.75);
            margin-bottom: 17px;
            border-radius: 4px;
            flex-shrink: 0;
        }

        .sidebar-menu {
            flex: 1;
            overflow-y: auto;
            overflow-x: hidden;
            padding-right: 4px;
        }

        .sidebar-menu::-webkit-scrollbar {
            width: 6px;
        }

        .sidebar-menu::-webkit-scrollbar-track {
            background: rgba(255,255,255,0.08);
            border-radius: 10px;
        }

        .sidebar-menu::-webkit-scrollbar-thumb {
            background: rgba(255,255,255,0.35);
            border-radius: 10px;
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
            font-weight: 600;
            font-size: 14px;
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

        /* =========================
           SIDEBAR ICONS
           ========================= */

        .menu-icon {
            width: 21px;
            height: 21px;
            border: 1.8px solid currentColor;
            border-radius: 5px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            font-size: 11px;
            font-weight: bold;
            position: relative;
        }

        .dashboard-icon {
            border-radius: 4px;
        }

        .dashboard-icon::before {
            content: "";
            width: 7px;
            height: 7px;
            border: 1.5px solid currentColor;
            border-radius: 2px;
        }

        .users-icon {
            position: relative;
        }

        .users-icon::before,
        .users-icon::after {
            content: "";
            position: absolute;
            border: 1.5px solid currentColor;
            border-radius: 50%;
        }

        .users-icon::before {
            width: 7px;
            height: 7px;
            top: 4px;
            left: 5px;
        }

        .users-icon::after {
            width: 6px;
            height: 6px;
            top: 5px;
            left: 11px;
        }

        .verification-icon {
            border-radius: 50%;
            position: relative;
        }

        .verification-icon::before {
            content: "";
            position: absolute;
            width: 7px;
            height: 4px;
            border-left: 1.8px solid currentColor;
            border-bottom: 1.8px solid currentColor;
            transform: rotate(-45deg);
            top: 6px;
            left: 5px;
        }

        .cause-icon {
            border-radius: 4px;
        }

        .cause-icon::before {
            content: "";
            width: 8px;
            height: 2px;
            background: currentColor;
            box-shadow: 0 4px 0 currentColor;
        }

        .donation-icon {
            border-radius: 50%;
            position: relative;
        }

        .donation-icon::before {
            content: "";
            position: absolute;
            width: 10px;
            height: 6px;
            border: 1.7px solid currentColor;
            border-radius: 50%;
            top: 5px;
            left: 4px;
        }

        .donation-icon::after {
            content: "";
            position: absolute;
            width: 8px;
            height: 6px;
            border-left: 1.7px solid currentColor;
            border-bottom: 1.7px solid currentColor;
            transform: rotate(-45deg);
            top: 9px;
            left: 7px;
        }

        .wallet-icon {
            border-radius: 4px;
            position: relative;
        }

        .wallet-icon::before {
            content: "";
            width: 11px;
            height: 7px;
            border: 1.5px solid currentColor;
            border-radius: 2px;
        }

        .wallet-icon::after {
            content: "";
            width: 3px;
            height: 3px;
            border: 1px solid currentColor;
            border-radius: 50%;
            position: absolute;
            right: 2px;
            top: 8px;
        }

        .expenditure-icon {
            border-radius: 4px;
            position: relative;
        }

        .expenditure-icon::before {
            content: "";
            width: 10px;
            height: 13px;
            border: 1.5px solid currentColor;
            border-radius: 2px;
        }

        .expenditure-icon::after {
            content: "";
            width: 6px;
            height: 1.5px;
            background: currentColor;
            box-shadow: 0 4px 0 currentColor;
            position: absolute;
        }

        .report-icon {
            border-radius: 4px;
            position: relative;
            overflow: hidden;
        }

        .report-icon::before {
            content: "";
            position: absolute;
            width: 3px;
            height: 7px;
            background: currentColor;
            left: 4px;
            bottom: 4px;
            border-radius: 1px;
            box-shadow:
                5px -3px 0 currentColor,
                10px -7px 0 currentColor;
        }

        .report-icon::after {
            content: "";
            position: absolute;
            width: 14px;
            height: 1.5px;
            background: currentColor;
            left: 3px;
            bottom: 3px;
            border-radius: 2px;
        }

        .activity-icon {
            position: relative;
        }

        .activity-icon::before {
            content: "";
            width: 14px;
            height: 8px;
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

        /* =========================
           LOGOUT
           ========================= */

        .logout-wrapper {
            margin-top: 10px;
            padding-top: 15px;
            border-top: 2px solid rgba(255,255,255,0.45);
            flex-shrink: 0;
        }

        .sidebar .logout {
            color: #F2F7F2;
            margin: 0;
        }

        .sidebar .logout:hover {
            background: rgba(255,255,255,0.12);
            color: #FFFFFF;
        }

        .logout-icon {
            width: 21px;
            height: 21px;
            border: none;
            border-radius: 0;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            position: relative;
        }

        .logout-icon svg {
            width: 21px;
            height: 21px;
            fill: none;
            stroke: currentColor;
            stroke-width: 1.9;
            stroke-linecap: round;
            stroke-linejoin: round;
        }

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

        /* =========================
           NAVBAR
           ========================= */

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
            margin-left: 10px;
        }

        .brand-icon {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            background: #E8F2E8;
            display: flex;
            align-items: center;
            justify-content: center;
            position: relative;
            flex-shrink: 0;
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
            transition: 0.2s;
        }

        .nav-links a:hover {
            color: #5F8D6E;
        }

        .nav-links .logout {
            background: #EEF4EE;
            padding: 9px 15px;
            border-radius: 8px;
            border: 1px solid #D9E5D9;
        }

        /* =========================
           MAIN
           ========================= */

        .container {
            width: 88%;
            max-width: 1250px;
            margin: 40px auto;
        }

        /* =========================
           WELCOME
           ========================= */

        .welcome {
            position: relative;
            background: linear-gradient(
                135deg,
                #355E3B,
                #4F7D5A,
                #5F8D6E
            );
            border-radius: 20px;
            padding: 24px 30px 22px 30px;
            margin-bottom: 30px;
            overflow: hidden;
            box-shadow: 0 10px 28px rgba(53,94,59,0.18);
            border: 1px solid #355E3B;
        }

        .welcome::after {
            content: "";
            position: absolute;
            width: 190px;
            height: 190px;
            right: -65px;
            top: -90px;
            border-radius: 50%;
            background: rgba(255,255,255,0.08);
        }

        .welcome::before {
            content: "";
            position: absolute;
            width: 6px;
            height: calc(100% - 34px);
            left: 0;
            top: 17px;
            background: #DCEBDD;
            border-radius: 0 5px 5px 0;
        }

        .welcome-content {
            position: relative;
            z-index: 2;
        }

        .welcome h1 {
            color: white;
            font-size: 31px;
            font-weight: 800;
            line-height: 1.2;
            margin-bottom: 7px;
        }

        .welcome p {
            color: #EDF5ED;
            font-size: 14px;
            line-height: 1.55;
            max-width: 900px;
            font-weight: 500;
        }

        .welcome-line {
            position: relative;
            z-index: 2;
            height: 2px;
            width: 100%;
            background: rgba(255,255,255,0.40);
            border-radius: 5px;
            margin-top: 16px;
        }

        /* =========================
           STATUS
           ========================= */

        .status-card {
            background: #FFFFFF;
            border: 1px solid #6E746F;
            border-radius: 17px;
            padding: 22px 25px;
            margin-bottom: 25px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .status-title {
            color: #26352B;
            font-size: 14px;
            font-weight: 700;
            margin-bottom: 5px;
        }

        .status-subtitle {
            color: #718077;
            font-size: 12px;
        }

        .status-badge {
            display: inline-block;
            padding: 8px 15px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
        }

        .pending {
            background: #FFF6DF;
            color: #876A21;
            border: 1px solid #E9D9A7;
        }

        .approved {
            background: #E7F2E9;
            color: #355E3B;
            border: 1px solid #CFE1D1;
        }

        .rejected {
            background: #F8F0EE;
            color: #7B514B;
            border: 1px solid #E5D5D1;
        }

        /* =========================
           DETAIL SECTION
           ========================= */

        .section {
            background: rgba(255,255,255,0.97);
            border-radius: 17px;
            padding: 28px;
            margin-bottom: 25px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
            border: 1px solid #6E746F;
        }

        .section-title {
            display: flex;
            align-items: stretch;
            gap: 12px;
            margin-bottom: 23px;
            padding-bottom: 17px;
            border-bottom: 1px solid #BFC5BF;
        }

        .section-title-line {
            width: 4px;
            min-width: 4px;
            background: #5F8D6E;
            border-radius: 4px;
        }

        .section-title h2 {
            color: #26352B;
            font-size: 21px;
            font-weight: 700;
            line-height: 1.25;
        }

        .section-title p {
            margin-top: 5px;
            color: #59655D;
            font-size: 13px;
            line-height: 1.5;
        }

        /* =========================
           DETAILS GRID
           ========================= */

        .details-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 15px;
        }

        .detail-box {
            background: #FAFCF9;
            border: 1px solid #D0D8D0;
            border-radius: 10px;
            padding: 16px 17px;
        }

        .detail-box.full {
            grid-column: 1 / -1;
        }

        .detail-label {
            color: #718077;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            margin-bottom: 7px;
        }

        .detail-value {
            color: #26352B;
            font-size: 14px;
            font-weight: 600;
            line-height: 1.6;
            word-break: break-word;
        }

        .detail-value.highlight {
            color: #355E3B;
            font-size: 17px;
            font-weight: 700;
        }

        /* =========================
           BOTTOM ACTIONS
           ========================= */

        .bottom-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            background: #FFFFFF;
            border: 1px solid #6E746F;
            border-radius: 17px;
            padding: 20px 24px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
        }

        .back-btn {
            text-decoration: none;
            color: #355E3B;
            background: #EEF4EE;
            border: 1px solid #D5E1D5;
            padding: 10px 17px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 700;
            transition: 0.2s;
        }

        .back-btn:hover {
            background: #E4EEE4;
            transform: translateY(-1px);
        }

        .status-actions {
            display: flex;
            gap: 8px;
        }

        .approve-btn,
        .reject-btn {
            text-decoration: none;
            padding: 10px 17px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 700;
            transition: 0.2s;
        }

        .approve-btn {
            color: #355E3B;
            background: #E7F2E9;
            border: 1px solid #CFE1D1;
        }

        .reject-btn {
            color: #7B514B;
            background: #F8F0EE;
            border: 1px solid #E5D5D1;
        }

        .approve-btn:hover,
        .reject-btn:hover {
            transform: translateY(-1px);
        }

        /* =========================
           FOOTER
           ========================= */

        footer {
            text-align: center;
            padding: 30px;
            color: #718077;
            font-size: 13px;
        }

        /* =========================
           RESPONSIVE
           ========================= */

        @media (max-width: 800px) {

            .details-grid {
                grid-template-columns: 1fr;
            }

            .detail-box.full {
                grid-column: auto;
            }

            .status-card {
                align-items: flex-start;
                flex-direction: column;
                gap: 12px;
            }

            .bottom-actions {
                flex-direction: column;
                align-items: stretch;
            }

            .status-actions {
                width: 100%;
            }

            .approve-btn,
            .reject-btn,
            .back-btn {
                text-align: center;
                flex: 1;
            }
        }

        @media (max-width: 600px) {

            nav {
                padding: 14px 5%;
                min-height: 90px;
            }

            .brand {
                margin-left: 55px;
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

            .nav-links {
                gap: 10px;
            }

            .nav-links a {
                font-size: 12px;
            }

            .nav-links .logout {
                padding: 8px 10px;
            }

            .container {
                width: 92%;
            }

            .welcome {
                padding: 21px 22px;
            }

            .welcome h1 {
                font-size: 25px;
            }

            .welcome p {
                font-size: 13px;
            }

            .section {
                padding: 21px;
            }

            .details-grid {
                gap: 11px;
            }

            .detail-box {
                padding: 14px;
            }
        }

    </style>

</head>

<body>

    <!-- MENU BUTTON -->

    <button class="menu-btn"
            onclick="toggleMenu()"
            aria-label="Open menu">

        <span></span>
        <span></span>
        <span></span>

    </button>

    <!-- OVERLAY -->

    <div class="overlay"
         id="overlay"
         onclick="toggleMenu()">
    </div>

    <!-- SIDEBAR -->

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

            <a href="ngo-verification.jsp" class="active">
                <span class="menu-icon verification-icon"></span>
                NGO Verification
            </a>

            <a href="admin-cause-requests.jsp">
                <span class="menu-icon cause-icon"></span>
                Cause Requests
            </a>

            <a href="donation-history.jsp">
                <span class="menu-icon donation-icon"></span>
                Donations
            </a>

            <a href="admin-fund-allocation.jsp">
                <span class="menu-icon wallet-icon"></span>
                Fund Allocation
            </a>

            <a href="#">
                <span class="menu-icon expenditure-icon"></span>
                Expenditure
            </a>

            <a href="#">
                <span class="menu-icon report-icon"></span>
                Reports
            </a>

            <a href="#">
                <span class="menu-icon activity-icon"></span>
                Activities
            </a>

        </div>

        <!-- LOGOUT -->

        <div class="logout-wrapper">

            <a href="login.jsp" class="logout">

                <span class="menu-icon logout-icon">

                    <svg viewBox="0 0 24 24" aria-hidden="true">

                        <path d="M10 5H6a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h4"/>
                        <path d="M13 8l4 4-4 4"/>
                        <path d="M17 12H9"/>

                    </svg>

                </span>

                Logout

            </a>

        </div>

    </div>

    <!-- NAVBAR -->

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

    <!-- MAIN -->

    <div class="container">

        <!-- PAGE HEADER -->

        <div class="welcome">

            <div class="welcome-content">

                <h1>
                    View NGO Details
                </h1>

                <p>
                    Review the complete organization information,
                    funding request details, and verification status
                    before making an administrative decision.
                </p>

            </div>

            <div class="welcome-line"></div>

        </div>

        <!-- STATUS -->

        <div class="status-card">

            <div>

                <div class="status-title">
                    NGO Verification Status
                </div>

                <div class="status-subtitle">
                    Current verification status of this organization
                </div>

            </div>

            <span class="status-badge <%= statusClass %>">

                <%
                    if ("APPROVED".equals(statusUpper)) {
                %>
                    Approved
                <%
                    } else if ("REJECTED".equals(statusUpper)) {
                %>
                    Rejected
                <%
                    } else {
                %>
                    Pending
                <%
                    }
                %>

            </span>

        </div>

        <!-- ORGANIZATION INFORMATION -->

        <div class="section">

            <div class="section-title">

                <div class="section-title-line"></div>

                <div>

                    <h2>
                        Organization Information
                    </h2>

                    <p>
                        Basic registration and contact information of the NGO.
                    </p>

                </div>

            </div>

            <div class="details-grid">

                <div class="detail-box">

                    <div class="detail-label">
                        NGO ID
                    </div>

                    <div class="detail-value highlight">
                        #NGO-<%= ngoId %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        NGO Name
                    </div>

                    <div class="detail-value highlight">
                        <%= ngoName %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Registration ID
                    </div>

                    <div class="detail-value">
                        <%= registrationId.isEmpty() ? "Not Provided" : registrationId %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Contact Person
                    </div>

                    <div class="detail-value">
                        <%= contactPerson.isEmpty() ? "Not Provided" : contactPerson %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Email Address
                    </div>

                    <div class="detail-value">
                        <%= email.isEmpty() ? "Not Provided" : email %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Mobile Number
                    </div>

                    <div class="detail-value">
                        <%= mobile.isEmpty() ? "Not Provided" : mobile %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Location
                    </div>

                    <div class="detail-value">
                        <%= location.isEmpty() ? "Not Provided" : location %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Address
                    </div>

                    <div class="detail-value">
                        <%= address.isEmpty() ? "Not Provided" : address %>
                    </div>

                </div>

            </div>

        </div>

        <!-- FUNDING INFORMATION -->

        <div class="section">

            <div class="section-title">

                <div class="section-title-line"></div>

                <div>

                    <h2>
                        Funding Request Information
                    </h2>

                    <p>
                        Details about the project and requested financial support.
                    </p>

                </div>

            </div>

            <div class="details-grid">

                <div class="detail-box">

                    <div class="detail-label">
                        Cause / Project Name
                    </div>

                    <div class="detail-value highlight">
                        <%= causeName.isEmpty() ? "Not Provided" : causeName %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Funding Category
                    </div>

                    <div class="detail-value">
                        <%= fundingCategory.isEmpty() ? "Not Provided" : fundingCategory %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Required Amount
                    </div>

                    <div class="detail-value highlight">
                        Rs. <%= requiredAmount.isEmpty() ? "0" : requiredAmount %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Beneficiaries
                    </div>

                    <div class="detail-value">
                        <%= beneficiaries.isEmpty() ? "Not Provided" : beneficiaries %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Priority
                    </div>

                    <div class="detail-value">
                        <%= priority.isEmpty() ? "Not Provided" : priority %>
                    </div>

                </div>

                <div class="detail-box">

                    <div class="detail-label">
                        Previous Funding
                    </div>

                    <div class="detail-value">
                        <%= previousFunding.isEmpty() ? "Not Provided" : previousFunding %>
                    </div>

                </div>

            </div>

        </div>

        <!-- PROJECT DETAILS -->

        <div class="section">

            <div class="section-title">

                <div class="section-title-line"></div>

                <div>

                    <h2>
                        Project Details
                    </h2>

                    <p>
                        Purpose, planned fund usage, and expected project outcomes.
                    </p>

                </div>

            </div>

            <div class="details-grid">

                <div class="detail-box full">

                    <div class="detail-label">
                        Purpose of Funding
                    </div>

                    <div class="detail-value">
                        <%= purpose.isEmpty() ? "Not Provided" : purpose %>
                    </div>

                </div>

                <div class="detail-box full">

                    <div class="detail-label">
                        Project Description
                    </div>

                    <div class="detail-value">
                        <%= description.isEmpty() ? "Not Provided" : description %>
                    </div>

                </div>

                <div class="detail-box full">

                    <div class="detail-label">
                        How Funds Will Be Used
                    </div>

                    <div class="detail-value">
                        <%= fundsUsage.isEmpty() ? "Not Provided" : fundsUsage %>
                    </div>

                </div>

                <div class="detail-box full">

                    <div class="detail-label">
                        Expected Impact / Outcomes
                    </div>

                    <div class="detail-value">
                        <%= expectedImpact.isEmpty() ? "Not Provided" : expectedImpact %>
                    </div>

                </div>

                <div class="detail-box full">

                    <div class="detail-label">
                        Additional Notes
                    </div>

                    <div class="detail-value">
                        <%= additionalNotes.isEmpty() ? "Not Provided" : additionalNotes %>
                    </div>

                </div>

            </div>

        </div>

        <!-- ACTIONS -->

        <div class="bottom-actions">

            <a href="ngo-verification.jsp" class="back-btn">
                Back to NGO Verification
            </a>

            <div class="status-actions">

                <%
                    if ("PENDING".equals(statusUpper)) {
                %>

                    <a href="<%= request.getContextPath() %>/UpdateNGOStatusServlet?id=<%= ngoId %>&status=APPROVED"
                       class="approve-btn"
                       onclick="return confirm('Are you sure you want to approve this NGO?');">
                        Approve NGO
                    </a>

                    <a href="<%= request.getContextPath() %>/UpdateNGOStatusServlet?id=<%= ngoId %>&status=REJECTED"
                       class="reject-btn"
                       onclick="return confirm('Are you sure you want to reject this NGO?');">
                        Reject NGO
                    </a>

                <%
                    } else if ("APPROVED".equals(statusUpper)) {
                %>

                    <a href="<%= request.getContextPath() %>/UpdateNGOStatusServlet?id=<%= ngoId %>&status=REJECTED"
                       class="reject-btn"
                       onclick="return confirm('Are you sure you want to reject this NGO?');">
                        Reject NGO
                    </a>

                <%
                    } else if ("REJECTED".equals(statusUpper)) {
                %>

                    <a href="<%= request.getContextPath() %>/UpdateNGOStatusServlet?id=<%= ngoId %>&status=APPROVED"
                       class="approve-btn"
                       onclick="return confirm('Are you sure you want to approve this NGO?');">
                        Approve NGO
                    </a>

                <%
                    }
                %>

            </div>

        </div>

    </div>

    <!-- FOOTER -->

   <footer>
    © 2026 Sahyog Foundation. All Rights Reserved. | Together, We Create Change.
</footer>

    <!-- JAVASCRIPT -->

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