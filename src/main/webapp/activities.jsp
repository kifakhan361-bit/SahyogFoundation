<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
    int totalActivities = 0;
    int donationActivities = 0;
    int allocationActivities = 0;
    int expenditureActivities = 0;
    int requestActivities = 0;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {

        con = DBConnection.getConnection();

        if (con != null) {

            /* Total donations */
            ps = con.prepareStatement(
                "SELECT COUNT(*) FROM donations"
            );
            rs = ps.executeQuery();

            if (rs.next()) {
                donationActivities = rs.getInt(1);
            }

            rs.close();
            ps.close();


            /* Total allocations */
            ps = con.prepareStatement(
                "SELECT COUNT(*) FROM fund_allocations"
            );
            rs = ps.executeQuery();

            if (rs.next()) {
                allocationActivities = rs.getInt(1);
            }

            rs.close();
            ps.close();


            /* Total expenditures */
            ps = con.prepareStatement(
                "SELECT COUNT(*) FROM expenditures"
            );
            rs = ps.executeQuery();

            if (rs.next()) {
                expenditureActivities = rs.getInt(1);
            }

            rs.close();
            ps.close();


            /* Total funding requests */
            ps = con.prepareStatement(
                "SELECT COUNT(*) FROM funding_requests"
            );
            rs = ps.executeQuery();

            if (rs.next()) {
                requestActivities = rs.getInt(1);
            }

            rs.close();
            ps.close();

            totalActivities =
                donationActivities
                + allocationActivities
                + expenditureActivities
                + requestActivities;
        }

    } catch (Exception e) {

        e.printStackTrace();

    } finally {

        try {
            if (rs != null) rs.close();
        } catch (Exception e) {
        }

        try {
            if (ps != null) ps.close();
        } catch (Exception e) {
        }

        try {
            if (con != null) con.close();
        } catch (Exception e) {
        }
    }
%>

<!DOCTYPE html>

<html>

<head>

    <meta charset="UTF-8">

    <title>Activities - Sahyog Foundation</title>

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
           HAMBURGER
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
            color: white;
            font-size: 23px;
            cursor: pointer;
            box-shadow: 0 5px 15px rgba(0,0,0,0.15);
            transition: 0.2s;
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
            box-shadow: 0 2px 12px rgba(53, 94, 59, 0.06);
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
           SAME GREEN HEADING BOX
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
            padding: 30px 34px 27px 34px;
            margin-bottom: 32px;
            overflow: hidden;
            box-shadow: 0 10px 28px rgba(53, 94, 59, 0.18);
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
            line-height: 1.2;
            margin-bottom: 10px;
        }

        .welcome p {
            color: #EDF5ED;
            font-size: 16px;
            line-height: 1.7;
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
            margin-top: 21px;
        }

        /* =========================
           ACTIVITY OVERVIEW
           ========================= */

        .overview-title {
            margin-bottom: 18px;
        }

        .overview-title h2 {
            font-size: 22px;
            color: #26352B;
            font-weight: 800;
        }

        .overview-title p {
            color: #68736C;
            font-size: 13px;
            margin-top: 5px;
        }

        .activity-stats {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 17px;
            margin-bottom: 28px;
        }

        .activity-stat {
            background: #FFFFFF;
            border: 1px solid #C8D0C9;
            border-radius: 16px;
            padding: 22px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
            position: relative;
            overflow: hidden;
        }

        .activity-stat::before {
            content: "";
            position: absolute;
            width: 5px;
            height: 100%;
            left: 0;
            top: 0;
            background: #5F8D6E;
        }

        .stat-label {
            color: #68736C;
            font-size: 12px;
            font-weight: 700;
            margin-bottom: 9px;
        }

        .stat-value {
            color: #355E3B;
            font-size: 28px;
            font-weight: 800;
        }

        /* =========================
           ACTIVITY TIMELINE
           ========================= */

        .activity-section {
            background: #FFFFFF;
            border: 1px solid #C8D0C9;
            border-radius: 17px;
            padding: 28px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
            margin-bottom: 28px;
        }

        .section-header {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding-bottom: 18px;
            margin-bottom: 22px;
            border-bottom: 2px solid #355E3B;
        }

        .section-line {
            width: 4px;
            min-width: 4px;
            height: 45px;
            background: #5F8D6E;
            border-radius: 4px;
        }

        .section-header h2 {
            color: #26352B;
            font-size: 22px;
            font-weight: 800;
        }

        .section-header p {
            color: #68736C;
            font-size: 13px;
            margin-top: 5px;
        }

        .timeline {
            position: relative;
            padding-left: 35px;
        }

        .timeline::before {
            content: "";
            position: absolute;
            left: 10px;
            top: 5px;
            bottom: 5px;
            width: 2px;
            background: #D7E3D8;
        }

        .timeline-item {
            position: relative;
            padding: 0 0 23px 18px;
        }

        .timeline-item:last-child {
            padding-bottom: 0;
        }

        .timeline-dot {
            position: absolute;
            width: 13px;
            height: 13px;
            border-radius: 50%;
            background: #5F8D6E;
            border: 3px solid #E7F1E9;
            left: -31px;
            top: 3px;
        }

        .activity-card {
            background: #F8FAF7;
            border: 1px solid #D5DDD6;
            border-radius: 12px;
            padding: 17px 18px;
        }

        .activity-card h3 {
            color: #355E3B;
            font-size: 15px;
            font-weight: 800;
            margin-bottom: 6px;
        }

        .activity-card p {
            color: #68736C;
            font-size: 12px;
            line-height: 1.6;
        }

        .activity-time {
            display: inline-block;
            margin-top: 8px;
            color: #5F8D6E;
            font-size: 11px;
            font-weight: 700;
        }

        /* =========================
           DATABASE ACTIVITY TABLE
           ========================= */

        .records-section {
            background: #FFFFFF;
            border: 1px solid #C8D0C9;
            border-radius: 17px;
            padding: 28px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
            margin-bottom: 28px;
        }

        .records-wrapper {
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 700px;
        }

        thead {
            background: #355E3B;
        }

        th {
            color: #FFFFFF;
            text-align: left;
            padding: 13px 14px;
            font-size: 12px;
            font-weight: 700;
        }

        td {
            padding: 14px;
            border-bottom: 1px solid #E1E6E1;
            color: #4F5B53;
            font-size: 12px;
        }

        tbody tr:nth-child(even) td {
            background: #F8FAF7;
        }

        tbody tr:hover td {
            background: #EEF5EE;
        }

        .activity-type {
            display: inline-block;
            padding: 6px 9px;
            border-radius: 7px;
            background: #EDF5ED;
            color: #355E3B;
            font-size: 10px;
            font-weight: 700;
        }

        /* =========================
           ACTIVITY SUMMARY
           ========================= */

        .summary-section {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 22px;
            margin-bottom: 28px;
        }

        .summary-card {
            background: #FFFFFF;
            border: 1px solid #C8D0C9;
            border-radius: 17px;
            padding: 27px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
        }

        .summary-card h2 {
            color: #26352B;
            font-size: 20px;
            font-weight: 800;
            margin-bottom: 8px;
        }

        .summary-card p {
            color: #68736C;
            font-size: 12px;
            line-height: 1.6;
            margin-bottom: 20px;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            padding: 13px 0;
            border-bottom: 1px solid #E1E6E1;
        }

        .summary-row:last-child {
            border-bottom: none;
        }

        .summary-row span {
            color: #59655D;
            font-size: 12px;
            font-weight: 600;
        }

        .summary-row strong {
            color: #355E3B;
            font-size: 15px;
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

        @media (max-width: 1000px) {

            .activity-stats {
                grid-template-columns: repeat(2, 1fr);
            }

            .summary-section {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 650px) {

            .activity-stats {
                grid-template-columns: 1fr;
            }

            .container {
                width: 92%;
            }

            .welcome {
                padding: 25px 22px;
            }

            .welcome h1 {
                font-size: 28px;
            }

            .welcome p {
                font-size: 14px;
            }

            .activity-section,
            .records-section,
            .summary-card {
                padding: 21px;
            }

            .brand-name {
                font-size: 24px;
            }

            .brand-subtitle {
                font-size: 13px;
            }

            .nav-links a {
                font-size: 12px;
            }
        }

    </style>

</head>

<body>


    <!-- HAMBURGER -->

    <button class="menu-btn" onclick="toggleMenu()">
        &#9776;
    </button>


    <div class="overlay" id="overlay" onclick="toggleMenu()"></div>


    <!-- SIDEBAR -->

    <div class="sidebar" id="sidebar">

        <h2>
            Sahyog Foundation
        </h2>

        <p>
            Admin Management Portal
        </p>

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

    <a href="<%= request.getContextPath() %>/ngo-verification.jsp">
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

    <a href="<%= request.getContextPath() %>/activities.jsp" class="active">
        <span class="menu-icon activity-icon"></span>
        Activities
    </a>

</div>

       <div class="logout-wrapper">

    <a href="<%= request.getContextPath() %>/login.jsp" class="logout">
        <span class="menu-icon logout-icon">
            <svg viewBox="0 0 24 24">
                <path d="M10 5H6a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h4"></path>
                <path d="M13 8l4 4-4 4"></path>
                <path d="M17 12H9"></path>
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


        <!-- SAME GREEN HEADING -->

        <div class="welcome">

            <div class="welcome-content">

                <h1>
                    Activities
                </h1>

                <p>
                    Monitor recent activities and important actions performed
                    across donations, funding requests, fund allocation, and
                    expenditure management.
                </p>

            </div>

            <div class="welcome-line"></div>

        </div>


        <!-- ACTIVITY OVERVIEW -->

        <div class="overview-title">

            <h2>
                Activity Overview
            </h2>

            <p>
                Current activity records available in the system.
            </p>

        </div>


        <div class="activity-stats">


            <div class="activity-stat">

                <div class="stat-label">
                    Total Activities
                </div>

                <div class="stat-value">
                    <%= totalActivities %>
                </div>

            </div>


            <div class="activity-stat">

                <div class="stat-label">
                    Donation Activities
                </div>

                <div class="stat-value">
                    <%= donationActivities %>
                </div>

            </div>


            <div class="activity-stat">

                <div class="stat-label">
                    Fund Allocations
                </div>

                <div class="stat-value">
                    <%= allocationActivities %>
                </div>

            </div>


            <div class="activity-stat">

                <div class="stat-label">
                    Expenditure Activities
                </div>

                <div class="stat-value">
                    <%= expenditureActivities %>
                </div>

            </div>

        </div>


        <!-- RECENT ACTIVITY TIMELINE -->

        <div class="activity-section">

            <div class="section-header">

                <div class="section-line"></div>

                <div>

                    <h2>
                        Recent System Activity
                    </h2>

                    <p>
                        Important activities currently tracked by the system.
                    </p>

                </div>

            </div>


            <div class="timeline">


                <div class="timeline-item">

                    <div class="timeline-dot"></div>

                    <div class="activity-card">

                        <h3>
                            Donation Records
                        </h3>

                        <p>
                            Donation transactions are being recorded and
                            maintained in the donation management module.
                        </p>

                        <span class="activity-time">
                            <%= donationActivities %> records available
                        </span>

                    </div>

                </div>


                <div class="timeline-item">

                    <div class="timeline-dot"></div>

                    <div class="activity-card">

                        <h3>
                            Funding Requests
                        </h3>

                        <p>
                            NGO and cause funding requests are tracked for
                            administrative review and approval.
                        </p>

                        <span class="activity-time">
                            <%= requestActivities %> requests available
                        </span>

                    </div>

                </div>


                <div class="timeline-item">

                    <div class="timeline-dot"></div>

                    <div class="activity-card">

                        <h3>
                            Fund Allocation
                        </h3>

                        <p>
                            Approved funds allocated to NGOs and causes are
                            maintained as allocation records.
                        </p>

                        <span class="activity-time">
                            <%= allocationActivities %> allocation records
                        </span>

                    </div>

                </div>


                <div class="timeline-item">

                    <div class="timeline-dot"></div>

                    <div class="activity-card">

                        <h3>
                            Expenditure Records
                        </h3>

                        <p>
                            Fund usage and expenditure entries are recorded
                            to monitor utilization of allocated funds.
                        </p>

                        <span class="activity-time">
                            <%= expenditureActivities %> expenditure records
                        </span>

                    </div>

                </div>


            </div>

        </div>


        <!-- ACTIVITY RECORDS -->

        <div class="records-section">

            <div class="section-header">

                <div class="section-line"></div>

                <div>

                    <h2>
                        Latest Donation Activity
                    </h2>

                    <p>
                        Recently recorded donation transactions.
                    </p>

                </div>

            </div>


            <div class="records-wrapper">

                <table>

                    <thead>

                        <tr>

                            <th>
                                Activity
                            </th>

                            <th>
                                Donor
                            </th>

                            <th>
                                Purpose
                            </th>

                            <th>
                                Amount
                            </th>

                            <th>
                                Date
                            </th>

                            <th>
                                Status
                            </th>

                        </tr>

                    </thead>


                    <tbody>

                    <%

                        Connection activityCon = null;
                        PreparedStatement activityPs = null;
                        ResultSet activityRs = null;

                        try {

                            activityCon = DBConnection.getConnection();

                            if (activityCon != null) {

                                activityPs = activityCon.prepareStatement(
                                    "SELECT donor_name, purpose, amount, " +
                                    "donation_date " +
                                    "FROM donations " +
                                    "ORDER BY id DESC LIMIT 8"
                                );

                                activityRs = activityPs.executeQuery();

                                boolean found = false;

                                while (activityRs.next()) {

                                    found = true;

                    %>

                        <tr>

                            <td>

                                <span class="activity-type">
                                    Donation
                                </span>

                            </td>

                            <td>
                                <%= activityRs.getString("donor_name") %>
                            </td>

                            <td>
                                <%= activityRs.getString("purpose") == null
                                    ? "General Fund"
                                    : activityRs.getString("purpose") %>
                            </td>

                            <td style="font-weight:800;color:#355E3B;">

                                Rs.<%= String.format(
                                    "%,.0f",
                                    activityRs.getDouble("amount")
                                ) %>

                            </td>

                            <td>
                                <%= activityRs.getDate("donation_date") %>
                            </td>

                            <td>

                                <span class="activity-type">
                                    Recorded
                                </span>

                            </td>

                        </tr>

                    <%

                                }

                                if (!found) {

                    %>

                        <tr>

                            <td colspan="6"
                                style="text-align:center;padding:28px;">

                                No activity records available yet.

                            </td>

                        </tr>

                    <%

                                }

                                activityRs.close();
                                activityPs.close();
                                activityCon.close();
                            }

                        } catch (Exception e) {

                            e.printStackTrace();

                    %>

                        <tr>

                            <td colspan="6"
                                style="text-align:center;padding:28px;">

                                Activity records could not be loaded.

                            </td>

                        </tr>

                    <%

                        }

                    %>

                    </tbody>

                </table>

            </div>

        </div>


        <!-- ACTIVITY SUMMARY -->

        <div class="summary-section">


            <div class="summary-card">

                <h2>
                    System Actions
                </h2>

                <p>
                    Summary of major activities currently handled by the
                    foundation management system.
                </p>


                <div class="summary-row">

                    <span>
                        Donations Recorded
                    </span>

                    <strong>
                        <%= donationActivities %>
                    </strong>

                </div>


                <div class="summary-row">

                    <span>
                        Funding Requests
                    </span>

                    <strong>
                        <%= requestActivities %>
                    </strong>

                </div>


                <div class="summary-row">

                    <span>
                        Fund Allocations
                    </span>

                    <strong>
                        <%= allocationActivities %>
                    </strong>

                </div>


                <div class="summary-row">

                    <span>
                        Expenditures
                    </span>

                    <strong>
                        <%= expenditureActivities %>
                    </strong>

                </div>

            </div>


            <div class="summary-card">

                <h2>
                    Activity Monitoring
                </h2>

                <p>
                    Activities help administrators track important financial
                    and operational actions from one place.
                </p>


                <div class="summary-row">

                    <span>
                        Donation Monitoring
                    </span>

                    <strong>
                        Active
                    </strong>

                </div>


                <div class="summary-row">

                    <span>
                        Allocation Monitoring
                    </span>

                    <strong>
                        Active
                    </strong>

                </div>


                <div class="summary-row">

                    <span>
                        Expenditure Monitoring
                    </span>

                    <strong>
                        Active
                    </strong>

                </div>


                <div class="summary-row">

                    <span>
                        Request Monitoring
                    </span>

                    <strong>
                        Active
                    </strong>

                </div>

            </div>

        </div>

    </div>


    <!-- FOOTER -->

    <footer>
    © 2026 Sahyog Foundation. All Rights Reserved. | Together, We Create Change.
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