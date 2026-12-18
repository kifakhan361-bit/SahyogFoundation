<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
    int totalDonations = 0;
    double totalDonationAmount = 0;

    int totalExpenditures = 0;
    double totalExpenditureAmount = 0;

    int totalRequests = 0;
    int pendingRequests = 0;
    int approvedRequests = 0;
    int rejectedRequests = 0;

    int totalUsers = 0;
    int totalDonors = 0;
    int totalNGOs = 0;

    double totalAllocatedAmount = 0;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {

        con = DBConnection.getConnection();

        if (con != null) {

            /* DONATIONS */

            ps = con.prepareStatement(
                "SELECT COUNT(*) AS total_count, " +
                "COALESCE(SUM(amount),0) AS total_amount " +
                "FROM donations"
            );

            rs = ps.executeQuery();

            if (rs.next()) {
                totalDonations = rs.getInt("total_count");
                totalDonationAmount = rs.getDouble("total_amount");
            }

            rs.close();
            ps.close();


            /* EXPENDITURES */

            ps = con.prepareStatement(
                "SELECT COUNT(*) AS total_count, " +
                "COALESCE(SUM(used_amount),0) AS total_amount " +
                "FROM expenditures"
            );

            rs = ps.executeQuery();

            if (rs.next()) {
                totalExpenditures = rs.getInt("total_count");
                totalExpenditureAmount = rs.getDouble("total_amount");
            }

            rs.close();
            ps.close();


            /* FUND ALLOCATION */

            ps = con.prepareStatement(
                "SELECT COALESCE(SUM(allocated_amount),0) AS total_amount " +
                "FROM fund_allocations"
            );

            rs = ps.executeQuery();

            if (rs.next()) {
                totalAllocatedAmount = rs.getDouble("total_amount");
            }

            rs.close();
            ps.close();


            /* FUNDING REQUESTS */

            ps = con.prepareStatement(
                "SELECT COUNT(*) AS total_requests, " +
                "SUM(CASE WHEN UPPER(status) = 'PENDING' THEN 1 ELSE 0 END) AS pending_requests, " +
                "SUM(CASE WHEN UPPER(status) = 'APPROVED' THEN 1 ELSE 0 END) AS approved_requests, " +
                "SUM(CASE WHEN UPPER(status) = 'REJECTED' THEN 1 ELSE 0 END) AS rejected_requests " +
                "FROM funding_requests"
            );

            rs = ps.executeQuery();

            if (rs.next()) {
                totalRequests = rs.getInt("total_requests");
                pendingRequests = rs.getInt("pending_requests");
                approvedRequests = rs.getInt("approved_requests");
                rejectedRequests = rs.getInt("rejected_requests");
            }

            rs.close();
            ps.close();


            /* USERS */

            ps = con.prepareStatement(
                "SELECT COUNT(*) AS total_users, " +
                "SUM(CASE WHEN UPPER(role) = 'DONOR' THEN 1 ELSE 0 END) AS total_donors, " +
                "SUM(CASE WHEN UPPER(role) = 'NGO' THEN 1 ELSE 0 END) AS total_ngos " +
                "FROM users"
            );

            rs = ps.executeQuery();

            if (rs.next()) {
                totalUsers = rs.getInt("total_users");
                totalDonors = rs.getInt("total_donors");
                totalNGOs = rs.getInt("total_ngos");
            }

            rs.close();
            ps.close();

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

    double remainingFunds = totalDonationAmount - totalExpenditureAmount;

    if (remainingFunds < 0) {
        remainingFunds = 0;
    }

    double allocationPercentage = 0;

    if (totalDonationAmount > 0) {
        allocationPercentage =
            (totalAllocatedAmount / totalDonationAmount) * 100;
    }

    if (allocationPercentage > 100) {
        allocationPercentage = 100;
    }

    double expenditurePercentage = 0;

    if (totalDonationAmount > 0) {
        expenditurePercentage =
            (totalExpenditureAmount / totalDonationAmount) * 100;
    }

    if (expenditurePercentage > 100) {
        expenditurePercentage = 100;
    }
%>

<!DOCTYPE html>

<html>

<head>

    <meta charset="UTF-8">

    <title>Reports - Sahyog Foundation</title>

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
           SIDEBAR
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
           MENU ICONS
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

        /* =========================
           SAME PAGE HEADER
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
           REPORT HEADER
           ========================= */

        .report-heading {
            margin-bottom: 18px;
        }

        .report-heading h2 {
            color: #26352B;
            font-size: 22px;
            font-weight: 800;
        }

        .report-heading p {
            color: #68736C;
            font-size: 13px;
            margin-top: 5px;
        }

        /* =========================
           FINANCIAL CARDS
           ========================= */

        .financial-cards {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 17px;
            margin-bottom: 27px;
        }

        .financial-card {
            background: #FFFFFF;
            border: 1px solid #C8D0C9;
            border-radius: 16px;
            padding: 22px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
            position: relative;
            overflow: hidden;
            transition: 0.2s;
        }

        .financial-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 11px 28px rgba(53,94,59,0.12);
        }

        .financial-card::before {
            content: "";
            position: absolute;
            left: 0;
            top: 0;
            width: 5px;
            height: 100%;
            background: #5F8D6E;
        }

        .financial-label {
            color: #68736C;
            font-size: 12px;
            font-weight: 700;
            margin-bottom: 10px;
        }

        .financial-value {
            color: #355E3B;
            font-size: 24px;
            font-weight: 800;
        }

        .financial-note {
            color: #8A938C;
            font-size: 11px;
            margin-top: 7px;
        }

        /* =========================
           FINANCIAL PERFORMANCE
           ========================= */

        .performance-section {
            background: #FFFFFF;
            border: 1px solid #C8D0C9;
            border-radius: 17px;
            padding: 28px;
            margin-bottom: 27px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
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

        .performance-row {
            margin-bottom: 20px;
        }

        .performance-row:last-child {
            margin-bottom: 0;
        }

        .performance-top {
            display: flex;
            justify-content: space-between;
            margin-bottom: 8px;
        }

        .performance-name {
            color: #59655D;
            font-size: 13px;
            font-weight: 700;
        }

        .performance-amount {
            color: #355E3B;
            font-size: 13px;
            font-weight: 800;
        }

        .progress-track {
            width: 100%;
            height: 10px;
            background: #EAF0EA;
            border-radius: 20px;
            overflow: hidden;
        }

        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, #355E3B, #6D9878);
            border-radius: 20px;
        }

        /* =========================
           REPORT TABLES
           ========================= */

        .table-section {
            background: #FFFFFF;
            border: 1px solid #C8D0C9;
            border-radius: 17px;
            padding: 28px;
            margin-bottom: 27px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
        }

        .table-wrapper {
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 720px;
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
            white-space: nowrap;
        }

        td {
            padding: 14px;
            border-bottom: 1px solid #E1E6E1;
            color: #4F5B53;
            font-size: 12px;
            background: #FFFFFF;
        }

        tbody tr:nth-child(even) td {
            background: #F8FAF7;
        }

        tbody tr:hover td {
            background: #EEF5EE;
        }

        .amount-cell {
            color: #355E3B;
            font-weight: 800;
        }

        .status {
            display: inline-block;
            padding: 6px 9px;
            border-radius: 7px;
            font-size: 10px;
            font-weight: 700;
            background: #EDF5ED;
            color: #355E3B;
        }

        /* =========================
           STATUS + USER REPORT
           ========================= */

        .two-column {
            display: grid;
            grid-template-columns: 1.1fr 1fr;
            gap: 22px;
            margin-bottom: 27px;
        }

        .info-section {
            background: #FFFFFF;
            border: 1px solid #C8D0C9;
            border-radius: 17px;
            padding: 28px;
            box-shadow: 0 7px 22px rgba(53,94,59,0.07);
        }

        .status-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 13px;
        }

        .status-card {
            background: #F7FAF6;
            border: 1px solid #CBD4CC;
            border-radius: 12px;
            padding: 20px 12px;
            text-align: center;
        }

        .status-card strong {
            display: block;
            color: #355E3B;
            font-size: 27px;
            font-weight: 800;
            margin-bottom: 7px;
        }

        .status-card span {
            color: #68736C;
            font-size: 11px;
            font-weight: 700;
        }

        .user-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 14px 0;
            border-bottom: 1px solid #E1E6E1;
        }

        .user-row:last-child {
            border-bottom: none;
        }

        .user-row span {
            color: #59655D;
            font-size: 13px;
            font-weight: 600;
        }

        .user-row strong {
            color: #355E3B;
            font-size: 19px;
            font-weight: 800;
        }

        /* =========================
           REPORT LINKS
           ========================= */

        .report-links {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 15px;
        }

        .report-link {
            text-decoration: none;
            background: #F7FAF6;
            border: 1px solid #C8D0C9;
            border-radius: 13px;
            padding: 18px;
            transition: 0.2s;
        }

        .report-link:hover {
            background: #EEF5EE;
            border-color: #9EB5A2;
            transform: translateY(-2px);
        }

        .report-link h3 {
            color: #355E3B;
            font-size: 15px;
            margin-bottom: 6px;
        }

        .report-link p {
            color: #68736C;
            font-size: 11px;
            line-height: 1.5;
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

        @media (max-width: 1050px) {

            .financial-cards {
                grid-template-columns: repeat(2, 1fr);
            }

            .report-links {
                grid-template-columns: repeat(2, 1fr);
            }

            .two-column {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 700px) {

            .status-grid {
                grid-template-columns: 1fr;
            }

            .financial-cards {
                grid-template-columns: 1fr;
            }

            .report-links {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 600px) {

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

            .performance-section,
            .table-section,
            .info-section {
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

    <!-- SAME HAMBURGER -->

    <button class="menu-btn" onclick="toggleMenu()">&#9776;</button>

    <div class="overlay" id="overlay" onclick="toggleMenu()"></div>


    <!-- SAME SIDEBAR -->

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

    <a href="<%= request.getContextPath() %>/reports.jsp" class="active">
        <span class="menu-icon report-icon"></span>
        Reports
    </a>

    <a href="<%= request.getContextPath() %>/activities.jsp">
        <span class="menu-icon activity-icon"></span>
        Activities
    </a>

</div>


       <div class="logout-wrapper">

    <a href="<%= request.getContextPath() %>/login.jsp" class="logout">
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


    <!-- SAME NAVBAR -->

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


    <div class="container">


        <!-- SAME GREEN HEADER -->

        <div class="welcome">

            <div class="welcome-content">

                <h1>
                    Reports & Analytics
                </h1>

                <p>
                    View donation, fund allocation, expenditure, NGO, and
                    funding request reports to monitor the overall performance
                    and financial activities of the Sahyog Foundation.
                </p>

            </div>

            <div class="welcome-line"></div>

        </div>


        <!-- =========================
             REPORT OVERVIEW
             ========================= -->

        <div class="report-heading">

            <h2>
                Financial Overview
            </h2>

            <p>
                A quick view of the foundation's current financial position.
            </p>

        </div>


        <div class="financial-cards">


            <div class="financial-card">

                <div class="financial-label">
                    Total Donations
                </div>

                <div class="financial-value">
                    Rs.<%= String.format("%,.0f", totalDonationAmount) %>
                </div>

                <div class="financial-note">
                    <%= totalDonations %> donation records
                </div>

            </div>


            <div class="financial-card">

                <div class="financial-label">
                    Total Allocated Funds
                </div>

                <div class="financial-value">
                    Rs.<%= String.format("%,.0f", totalAllocatedAmount) %>
                </div>

                <div class="financial-note">
                    Funds distributed to approved causes
                </div>

            </div>


            <div class="financial-card">

                <div class="financial-label">
                    Total Expenditure
                </div>

                <div class="financial-value">
                    Rs.<%= String.format("%,.0f", totalExpenditureAmount) %>
                </div>

                <div class="financial-note">
                    <%= totalExpenditures %> expenditure records
                </div>

            </div>


            <div class="financial-card">

                <div class="financial-label">
                    Remaining Funds
                </div>

                <div class="financial-value">
                    Rs.<%= String.format("%,.0f", remainingFunds) %>
                </div>

                <div class="financial-note">
                    Calculated from received and used funds
                </div>

            </div>

        </div>


        <!-- =========================
             FINANCIAL PERFORMANCE
             ========================= -->

        <div class="performance-section">

            <div class="section-title">

                <div class="section-title-main">

                    <div class="section-title-line"></div>

                    <div>

                        <h2>
                            Financial Performance
                        </h2>

                        <p>
                            Visual representation of fund allocation and utilization.
                        </p>

                    </div>

                </div>

                <span>
                    Financial Analysis
                </span>

            </div>


            <div class="performance-row">

                <div class="performance-top">

                    <span class="performance-name">
                        Funds Allocated
                    </span>

                    <span class="performance-amount">
                        Rs.<%= String.format("%,.0f", totalAllocatedAmount) %>
                    </span>

                </div>

                <div class="progress-track">

                    <div class="progress-fill"
                         style="width:<%= allocationPercentage %>%;">
                    </div>

                </div>

            </div>


            <div class="performance-row">

                <div class="performance-top">

                    <span class="performance-name">
                        Funds Utilized
                    </span>

                    <span class="performance-amount">
                        Rs.<%= String.format("%,.0f", totalExpenditureAmount) %>
                    </span>

                </div>

                <div class="progress-track">

                    <div class="progress-fill"
                         style="width:<%= expenditurePercentage %>%;">
                    </div>

                </div>

            </div>


            <div class="performance-row">

                <div class="performance-top">

                    <span class="performance-name">
                        Remaining Funds
                    </span>

                    <span class="performance-amount">
                        Rs.<%= String.format("%,.0f", remainingFunds) %>
                    </span>

                </div>

                <div class="progress-track">

                    <div class="progress-fill"
                         style="width:<%= (100 - expenditurePercentage) %>%;">
                    </div>

                </div>

            </div>

        </div>


        <!-- =========================
             DONATION REPORT
             ========================= -->

        <div class="table-section">

            <div class="section-title">

                <div class="section-title-main">

                    <div class="section-title-line"></div>

                    <div>

                        <h2>
                            Donation Report
                        </h2>

                        <p>
                            Latest donation records received by Sahyog Foundation.
                        </p>

                    </div>

                </div>

                <span>
                    <%= totalDonations %> Records
                </span>

            </div>


            <div class="table-wrapper">

                <table>

                    <thead>

                        <tr>

                            <th>
                                Donation ID
                            </th>

                            <th>
                                Donor
                            </th>

                            <th>
                                Cause / Purpose
                            </th>

                            <th>
                                Amount
                            </th>

                            <th>
                                Payment Method
                            </th>

                            <th>
                                Date
                            </th>

                        </tr>

                    </thead>

                    <tbody>

                    <%

                        Connection donationCon = null;
                        PreparedStatement donationPs = null;
                        ResultSet donationRs = null;

                        try {

                            donationCon = DBConnection.getConnection();

                            if (donationCon != null) {

                                donationPs = donationCon.prepareStatement(
                                    "SELECT id, donor_name, purpose, amount, " +
                                    "payment_method, donation_date " +
                                    "FROM donations " +
                                    "ORDER BY id DESC LIMIT 8"
                                );

                                donationRs = donationPs.executeQuery();

                                boolean hasDonation = false;

                                while (donationRs.next()) {

                                    hasDonation = true;

                    %>

                        <tr>

                            <td>
                                #DON-<%= donationRs.getInt("id") %>
                            </td>

                            <td>
                                <%= donationRs.getString("donor_name") %>
                            </td>

                            <td>
                                <%= donationRs.getString("purpose") == null
                                    ? "General Fund"
                                    : donationRs.getString("purpose") %>
                            </td>

                            <td class="amount-cell">
                                Rs.<%= String.format(
                                    "%,.0f",
                                    donationRs.getDouble("amount")
                                ) %>
                            </td>

                            <td>
                                <%= donationRs.getString("payment_method") %>
                            </td>

                            <td>
                                <%= donationRs.getDate("donation_date") %>
                            </td>

                        </tr>

                    <%

                                }

                                if (!hasDonation) {

                    %>

                        <tr>

                            <td colspan="6" style="text-align:center;padding:25px;">
                                No donation records available.
                            </td>

                        </tr>

                    <%

                                }

                                donationRs.close();
                                donationPs.close();
                                donationCon.close();
                            }

                        } catch (Exception e) {

                            e.printStackTrace();

                    %>

                        <tr>

                            <td colspan="6" style="text-align:center;padding:25px;">
                                Donation report could not be loaded.
                            </td>

                        </tr>

                    <%

                        }

                    %>

                    </tbody>

                </table>

            </div>

        </div>


        <!-- =========================
             FUND ALLOCATION REPORT
             ========================= -->

        <div class="table-section">

            <div class="section-title">

                <div class="section-title-main">

                    <div class="section-title-line"></div>

                    <div>

                        <h2>
                            Fund Allocation Report
                        </h2>

                        <p>
                            Overview of funds allocated to NGOs and causes.
                        </p>

                    </div>

                </div>

                <span>
                    Allocation Records
                </span>

            </div>


            <div class="table-wrapper">

                <table>

                    <thead>

                        <tr>

                            <th>
                                Allocation ID
                            </th>

                            <th>
                                NGO
                            </th>

                            <th>
                                Cause
                            </th>

                            <th>
                                Allocated Amount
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

                        Connection allocationCon = null;
                        PreparedStatement allocationPs = null;
                        ResultSet allocationRs = null;

                        try {

                            allocationCon = DBConnection.getConnection();

                            if (allocationCon != null) {

                                allocationPs = allocationCon.prepareStatement(
                                    "SELECT id, ngo_name, cause_name, " +
                                    "allocated_amount, allocation_date, status " +
                                    "FROM fund_allocations " +
                                    "ORDER BY id DESC LIMIT 8"
                                );

                                allocationRs = allocationPs.executeQuery();

                                boolean hasAllocation = false;

                                while (allocationRs.next()) {

                                    hasAllocation = true;

                    %>

                        <tr>

                            <td>
                                #ALLOC-<%= allocationRs.getInt("id") %>
                            </td>

                            <td>
                                <%= allocationRs.getString("ngo_name") %>
                            </td>

                            <td>
                                <%= allocationRs.getString("cause_name") %>
                            </td>

                            <td class="amount-cell">
                                Rs.<%= String.format(
                                    "%,.0f",
                                    allocationRs.getDouble("allocated_amount")
                                ) %>
                            </td>

                            <td>
                                <%= allocationRs.getDate("allocation_date") %>
                            </td>

                            <td>

                                <span class="status">
                                    <%= allocationRs.getString("status") %>
                                </span>

                            </td>

                        </tr>

                    <%

                                }

                                if (!hasAllocation) {

                    %>

                        <tr>

                            <td colspan="6" style="text-align:center;padding:25px;">
                                No fund allocation records available.
                            </td>

                        </tr>

                    <%

                                }

                                allocationRs.close();
                                allocationPs.close();
                                allocationCon.close();
                            }

                        } catch (Exception e) {

                            e.printStackTrace();

                    %>

                        <tr>

                            <td colspan="6" style="text-align:center;padding:25px;">
                                Fund allocation report could not be loaded.
                            </td>

                        </tr>

                    <%

                        }

                    %>

                    </tbody>

                </table>

            </div>

        </div>


        <!-- =========================
             EXPENDITURE REPORT
             ========================= -->

        <div class="table-section">

            <div class="section-title">

                <div class="section-title-main">

                    <div class="section-title-line"></div>

                    <div>

                        <h2>
                            Expenditure Report
                        </h2>

                        <p>
                            Latest recorded expenses and fund utilization details.
                        </p>

                    </div>

                </div>

                <span>
                    <%= totalExpenditures %> Records
                </span>

            </div>


            <div class="table-wrapper">

                <table>

                    <thead>

                        <tr>

                            <th>
                                Expense ID
                            </th>

                            <th>
                                NGO
                            </th>

                            <th>
                                Cause
                            </th>

                            <th>
                                Used Amount
                            </th>

                            <th>
                                Purpose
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

                        Connection expenditureCon = null;
                        PreparedStatement expenditurePs = null;
                        ResultSet expenditureRs = null;

                        try {

                            expenditureCon = DBConnection.getConnection();

                            if (expenditureCon != null) {

                                expenditurePs = expenditureCon.prepareStatement(
                                    "SELECT id, ngo_name, cause_name, used_amount, " +
                                    "purpose, expenditure_date, status " +
                                    "FROM expenditures " +
                                    "ORDER BY id DESC LIMIT 8"
                                );

                                expenditureRs = expenditurePs.executeQuery();

                                boolean hasExpenditure = false;

                                while (expenditureRs.next()) {

                                    hasExpenditure = true;

                    %>

                        <tr>

                            <td>
                                #EXP-<%= expenditureRs.getInt("id") %>
                            </td>

                            <td>
                                <%= expenditureRs.getString("ngo_name") %>
                            </td>

                            <td>
                                <%= expenditureRs.getString("cause_name") %>
                            </td>

                            <td class="amount-cell">
                                Rs.<%= String.format(
                                    "%,.0f",
                                    expenditureRs.getDouble("used_amount")
                                ) %>
                            </td>

                            <td>
                                <%= expenditureRs.getString("purpose") %>
                            </td>

                            <td>
                                <%= expenditureRs.getDate("expenditure_date") %>
                            </td>

                            <td>

                                <span class="status">
                                    <%= expenditureRs.getString("status") %>
                                </span>

                            </td>

                        </tr>

                    <%

                                }

                                if (!hasExpenditure) {

                    %>

                        <tr>

                            <td colspan="7" style="text-align:center;padding:25px;">
                                No expenditure records available.
                            </td>

                        </tr>

                    <%

                                }

                                expenditureRs.close();
                                expenditurePs.close();
                                expenditureCon.close();
                            }

                        } catch (Exception e) {

                            e.printStackTrace();

                    %>

                        <tr>

                            <td colspan="7" style="text-align:center;padding:25px;">
                                Expenditure report could not be loaded.
                            </td>

                        </tr>

                    <%

                        }

                    %>

                    </tbody>

                </table>

            </div>

        </div>


        <!-- =========================
             REQUEST + USER REPORT
             ========================= -->

        <div class="two-column">


            <div class="info-section">

                <div class="section-title">

                    <div class="section-title-main">

                        <div class="section-title-line"></div>

                        <div>

                            <h2>
                                Funding Request Status
                            </h2>

                            <p>
                                Current status of submitted funding requests.
                            </p>

                        </div>

                    </div>

                </div>


                <div class="status-grid">

                    <div class="status-card">

                        <strong>
                            <%= pendingRequests %>
                        </strong>

                        <span>
                            Pending
                        </span>

                    </div>


                    <div class="status-card">

                        <strong>
                            <%= approvedRequests %>
                        </strong>

                        <span>
                            Approved
                        </span>

                    </div>


                    <div class="status-card">

                        <strong>
                            <%= rejectedRequests %>
                        </strong>

                        <span>
                            Rejected
                        </span>

                    </div>

                </div>

            </div>


            <div class="info-section">

                <div class="section-title">

                    <div class="section-title-main">

                        <div class="section-title-line"></div>

                        <div>

                            <h2>
                                User Overview
                            </h2>

                            <p>
                                Registered users by account role.
                            </p>

                        </div>

                    </div>

                </div>


                <div class="user-row">

                    <span>
                        Total Users
                    </span>

                    <strong>
                        <%= totalUsers %>
                    </strong>

                </div>


                <div class="user-row">

                    <span>
                        Registered Donors
                    </span>

                    <strong>
                        <%= totalDonors %>
                    </strong>

                </div>


                <div class="user-row">

                    <span>
                        Registered NGOs
                    </span>

                    <strong>
                        <%= totalNGOs %>
                    </strong>

                </div>

            </div>

        </div>


        <!-- =========================
             REPORT ACCESS
             ========================= -->

        <div class="performance-section">

            <div class="section-title">

                <div class="section-title-main">

                    <div class="section-title-line"></div>

                    <div>

                        <h2>
                            Report Access
                        </h2>

                        <p>
                            Open detailed records for each management area.
                        </p>

                    </div>

                </div>

                <span>
                    Quick Access
                </span>

            </div>


            <div class="report-links">

                <a href="donation-history.jsp" class="report-link">

                    <h3>
                        Donation Records
                    </h3>

                    <p>
                        View complete donation history and donor records.
                    </p>

                </a>


                <a href="admin-fund-allocation.jsp" class="report-link">

                    <h3>
                        Fund Allocation
                    </h3>

                    <p>
                        Review fund distribution and allocation records.
                    </p>

                </a>


                <a href="expenditure.jsp" class="report-link">

                    <h3>
                        Expenditure Records
                    </h3>

                    <p>
                        Review expenses and recorded fund utilization.
                    </p>

                </a>


                <a href="admin-cause-requests.jsp" class="report-link">

                    <h3>
                        Funding Requests
                    </h3>

                    <p>
                        Review submitted causes and request statuses.
                    </p>

                </a>

            </div>

        </div>

    </div>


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