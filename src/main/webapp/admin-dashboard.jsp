<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%

    int totalUsers = 0;
    int totalDonors = 0;
    int totalNGOs = 0;
    int totalDonations = 0;
    int totalRequests = 0;
    int pendingRequests = 0;
    int approvedRequests = 0;

    double totalDonationAmount = 0;
    double totalAllocatedAmount = 0;
    double totalExpenditureAmount = 0;
    double availableFunds = 0;

    int allocationCount = 0;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {

        con = DBConnection.getConnection();

        if (con != null) {

            /* =========================
               USER STATISTICS
               ========================= */

            String userSql =
                "SELECT COUNT(*) AS total_users, " +
                "COALESCE(SUM(UPPER(role) = 'DONOR'), 0) AS total_donors, " +
                "COALESCE(SUM(UPPER(role) = 'NGO'), 0) AS total_ngos " +
                "FROM users";

            ps = con.prepareStatement(userSql);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalUsers = rs.getInt("total_users");
                totalDonors = rs.getInt("total_donors");
                totalNGOs = rs.getInt("total_ngos");

            }

            rs.close();
            ps.close();


            /* =========================
               DONATION STATISTICS
               ========================= */

            String donationSql =
                "SELECT COUNT(*) AS total_donations, " +
                "COALESCE(SUM(amount), 0) AS total_amount " +
                "FROM donations";

            ps = con.prepareStatement(donationSql);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalDonations = rs.getInt("total_donations");
                totalDonationAmount = rs.getDouble("total_amount");

            }

            rs.close();
            ps.close();


            /* =========================
               FUNDING REQUEST STATISTICS
               ========================= */

            String requestSql =
                "SELECT " +
                "COUNT(*) AS total_requests, " +
                "COALESCE(SUM(UPPER(status) = 'PENDING'), 0) AS pending_requests, " +
                "COALESCE(SUM(UPPER(status) = 'APPROVED'), 0) AS approved_requests " +
                "FROM funding_requests";

            ps = con.prepareStatement(requestSql);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalRequests = rs.getInt("total_requests");
                pendingRequests = rs.getInt("pending_requests");
                approvedRequests = rs.getInt("approved_requests");

            }

            rs.close();
            ps.close();


            /* =========================
               FUND ALLOCATION STATISTICS
               ========================= */

            String allocationSql =
                "SELECT " +
                "COALESCE(SUM(allocated_amount), 0) AS total_allocated, " +
                "COUNT(*) AS allocation_count " +
                "FROM fund_allocations " +
                "WHERE UPPER(TRIM(status)) = 'ALLOCATED'";

            ps = con.prepareStatement(allocationSql);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalAllocatedAmount =
                    rs.getDouble("total_allocated");

                allocationCount =
                    rs.getInt("allocation_count");

            }

            rs.close();
            ps.close();


            /* =========================
               EXPENDITURE STATISTICS
               ========================= */

            String expenditureSql =
                "SELECT COALESCE(SUM(used_amount), 0) AS total_expenditure " +
                "FROM expenditures";

            ps = con.prepareStatement(expenditureSql);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalExpenditureAmount =
                    rs.getDouble("total_expenditure");

            }

            rs.close();
            ps.close();


            /* =========================
               AVAILABLE FUNDS
               ========================= */

            availableFunds =
                totalDonationAmount - totalAllocatedAmount;

            if (availableFunds < 0) {
                availableFunds = 0;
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


    String formattedDonationAmount =
        String.format("%,.0f", totalDonationAmount);

    String formattedAllocatedAmount =
        String.format("%,.0f", totalAllocatedAmount);

    String formattedExpenditureAmount =
        String.format("%,.0f", totalExpenditureAmount);

    String formattedAvailableFunds =
        String.format("%,.0f", availableFunds);

%>


<!DOCTYPE html>

<html>

<head>

    <meta charset="UTF-8">

    <title>Admin Dashboard - Sahyog Foundation</title>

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
           ADMIN SIDEBAR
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
           MENU ICON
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

        /* DASHBOARD ICON */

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

        /* USER MANAGEMENT ICON */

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

        /* NGO VERIFICATION ICON */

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

        /* CAUSE REQUEST ICON */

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

        /* MAJOR DONATIONS ICON */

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

        /* FUND ALLOCATION ICON */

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

        /* EXPENDITURE ICON */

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

        /* REPORT ICON */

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

        /* ACTIVITY ICON */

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
           STATISTICS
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
            box-shadow: 0 7px 22px rgba(53, 94, 59, 0.08);
            border: 1px solid #BFC8BF;
            transition: 0.2s;
        }

        .stat-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(53, 94, 59, 0.13);
        }

        .stat-card:after {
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
           SECTION
           ========================= */

        .section {
            background: rgba(255, 255, 255, 0.97);
            border-radius: 17px;
            padding: 28px;
            margin-bottom: 26px;
            box-shadow: 0 7px 22px rgba(53, 94, 59, 0.07);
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

        .section-title > span {
            color: #59655D;
            font-size: 12px;
            font-weight: 600;
            background: #F1F6F0;
            border: 1px solid #DCE6DC;
            padding: 7px 10px;
            border-radius: 8px;
        }

        /* =========================
           ADMIN ACTIONS
           ========================= */

        .action-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 15px;
        }

        .action-card {
            text-decoration: none;
            background: #F6F9F5;
            border: 1px solid #707670;
            border-radius: 12px;
            padding: 20px;
            transition: 0.2s;
        }

        .action-card:hover {
            transform: translateY(-3px);
            background: #F1F7F0;
            box-shadow: 0 7px 17px rgba(53, 94, 59, 0.11);
            border-color: #5F8D6E;
        }

        .action-icon {
            width: 43px;
            height: 43px;
            border-radius: 12px;
            background: #E5F0E5;
            border: 1px solid #C9DCC9;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 14px;
            color: #355E3B;
            position: relative;
        }

        .icon-users::before,
        .icon-users::after {
            content: "";
            position: absolute;
            border: 2px solid #355E3B;
            border-radius: 50%;
        }

        .icon-users::before {
            width: 9px;
            height: 9px;
            top: 9px;
            left: 12px;
        }

        .icon-users::after {
            width: 7px;
            height: 7px;
            top: 11px;
            left: 24px;
        }

        .icon-shield::before {
            content: "";
            position: absolute;
            width: 18px;
            height: 21px;
            border: 2px solid #355E3B;
            border-radius: 10px 10px 13px 13px;
            top: 8px;
            left: 11px;
            transform: rotate(45deg);
        }

        .icon-shield::after {
            content: "";
            position: absolute;
            width: 8px;
            height: 4px;
            border-left: 2px solid #355E3B;
            border-bottom: 2px solid #355E3B;
            transform: rotate(-45deg);
            top: 17px;
            left: 17px;
        }

        .icon-document::before {
            content: "";
            position: absolute;
            width: 17px;
            height: 22px;
            border: 2px solid #355E3B;
            border-radius: 3px;
            top: 8px;
            left: 12px;
        }

        .icon-document::after {
            content: "";
            position: absolute;
            width: 9px;
            height: 2px;
            background: #355E3B;
            left: 16px;
            top: 17px;
            box-shadow: 0 5px 0 #355E3B;
        }

        .icon-donation::before {
            content: "";
            position: absolute;
            width: 20px;
            height: 15px;
            border: 2px solid #355E3B;
            border-radius: 12px 12px 8px 8px;
            top: 13px;
            left: 10px;
        }

        .icon-donation::after {
            content: "";
            position: absolute;
            width: 9px;
            height: 5px;
            border-top: 2px solid #355E3B;
            border-radius: 50%;
            top: 9px;
            left: 15px;
        }

        .icon-wallet::before {
            content: "";
            position: absolute;
            width: 25px;
            height: 17px;
            border: 2px solid #355E3B;
            border-radius: 5px;
            top: 12px;
            left: 8px;
        }

        .icon-wallet::after {
            content: "";
            position: absolute;
            width: 7px;
            height: 7px;
            border: 2px solid #355E3B;
            border-radius: 50%;
            top: 17px;
            right: 10px;
        }

        .icon-receipt::before {
            content: "";
            position: absolute;
            width: 19px;
            height: 23px;
            border: 2px solid #355E3B;
            border-radius: 3px;
            top: 8px;
            left: 11px;
        }

        .icon-receipt::after {
            content: "";
            position: absolute;
            width: 10px;
            height: 2px;
            background: #355E3B;
            left: 16px;
            top: 16px;
            box-shadow: 0 5px 0 #355E3B;
        }

        .icon-report::before {
            content: "";
            position: absolute;
            width: 4px;
            height: 12px;
            background: #355E3B;
            left: 11px;
            bottom: 10px;
            border-radius: 2px;
            box-shadow:
                7px -5px 0 #355E3B,
                14px -10px 0 #355E3B;
        }

        .icon-report::after {
            content: "";
            position: absolute;
            width: 25px;
            height: 2px;
            background: #355E3B;
            left: 8px;
            bottom: 9px;
        }

        .icon-activity::before {
            content: "";
            position: absolute;
            width: 25px;
            height: 13px;
            border-bottom: 2px solid #355E3B;
            left: 8px;
            top: 13px;
            transform: skewY(-25deg);
        }

        .icon-activity::after {
            content: "";
            position: absolute;
            width: 6px;
            height: 6px;
            border-radius: 50%;
            background: #355E3B;
            left: 18px;
            top: 18px;
        }

        .action-card h3 {
            color: #355E3B;
            font-size: 15px;
            margin-bottom: 7px;
        }

        .action-card p {
            color: #66736A;
            font-size: 12px;
            line-height: 1.55;
        }

        /* =========================
           PENDING
           ========================= */

        .pending-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 18px;
        }

        .pending-card {
            border: 1px solid #707670;
            border-radius: 13px;
            padding: 21px;
            background: #FBFCFA;
            transition: 0.2s;
        }

        .pending-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(53, 94, 59, 0.08);
        }

        .pending-card h3 {
            color: #355E3B;
            font-size: 16px;
            margin-bottom: 8px;
        }

        .pending-card p {
            color: #626D65;
            font-size: 13px;
            line-height: 1.5;
            margin-bottom: 14px;
        }

        .count {
            font-size: 26px;
            color: #355E3B;
            font-weight: bold;
            margin-bottom: 13px;
        }

        .count-label {
            display: block;
            color: #7A867E;
            font-size: 11px;
            margin-top: -9px;
            margin-bottom: 12px;
        }

        .no-data {
            font-size: 19px;
            color: #6B776F;
            font-weight: 700;
            margin-bottom: 13px;
        }

        .no-data-label {
            display: block;
            color: #7A867E;
            font-size: 11px;
            margin-bottom: 12px;
        }

        .view-btn {
            display: inline-block;
            text-decoration: none;
            background: #EEF4EE;
            color: #355E3B;
            padding: 9px 14px;
            border-radius: 7px;
            border: 1px solid #D5E1D5;
            font-size: 12px;
            font-weight: bold;
            transition: 0.2s;
        }

        .view-btn:hover {
            background: #E1EBE1;
        }

        /* =========================
           ACTIVITY
           ========================= */

        .activity {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 16px 0;
            border-bottom: 1px solid #DDE3DD;
        }

        .activity:last-child {
            border-bottom: none;
        }

        .activity-left {
            padding-left: 4px;
        }

        .activity-left h4 {
            color: #355E3B;
            font-size: 14px;
            margin-bottom: 5px;
        }

        .activity-left p {
            color: #68736C;
            font-size: 12px;
        }

        .activity-date {
            color: #68736C;
            font-size: 12px;
            background: #F3F6F2;
            padding: 6px 9px;
            border-radius: 7px;
        }

        .empty-activity {
            padding: 25px;
            text-align: center;
            background: #F7FAF6;
            border: 1px solid #D8E2D8;
            border-radius: 11px;
            color: #68736C;
            font-size: 13px;
        }

        /* =========================
           FUND OVERVIEW
           ========================= */

        .fund-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 15px;
        }

        .fund-box {
            background: #F7FAF6;
            border: 1px solid #707670;
            border-radius: 11px;
            padding: 19px;
            transition: 0.2s;
        }

        .fund-box:hover {
            background: #F1F7F0;
            transform: translateY(-2px);
        }

        .fund-box span {
            display: block;
            color: #68736C;
            font-size: 12px;
            margin-bottom: 7px;
        }

        .fund-box strong {
            color: #355E3B;
            font-size: 19px;
        }

        .fund-help {
            margin-top: 17px;
            background: #F7FAF6;
            border: 1px solid #D3DED3;
            border-radius: 9px;
            padding: 11px 13px;
            color: #66736A;
            font-size: 12px;
            line-height: 1.5;
        }

        .not-available {
            color: #6B776F !important;
            font-size: 16px !important;
        }

        /* =========================
           STATUS
           ========================= */

        .status {
            display: inline-block;
            padding: 6px 11px;
            border-radius: 18px;
            background: #E7F2E9;
            color: #355E3B;
            font-size: 11px;
            font-weight: bold;
            border: 1px solid #CFE1D1;
        }

        /* =========================
           GUIDANCE
           ========================= */

        .guidance-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 15px;
        }

        .guidance-card {
            background: #F8FAF7;
            border: 1px solid #707670;
            border-radius: 12px;
            padding: 18px;
        }

        .guidance-card h3 {
            color: #355E3B;
            font-size: 14px;
            margin-bottom: 7px;
        }

        .guidance-card p {
            color: #66736A;
            font-size: 12px;
            line-height: 1.55;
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

            .action-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .pending-grid {
                grid-template-columns: 1fr;
            }

            .fund-grid {
                grid-template-columns: repeat(2, 1fr);
            }

            .guidance-grid {
                grid-template-columns: 1fr;
            }

        }

        @media (max-width: 600px) {

            .stats-grid,
            .action-grid,
            .fund-grid {
                grid-template-columns: 1fr;
            }

            nav {
                padding: 14px 5%;
                min-height: 90px;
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
                padding: 25px 22px;
            }

            .welcome h1 {
                font-size: 27px;
            }

            .welcome p {
                font-size: 14px;
            }

            .section {
                padding: 21px;
            }

            .section-title {
                display: block;
            }

            .section-title > span {
                display: inline-block;
                margin-top: 10px;
            }

        }

    </style>

</head>


<body>


<!-- ADMIN SIDEBAR MENU BUTTON -->

<button class="menu-btn" onclick="toggleMenu()">☰</button>

<div class="overlay" id="overlay" onclick="toggleMenu()"></div>


<!-- ADMIN SIDEBAR -->

<div class="sidebar" id="sidebar">

    <h2>Sahyog Foundation</h2>

    <p>Admin Management Portal</p>

    <div class="sidebar-divider"></div>


    <!-- SCROLLABLE SIDEBAR CONTENT -->

    <div class="sidebar-menu">

        <a href="admin-dashboard.jsp" class="active">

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


        <a href="admin-cause-requests.jsp">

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


    <!-- ONLY HOME AND LOGOUT -->

    <div class="nav-links">

        <a href="index.jsp">
            Home
        </a>

        <a href="login.jsp" class="logout">
            Logout
        </a>

    </div>

</nav>


<div class="container">


    <!-- ADMIN HEADER -->

    <div class="welcome">

        <div class="welcome-content">

            <h1>
                Admin Dashboard
            </h1>

            <p>
                Welcome Admin. Monitor users, NGOs, requests, donations and
                fund activities from one place.
            </p>

        </div>

        <div class="welcome-line"></div>

    </div>


    <!-- REAL DATABASE STATISTICS -->

    <div class="stats-grid">


        <div class="stat-card">

            <div class="label">
                Total Users
            </div>

            <div class="number">
                <%= totalUsers %>
            </div>

            <div class="small">
                Registered accounts
            </div>

        </div>


        <div class="stat-card">

            <div class="label">
                Total Donors
            </div>

            <div class="number">
                <%= totalDonors %>
            </div>

            <div class="small">
                Registered donors
            </div>

        </div>


        <div class="stat-card">

            <div class="label">
                Registered NGOs
            </div>

            <div class="number">
                <%= totalNGOs %>
            </div>

            <div class="small">
                Registered NGOs
            </div>

        </div>


        <div class="stat-card">

            <div class="label">
                Total Donations
            </div>

            <div class="number">
                Rs.<%= formattedDonationAmount %>
            </div>

            <div class="small">
                Funds received
            </div>

        </div>

    </div>

    <!-- PENDING VERIFICATIONS -->

    <div class="section">

        <div class="section-title">

            <div class="section-title-main">

                <div class="section-title-line"></div>

                <div>

                    <h2>
                        Pending Verifications
                    </h2>

                    <p>
                        Review items that require administrative attention before approval.
                    </p>

                </div>

            </div>

            <span>
                Database Based
            </span>

        </div>


        <div class="pending-grid">


            <div class="pending-card">

                <h3>
                    NGO Verification
                </h3>

                <p>
                    NGO verification status is not stored in the current database.
                </p>

                <div class="no-data">
                    No Records
                </div>

                <span class="no-data-label">
                    Verification data not available
                </span>

                <a href="#" class="view-btn">
                    Manage NGOs
                </a>

            </div>


            <div class="pending-card">

                <h3>
                    Cause Requests
                </h3>

                <p>
                    Funding requests currently stored in the system.
                </p>

                <div class="count">
                    <%= pendingRequests %>
                </div>

                <span class="count-label">
                    Pending requests
                </span>

                <a href="admin-cause-requests.jsp" class="view-btn">
                    Review Requests
                </a>

            </div>


            <div class="pending-card">

                <h3>
                    Fund Allocations
                </h3>

                <p>
                    Fund allocation records currently stored in the system.
                </p>

                <div class="count">
                    <%= allocationCount %>
                </div>

                <span class="count-label">
                    Completed allocation entries
                </span>

                <a href="admin-fund-allocation.jsp" class="view-btn">
                    Manage Allocation
                </a>

            </div>

        </div>

    </div>


    <!-- FUND OVERVIEW -->

    <div class="section">

        <div class="section-title">

            <div class="section-title-main">

                <div class="section-title-line"></div>

                <div>

                    <h2>
                        Fund Overview
                    </h2>

                    <p>
                        Track actual donation funds and connected financial records.
                    </p>

                </div>

            </div>

            <span>
                Database Based
            </span>

        </div>


        <div class="fund-grid">


            <div class="fund-box">

                <span>
                    Total Funds Received
                </span>

                <strong>
                    Rs.<%= formattedDonationAmount %>
                </strong>

            </div>


            <div class="fund-box">

                <span>
                    Allocated Funds
                </span>

                <strong>
                    Rs.<%= formattedAllocatedAmount %>
                </strong>

            </div>


            <div class="fund-box">

                <span>
                    Funds Used
                </span>

                <strong>
                    Rs.<%= formattedExpenditureAmount %>
                </strong>

            </div>


            <div class="fund-box">

                <span>
                    Available Funds
                </span>

                <strong>
                    Rs.<%= formattedAvailableFunds %>
                </strong>

            </div>

        </div>


        <div class="fund-help">

            Actual donation, allocation and expenditure records are shown
            from the connected database.

        </div>

    </div>


    <!-- REAL RECENT ACTIVITIES -->

    <div class="section" id="recent-activities">

        <div class="section-title">

            <div class="section-title-main">

                <div class="section-title-line"></div>

                <div>

                    <h2>
                        Recent Activities
                    </h2>

                    <p>
                        Activities are shown only when corresponding records exist in the database.
                    </p>

                </div>

            </div>

            <span>
                Real Records
            </span>

        </div>


        <%

            boolean hasActivities = false;

            Connection activityCon = null;

            PreparedStatement donationPs = null;
            PreparedStatement requestPs = null;

            ResultSet donationRs = null;
            ResultSet requestRs = null;

            try {

                activityCon = DBConnection.getConnection();

                if (activityCon != null) {


                    /* =========================
                       RECENT DONATIONS
                       ========================= */

                    String recentDonationSql =
                        "SELECT donor_name, amount, donation_date " +
                        "FROM donations " +
                        "ORDER BY id DESC " +
                        "LIMIT 3";

                    donationPs =
                        activityCon.prepareStatement(recentDonationSql);

                    donationRs =
                        donationPs.executeQuery();


                    while (donationRs.next()) {

                        hasActivities = true;

                        String donorName =
                            donationRs.getString("donor_name");

                        double amount =
                            donationRs.getDouble("amount");

                        String donationDate =
                            donationRs.getString("donation_date");

        %>


        <div class="activity">

            <div class="activity-left">

                <h4>
                    Donation received
                </h4>

                <p>

                    <%= donorName %> donated

                    Rs.<%= String.format("%,.0f", amount) %>.

                </p>

            </div>

            <div class="activity-date">

                <%= donationDate %>

            </div>

        </div>


        <%

                    }


                    donationRs.close();
                    donationPs.close();


                    /* =========================
                       RECENT FUNDING REQUESTS
                       ========================= */

                    String recentRequestSql =
                        "SELECT ngo_name, cause_name, status, request_date " +
                        "FROM funding_requests " +
                        "ORDER BY id DESC " +
                        "LIMIT 3";

                    requestPs =
                        activityCon.prepareStatement(recentRequestSql);

                    requestRs =
                        requestPs.executeQuery();


                    while (requestRs.next()) {

                        hasActivities = true;

                        String ngoName =
                            requestRs.getString("ngo_name");

                        String causeName =
                            requestRs.getString("cause_name");

                        String requestStatus =
                            requestRs.getString("status");

                        String requestDate =
                            requestRs.getString("request_date");

        %>


        <div class="activity">

            <div class="activity-left">

                <h4>
                    Funding request submitted
                </h4>

                <p>

                    <%= ngoName %> submitted

                    <%= causeName %>.

                    Status: <%= requestStatus %>.

                </p>

            </div>

            <div class="activity-date">

                <%= requestDate %>

            </div>

        </div>


        <%

                    }

                }

            } catch (Exception e) {

                e.printStackTrace();

            } finally {

                try {
                    if (donationRs != null) donationRs.close();
                } catch (Exception e) {}

                try {
                    if (requestRs != null) requestRs.close();
                } catch (Exception e) {}

                try {
                    if (donationPs != null) donationPs.close();
                } catch (Exception e) {}

                try {
                    if (requestPs != null) requestPs.close();
                } catch (Exception e) {}

                try {
                    if (activityCon != null) activityCon.close();
                } catch (Exception e) {}

            }


            if (!hasActivities) {

        %>


        <div class="empty-activity">

            No activities have been recorded yet.

        </div>


        <%

            }

        %>

    </div>


    <!-- ADMIN GUIDANCE -->

    <div class="section">

        <div class="section-title">

            <div class="section-title-main">

                <div class="section-title-line"></div>

                <div>

                    <h2>
                        Admin Guidance
                    </h2>

                    <p>
                        Simple reminders for managing the Sahyog Foundation system.
                    </p>

                </div>

            </div>

            <span>
                Management Overview
            </span>

        </div>


        <div class="guidance-grid">


            <div class="guidance-card">

                <h3>
                    Review Before Approval
                </h3>

                <p>
                    Check NGO and funding request information carefully before
                    approving any request.
                </p>

            </div>


            <div class="guidance-card">

                <h3>
                    Monitor Funds
                </h3>

                <p>
                    Use actual donation records when reviewing the foundation's
                    current financial position.
                </p>

            </div>


            <div class="guidance-card">

                <h3>
                    Maintain Records
                </h3>

                <p>
                    Keep donation, request, allocation and expenditure records
                    updated for accurate reporting.
                </p>

            </div>

        </div>

    </div>

</div>


<footer>

    © 2026 Sahyog Foundation. All Rights Reserved. |
    Together, We Create Change.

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