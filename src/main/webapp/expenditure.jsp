<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
    double totalAllocated = 0;
    double totalExpenditure = 0;
    double remainingFunds = 0;
    int totalRecords = 0;

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {

        con = DBConnection.getConnection();

        if (con != null) {

            String summarySql =
                "SELECT " +
                "COALESCE((SELECT SUM(allocated_amount) " +
                "FROM ngo_fund_allocations), 0) AS total_allocated, " +

                "COALESCE((SELECT SUM(amount) " +
                "FROM ngo_expenditures), 0) AS total_expenditure, " +

                "COALESCE((SELECT COUNT(*) " +
                "FROM ngo_expenditures), 0) AS total_records";

            ps = con.prepareStatement(summarySql);
            rs = ps.executeQuery();

            if (rs.next()) {

                totalAllocated =
                    rs.getDouble("total_allocated");

                totalExpenditure =
                    rs.getDouble("total_expenditure");

                totalRecords =
                    rs.getInt("total_records");
            }

            remainingFunds =
                totalAllocated - totalExpenditure;

            if (remainingFunds < 0) {
                remainingFunds = 0;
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

    String formattedAllocated =
        String.format("%,.0f", totalAllocated);

    String formattedExpenditure =
        String.format("%,.0f", totalExpenditure);

    String formattedRemaining =
        String.format("%,.0f", remainingFunds);

    double utilization = 0;

    if (totalAllocated > 0) {

        utilization =
            (totalExpenditure / totalAllocated) * 100;
    }

    if (utilization > 100) {
        utilization = 100;
    }

    String success = request.getParameter("success");
    String error = request.getParameter("error");
%>

<!DOCTYPE html>

<html>

<head>

    <meta charset="UTF-8">

    <title>Expenditure - Sahyog Foundation</title>

    <style>

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {

            font-family: Arial, sans-serif;

            background:
                linear-gradient(
                    135deg,
                    #F4F8F3,
                    #FAF6EC
                );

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

            box-shadow:
                0 5px 15px rgba(0,0,0,0.15);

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

            background:
                rgba(255,255,255,0.75);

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

            background:
                rgba(255,255,255,0.08);

            border-radius: 10px;
        }

        .sidebar-menu::-webkit-scrollbar-thumb {

            background:
                rgba(255,255,255,0.35);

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

            background:
                rgba(255,255,255,0.13);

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

            box-shadow:
                0 4px 0 currentColor;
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

            box-shadow:
                0 4px 0 currentColor;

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

            border-top:
                2px solid rgba(255,255,255,0.45);

            flex-shrink: 0;
        }

        .sidebar .logout {

            color: #F2F7F2;

            margin: 0;
        }

        .sidebar .logout:hover {

            background:
                rgba(255,255,255,0.12);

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

            background:
                rgba(0,0,0,0.35);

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

            border-bottom:
                1px solid #DCE5DC;

            box-shadow:
                0 2px 12px rgba(53, 94, 59, 0.06);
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
           PAGE HEADER
           ========================= */

        .welcome {

            position: relative;

            background:
                linear-gradient(
                    135deg,
                    #355E3B,
                    #4F7D5A,
                    #5F8D6E
                );

            border-radius: 20px;

            padding: 30px 34px 27px 34px;

            margin-bottom: 32px;

            overflow: hidden;

            box-shadow:
                0 10px 28px rgba(53, 94, 59, 0.18);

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

            background:
                rgba(255,255,255,0.08);
        }

        .welcome::before {

            content: "";

            position: absolute;

            width: 6px;

            height: calc(100% - 42px);

            left: 0;
            top: 21px;

            background: #DCEBDD;

            border-radius:
                0 5px 5px 0;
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

            background:
                rgba(255,255,255,0.40);

            border-radius: 5px;

            margin-top: 21px;
        }

        /* =========================
           STATISTICS
           ========================= */

        .stats-grid {

            display: grid;

            grid-template-columns:
                repeat(4, 1fr);

            gap: 18px;

            margin-bottom: 30px;
        }

        .stat-card {

            position: relative;

            overflow: hidden;

            background: white;

            border-radius: 16px;

            padding: 23px;

            box-shadow:
                0 7px 22px rgba(53, 94, 59, 0.08);

            border:
                1px solid #BFC8BF;

            transition: 0.2s;
        }

        .stat-card:hover {

            transform:
                translateY(-3px);

            box-shadow:
                0 10px 25px rgba(53, 94, 59, 0.13);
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

            color: #355E3B;

            font-size: 18px;

            font-weight: 800;

            margin-bottom: 12px;

            position: relative;

            z-index: 2;

            display: inline-block;

            background: #E7F1E9;

            padding: 8px 11px;

            border-radius: 8px;

            border: 1px solid #C8DACB;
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
           MESSAGES
           ========================= */

        .message {

            padding: 13px 16px;

            border-radius: 9px;

            margin-bottom: 22px;

            font-size: 13px;

            font-weight: 600;
        }

        .success-message {

            background: #E7F1E9;

            color: #355E3B;

            border: 1px solid #BFD5C2;
        }

        .error-message {

            background: #FBEAEA;

            color: #8A3535;

            border: 1px solid #E7BDBD;
        }

        .warning-message {

            background: #FFF6DF;

            color: #765C1F;

            border: 1px solid #E5D39B;
        }

        /* =========================
           CONTENT GRID
           ========================= */

        .top-grid {

            display: grid;

            grid-template-columns:
                1fr 1fr;

            gap: 24px;

            margin-bottom: 26px;
        }

        .section {

            background:
                rgba(255,255,255,0.97);

            border-radius: 17px;

            padding: 28px;

            margin-bottom: 26px;

            box-shadow:
                0 7px 22px rgba(53,94,59,0.07);

            border:
                1px solid #6E746F;
        }

        .top-grid .section {
            margin-bottom: 0;
        }

        .section-title {

            display: flex;

            justify-content: space-between;

            align-items: flex-start;

            margin-bottom: 23px;

            padding-bottom: 17px;

            border-bottom:
                1px solid #BFC5BF;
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
           FUND OVERVIEW
           ========================= */

        .fund-overview {

            display: grid;

            grid-template-columns:
                1fr 1fr;

            gap: 14px;
        }

        .fund-box {

            background: #F7FAF6;

            border:
                1px solid #707670;

            border-radius: 12px;

            padding: 18px;

            transition: 0.2s;
        }

        .fund-box:hover {

            background: #F1F7F0;

            transform:
                translateY(-2px);
        }

        .fund-box span {

            display: block;

            color: #68736C;

            font-size: 12px;

            margin-bottom: 7px;
        }

        .fund-box strong {

            color: #355E3B;

            font-size: 20px;
        }

        .fund-box.remaining strong {
            color: #4E765A;
        }

        .progress-area {
            margin-top: 20px;
        }

        .progress-header {

            display: flex;

            justify-content: space-between;

            margin-bottom: 8px;

            color: #59655D;

            font-size: 12px;

            font-weight: 600;
        }

        .progress-bar {

            width: 100%;

            height: 12px;

            background: #E7EEE7;

            border-radius: 20px;

            overflow: hidden;
        }

        .progress-fill {

            height: 100%;

            background:
                linear-gradient(
                    90deg,
                    #5F8D6E,
                    #355E3B
                );

            border-radius: 20px;

            transition: width 0.3s ease;
        }

        .fund-note {

            margin-top: 14px;

            padding: 11px 13px;

            background: #F7FAF6;

            border:
                1px solid #D3DED3;

            border-radius: 9px;

            color: #66736A;

            font-size: 12px;

            line-height: 1.5;
        }

        /* =========================
           ADD EXPENDITURE FORM
           ========================= */

        .form-grid {

            display: grid;

            grid-template-columns:
                1fr 1fr;

            gap: 16px;
        }

        .form-group {

            display: flex;

            flex-direction: column;
        }

        .form-group.full {

            grid-column:
                1 / -1;
        }

        .form-group label {

            color: #355E3B;

            font-size: 13px;

            font-weight: 700;

            margin-bottom: 7px;
        }

        .form-group input,
        .form-group select,
        .form-group textarea {

            width: 100%;

            border:
                1px solid #BFC8BF;

            border-radius: 9px;

            padding: 11px 12px;

            font-family: Arial, sans-serif;

            font-size: 13px;

            color: #26352B;

            background: #FBFCFA;

            outline: none;

            transition: 0.2s;
        }

        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {

            border-color: #5F8D6E;

            box-shadow:
                0 0 0 3px rgba(95,141,110,0.10);

            background: #FFFFFF;
        }

        .form-group textarea {

            min-height: 90px;

            resize: vertical;
        }

        .form-actions {

            margin-top: 18px;

            display: flex;

            justify-content: flex-end;
        }

        .add-btn {

            border: none;

            background: #355E3B;

            color: white;

            padding: 11px 20px;

            border-radius: 9px;

            font-size: 13px;

            font-weight: 700;

            cursor: pointer;

            transition: 0.2s;
        }

        .add-btn:hover {

            background: #4E765A;

            transform:
                translateY(-1px);
        }

        /* =========================
           TABLE
           ========================= */

        .table-wrapper {

            width: 100%;

            overflow-x: auto;
        }

        .expense-table {

            width: 100%;

            border-collapse: collapse;

            min-width: 900px;
        }

        .expense-table th {

            text-align: left;

            padding: 13px 12px;

            background: #F1F6F0;

            color: #355E3B;

            font-size: 12px;

            font-weight: 700;

            border-bottom:
                1px solid #CBD8CB;
        }

        .expense-table td {

            padding: 14px 12px;

            color: #59655D;

            font-size: 12px;

            border-bottom:
                1px solid #E0E6E0;

            vertical-align: middle;
        }

        .expense-table tbody tr:hover {
            background: #F8FAF7;
        }

        .amount {

            color: #355E3B !important;

            font-weight: 700;
        }

        .purpose {

            color: #26352B !important;

            font-weight: 600;
        }

        .empty-row {

            text-align: center;

            padding: 30px !important;

            color: #718077 !important;
        }

        .action-btn {

            display: inline-block;

            text-decoration: none;

            background: #EEF4EE;

            color: #355E3B;

            border:
                1px solid #D5E1D5;

            padding: 7px 10px;

            border-radius: 7px;

            font-size: 11px;

            font-weight: 700;

            margin-right: 4px;

            transition: 0.2s;
        }

        .action-btn:hover {

            background: #E1EBE1;

            transform: translateY(-1px);
        }

        .view-btn {
            color: #355E3B;
        }

        .edit-btn {
            color: #5F6F48;
        }

        /* =========================
           MONTHLY ANALYTICS
           ========================= */

        .analytics-grid {

            display: grid;

            grid-template-columns:
                repeat(12, minmax(55px, 1fr));

            gap: 12px;

            align-items: end;

            width: 100%;

            min-height: 230px;

            padding: 15px 5px 5px;
        }

        .month-item {

            height: 100%;

            min-width: 0;

            display: flex;

            flex-direction: column;

            justify-content: flex-end;

            align-items: center;

            text-align: center;
        }

        .month-value {

            font-size: 10px;

            color: #59655D;

            margin-bottom: 7px;

            min-height: 15px;

            white-space: nowrap;
        }

        .bar-area {

            width: 34px;

            height: 145px;

            display: flex;

            align-items: flex-end;

            justify-content: center;

            background: #F2F6F1;

            border-radius:
                8px 8px 4px 4px;

            overflow: hidden;

            border:
                1px solid #E0E8DF;
        }

        .month-bar {

            width: 100%;

            height: 0%;

            background:
                linear-gradient(
                    180deg,
                    #5F8D6E,
                    #355E3B
                );

            border-radius:
                7px 7px 0 0;

            transition:
                height 0.3s ease;
        }

        .month-name {

            margin-top: 9px;

            font-size: 11px;

            color: #68736C;

            font-weight: 600;

            min-height: 15px;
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

                grid-template-columns:
                    repeat(2, 1fr);
            }

            .top-grid {

                grid-template-columns: 1fr;
            }

            .analytics-grid {

                grid-template-columns:
                    repeat(6, minmax(55px, 1fr));

                gap: 12px;

                overflow-x: auto;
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

            .fund-overview {
                grid-template-columns: 1fr;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }

            .form-group.full {
                grid-column: auto;
            }

            .analytics-grid {

                grid-template-columns:
                    repeat(6, 60px);

                gap: 8px;

                overflow-x: auto;

                padding-bottom: 8px;
            }

            .bar-area {

                width: 28px;

                height: 125px;
            }

            .month-value {
                font-size: 9px;
            }

            .month-name {
                font-size: 10px;
            }
        }

    </style>

</head>

<body>

    <!-- ADMIN SIDEBAR MENU BUTTON -->

    <button
        class="menu-btn"
        onclick="toggleMenu()"
    >
        &#9776;
    </button>

    <div
        class="overlay"
        id="overlay"
        onclick="toggleMenu()"
    ></div>

    <!-- ADMIN SIDEBAR -->

    <div
        class="sidebar"
        id="sidebar"
    >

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

            <a
                href="<%= request.getContextPath() %>/expenditure.jsp"
                class="active"
            >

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

        <div class="logout-wrapper">

            <a
                href="<%= request.getContextPath() %>/login.jsp"
                class="logout"
            >

                <span class="menu-icon logout-icon">

                    <svg
                        viewBox="0 0 24 24"
                        aria-hidden="true"
                    >

                        <path
                            d="M10 5H6a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h4"
                        ></path>

                        <path
                            d="M13 8l4 4-4 4"
                        ></path>

                        <path
                            d="M17 12H9"
                        ></path>

                    </svg>

                </span>

                Logout

            </a>

        </div>

    </div>

    <!-- NAVBAR -->

    <nav>

        <a
            href="index.jsp"
            class="brand"
        >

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

            <a
                href="login.jsp"
                class="logout"
            >
                Logout
            </a>

        </div>

    </nav>

    <div class="container">

        <!-- PAGE HEADER -->

        <div class="welcome">

            <div class="welcome-content">

                <h1>
                    Expenditure Management
                </h1>

                <p>
                    Monitor how allocated funds are being used and maintain
                    transparent expenditure records for the Sahyog Foundation.
                </p>

            </div>

            <div class="welcome-line"></div>

        </div>

        <!-- SUCCESS / ERROR MESSAGE -->

        <%
            if ("1".equals(success)) {
        %>

            <div class="message success-message">
                Expenditure added successfully.
            </div>

        <%
            } else if ("noallocation".equals(error)) {
        %>

            <div class="message warning-message">
                No matching fund allocation found. Please allocate funds first.
            </div>

        <%
            } else if ("exceed".equals(error)) {
        %>

            <div class="message error-message">
                Expenditure amount cannot be greater than the remaining allocated fund.
            </div>

        <%
            } else if ("1".equals(error)) {
        %>

            <div class="message error-message">
                Unable to add expenditure. Please check the entered details.
            </div>

        <%
            }
        %>

        <!-- STATISTICS -->

        <div class="stats-grid">

            <div class="stat-card">

                <div class="label">
                    Total Allocated Funds
                </div>

                <div class="number">
                    Rs.<%= formattedAllocated %>
                </div>

                <div class="small">
                    From NGO fund allocation records
                </div>

            </div>

            <div class="stat-card">

                <div class="label">
                    Total Expenditure
                </div>

                <div class="number">
                    Rs.<%= formattedExpenditure %>
                </div>

                <div class="small">
                    Actual NGO expenditure records
                </div>

            </div>

            <div class="stat-card">

                <div class="label">
                    Remaining Funds
                </div>

                <div class="number">
                    Rs.<%= formattedRemaining %>
                </div>

                <div class="small">
                    Allocated funds minus expenditure
                </div>

            </div>

            <div class="stat-card">

                <div class="label">
                    Total Expenses
                </div>

                <div class="number">
                    <%= totalRecords %>
                </div>

                <div class="small">
                    Recorded expenditure entries
                </div>

            </div>

        </div>

        <!-- TOP GRID -->

        <div class="top-grid">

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
                                Quick view of allocation and expenditure position.
                            </p>

                        </div>

                    </div>

                </div>

                <div class="fund-overview">

                    <div class="fund-box">

                        <span>
                            Total Allocated
                        </span>

                        <strong>
                            Rs.<%= formattedAllocated %>
                        </strong>

                    </div>

                    <div class="fund-box">

                        <span>
                            Total Spent
                        </span>

                        <strong>
                            Rs.<%= formattedExpenditure %>
                        </strong>

                    </div>

                    <div class="fund-box remaining">

                        <span>
                            Remaining
                        </span>

                        <strong>
                            Rs.<%= formattedRemaining %>
                        </strong>

                    </div>

                    <div class="fund-box">

                        <span>
                            Records
                        </span>

                        <strong>
                            <%= totalRecords %>
                        </strong>

                    </div>

                </div>

                <div class="progress-area">

                    <div class="progress-header">

                        <span>
                            Expenditure Utilization
                        </span>

                        <span>
                            <%= String.format("%.1f", utilization) %>%
                        </span>

                    </div>

                    <div class="progress-bar">

                        <div
                            class="progress-fill"
                            style="width: <%= utilization %>%"
                        ></div>

                    </div>

                </div>

                <div class="fund-note">

                    Expenditure is directly connected with allocated funds.
                    Only available allocated funds can be used for expenditure
                    entries.

                </div>

            </div>

            <!-- ADD EXPENDITURE -->

            <div class="section">

                <div class="section-title">

                    <div class="section-title-main">

                        <div class="section-title-line"></div>

                        <div>

                            <h2>
                                Add Expenditure
                            </h2>

                            <p>
                                Record the use of allocated NGO funds.
                            </p>

                        </div>

                    </div>

                </div>

                <form
                    action="<%= request.getContextPath() %>/ExpenditureServlet"
                    method="post"
                >

                    <div class="form-grid">

                        <!-- ALLOCATION -->

                        <div class="form-group full">

                            <label>
                                Allocated Fund
                            </label>

                            <select
                                name="allocationId"
                                id="allocationId"
                                required
                                onchange="updateAllocation()"
                            >

                                <option value="">
                                    Select Allocated Fund
                                </option>

                                <%

                                    Connection allocationCon = null;

                                    PreparedStatement allocationPs = null;

                                    ResultSet allocationRs = null;

                                    try {

                                        allocationCon =
                                            DBConnection.getConnection();

                                        if (allocationCon != null) {

                                            String allocationSql =

                                                "SELECT " +
                                                "nfa.allocation_id, " +
                                                "nfa.ngo_id, " +
                                                "nfa.request_id, " +
                                                "nfa.allocated_amount, " +
                                                "n.ngo_name, " +
                                                "nfr.cause_title, " +

                                                "COALESCE((" +
                                                "SELECT SUM(ne.amount) " +
                                                "FROM ngo_expenditures ne " +
                                                "WHERE ne.allocation_id = nfa.allocation_id" +
                                                "), 0) AS used_amount " +

                                                "FROM ngo_fund_allocations nfa " +

                                                "INNER JOIN ngos n " +
                                                "ON nfa.ngo_id = n.ngo_id " +

                                                "INNER JOIN ngo_funding_requests nfr " +
                                                "ON nfa.request_id = nfr.request_id " +

                                                "ORDER BY nfa.allocation_id DESC";

                                            allocationPs =
                                                allocationCon.prepareStatement(
                                                    allocationSql
                                                );

                                            allocationRs =
                                                allocationPs.executeQuery();

                                            while (allocationRs.next()) {

                                                int allocationId =
                                                    allocationRs.getInt(
                                                        "allocation_id"
                                                    );

                                                String allocationNgo =
                                                    allocationRs.getString(
                                                        "ngo_name"
                                                    );

                                                String allocationCause =
                                                    allocationRs.getString(
                                                        "cause_title"
                                                    );

                                                double allocatedAmount =
                                                    allocationRs.getDouble(
                                                        "allocated_amount"
                                                    );

                                                double usedAmount =
                                                    allocationRs.getDouble(
                                                        "used_amount"
                                                    );

                                                double allocationRemaining =
                                                    allocatedAmount -
                                                    usedAmount;

                                                if (allocationRemaining <= 0) {
                                                    continue;
                                                }

                                %>

                                    <option
                                        value="<%= allocationId %>"
                                        data-ngo="<%= allocationNgo == null ? "" : allocationNgo %>"
                                        data-cause="<%= allocationCause == null ? "" : allocationCause %>"
                                        data-remaining="<%= allocationRemaining %>"
                                    >

                                        <%= allocationNgo == null ? "-" : allocationNgo %>
                                        -
                                        <%= allocationCause == null ? "-" : allocationCause %>
                                        -
                                        Remaining:
                                        Rs.<%= String.format(
                                            "%,.0f",
                                            allocationRemaining
                                        ) %>

                                    </option>

                                <%

                                            }

                                        }

                                    } catch (Exception e) {

                                        e.printStackTrace();

                                    } finally {

                                        try {
                                            if (allocationRs != null)
                                                allocationRs.close();
                                        } catch (Exception e) {}

                                        try {
                                            if (allocationPs != null)
                                                allocationPs.close();
                                        } catch (Exception e) {}

                                        try {
                                            if (allocationCon != null)
                                                allocationCon.close();
                                        } catch (Exception e) {}
                                    }

                                %>

                            </select>

                        </div>

                        <!-- NGO NAME -->

                        <div class="form-group">

                            <label>
                                NGO Name
                            </label>

                            <input
                                type="text"
                                name="ngo_name"
                                id="ngoName"
                                placeholder="Select allocated fund first"
                                readonly
                                required
                            >

                        </div>

                        <!-- CAUSE NAME -->

                        <div class="form-group">

                            <label>
                                Cause Name
                            </label>

                            <input
                                type="text"
                                name="cause_name"
                                id="causeName"
                                placeholder="Select allocated fund first"
                                readonly
                                required
                            >

                        </div>

                        <!-- AMOUNT -->

                        <div class="form-group">

                            <label>
                                Amount
                            </label>

                            <input
                                type="number"
                                name="amount"
                                id="amount"
                                step="0.01"
                                min="0.01"
                                placeholder="Enter amount"
                                required
                            >

                        </div>

                        <!-- DATE -->

                        <div class="form-group">

                            <label>
                                Expenditure Date
                            </label>

                            <input
                                type="date"
                                name="expenditure_date"
                                id="expenditureDate"
                                required
                            >

                        </div>

                        <!-- DESCRIPTION -->

                        <div class="form-group full">

                            <label>
                                Description
                            </label>

                            <textarea
                                name="description"
                                placeholder="Enter expenditure details..."
                            ></textarea>

                        </div>

                    </div>

                    <div class="form-actions">

                        <button
                            type="submit"
                            class="add-btn"
                        >
                            + Add Expenditure
                        </button>

                    </div>

                </form>

            </div>

        </div>

        <!-- EXPENDITURE RECORDS -->

        <div class="section">

            <div class="section-title">

                <div class="section-title-main">

                    <div class="section-title-line"></div>

                    <div>

                        <h2>
                            Expenditure Records
                        </h2>

                        <p>
                            Actual expenditure records stored in the database.
                        </p>

                    </div>

                </div>

            </div>

            <div class="table-wrapper">

                <table class="expense-table">

                    <thead>

                        <tr>

                            <th>ID</th>

                            <th>NGO Name</th>

                            <th>Cause</th>

                            <th>Amount</th>

                            <th>Date</th>

                            <th>Description</th>

                            <th>Action</th>

                        </tr>

                    </thead>

                    <tbody>

                    <%

                        Connection tableCon = null;

                        PreparedStatement tablePs = null;

                        ResultSet tableRs = null;

                        boolean hasRecords = false;

                        boolean tableError = false;

                        try {

                            tableCon =
                                DBConnection.getConnection();

                            if (tableCon != null) {

                                String tableSql =

                                    "SELECT " +
                                    "ne.expenditure_id, " +
                                    "n.ngo_name, " +
                                    "nfr.cause_title, " +
                                    "ne.amount, " +
                                    "ne.expenditure_date, " +
                                    "ne.description, " +
                                    "ne.allocation_id " +

                                    "FROM ngo_expenditures ne " +

                                    "INNER JOIN ngos n " +
                                    "ON ne.ngo_id = n.ngo_id " +

                                    "INNER JOIN ngo_fund_allocations nfa " +
                                    "ON ne.allocation_id = nfa.allocation_id " +

                                    "INNER JOIN ngo_funding_requests nfr " +
                                    "ON nfa.request_id = nfr.request_id " +

                                    "ORDER BY ne.expenditure_id DESC";

                                tablePs =
                                    tableCon.prepareStatement(
                                        tableSql
                                    );

                                tableRs =
                                    tablePs.executeQuery();

                                while (tableRs.next()) {

                                    hasRecords = true;

                                    int expenditureId =
                                        tableRs.getInt(
                                            "expenditure_id"
                                        );

                                    String ngoName =
                                        tableRs.getString(
                                            "ngo_name"
                                        );

                                    String causeTitle =
                                        tableRs.getString(
                                            "cause_title"
                                        );

                                    double expenditureAmount =
                                        tableRs.getDouble(
                                            "amount"
                                        );

                                    String expenditureDate =
                                        tableRs.getString(
                                            "expenditure_date"
                                        );

                                    String description =
                                        tableRs.getString(
                                            "description"
                                        );

                    %>

                        <tr>

                            <td>

                                #EXP-<%= expenditureId %>

                            </td>

                            <td>

                                <%= ngoName == null
                                    ? "-"
                                    : ngoName %>

                            </td>

                            <td>

                                <%= causeTitle == null
                                    ? "-"
                                    : causeTitle %>

                            </td>

                            <td class="amount">

                                Rs.<%= String.format(
                                    "%,.0f",
                                    expenditureAmount
                                ) %>

                            </td>

                            <td>

                                <%= expenditureDate == null
                                    ? "-"
                                    : expenditureDate %>

                            </td>

                            <td class="purpose">

                                <%= description == null
                                    || description.trim().isEmpty()
                                    ? "-"
                                    : description %>

                            </td>

                            <td>

                                <!-- REAL DATABASE ID -->

                                <a
                                    href="<%= request.getContextPath() %>/ViewExpenditureServlet?id=<%= expenditureId %>"
                                    class="action-btn view-btn"
                                >
                                    View
                                </a>

                                <!-- REAL DATABASE ID -->

                                <a
                                    href="<%= request.getContextPath() %>/EditExpenditureServlet?id=<%= expenditureId %>"
                                    class="action-btn edit-btn"
                                >
                                    Edit
                                </a>

                            </td>

                        </tr>

                    <%

                                }

                            }

                        } catch (Exception e) {

                            e.printStackTrace();

                            tableError = true;

                    %>

                        <tr>

                            <td
                                colspan="7"
                                class="empty-row"
                            >

                                Unable to load expenditure records.

                            </td>

                        </tr>

                    <%

                        } finally {

                            try {
                                if (tableRs != null)
                                    tableRs.close();
                            } catch (Exception e) {}

                            try {
                                if (tablePs != null)
                                    tablePs.close();
                            } catch (Exception e) {}

                            try {
                                if (tableCon != null)
                                    tableCon.close();
                            } catch (Exception e) {}
                        }

                        if (!hasRecords && !tableError) {

                    %>

                        <tr>

                            <td
                                colspan="7"
                                class="empty-row"
                            >

                                No expenditure records have been added yet.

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
             MONTHLY ANALYTICS
             ========================= -->

        <%

            double[] monthlyExpenditure =
                new double[12];

            Connection monthlyCon = null;

            PreparedStatement monthlyPs = null;

            ResultSet monthlyRs = null;

            double maxMonthlyExpenditure = 0;

            try {

                monthlyCon =
                    DBConnection.getConnection();

                if (monthlyCon != null) {

                    String monthlySql =

                        "SELECT " +
                        "MONTH(expenditure_date) AS month_no, " +
                        "COALESCE(SUM(amount), 0) AS monthly_total " +

                        "FROM ngo_expenditures " +

                        "GROUP BY MONTH(expenditure_date) " +

                        "ORDER BY MONTH(expenditure_date)";

                    monthlyPs =
                        monthlyCon.prepareStatement(
                            monthlySql
                        );

                    monthlyRs =
                        monthlyPs.executeQuery();

                    while (monthlyRs.next()) {

                        int monthNo =
                            monthlyRs.getInt("month_no");

                        double monthlyTotal =
                            monthlyRs.getDouble("monthly_total");

                        if (
                            monthNo >= 1 &&
                            monthNo <= 12
                        ) {

                            monthlyExpenditure[
                                monthNo - 1
                            ] = monthlyTotal;

                            if (
                                monthlyTotal >
                                maxMonthlyExpenditure
                            ) {

                                maxMonthlyExpenditure =
                                    monthlyTotal;
                            }
                        }
                    }
                }

            } catch (Exception e) {

                e.printStackTrace();

            } finally {

                try {
                    if (monthlyRs != null)
                        monthlyRs.close();
                } catch (Exception e) {}

                try {
                    if (monthlyPs != null)
                        monthlyPs.close();
                } catch (Exception e) {}

                try {
                    if (monthlyCon != null)
                        monthlyCon.close();
                } catch (Exception e) {}
            }

            String[] monthNames = {

                "Jan",
                "Feb",
                "Mar",
                "Apr",
                "May",
                "Jun",
                "Jul",
                "Aug",
                "Sep",
                "Oct",
                "Nov",
                "Dec"

            };

        %>

        <div class="section">

            <div class="section-title">

                <div class="section-title-main">

                    <div class="section-title-line"></div>

                    <div>

                        <h2>
                            Monthly Expenditure
                        </h2>

                        <p>
                            Visual overview of actual expenditure activity.
                        </p>

                    </div>

                </div>

            </div>

            <div class="analytics-grid">

                <%

                    for (int i = 0; i < 12; i++) {

                        double monthAmount =
                            monthlyExpenditure[i];

                        double barHeight = 0;

                        if (
                            maxMonthlyExpenditure > 0
                        ) {

                            barHeight =
                                (
                                    monthAmount /
                                    maxMonthlyExpenditure
                                ) * 100;
                        }

                %>

                <div class="month-item">

                    <div class="month-value">

                        Rs.<%= String.format(
                            "%,.0f",
                            monthAmount
                        ) %>

                    </div>

                    <div class="bar-area">

                        <div
                            class="month-bar"
                            style="height: <%= barHeight %>%;"
                        ></div>

                    </div>

                    <div class="month-name">

                        <%= monthNames[i] %>

                    </div>

                </div>

                <%

                    }

                %>

            </div>

        </div>

    </div>

    <footer>

        © 2026 Sahyog Foundation.
        All Rights Reserved.
        | Together, We Create Change.

    </footer>

    <script>

        function toggleMenu() {

            document
                .getElementById("sidebar")
                .classList.toggle("active");

            document
                .getElementById("overlay")
                .classList.toggle("active");
        }

        function updateAllocation() {

            const allocationSelect =
                document.getElementById("allocationId");

            const ngoInput =
                document.getElementById("ngoName");

            const causeInput =
                document.getElementById("causeName");

            const amountInput =
                document.getElementById("amount");

            const selectedOption =
                allocationSelect.options[
                    allocationSelect.selectedIndex
                ];

            if (
                !selectedOption ||
                !selectedOption.value
            ) {

                ngoInput.value = "";

                causeInput.value = "";

                amountInput.removeAttribute("max");

                amountInput.placeholder =
                    "Enter amount";

                return;
            }

            const ngo =
                selectedOption.getAttribute(
                    "data-ngo"
                );

            const cause =
                selectedOption.getAttribute(
                    "data-cause"
                );

            const remaining =
                selectedOption.getAttribute(
                    "data-remaining"
                );

            ngoInput.value =
                ngo || "";

            causeInput.value =
                cause || "";

            if (remaining) {

                amountInput.max =
                    parseFloat(remaining);

                amountInput.placeholder =
                    "Maximum: Rs." +
                    Number(
                        remaining
                    ).toLocaleString(
                        "en-IN"
                    );
            }
        }

        document
            .querySelector("form")
            .addEventListener(
                "submit",
                function(event) {

                    const amount =
                        parseFloat(
                            document
                                .getElementById("amount")
                                .value
                        );

                    const maxAmount =
                        parseFloat(
                            document
                                .getElementById("amount")
                                .max
                        );

                    if (
                        !isNaN(maxAmount) &&
                        amount > maxAmount
                    ) {

                        event.preventDefault();

                        alert(
                            "Expenditure amount cannot be greater than the remaining allocated fund."
                        );
                    }
                }
            );

    </script>

</body>

</html>