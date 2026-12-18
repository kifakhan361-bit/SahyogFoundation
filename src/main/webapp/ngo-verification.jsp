<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
    int totalNGOs = 0;
    int pendingNGOs = 0;
    int approvedNGOs = 0;
    int rejectedNGOs = 0;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {

        con = DBConnection.getConnection();

        if (con != null) {

            String countSql =
                    "SELECT " +
                    "COUNT(*) AS total_ngos, " +

                    "COALESCE(SUM(" +
                    "CASE " +
                    "WHEN UPPER(COALESCE(NULLIF(u.verification_status,''), " +
                    "NULLIF(n.verification_status,''), " +
                    "NULLIF(fr.status,''), 'PENDING')) = 'PENDING' " +
                    "THEN 1 ELSE 0 END" +
                    "),0) AS pending_ngos, " +

                    "COALESCE(SUM(" +
                    "CASE " +
                    "WHEN UPPER(COALESCE(NULLIF(u.verification_status,''), " +
                    "NULLIF(n.verification_status,''), " +
                    "NULLIF(fr.status,''), 'PENDING')) = 'APPROVED' " +
                    "THEN 1 ELSE 0 END" +
                    "),0) AS approved_ngos, " +

                    "COALESCE(SUM(" +
                    "CASE " +
                    "WHEN UPPER(COALESCE(NULLIF(u.verification_status,''), " +
                    "NULLIF(n.verification_status,''), " +
                    "NULLIF(fr.status,''), 'PENDING')) = 'REJECTED' " +
                    "THEN 1 ELSE 0 END" +
                    "),0) AS rejected_ngos " +

                    "FROM users u " +

                    "LEFT JOIN ngos n " +
                    "ON n.user_id = u.id " +

                    "LEFT JOIN funding_requests fr " +
                    "ON fr.id = (" +
                    "SELECT MAX(fr2.id) " +
                    "FROM funding_requests fr2 " +
                    "WHERE fr2.user_id = u.id" +
                    ") " +

                    "WHERE UPPER(u.role) = 'NGO'";

            ps = con.prepareStatement(countSql);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalNGOs = rs.getInt("total_ngos");
                pendingNGOs = rs.getInt("pending_ngos");
                approvedNGOs = rs.getInt("approved_ngos");
                rejectedNGOs = rs.getInt("rejected_ngos");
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
%>

<!DOCTYPE html>

<html>

<head>

    <meta charset="UTF-8">

    <title>NGO Verification - Sahyog Foundation</title>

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
           WELCOME BOX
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
            margin-bottom: 32px;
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
           SUMMARY CARDS
           ========================= */

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 18px;
            margin-bottom: 30px;
        }

        .stat-card {
            position: relative;
            overflow: hidden;
            background: white;
            border-radius: 16px;
            padding: 23px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.08);
            border: 1px solid #BFC8BF;
            transition: 0.2s;
        }

        .stat-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(53,94,59,0.13);
        }

        .stat-card::after {
            content: "";
            position: absolute;
            width: 70px;
            height: 70px;
            right: -28px;
            top: -28px;
            border-radius: 50%;
            background: #EEF5ED;
        }

        .stat-card .label {
            color: #66736A;
            font-size: 13px;
            margin-bottom: 9px;
            position: relative;
            z-index: 2;
        }

        .stat-card .number {
            color: #355E3B;
            font-size: 29px;
            font-weight: bold;
            position: relative;
            z-index: 2;
        }

        .stat-card .small {
            margin-top: 7px;
            color: #5F8D6E;
            font-size: 12px;
            position: relative;
            z-index: 2;
        }

        /* =========================
           VERIFICATION SECTION
           ========================= */

        .section {
            background: rgba(255,255,255,0.97);
            border-radius: 17px;
            padding: 28px;
            margin-bottom: 26px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
            border: 1px solid #6E746F;
        }

        .section-title {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 23px;
            padding-bottom: 17px;
            border-bottom: 1px solid #BFC5BF;
        }

        .section-title-main {
            display: flex;
            align-items: stretch;
            gap: 12px;
        }

        .section-title-line {
            width: 4px;
            min-width: 4px;
            background: #5F8D6E;
            border-radius: 4px;
        }

        .section-title h2 {
            color: #26352B;
            font-size: 22px;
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
           SEARCH / FILTER
           ========================= */

        .filter-row {
            display: grid;
            grid-template-columns: 1fr 220px;
            gap: 15px;
            margin-bottom: 24px;
        }

        .search-box,
        .filter-box {
            position: relative;
        }

        .search-box input,
        .filter-box select {
            width: 100%;
            height: 46px;
            border: 1px solid #BFC8BF;
            border-radius: 9px;
            background: #FFFFFF;
            color: #26352B;
            padding: 0 14px;
            font-size: 13px;
            outline: none;
        }

        .search-box input:focus,
        .filter-box select:focus {
            border-color: #5F8D6E;
            box-shadow: 0 0 0 3px rgba(95,141,110,0.10);
        }

        .search-box input::placeholder {
            color: #89938C;
        }

        /* =========================
           NGO TABLE
           ========================= */

        .table-wrapper {
            width: 100%;
            overflow-x: auto;
            border: 1px solid #D0D8D0;
            border-radius: 11px;
        }

        .ngo-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 1100px;
        }

        .ngo-table th {
            background: #F1F6F0;
            color: #355E3B;
            font-size: 12px;
            font-weight: 700;
            text-align: left;
            padding: 14px 15px;
            border-bottom: 1px solid #CBD6CB;
        }

        .ngo-table td {
            padding: 15px;
            font-size: 13px;
            color: #59655D;
            border-bottom: 1px solid #E0E6E0;
            background: #FFFFFF;
        }

        .ngo-table tr:last-child td {
            border-bottom: none;
        }

        .ngo-table tr:hover td {
            background: #FAFCF9;
        }

        .ngo-id {
            color: #355E3B;
            font-weight: 700;
        }

        .ngo-name {
            color: #26352B;
            font-weight: 700;
        }

        .status-badge {
            display: inline-block;
            padding: 6px 10px;
            border-radius: 15px;
            font-size: 11px;
            font-weight: bold;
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
           ACTIONS
           ========================= */

        .actions {
            display: flex;
            gap: 6px;
            flex-wrap: wrap;
        }

        .action-btn {
            display: inline-block;
            text-decoration: none;
            padding: 7px 10px;
            border-radius: 6px;
            font-size: 11px;
            font-weight: 700;
            transition: 0.2s;
            cursor: pointer;
        }

        .verify-btn {
            color: #355E3B;
            background: #E7F2E9;
            border: 1px solid #CFE1D1;
        }

        .reject-btn {
            color: #7B514B;
            background: #F8F0EE;
            border: 1px solid #E5D5D1;
        }

        .action-btn:hover {
            transform: translateY(-1px);
        }

        .empty-row {
            text-align: center;
            padding: 30px !important;
            color: #78847C !important;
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

        @media (max-width: 950px) {

            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .filter-row {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 600px) {

            .stats-grid {
                grid-template-columns: 1fr;
            }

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

            .section-title {
                display: block;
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

            <a href="<%= request.getContextPath() %>/admin-dashboard.jsp">

                <span class="menu-icon dashboard-icon"></span>

                Dashboard

            </a>


            <a href="<%= request.getContextPath() %>/user-management.jsp">

                <span class="menu-icon users-icon"></span>

                User Management

            </a>


            <a href="<%= request.getContextPath() %>/ngo-verification.jsp"
               class="active">

                <span class="menu-icon verification-icon"></span>

                NGO Verification

            </a>


            <a href="<%= request.getContextPath() %>/admin-cause-requests.jsp">

                <span class="menu-icon cause-icon"></span>

                Cause Requests

            </a>


            <a href="<%= request.getContextPath() %>/admin-donation-history.jsp">

                <span class="menu-icon donation-icon"></span>

                Donations

            </a>


            <a href="<%= request.getContextPath() %>/admin-fund-allocation.jsp">

                <span class="menu-icon wallet-icon"></span>

                Fund Allocation

            </a>


            <a href="<%= request.getContextPath() %>/expenditure.jsp">

                <span class="menu-icon expenditure-icon"></span>

                Expenditure

            </a>


            <a href="<%= request.getContextPath() %>/reports.jsp">

                <span class="menu-icon report-icon"></span>

                Reports

            </a>


            <a href="<%= request.getContextPath() %>/activities.jsp">

                <span class="menu-icon activity-icon"></span>

                Activities

            </a>

        </div>


        <!-- LOGOUT -->

        <div class="logout-wrapper">

            <a href="login.jsp" class="logout">

                <span class="menu-icon logout-icon">

                    <svg viewBox="0 0 24 24" aria-hidden="true">

                        <path d="M10 5H6a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h4">
                        </path>

                        <path d="M13 8l4 4-4 4">
                        </path>

                        <path d="M17 12H9">
                        </path>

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
                    NGO Verification
                </h1>

                <p>
                    Review registered NGO information and verify eligible
                    organizations before they can participate in the
                    Sahyog Foundation funding process.
                </p>

            </div>

            <div class="welcome-line"></div>

        </div>


        <!-- SUMMARY CARDS -->

        <div class="stats-grid">

            <div class="stat-card">

                <div class="label">
                    Total NGOs
                </div>

                <div class="number">
                    <%= totalNGOs %>
                </div>

                <div class="small">
                    NGO verification records
                </div>

            </div>


            <div class="stat-card">

                <div class="label">
                    Pending Verification
                </div>

                <div class="number">
                    <%= pendingNGOs %>
                </div>

                <div class="small">
                    Waiting for admin review
                </div>

            </div>


            <div class="stat-card">

                <div class="label">
                    Approved NGOs
                </div>

                <div class="number">
                    <%= approvedNGOs %>
                </div>

                <div class="small">
                    Successfully approved
                </div>

            </div>


            <div class="stat-card">

                <div class="label">
                    Rejected NGOs
                </div>

                <div class="number">
                    <%= rejectedNGOs %>
                </div>

                <div class="small">
                    Verification rejected
                </div>

            </div>

        </div>


        <!-- NGO VERIFICATION SECTION -->

        <div class="section">

            <div class="section-title">

                <div class="section-title-main">

                    <div class="section-title-line"></div>

                    <div>

                        <h2>
                            Registered NGOs
                        </h2>

                        <p>
                            Review NGO details and manage verification status.
                        </p>

                    </div>

                </div>

            </div>


            <!-- SEARCH AND FILTER -->

            <div class="filter-row">

                <div class="search-box">

                    <input
                        type="text"
                        id="searchInput"
                        placeholder="Search by NGO name, email or registration ID..."
                        onkeyup="filterNGOs">

                </div>


                <div class="filter-box">

                    <select
                        id="statusFilter"
                        onchange="filterNGOs()">

                        <option value="ALL">
                            All Status
                        </option>

                        <option value="PENDING">
                            Pending
                        </option>

                        <option value="APPROVED">
                            Approved
                        </option>

                        <option value="REJECTED">
                            Rejected
                        </option>

                    </select>

                </div>

            </div>


            <!-- NGO TABLE -->

            <div class="table-wrapper">

                <table class="ngo-table">

                    <thead>

                        <tr>

                            <th>NGO ID</th>
                            <th>NGO Name</th>
                            <th>Registration ID</th>
                            <th>Contact Person</th>
                            <th>Email</th>
                            <th>Mobile</th>
                            <th>Location</th>
                            <th>Status</th>
                            <th>Actions</th>

                        </tr>

                    </thead>


                    <tbody id="ngoTableBody">

                        <%

                            Connection ngoCon = null;
                            PreparedStatement ngoPs = null;
                            ResultSet ngoRs = null;

                            boolean hasNGOs = false;

                            try {

                                ngoCon = DBConnection.getConnection();

                                if (ngoCon != null) {

                                    String ngoSql =

                                            "SELECT " +

                                            "u.id AS user_id, " +
                                            "u.name AS user_name, " +
                                            "u.email AS user_email, " +
                                            "u.verification_status AS user_verification_status, " +

                                            "n.ngo_id, " +
                                            "n.ngo_name, " +
                                            "n.registration_number, " +
                                            "n.email AS ngo_email, " +
                                            "n.phone, " +
                                            "n.city, " +
                                            "n.state, " +
                                            "n.address, " +
                                            "n.verification_status AS ngo_verification_status, " +

                                            "fr.ngo_name AS fr_ngo_name, " +
                                            "fr.registration_id AS fr_registration_id, " +
                                            "fr.contact_person AS fr_contact_person, " +
                                            "fr.email AS fr_email, " +
                                            "fr.mobile AS fr_mobile, " +
                                            "fr.location AS fr_location, " +
                                            "fr.status AS fr_status " +

                                            "FROM users u " +

                                            "LEFT JOIN ngos n " +
                                            "ON n.user_id = u.id " +

                                            "LEFT JOIN funding_requests fr " +
                                            "ON fr.id = (" +
                                            "SELECT MAX(fr2.id) " +
                                            "FROM funding_requests fr2 " +
                                            "WHERE fr2.user_id = u.id" +
                                            ") " +

                                            "WHERE UPPER(u.role) = 'NGO' " +

                                            "ORDER BY u.id DESC";


                                    ngoPs = ngoCon.prepareStatement(ngoSql);

                                    ngoRs = ngoPs.executeQuery();


                                    while (ngoRs.next()) {

                                        hasNGOs = true;


                                        int ngoTableId =
                                                ngoRs.getInt("ngo_id");

                                        int userId =
                                                ngoRs.getInt("user_id");

                                        int displayNgoId =
                                                ngoRs.wasNull()
                                                ? userId
                                                : ngoTableId;


                                        String ngoName =
                                                ngoRs.getString("ngo_name");

                                        if (ngoName == null ||
                                            ngoName.trim().isEmpty()) {

                                            ngoName =
                                                ngoRs.getString("fr_ngo_name");
                                        }

                                        if (ngoName == null ||
                                            ngoName.trim().isEmpty()) {

                                            ngoName =
                                                ngoRs.getString("user_name");
                                        }


                                        String registrationId =
                                                ngoRs.getString(
                                                    "registration_number"
                                                );

                                        if (registrationId == null ||
                                            registrationId.trim().isEmpty()) {

                                            registrationId =
                                                ngoRs.getString(
                                                    "fr_registration_id"
                                                );
                                        }


                                        String contactPerson =
                                                ngoRs.getString("user_name");

                                        if (contactPerson == null ||
                                            contactPerson.trim().isEmpty()) {

                                            contactPerson =
                                                ngoRs.getString(
                                                    "fr_contact_person"
                                                );
                                        }


                                        String email =
                                                ngoRs.getString("ngo_email");

                                        if (email == null ||
                                            email.trim().isEmpty()) {

                                            email =
                                                ngoRs.getString("user_email");
                                        }

                                        if (email == null ||
                                            email.trim().isEmpty()) {

                                            email =
                                                ngoRs.getString("fr_email");
                                        }


                                        String mobile =
                                                ngoRs.getString("phone");

                                        if (mobile == null ||
                                            mobile.trim().isEmpty()) {

                                            mobile =
                                                ngoRs.getString("fr_mobile");
                                        }


                                        String city =
                                                ngoRs.getString("city");

                                        String state =
                                                ngoRs.getString("state");

                                        String location = "";

                                        if (city != null &&
                                            !city.trim().isEmpty()) {

                                            location = city.trim();
                                        }

                                        if (state != null &&
                                            !state.trim().isEmpty()) {

                                            if (!location.isEmpty()) {
                                                location += ", ";
                                            }

                                            location += state.trim();
                                        }

                                        if (location.isEmpty()) {

                                            location =
                                                ngoRs.getString(
                                                    "fr_location"
                                                );
                                        }


                                        String status =
                                                ngoRs.getString(
                                                    "user_verification_status"
                                                );

                                        if (status == null ||
                                            status.trim().isEmpty()) {

                                            status =
                                                ngoRs.getString(
                                                    "ngo_verification_status"
                                                );
                                        }

                                        if (status == null ||
                                            status.trim().isEmpty()) {

                                            status =
                                                ngoRs.getString("fr_status");
                                        }

                                        if (status == null ||
                                            status.trim().isEmpty()) {

                                            status = "PENDING";
                                        }


                                        if (ngoName == null)
                                            ngoName = "";

                                        if (registrationId == null)
                                            registrationId = "";

                                        if (contactPerson == null)
                                            contactPerson = "";

                                        if (email == null)
                                            email = "";

                                        if (mobile == null)
                                            mobile = "";

                                        if (location == null)
                                            location = "";


                                        String statusUpper =
                                                status.trim().toUpperCase();


                                        String statusClass =
                                                "pending";


                                        if ("APPROVED".equals(statusUpper)) {

                                            statusClass =
                                                "approved";

                                        } else if ("REJECTED".equals(statusUpper)) {

                                            statusClass =
                                                "rejected";
                                        }

                        %>

                        <tr
                            data-name="<%= ngoName.toLowerCase() %>"
                            data-email="<%= email.toLowerCase() %>"
                            data-registration="<%= registrationId.toLowerCase() %>"
                            data-status="<%= statusUpper %>">


                            <td>

                                <span class="ngo-id">

                                    #NGO-<%= displayNgoId %>

                                </span>

                            </td>


                            <td>

                                <span class="ngo-name">

                                    <%= ngoName %>

                                </span>

                            </td>


                            <td>

                                <%= registrationId %>

                            </td>


                            <td>

                                <%= contactPerson %>

                            </td>


                            <td>

                                <%= email %>

                            </td>


                            <td>

                                <%= mobile %>

                            </td>


                            <td>

                                <%= location %>

                            </td>


                            <td>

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

                            </td>


                            <!-- ACTIONS -->

                            <td>

                                <div class="actions">

                                    <%

                                        if ("PENDING".equals(statusUpper)) {

                                    %>

                                    <!-- APPROVE -->

                                    <a
                                        href="<%= request.getContextPath() %>/UpdateNGOStatusServlet?id=<%= userId %>&status=APPROVED"
                                        class="action-btn verify-btn"
                                        onclick="return confirm('Are you sure you want to approve this NGO?');">

                                        Approve

                                    </a>


                                    <!-- REJECT -->

                                    <a
                                        href="<%= request.getContextPath() %>/UpdateNGOStatusServlet?id=<%= userId %>&status=REJECTED"
                                        class="action-btn reject-btn"
                                        onclick="return confirm('Are you sure you want to reject this NGO?');">

                                        Reject

                                    </a>


                                    <%

                                        } else if ("APPROVED".equals(statusUpper)) {

                                    %>

                                    <!-- REJECT APPROVED NGO -->

                                    <a
                                        href="<%= request.getContextPath() %>/UpdateNGOStatusServlet?id=<%= userId %>&status=REJECTED"
                                        class="action-btn reject-btn"
                                        onclick="return confirm('Are you sure you want to reject this NGO?');">

                                        Reject

                                    </a>


                                    <%

                                        } else if ("REJECTED".equals(statusUpper)) {

                                    %>

                                    <!-- APPROVE REJECTED NGO -->

                                    <a
                                        href="<%= request.getContextPath() %>/UpdateNGOStatusServlet?id=<%= userId %>&status=APPROVED"
                                        class="action-btn verify-btn"
                                        onclick="return confirm('Are you sure you want to approve this NGO?');">

                                        Approve

                                    </a>


                                    <%

                                        }

                                    %>

                                </div>

                            </td>

                        </tr>


                        <%

                                    }

                                }

                            } catch (Exception e) {

                                e.printStackTrace();

                        %>

                        <tr>

                            <td colspan="9" class="empty-row">

                                Unable to load NGO records.

                            </td>

                        </tr>

                        <%

                            } finally {

                                try {

                                    if (ngoRs != null)
                                        ngoRs.close();

                                } catch (Exception e) {}


                                try {

                                    if (ngoPs != null)
                                        ngoPs.close();

                                } catch (Exception e) {}


                                try {

                                    if (ngoCon != null)
                                        ngoCon.close();

                                } catch (Exception e) {}

                            }


                            if (!hasNGOs) {

                        %>

                        <tr>

                            <td colspan="9" class="empty-row">

                                No NGO verification records found.

                            </td>

                        </tr>

                        <%

                            }

                        %>

                    </tbody>

                </table>

            </div>

        </div>

    </div>


    <!-- FOOTER -->

    <footer>

        © 2026 Sahyog Foundation. All Rights Reserved.
        | Together, We Create Change.

    </footer>


    <!-- JAVASCRIPT -->

    <script>

        function toggleMenu() {

            document.getElementById("sidebar")
                .classList.toggle("active");

            document.getElementById("overlay")
                .classList.toggle("active");
        }


        function filterNGOs() {

            var searchInput =
                document.getElementById("searchInput")
                    .value.toLowerCase();

            var statusFilter =
                document.getElementById("statusFilter")
                    .value.toUpperCase();

            var rows =
                document.querySelectorAll(
                    "#ngoTableBody tr[data-status]"
                );


            rows.forEach(function(row) {

                var name =
                    row.getAttribute("data-name");

                var email =
                    row.getAttribute("data-email");

                var registration =
                    row.getAttribute("data-registration");

                var status =
                    row.getAttribute("data-status");


                var searchMatch =

                    name.indexOf(searchInput) !== -1 ||

                    email.indexOf(searchInput) !== -1 ||

                    registration.indexOf(searchInput) !== -1;


                var statusMatch =

                    statusFilter === "ALL" ||

                    status === statusFilter;


                if (searchMatch && statusMatch) {

                    row.style.display = "";

                } else {

                    row.style.display = "none";

                }

            });

        }

    </script>

</body>

</html>