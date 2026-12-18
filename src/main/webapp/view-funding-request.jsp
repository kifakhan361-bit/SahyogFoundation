<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
String id = request.getParameter("id");

String ngoName = "";
String registrationId = "";
String contactPerson = "";
String email = "";
String mobile = "";
String address = "";
String causeName = "";
String fundingCategory = "";
String requiredAmount = "";
String location = "";
String requestDate = "";
String startDate = "";
String endDate = "";
String beneficiaries = "";
String purpose = "";
String description = "";
String fundsUsage = "";
String expectedImpact = "";
String previousFunding = "";
String priority = "";
String additionalNotes = "";
String status = "";

if (id != null && !id.trim().isEmpty()) {

    String sql = "SELECT * FROM funding_requests WHERE id = ?";

    try {

        Connection con = DBConnection.getConnection();

        if (con != null) {

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, Integer.parseInt(id));

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                ngoName = rs.getString("ngo_name");
                registrationId = rs.getString("registration_id");
                contactPerson = rs.getString("contact_person");
                email = rs.getString("email");
                mobile = rs.getString("mobile");
                address = rs.getString("address");
                causeName = rs.getString("cause_name");
                fundingCategory = rs.getString("funding_category");
                requiredAmount = rs.getString("required_amount");
                location = rs.getString("location");
                requestDate = rs.getString("request_date");
                startDate = rs.getString("start_date");
                endDate = rs.getString("end_date");
                beneficiaries = rs.getString("beneficiaries");
                purpose = rs.getString("purpose");
                description = rs.getString("description");
                fundsUsage = rs.getString("funds_usage");
                expectedImpact = rs.getString("expected_impact");
                previousFunding = rs.getString("previous_funding");
                priority = rs.getString("priority");
                additionalNotes = rs.getString("additional_notes");
                status = rs.getString("status");
            }

            rs.close();
            ps.close();
            con.close();
        }

    } catch (Exception e) {
        e.printStackTrace();
    }
}

String statusClass = "pending";

if ("APPROVED".equalsIgnoreCase(status)) {
    statusClass = "approved";
} else if ("REJECTED".equalsIgnoreCase(status)) {
    statusClass = "rejected";
}

String displayStatus =
        (status == null || status.trim().isEmpty())
        ? "PENDING"
        : status;
%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>View Funding Request - Sahyog Foundation</title>

<style>

/* =========================================================
   RESET
========================================================= */

* {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
}

/* =========================================================
   BODY
========================================================= */

body {
    font-family: "Segoe UI", Arial, sans-serif;

    background:
        linear-gradient(
            120deg,
            #F4F8F3 0%,
            #FAF6EC 100%
        );

    color: #26352B;
    min-height: 100vh;
}

/* =========================================================
   NAVBAR
========================================================= */

.navbar {
    width: 100%;
    min-height: 82px;

    background: rgba(255, 255, 255, 0.78);

    border-bottom: 1px solid #DCE6DA;

    display: flex;
    align-items: center;
    justify-content: space-between;

    padding: 0 7%;

    box-shadow:
        0 3px 14px
        rgba(53, 94, 59, 0.07);

    backdrop-filter: blur(10px);
}

/* =========================================================
   BRAND
========================================================= */

.logo {
    display: flex;
    align-items: center;
    gap: 12px;
}

.logo-icon {
    width: 48px;
    height: 48px;

    border-radius: 50%;

    background: #E8F2EA;

    display: flex;
    align-items: center;
    justify-content: center;

    color: #355E3B;

    font-size: 28px;
    font-weight: bold;
    line-height: 1;
}

.logo-text h2 {
    color: #355E3B;
    font-size: 23px;
    line-height: 1;
    font-weight: 700;
}

.logo-text span {
    display: block;

    font-size: 13px;

    color: #5F8D6E;

    font-weight: 600;

    margin-top: 4px;
}

/* =========================================================
   NAVIGATION
========================================================= */

.nav-links {
    display: flex;
    align-items: center;
    gap: 30px;
}

.nav-links a {
    text-decoration: none;

    color: #26352B;

    font-size: 15px;
    font-weight: 600;

    transition: 0.3s;
}

.nav-links a:hover {
    color: #5F8D6E;
}

/* =========================================================
   MAIN CONTAINER
========================================================= */

.container {
    width: 88%;
    max-width: 1250px;

    margin: 38px auto 60px;
}

/* =========================================================
   PAGE HEADER
========================================================= */

.welcome {
    position: relative;
    overflow: hidden;

    background:
        linear-gradient(
            135deg,
            #355E3B,
            #4F7D5A,
            #5F8D6E
        );

    border-radius: 20px;

    padding: 32px 36px;

    margin-bottom: 28px;

    box-shadow:
        0 12px 28px
        rgba(53, 94, 59, 0.16);
}

.welcome::before {
    content: "";

    position: absolute;

    left: 0;
    top: 20px;
    bottom: 20px;

    width: 6px;

    background: #DDEBD7;

    border-radius: 0 5px 5px 0;
}

.welcome::after {
    content: "";

    position: absolute;

    width: 190px;
    height: 190px;

    border: 1px solid rgba(255,255,255,0.15);

    border-radius: 50%;

    right: -55px;
    top: -75px;
}

.welcome-content {
    position: relative;
    z-index: 2;
}

.welcome h1 {
    color: #FFFFFF;

    font-size: 34px;

    font-weight: 800;

    margin-bottom: 9px;
}

.welcome p {
    color: #EAF2EA;

    font-size: 15px;

    line-height: 1.6;
}

/* =========================================================
   CARD
========================================================= */

.card {
    background: #FFFFFF;

    border: 1.5px solid #222222;

    border-radius: 18px;

    padding: 28px;

    margin-bottom: 22px;

    box-shadow:
        0 8px 22px
        rgba(53, 94, 59, 0.07);
}

/* =========================================================
   SECTION HEADER
========================================================= */

.section-heading {
    position: relative;

    padding: 2px 0 15px 16px;

    margin-bottom: 20px;

    border-bottom: 2px solid #355E3B;
}

.section-heading::before {
    content: "";

    position: absolute;

    left: 0;
    top: 1px;
    bottom: 15px;

    width: 4px;

    background: #355E3B;

    border-radius: 4px;
}

.section-heading h2 {
    color: #243D2A;

    font-size: 22px;

    font-weight: 800;

    margin-bottom: 5px;
}

.section-heading p {
    color: #5B6A5F;

    font-size: 13px;

    font-weight: 500;

    line-height: 1.5;
}

/* =========================================================
   REQUEST OVERVIEW
========================================================= */

.request-overview {
    display: grid;

    grid-template-columns: 1fr 1fr;

    gap: 16px 20px;
}

.overview-item {
    background: #F8FBF7;

    border: 1px solid #C9D4C8;

    border-radius: 12px;

    padding: 17px 18px;

    min-height: 78px;

    transition: 0.2s;
}

.overview-item:hover {
    background: #F4F9F3;

    border-color: #9EB5A0;
}

.overview-label {
    font-size: 11px;

    font-weight: 700;

    color: #5D7062;

    text-transform: uppercase;

    letter-spacing: 0.6px;

    margin-bottom: 8px;
}

.overview-value {
    font-size: 15px;

    font-weight: 600;

    color: #26352B;

    line-height: 1.5;
}

.request-id {
    color: #355E3B;

    font-size: 17px;

    font-weight: 800;

    letter-spacing: 0.3px;
}

.overview-amount {
    color: #355E3B;

    font-size: 18px;

    font-weight: 800;
}

/* =========================================================
   STATUS
========================================================= */

.status {
    display: inline-flex;

    align-items: center;
    justify-content: center;

    min-width: 105px;

    padding: 7px 15px;

    border-radius: 20px;

    font-size: 12px;

    font-weight: 700;

    text-transform: uppercase;

    letter-spacing: 0.4px;
}

.pending {
    background: #FFF4D6;
    color: #8B6813;
}

.approved {
    background: #E3F2E5;
    color: #347044;
}

.rejected {
    background: #F9E4E4;
    color: #A04444;
}

/* =========================================================
   GRID
========================================================= */

.grid {
    display: grid;

    grid-template-columns:
        repeat(2, 1fr);

    gap: 18px 24px;
}

/* =========================================================
   FIELD
========================================================= */

.field {
    border: 1px solid #C9D4C8;

    border-radius: 10px;

    padding: 14px 16px;

    background: #FAFCF9;

    transition: 0.2s;
}

.field:hover {
    border-color: #9EB5A0;

    background: #F7FAF6;
}

.field.full {
    grid-column: 1 / -1;
}

/* =========================================================
   LABEL
========================================================= */

.label {
    font-size: 11px;

    font-weight: 700;

    color: #5D7062;

    text-transform: uppercase;

    letter-spacing: 0.6px;

    margin-bottom: 7px;
}

/* =========================================================
   VALUE
========================================================= */

.value {
    font-size: 14px;

    color: #26352B;

    line-height: 1.6;

    min-height: 20px;

    white-space: pre-wrap;

    font-weight: 500;
}

/* =========================================================
   AMOUNT
========================================================= */

.amount {
    color: #355E3B;

    font-weight: 800;

    font-size: 18px;
}

/* =========================================================
   BACK BUTTON
========================================================= */

.back-btn {
    display: inline-flex;

    align-items: center;
    justify-content: center;

    padding: 12px 20px;

    border-radius: 10px;

    background: #5F8D6E;

    color: #FFFFFF;

    text-decoration: none;

    font-size: 13px;

    font-weight: 700;

    box-shadow:
        0 5px 14px
        rgba(53, 94, 59, 0.16);

    transition: 0.2s;
}

.back-btn:hover {
    background: #355E3B;

    transform: translateY(-1px);
}

/* =========================================================
   FOOTER
========================================================= */

.footer {
    width: 88%;
    max-width: 1250px;

    margin: 0 auto 25px;

    background: #355E3B;

    color: #DCE9DD;

    border-radius: 15px;

    padding: 20px;

    text-align: center;

    font-size: 12px;

    box-shadow:
        0 8px 22px
        rgba(53, 94, 59, 0.10);
}

/* =========================================================
   RESPONSIVE
========================================================= */

@media (max-width: 750px) {

    .navbar {
        padding: 14px 5%;
    }

    .nav-links {
        gap: 14px;
    }

    .nav-links a {
        font-size: 12px;
    }

    .container {
        width: 92%;

        margin-top: 25px;
    }

    .request-overview {
        grid-template-columns: 1fr;
    }

    .grid {
        grid-template-columns: 1fr;
    }

    .field.full {
        grid-column: auto;
    }

    .welcome {
        padding: 27px;
    }

    .welcome h1 {
        font-size: 27px;
    }

    .card {
        padding: 22px;
    }

    .section-heading h2 {
        font-size: 20px;
    }

    .footer {
        width: 92%;
    }
}

@media (max-width: 520px) {

    .logo-icon {
        width: 42px;
        height: 42px;

        font-size: 25px;
    }

    .logo-text h2 {
        font-size: 19px;
    }

    .logo-text span {
        font-size: 11px;
    }

    .nav-links {
        gap: 9px;
    }

    .nav-links a {
        font-size: 11px;
    }

    .welcome h1 {
        font-size: 24px;
    }

    .welcome p {
        font-size: 13px;
    }
}

</style>

</head>

<body>

<!-- =========================================================
     NAVBAR
========================================================= -->

<nav class="navbar">

    <div class="logo">

        <div class="logo-icon">
            &#9829;
        </div>

        <div class="logo-text">

            <h2>
                Sahyog
            </h2>

            <span>
                Foundation
            </span>

        </div>

    </div>

    <div class="nav-links">

        <a href="index.jsp">
            Home
        </a>

        <a href="admin-dashboard.jsp">
            Dashboard
        </a>

        <a href="login.jsp">
            Logout
        </a>

    </div>

</nav>


<!-- =========================================================
     MAIN
========================================================= -->

<main class="container">


    <!-- PAGE HEADER -->

    <section class="welcome">

        <div class="welcome-content">

            <h1>
                Funding Request Details
            </h1>

            <p>
                Complete information submitted by the NGO or requester.
            </p>

        </div>

    </section>


    <!-- =====================================================
         REQUEST OVERVIEW
    ====================================================== -->

    <div class="card">

        <div class="section-heading">

            <h2>
                Request Overview
            </h2>

            <p>
                Review the basic details and current status of this funding request.
            </p>

        </div>


        <div class="request-overview">

            <div class="overview-item">

                <div class="overview-label">
                    Request ID
                </div>

                <div class="overview-value request-id">
                    #REQ-<%= id %>
                </div>

            </div>


            <div class="overview-item">

                <div class="overview-label">
                    Request Status
                </div>

                <div class="overview-value">

                    <span class="status <%= statusClass %>">
                        <%= displayStatus %>
                    </span>

                </div>

            </div>


            <div class="overview-item">

                <div class="overview-label">
                    Cause / Project
                </div>

                <div class="overview-value">
                    <%= causeName %>
                </div>

            </div>


            <div class="overview-item">

                <div class="overview-label">
                    Funding Category
                </div>

                <div class="overview-value">
                    <%= fundingCategory %>
                </div>

            </div>


            <div class="overview-item">

                <div class="overview-label">
                    Required Amount
                </div>

                <div class="overview-value overview-amount">
                    Rs. <%= requiredAmount %>
                </div>

            </div>


            <div class="overview-item">

                <div class="overview-label">
                    Request Date
                </div>

                <div class="overview-value">
                    <%= requestDate %>
                </div>

            </div>

        </div>

    </div>


    <!-- =====================================================
         ORGANIZATION INFORMATION
    ====================================================== -->

    <div class="card">

        <div class="section-heading">

            <h2>
                Organization Information
            </h2>

            <p>
                Contact and registration information submitted by the NGO.
            </p>

        </div>


        <div class="grid">

            <div class="field">

                <div class="label">
                    NGO Name
                </div>

                <div class="value">
                    <%= ngoName %>
                </div>

            </div>


            <div class="field">

                <div class="label">
                    Registration ID
                </div>

                <div class="value">
                    <%= registrationId %>
                </div>

            </div>


            <div class="field">

                <div class="label">
                    Contact Person
                </div>

                <div class="value">
                    <%= contactPerson %>
                </div>

            </div>


            <div class="field">

                <div class="label">
                    Email Address
                </div>

                <div class="value">
                    <%= email %>
                </div>

            </div>


            <div class="field">

                <div class="label">
                    Mobile Number
                </div>

                <div class="value">
                    <%= mobile %>
                </div>

            </div>


            <div class="field">

                <div class="label">
                    Location
                </div>

                <div class="value">
                    <%= location %>
                </div>

            </div>


            <div class="field full">

                <div class="label">
                    Complete Address
                </div>

                <div class="value">
                    <%= address %>
                </div>

            </div>

        </div>

    </div>


    <!-- =====================================================
         PROJECT DETAILS
    ====================================================== -->

    <div class="card">

        <div class="section-heading">

            <h2>
                Project Details
            </h2>

            <p>
                Detailed information about the proposed cause, funding usage and expected impact.
            </p>

        </div>


        <div class="grid">

            <div class="field">

                <div class="label">
                    Beneficiaries
                </div>

                <div class="value">
                    <%= beneficiaries %>
                </div>

            </div>


            <div class="field">

                <div class="label">
                    Priority
                </div>

                <div class="value">
                    <%= priority %>
                </div>

            </div>


            <div class="field">

                <div class="label">
                    Expected Start Date
                </div>

                <div class="value">
                    <%= startDate %>
                </div>

            </div>


            <div class="field">

                <div class="label">
                    Expected End Date
                </div>

                <div class="value">
                    <%= endDate %>
                </div>

            </div>


            <div class="field full">

                <div class="label">
                    Purpose of Funding
                </div>

                <div class="value">
                    <%= purpose %>
                </div>

            </div>


            <div class="field full">

                <div class="label">
                    Detailed Project Description
                </div>

                <div class="value">
                    <%= description %>
                </div>

            </div>


            <div class="field full">

                <div class="label">
                    How Funds Will Be Used
                </div>

                <div class="value">
                    <%= fundsUsage %>
                </div>

            </div>


            <div class="field full">

                <div class="label">
                    Expected Impact / Outcomes
                </div>

                <div class="value">
                    <%= expectedImpact %>
                </div>

            </div>

        </div>

    </div>


    <!-- =====================================================
         ADDITIONAL INFORMATION
    ====================================================== -->

    <div class="card">

        <div class="section-heading">

            <h2>
                Additional Information
            </h2>

            <p>
                Previous funding information and any additional notes submitted with the request.
            </p>

        </div>


        <div class="grid">

            <div class="field full">

                <div class="label">
                    Previous Funding Received
                </div>

                <div class="value">
                    <%= previousFunding %>
                </div>

            </div>


            <div class="field full">

                <div class="label">
                    Additional Notes
                </div>

                <div class="value">
                    <%= additionalNotes %>
                </div>

            </div>

        </div>

    </div>


    <!-- BACK BUTTON -->

    <a class="back-btn"
       href="admin-cause-requests.jsp">

        Back to Cause Requests

    </a>


</main>


</body>

</html>