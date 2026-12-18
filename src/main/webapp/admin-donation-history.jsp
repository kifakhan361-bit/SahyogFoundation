<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>
<%@ page contentType="text/html; charset=ISO-8859-1" pageEncoding="ISO-8859-1" %>

<%
String userRole = (String) session.getAttribute("userRole");

if (userRole == null || !"ADMIN".equalsIgnoreCase(userRole)) {
    response.sendRedirect(request.getContextPath() + "/login.jsp");
    return;
}

int totalDonations = 0;
double totalAmount = 0.0;

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    con = DBConnection.getConnection();

    if (con != null) {
        String summarySql =
            "SELECT COUNT(*) AS total_donations, " +
            "COALESCE(SUM(amount), 0) AS total_amount " +
            "FROM donations";

        ps = con.prepareStatement(summarySql);
        rs = ps.executeQuery();

        if (rs.next()) {
            totalDonations = rs.getInt("total_donations");
            totalAmount = rs.getDouble("total_amount");
        }

        rs.close();
        ps.close();
    }
} catch (Exception e) {
    e.printStackTrace();
} finally {
    try {
        if (rs != null) {
            rs.close();
        }
    } catch (Exception e) {
    }

    try {
        if (ps != null) {
            ps.close();
        }
    } catch (Exception e) {
    }
}
%>

<!DOCTYPE html>
<html>

<head>

    <meta charset="ISO-8859-1">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Donation History | Admin | Sahyog Foundation</title>

    <style>

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: Arial, Helvetica, sans-serif;
            background: #F4F8F3;
            color: #26352B;
            min-height: 100vh;
        }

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

        .admin-header {
            width: 100%;
            height: 98px;
            background: #FFFFFF;
            border-bottom: 1px solid #DCE5DC;
            box-shadow: 0 2px 10px rgba(53,94,59,0.04);
            display: flex;
            align-items: center;
            padding-left: 100px;
        }

        .admin-header-brand {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .admin-header-icon {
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

        .admin-header-brand h2 {
            color: #355E3B;
            font-size: 29px;
            font-weight: 800;
            line-height: 1;
            margin: 0;
        }

        .admin-header-brand span {
            display: block;
            color: #5F8D6E;
            font-size: 15px;
            font-weight: 600;
            margin-top: 7px;
        }

        .main-content {
            width: 100%;
            max-width: 1400px;
            margin: 0 auto;
            padding: 38px 45px 55px;
        }

        .page-heading {
            background: #E7F1E9;
            border-left: 5px solid #355E3B;
            border-radius: 12px;
            padding: 22px 25px;
            margin-bottom: 25px;
        }

        .page-heading h1 {
            color: #355E3B;
            font-size: 28px;
            font-weight: 800;
            margin-bottom: 8px;
        }

        .page-heading p {
            color: #4E765A;
            font-size: 14px;
            line-height: 1.5;
        }

        .summary-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 20px;
            margin-bottom: 28px;
        }

        .summary-card {
            background: #FFFFFF;
            border: 1px solid #DCE5DC;
            border-radius: 14px;
            padding: 22px 24px;
            box-shadow: 0 4px 15px rgba(53,94,59,0.05);
        }

        .summary-label {
            color: #6B786E;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 9px;
        }

        .summary-value {
            color: #355E3B;
            font-size: 28px;
            font-weight: 800;
        }

        .table-card {
            background: #FFFFFF;
            border: 1px solid #DCE5DC;
            border-radius: 14px;
            box-shadow: 0 4px 15px rgba(53,94,59,0.05);
            overflow: hidden;
        }

        .table-header {
            padding: 22px 24px;
            border-bottom: 1px solid #E1E8E1;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
        }

        .table-header h2 {
            color: #355E3B;
            font-size: 19px;
            font-weight: 800;
        }

        .table-header span {
            color: #6B786E;
            font-size: 13px;
        }

        .table-wrapper {
            width: 100%;
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 1050px;
        }

        th {
            background: #F4F8F3;
            color: #355E3B;
            text-align: left;
            padding: 14px 16px;
            font-size: 12px;
            font-weight: 800;
            border-bottom: 1px solid #DCE5DC;
            white-space: nowrap;
        }

        td {
            padding: 15px 16px;
            font-size: 13px;
            color: #465349;
            border-bottom: 1px solid #EDF1ED;
            vertical-align: middle;
        }

        tbody tr:hover {
            background: #FAFCFA;
        }

        .donation-id {
            color: #355E3B;
            font-weight: 800;
            white-space: nowrap;
        }

        .donor-name {
            color: #355E3B;
            font-weight: 700;
            margin-bottom: 4px;
        }

        .donor-email {
            color: #6B786E;
            font-size: 12px;
            word-break: break-word;
        }

        .amount {
            color: #355E3B;
            font-weight: 800;
            white-space: nowrap;
        }

        .date {
            white-space: nowrap;
            color: #465349;
        }

        .payment {
            display: inline-block;
            padding: 6px 10px;
            border-radius: 7px;
            background: #F0F5F0;
            color: #355E3B;
            font-size: 11px;
            font-weight: 700;
        }

        .cause-name {
            color: #26352B;
            font-weight: 700;
            line-height: 1.35;
        }

        .ngo-name {
            color: #6B786E;
            font-size: 12px;
            margin-top: 4px;
            line-height: 1.35;
        }

        .purpose {
            max-width: 230px;
            color: #6B786E;
            line-height: 1.45;
        }

        .status {
            display: inline-flex;
            align-items: center;
            padding: 6px 11px;
            border-radius: 20px;
            background: #E7F1E9;
            color: #355E3B;
            font-size: 11px;
            font-weight: 700;
            white-space: nowrap;
        }

        .empty-state {
            padding: 60px 25px;
            text-align: center;
        }

        .empty-state h3 {
            color: #355E3B;
            font-size: 19px;
            margin-bottom: 8px;
        }

        .empty-state p {
            color: #6B786E;
            font-size: 14px;
        }

        .footer {
            width: 100%;
            color: #26352B;
            text-align: center;
            padding: 22px 15px;
            font-size: 13px;
        }

        @media (max-width: 900px) {

            .admin-header {
                padding-left: 85px;
            }

            .main-content {
                padding: 30px 25px 45px;
            }

            .summary-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 600px) {

            .admin-header {
                height: 88px;
                padding-left: 78px;
            }

            .admin-header-icon {
                width: 48px;
                height: 48px;
                font-size: 26px;
            }

            .admin-header-brand h2 {
                font-size: 23px;
            }

            .admin-header-brand span {
                font-size: 12px;
                margin-top: 5px;
            }

            .main-content {
                padding: 25px 15px 40px;
            }

            .page-heading h1 {
                font-size: 23px;
            }

            .table-header {
                align-items: flex-start;
                flex-direction: column;
            }
        }

    </style>

</head>

<body>


<!-- ADMIN SIDEBAR MENU BUTTON -->

<button class="menu-btn" onclick="toggleMenu()">&#9776;</button>

<div class="overlay"
     id="overlay"
     onclick="toggleMenu()">
</div>


<!-- ADMIN SIDEBAR -->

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


        <a href="<%= request.getContextPath() %>/admin-donation-history.jsp"
           class="active">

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


    <div class="logout-wrapper">

        <a href="<%= request.getContextPath() %>/login.jsp"
           class="logout">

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


<!-- ADMIN HEADER -->

<header class="admin-header">

    <div class="admin-header-brand">

        <div class="admin-header-icon">
            &#9829;
        </div>

        <div>

            <h2>Sahyog</h2>

            <span>Foundation</span>

        </div>

    </div>

</header>


<!-- MAIN CONTENT -->

<main class="main-content">


    <div class="page-heading">

        <h1>Donation History</h1>

        <p>
            View and monitor all donations received by
            Sahyog Foundation.
        </p>

    </div>


    <!-- SUMMARY CARDS -->

    <div class="summary-grid">


        <div class="summary-card">

            <div class="summary-label">
                Total Donations
            </div>

            <div class="summary-value">
                <%= totalDonations %>
            </div>

        </div>


        <div class="summary-card">

            <div class="summary-label">
                Total Amount Received
            </div>

            <div class="summary-value">
                Rs. <%= String.format("%.2f", totalAmount) %>
            </div>

        </div>

    </div>


    <!-- DONATION TABLE -->

    <div class="table-card">

        <div class="table-header">

            <h2>
                All Donation Records
            </h2>

            <span>
                Complete donation history
            </span>

        </div>


        <div class="table-wrapper">

            <table>

                <thead>

                    <tr>

                        <th>Donation ID</th>

                        <th>Donor</th>

                        <th>Amount</th>

                        <th>Date</th>

                        <th>Payment</th>

                        <th>NGO / Cause</th>

                        <th>Purpose</th>

                        <th>Status</th>

                    </tr>

                </thead>


                <tbody>

                <%
                boolean hasDonations = false;

                Connection donationCon = null;
                PreparedStatement donationPs = null;
                ResultSet donationRs = null;

                try {

                    donationCon = DBConnection.getConnection();

                    if (donationCon != null) {

                        String donationSql =
                            "SELECT d.id, " +
                            "d.donor_name, " +
                            "d.donor_email, " +
                            "d.amount, " +
                            "d.donation_date, " +
                            "d.payment_method, " +
                            "d.purpose, " +
                            "fr.ngo_name, " +
                            "fr.cause_name " +
                            "FROM donations d " +
                            "LEFT JOIN funding_requests fr " +
                            "ON d.request_id = fr.id " +
                            "ORDER BY d.id DESC";

                        donationPs =
                            donationCon.prepareStatement(donationSql);

                        donationRs =
                            donationPs.executeQuery();


                        while (donationRs.next()) {

                            hasDonations = true;

                            int donationId =
                                donationRs.getInt("id");

                            String donorName =
                                donationRs.getString("donor_name");

                            String donorEmail =
                                donationRs.getString("donor_email");

                            double amount =
                                donationRs.getDouble("amount");

                            String donationDate =
                                donationRs.getString("donation_date");

                            String paymentMethod =
                                donationRs.getString("payment_method");

                            String ngoName =
                                donationRs.getString("ngo_name");

                            String causeName =
                                donationRs.getString("cause_name");

                            String purpose =
                                donationRs.getString("purpose");


                            if (donorName == null ||
                                donorName.trim().isEmpty()) {

                                donorName = "Unknown Donor";
                            }

                            if (donorEmail == null ||
                                donorEmail.trim().isEmpty()) {

                                donorEmail = "-";
                            }

                            if (paymentMethod == null ||
                                paymentMethod.trim().isEmpty()) {

                                paymentMethod = "-";
                            }

                            if (ngoName == null ||
                                ngoName.trim().isEmpty()) {

                                ngoName = "Not Available";
                            }

                            if (causeName == null ||
                                causeName.trim().isEmpty()) {

                                causeName = "General Donation";
                            }

                            if (purpose == null ||
                                purpose.trim().isEmpty()) {

                                purpose = "No purpose provided";
                            }
                %>

                <tr>

                    <td>

                        <span class="donation-id">
                            #<%= donationId %>
                        </span>

                    </td>


                    <td>

                        <div class="donor-name">
                            <%= donorName %>
                        </div>

                        <div class="donor-email">
                            <%= donorEmail %>
                        </div>

                    </td>


                    <td>

                        <span class="amount">
                            Rs. <%= String.format("%.2f", amount) %>
                        </span>

                    </td>


                    <td>

                        <span class="date">
                            <%= donationDate == null ? "-" : donationDate %>
                        </span>

                    </td>


                    <td>

                        <span class="payment">
                            <%= paymentMethod %>
                        </span>

                    </td>


                    <td>

                        <div class="cause-name">
                            <%= causeName %>
                        </div>

                        <div class="ngo-name">
                            <%= ngoName %>
                        </div>

                    </td>


                    <td>

                        <div class="purpose">
                            <%= purpose %>
                        </div>

                    </td>


                    <td>

                        <span class="status">
                            Successful
                        </span>

                    </td>

                </tr>

                <%
                        }
                    }

                } catch (Exception e) {

                    e.printStackTrace();

                } finally {

                    try {
                        if (donationRs != null) {
                            donationRs.close();
                        }
                    } catch (Exception e) {
                    }

                    try {
                        if (donationPs != null) {
                            donationPs.close();
                        }
                    } catch (Exception e) {
                    }

                    try {
                        if (donationCon != null) {
                            donationCon.close();
                        }
                    } catch (Exception e) {
                    }
                }


                if (!hasDonations) {
                %>

                <tr>

                    <td colspan="8">

                        <div class="empty-state">

                            <h3>
                                No Donations Found
                            </h3>

                            <p>
                                No donation records are currently available.
                            </p>

                        </div>

                    </td>

                </tr>

                <%
                }
                %>

                </tbody>

            </table>

        </div>

    </div>

</main>


<!-- FOOTER -->

<footer class="footer">

    <p>
        &copy; 2026 Sahyog Foundation. All Rights Reserved.
        | Together, We Create Change.
    </p>

</footer>


<!-- SIDEBAR SCRIPT -->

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