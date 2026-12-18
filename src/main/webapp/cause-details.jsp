<%@ page language="java"
    contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.sahyogcontroller.DBConnection" %>

<%
    String causeId = request.getParameter("cause");

    if (causeId == null || causeId.trim().isEmpty()) {
        causeId = "education";
    }

    String category = "";
    String title = "";
    String ngo = "";
    String description = "";
    String location = "";
    String beneficiaries = "";
    String requiredAmount = "";
    String raisedAmount = "";
    String remainingAmount = "";
    String requestDate = "";
    String verifiedDate = "";
    String updatedDate = "";

    int progress = 0;

    /* ----------------------------------------------------
       CAUSE DATA
       ---------------------------------------------------- */

    if ("education".equalsIgnoreCase(causeId)) {

        category = "Education";
        title = "Education Support for Underprivileged Children";
        ngo = "Sahyog Education Foundation";
        description = "Supporting children with educational resources, learning materials and better opportunities for their future.";
        location = "Delhi, India";
        beneficiaries = "250+ Children";
        requiredAmount = "₹5,00,000";
        raisedAmount = "₹3,75,000";
        remainingAmount = "₹1,25,000";
        progress = 75;
        requestDate = "10 August 2026";
        verifiedDate = "12 August 2026";
        updatedDate = "28 August 2026";

    } else if ("healthcare".equalsIgnoreCase(causeId)) {

        category = "Healthcare";
        title = "Healthcare Support for Low-Income Families";
        ngo = "Sahyog Health Initiative";
        description = "Providing essential healthcare support and medical assistance to families who need it most.";
        location = "Mumbai, Maharashtra";
        beneficiaries = "180+ Families";
        requiredAmount = "₹6,00,000";
        raisedAmount = "₹4,20,000";
        remainingAmount = "₹1,80,000";
        progress = 70;
        requestDate = "08 August 2026";
        verifiedDate = "11 August 2026";
        updatedDate = "27 August 2026";

    } else if ("community".equalsIgnoreCase(causeId)) {

        category = "Community";
        title = "Community Development Initiative";
        ngo = "Sahyog Community Foundation";
        description = "Helping local communities improve access to essential facilities and support services.";
        location = "Pune, Maharashtra";
        beneficiaries = "320+ People";
        requiredAmount = "₹4,50,000";
        raisedAmount = "₹2,85,000";
        remainingAmount = "₹1,65,000";
        progress = 63;
        requestDate = "06 August 2026";
        verifiedDate = "09 August 2026";
        updatedDate = "26 August 2026";

    } else if ("food".equalsIgnoreCase(causeId)) {

        category = "Food & Nutrition";
        title = "Food Support for Families";
        ngo = "Sahyog Food Relief Foundation";
        description = "Providing nutritious food support to families and individuals facing financial difficulties.";
        location = "Jaipur, Rajasthan";
        beneficiaries = "400+ Families";
        requiredAmount = "₹3,50,000";
        raisedAmount = "₹2,45,000";
        remainingAmount = "₹1,05,000";
        progress = 70;
        requestDate = "05 August 2026";
        verifiedDate = "08 August 2026";
        updatedDate = "29 August 2026";

    } else if ("digital".equalsIgnoreCase(causeId)) {

        category = "Digital Support";
        title = "Digital Learning Access for Students";
        ngo = "Sahyog Digital Education Trust";
        description = "Helping students gain access to digital learning resources and educational technology.";
        location = "Bengaluru, Karnataka";
        beneficiaries = "150+ Students";
        requiredAmount = "₹4,00,000";
        raisedAmount = "₹2,80,000";
        remainingAmount = "₹1,20,000";
        progress = 70;
        requestDate = "03 August 2026";
        verifiedDate = "07 August 2026";
        updatedDate = "25 August 2026";

    } else if ("women".equalsIgnoreCase(causeId)) {

        category = "Women Empowerment";
        title = "Women Skill Development Program";
        ngo = "Sahyog Women Development Trust";
        description = "Supporting women through skill development, training and opportunities for financial independence.";
        location = "Lucknow, Uttar Pradesh";
        beneficiaries = "120+ Women";
        requiredAmount = "₹4,75,000";
        raisedAmount = "₹3,10,000";
        remainingAmount = "₹1,65,000";
        progress = 65;
        requestDate = "02 August 2026";
        verifiedDate = "06 August 2026";
        updatedDate = "24 August 2026";

    } else if ("child-nutrition".equalsIgnoreCase(causeId)) {

        category = "Child Nutrition";
        title = "Nutrition Support for Children";
        ngo = "Sahyog Child Care Foundation";
        description = "Improving nutrition and food access for children from economically weaker families.";
        location = "Kolkata, West Bengal";
        beneficiaries = "280+ Children";
        requiredAmount = "₹5,25,000";
        raisedAmount = "₹3,60,000";
        remainingAmount = "₹1,65,000";
        progress = 69;
        requestDate = "01 August 2026";
        verifiedDate = "05 August 2026";
        updatedDate = "23 August 2026";

    } else if ("clean-water".equalsIgnoreCase(causeId)) {

        category = "Clean Water";
        title = "Clean Drinking Water Initiative";
        ngo = "Sahyog Water Relief Trust";
        description = "Working to improve access to clean and safe drinking water for communities in need.";
        location = "Nagpur, Maharashtra";
        beneficiaries = "500+ People";
        requiredAmount = "₹7,00,000";
        raisedAmount = "₹4,90,000";
        remainingAmount = "₹2,10,000";
        progress = 70;
        requestDate = "30 July 2026";
        verifiedDate = "04 August 2026";
        updatedDate = "22 August 2026";

    } else if ("scholarship".equalsIgnoreCase(causeId)) {

        category = "Education";
        title = "Scholarship Support for Students";
        ngo = "Sahyog Student Welfare Foundation";
        description = "Supporting deserving students with financial assistance for their education.";
        location = "Ahmedabad, Gujarat";
        beneficiaries = "100+ Students";
        requiredAmount = "₹3,00,000";
        raisedAmount = "₹2,10,000";
        remainingAmount = "₹90,000";
        progress = 70;
        requestDate = "28 July 2026";
        verifiedDate = "02 August 2026";
        updatedDate = "21 August 2026";

    } else if ("medical-care".equalsIgnoreCase(causeId)) {

        category = "Healthcare";
        title = "Essential Medical Care Support";
        ngo = "Sahyog Medical Assistance Trust";
        description = "Helping individuals and families meet essential medical expenses and healthcare needs.";
        location = "Chennai, Tamil Nadu";
        beneficiaries = "140+ Patients";
        requiredAmount = "₹5,50,000";
        raisedAmount = "₹3,85,000";
        remainingAmount = "₹1,65,000";
        progress = 70;
        requestDate = "27 July 2026";
        verifiedDate = "01 August 2026";
        updatedDate = "20 August 2026";

    } else if ("family-food".equalsIgnoreCase(causeId)) {

        category = "Food & Nutrition";
        title = "Family Food Assistance Program";
        ngo = "Sahyog Family Support Foundation";
        description = "Providing regular food assistance to families facing financial hardship.";
        location = "Hyderabad, Telangana";
        beneficiaries = "350+ Families";
        requiredAmount = "₹4,25,000";
        raisedAmount = "₹2,95,000";
        remainingAmount = "₹1,30,000";
        progress = 69;
        requestDate = "25 July 2026";
        verifiedDate = "30 July 2026";
        updatedDate = "19 August 2026";

    } else if ("rural-development".equalsIgnoreCase(causeId)) {

        category = "Rural Development";
        title = "Rural Community Development";
        ngo = "Sahyog Rural Development Trust";
        description = "Supporting rural communities through essential development and community improvement initiatives.";
        location = "Bhopal, Madhya Pradesh";
        beneficiaries = "450+ People";
        requiredAmount = "₹6,50,000";
        raisedAmount = "₹4,15,000";
        remainingAmount = "₹2,35,000";
        progress = 64;
        requestDate = "23 July 2026";
        verifiedDate = "29 July 2026";
        updatedDate = "18 August 2026";

    } else {

        category = "Education";
        title = "Education Support for Underprivileged Children";
        ngo = "Sahyog Education Foundation";
        description = "Supporting children with educational resources and better opportunities.";
        location = "Delhi, India";
        beneficiaries = "250+ Children";
        requiredAmount = "₹5,00,000";
        raisedAmount = "₹3,75,000";
        remainingAmount = "₹1,25,000";
        progress = 75;
        requestDate = "10 August 2026";
        verifiedDate = "12 August 2026";
        updatedDate = "28 August 2026";
    }


    /* ----------------------------------------------------
       REAL DONATION STATISTICS
       ---------------------------------------------------- */

    int actualDonationCount = 0;
    double actualDonationTotal = 0.0;
    double averageDonation = 0.0;
    String lastDonationDate = "No donations yet";

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {

        con = DBConnection.getConnection();

        if (con != null) {

            String donationSql =
                "SELECT COUNT(*) AS donation_count, " +
                "COALESCE(SUM(amount), 0) AS donation_total, " +
                "COALESCE(AVG(amount), 0) AS donation_average, " +
                "MAX(donation_date) AS last_date " +
                "FROM donations WHERE purpose = ?";

            ps = con.prepareStatement(donationSql);
            ps.setString(1, title);

            rs = ps.executeQuery();

            if (rs.next()) {

                actualDonationCount =
                    rs.getInt("donation_count");

                actualDonationTotal =
                    rs.getDouble("donation_total");

                averageDonation =
                    rs.getDouble("donation_average");

                if (rs.getDate("last_date") != null) {

                    lastDonationDate =
                        rs.getDate("last_date").toString();
                }
            }

        }

    } catch (Exception e) {

        e.printStackTrace();

    } finally {

        try {
            if (rs != null) rs.close();
        } catch (Exception ignored) {}

        try {
            if (ps != null) ps.close();
        } catch (Exception ignored) {}

        try {
            if (con != null) con.close();
        } catch (Exception ignored) {}
    }


    /* ----------------------------------------------------
       PUBLIC SUPPORTER COUNT
       Counts donation records only.
       Donor identity is NOT exposed.
       ---------------------------------------------------- */

    int supporterCount = 0;

    Connection supporterCon = null;
    PreparedStatement supporterPs = null;
    ResultSet supporterRs = null;

    try {

        supporterCon = DBConnection.getConnection();

        if (supporterCon != null) {

            String supporterSql =
                "SELECT COUNT(*) AS supporter_count " +
                "FROM donations WHERE purpose = ?";

            supporterPs =
                supporterCon.prepareStatement(supporterSql);

            supporterPs.setString(1, title);

            supporterRs =
                supporterPs.executeQuery();

            if (supporterRs.next()) {

                supporterCount =
                    supporterRs.getInt("supporter_count");
            }
        }

    } catch (Exception e) {

        e.printStackTrace();

    } finally {

        try {
            if (supporterRs != null) supporterRs.close();
        } catch (Exception ignored) {}

        try {
            if (supporterPs != null) supporterPs.close();
        } catch (Exception ignored) {}

        try {
            if (supporterCon != null) supporterCon.close();
        } catch (Exception ignored) {}
    }
%>


<!DOCTYPE html>

<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title><%= title %> | Sahyog Foundation</title>


<style>

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {

    font-family: Arial, Helvetica, sans-serif;

    background:
        linear-gradient(135deg, #f4f8f3, #faf6ec);

    color: #26352b;

    min-height: 100vh;
}


/* =========================
   NAVBAR
   ========================= */

.navbar {

    height: 72px;

    background: rgba(255,255,255,0.97);

    border-bottom: 1px solid #dce7dd;

    display: flex;

    align-items: center;

    justify-content: space-between;

    padding: 0 7%;

    position: sticky;

    top: 0;

    z-index: 100;
}

.logo {

    display: flex;

    align-items: center;

    gap: 12px;
}

.brand-icon {

    width: 48px;

    height: 48px;

    border-radius: 50%;

    background: #e7f1e9;

    display: flex;

    align-items: center;

    justify-content: center;

    color: #355e3b;

    font-size: 24px;

    line-height: 1;

    border: 1px solid #d5e5d8;
}

.logo-text {

    display: flex;

    flex-direction: column;

    line-height: 1.05;
}

.logo-title {

    font-size: 23px;

    font-weight: 700;

    color: #355e3b;
}

.logo-subtitle {

    margin-top: 4px;

    font-size: 14px;

    font-weight: 700;

    color: #6f9278;
}

.nav-links {

    display: flex;

    gap: 30px;
}

.nav-links a {

    text-decoration: none;

    color: #405247;

    font-size: 15px;

    font-weight: 600;

    transition: 0.2s ease;
}

.nav-links a:hover {

    color: #5f8d6e;
}


/* =========================
   MAIN CONTAINER
   ========================= */

.container {

    width: 86%;

    max-width: 1180px;

    margin: 42px auto 70px;
}


/* =========================
   VERIFIED BADGE
   ========================= */

.verified-badge {

    display: inline-flex;

    align-items: center;

    gap: 7px;

    background: #e6f3e8;

    color: #347044;

    border: 1px solid #c7e2cc;

    padding: 8px 15px;

    border-radius: 30px;

    font-size: 13px;

    font-weight: 700;

    margin-bottom: 18px;
}


/* =========================
   HERO
   ========================= */

.hero {

    background: rgba(255,255,255,0.92);

    border: 1px solid #dce7dd;

    border-radius: 22px;

    padding: 38px;

    box-shadow:
        0 10px 30px rgba(53,94,59,0.08);

    margin-bottom: 25px;
}

.category {

    color: #668a70;

    font-size: 14px;

    font-weight: 700;

    margin-bottom: 9px;
}

.hero h1 {

    font-size: 34px;

    line-height: 1.2;

    color: #263f2d;

    margin-bottom: 13px;
}

.ngo-name {

    font-size: 15px;

    color: #607167;

    margin-bottom: 20px;
}

.description {

    font-size: 16px;

    line-height: 1.75;

    color: #536258;

    max-width: 900px;
}


/* =========================
   REQUEST ID
   ========================= */

.request-meta {

    display: flex;

    align-items: center;

    gap: 10px;

    margin-top: 22px;

    padding-top: 18px;

    border-top: 1px solid #e6ece7;

    font-size: 13px;
}

.request-meta-label {

    color: #7b877f;
}

.request-meta-value {

    color: #355e3b;

    font-weight: 700;

    letter-spacing: 0.3px;
}


/* =========================
   BASIC INFO
   ========================= */

.info-grid {

    display: grid;

    grid-template-columns: repeat(2, 1fr);

    gap: 18px;

    margin-bottom: 25px;
}

.info-box {

    background: rgba(255,255,255,0.94);

    border: 1px solid #dce7dd;

    border-radius: 17px;

    padding: 23px;

    box-shadow:
        0 6px 20px rgba(53,94,59,0.06);
}

.info-label {

    color: #78857c;

    font-size: 13px;

    margin-bottom: 8px;
}

.info-value {

    font-size: 18px;

    color: #355e3b;

    font-weight: 700;
}


/* =========================
   SECTION
   ========================= */

.section {

    background: rgba(255,255,255,0.94);

    border: 1px solid #dce7dd;

    border-radius: 20px;

    padding: 30px;

    margin-bottom: 25px;

    box-shadow:
        0 7px 24px rgba(53,94,59,0.06);
}

.section-title {

    font-size: 22px;

    color: #304c38;

    margin-bottom: 23px;
}

.section-description {

    color: #77837a;

    font-size: 14px;

    margin-top: -14px;

    margin-bottom: 23px;
}


/* =========================
   NGO INFORMATION
   ========================= */

.ngo-grid {

    display: grid;

    grid-template-columns: repeat(2, 1fr);

    gap: 16px;
}

.ngo-card {

    background: #f7faf6;

    border: 1px solid #e0e9e1;

    border-radius: 14px;

    padding: 19px;
}

.ngo-card-label {

    font-size: 12px;

    color: #7b877f;

    margin-bottom: 7px;
}

.ngo-card-value {

    font-size: 15px;

    font-weight: 700;

    color: #355e3b;
}

.status-small {

    display: inline-flex;

    align-items: center;

    gap: 6px;

    color: #347044;
}


/* =========================
   FUNDING
   ========================= */

.funding-layout {

    display: grid;

    grid-template-columns: 1fr 260px;

    gap: 35px;

    align-items: center;
}

.fund-cards {

    display: grid;

    grid-template-columns: repeat(3, 1fr);

    gap: 15px;

    margin-bottom: 28px;
}

.fund-card {

    background: #f7faf6;

    border: 1px solid #e0e9e1;

    border-radius: 15px;

    padding: 21px;
}

.fund-card .label {

    color: #7a877d;

    font-size: 13px;

    margin-bottom: 8px;
}

.fund-card .amount {

    color: #355e3b;

    font-size: 23px;

    font-weight: 700;
}


/* =========================
   PROGRESS BAR
   ========================= */

.progress-header {

    display: flex;

    justify-content: space-between;

    margin-bottom: 9px;

    font-size: 14px;

    font-weight: 700;

    color: #506057;
}

.progress-bar {

    height: 13px;

    width: 100%;

    background: #e7eee8;

    border-radius: 20px;

    overflow: hidden;
}

.progress-fill {

    height: 100%;

    width: <%= progress %>%;

    background:
        linear-gradient(90deg, #5f8d6e, #82a88b);

    border-radius: 20px;
}


/* =========================
   CIRCULAR CHART
   ========================= */

.chart-area {

    display: flex;

    align-items: center;

    justify-content: center;

    min-height: 240px;
}

.progress-chart {

    position: relative;

    width: 205px;

    height: 205px;
}

.progress-chart svg {

    width: 205px;

    height: 205px;

    transform: rotate(-90deg);
}

.progress-chart circle {

    fill: none;

    stroke-width: 14;
}

.chart-background {

    stroke: #e7eee8;
}

.chart-progress {

    stroke: #5f8d6e;

    stroke-linecap: round;

    stroke-dasharray: 502.65;

    stroke-dashoffset:
        <%= 502.65 - ((502.65 * progress) / 100.0) %>;
}

.chart-center {

    position: absolute;

    inset: 0;

    display: flex;

    flex-direction: column;

    align-items: center;

    justify-content: center;

    text-align: center;
}

.chart-percentage {

    font-size: 34px;

    font-weight: 700;

    color: #355e3b;
}

.chart-label {

    font-size: 12px;

    color: #7a877d;

    margin-top: 4px;
}


/* =========================
   FUNDING STATUS
   ========================= */

.funding-status {

    display: flex;

    align-items: center;

    justify-content: space-between;

    margin-top: 22px;

    padding: 15px 18px;

    border-radius: 12px;

    background: #f0f7f1;

    border: 1px solid #d7e8d9;
}

.status-label {

    color: #66756b;

    font-size: 13px;
}

.status-value {

    color: #347044;

    font-weight: 700;

    font-size: 14px;
}


/* =========================
   DONATION STATISTICS
   ========================= */

.stats-grid {

    display: grid;

    grid-template-columns: repeat(4, 1fr);

    gap: 16px;
}

.stat-card {

    background: #f7faf6;

    border: 1px solid #e0e9e1;

    border-radius: 15px;

    padding: 20px;

    min-height: 112px;
}

.stat-label {

    color: #7a877d;

    font-size: 12px;

    margin-bottom: 9px;
}

.stat-value {

    color: #355e3b;

    font-size: 23px;

    font-weight: 700;

    line-height: 1.25;
}

.stat-note {

    color: #89938c;

    font-size: 11px;

    margin-top: 6px;
}


/* =========================
   RECENT DONATIONS
   ========================= */

.donation-table-wrapper {

    overflow-x: auto;

    border: 1px solid #e0e9e1;

    border-radius: 14px;
}

.donation-table {

    width: 100%;

    border-collapse: collapse;

    min-width: 520px;
}

.donation-table th {

    text-align: left;

    background: #f4f8f3;

    color: #66756b;

    font-size: 12px;

    font-weight: 700;

    padding: 14px 17px;

    border-bottom: 1px solid #dfe8e1;
}

.donation-table td {

    padding: 15px 17px;

    font-size: 13px;

    color: #536258;

    border-bottom: 1px solid #edf1ed;
}

.donation-table tr:last-child td {

    border-bottom: none;
}

.donation-name {

    color: #66756b;

    font-weight: 700;
}

.donation-amount {

    color: #355e3b;

    font-weight: 700;
}

.payment-badge {

    display: inline-flex;

    padding: 5px 9px;

    border-radius: 20px;

    background: #eef6ef;

    color: #4f765a;

    font-size: 11px;

    font-weight: 700;
}

.no-donations {

    padding: 35px 20px;

    text-align: center;

    color: #7a877d;

    font-size: 14px;
}


/* =========================
   PRIVACY NOTE
   ========================= */

.privacy-note {

    margin-top: 15px;

    padding: 13px 16px;

    background: #faf6ec;

    border: 1px solid #ece3d0;

    border-radius: 11px;

    color: #7a7467;

    font-size: 12px;

    line-height: 1.5;
}


/* =========================
   SUPPORTERS
   ========================= */

.supporter-box {

    display: flex;

    align-items: center;

    justify-content: space-between;

    background:
        linear-gradient(135deg, #eef6ef, #faf6ec);

    border: 1px solid #dce8dd;

    border-radius: 16px;

    padding: 22px 25px;
}

.supporter-left {

    display: flex;

    align-items: center;

    gap: 15px;
}

.supporter-icon {

    width: 48px;

    height: 48px;

    border-radius: 50%;

    background: #dcecdf;

    display: flex;

    align-items: center;

    justify-content: center;

    font-size: 21px;
}

.supporter-title {

    font-weight: 700;

    color: #355e3b;

    margin-bottom: 4px;
}

.supporter-subtitle {

    font-size: 13px;

    color: #77837a;
}

.supporter-number {

    font-size: 27px;

    font-weight: 700;

    color: #355e3b;
}


/* =========================
   TIMELINE
   ========================= */

.timeline {

    position: relative;

    margin-top: 10px;
}

.timeline-item {

    display: flex;

    gap: 18px;

    position: relative;

    padding-bottom: 25px;
}

.timeline-item:last-child {

    padding-bottom: 0;
}

.timeline-line {

    position: absolute;

    left: 7px;

    top: 16px;

    bottom: 0;

    width: 2px;

    background: #dce7dd;
}

.timeline-item:last-child .timeline-line {

    display: none;
}

.timeline-dot {

    width: 16px;

    height: 16px;

    min-width: 16px;

    background: #5f8d6e;

    border: 4px solid #dcecdf;

    border-radius: 50%;

    z-index: 2;
}

.timeline-content h4 {

    color: #355e3b;

    font-size: 15px;

    margin-bottom: 4px;
}

.timeline-content p {

    color: #7a857d;

    font-size: 13px;
}


/* =========================
   ACTIONS
   ========================= */

.actions {

    display: flex;

    gap: 15px;

    margin-top: 28px;
}

.btn {

    text-decoration: none;

    border-radius: 10px;

    padding: 14px 27px;

    font-size: 15px;

    font-weight: 700;

    text-align: center;

    transition: 0.2s ease;
}

.btn-primary {

    background: #5f8d6e;

    color: white;

    box-shadow:
        0 6px 15px rgba(95,141,110,0.22);
}

.btn-primary:hover {

    background: #4f7c5e;
}

.btn-secondary {

    background: white;

    color: #496050;

    border: 1px solid #cbd9ce;
}

.btn-secondary:hover {

    background: #f5f8f5;
}


/* =========================
   FOOTER
   ========================= */

.footer {

    background: #304c38;

    color: #dce9de;

    text-align: center;

    padding: 25px;

    font-size: 13px;
}


/* =========================
   RESPONSIVE
   ========================= */

@media(max-width: 950px) {

    .funding-layout {

        grid-template-columns: 1fr;
    }

    .chart-area {

        min-height: 210px;
    }

    .stats-grid {

        grid-template-columns: repeat(2, 1fr);
    }
}

@media(max-width: 800px) {

    .navbar {

        padding: 0 5%;
    }

    .nav-links {

        gap: 13px;
    }

    .container {

        width: 92%;
    }

    .hero h1 {

        font-size: 27px;
    }

    .info-grid,
    .fund-cards,
    .ngo-grid {

        grid-template-columns: 1fr;
    }

    .supporter-box {

        gap: 15px;
    }
}

@media(max-width: 550px) {

    .nav-links {

        display: none;
    }

    .hero,
    .section {

        padding: 22px;
    }

    .actions {

        flex-direction: column;
    }

    .btn {

        width: 100%;
    }

    .stats-grid {

        grid-template-columns: 1fr;
    }

    .logo-title {

        font-size: 19px;
    }

    .logo-subtitle {

        font-size: 12px;
    }

    .brand-icon {

        width: 43px;

        height: 43px;
    }

    .supporter-box {

        flex-direction: column;

        align-items: flex-start;
    }

    .supporter-number {

        padding-left: 63px;
    }
}

</style>

</head>


<body>


<!-- =========================
     NAVBAR
     ========================= -->

<nav class="navbar">

    <div class="logo">

        <div class="brand-icon">
            ♥
        </div>

        <div class="logo-text">

            <div class="logo-title">
                Sahyog
            </div>

            <div class="logo-subtitle">
                Foundation
            </div>

        </div>

    </div>


    <div class="nav-links">

        <a href="index.jsp">
            Home
        </a>

        <a href="donor-dashboard.jsp">
            Dashboard
        </a>

        <a href="verified-causes.jsp">
            Causes
        </a>

    </div>

</nav>


<!-- =========================
     MAIN
     ========================= -->

<div class="container">


    <div class="verified-badge">

        ✓ Admin Verified

    </div>


    <!-- HERO -->

    <div class="hero">

        <div class="category">

            <%= category %>

        </div>


        <h1>

            <%= title %>

        </h1>


        <div class="ngo-name">

            Managed by
            <strong><%= ngo %></strong>

        </div>


        <p class="description">

            <%= description %>

        </p>


        <div class="request-meta">

            <span class="request-meta-label">

                Request ID

            </span>

            <span class="request-meta-value">

                #<%= causeId.toUpperCase() %>-001

            </span>

        </div>

    </div>


    <!-- BASIC INFORMATION -->

    <div class="info-grid">


        <div class="info-box">

            <div class="info-label">

                Location

            </div>

            <div class="info-value">

                📍 <%= location %>

            </div>

        </div>


        <div class="info-box">

            <div class="info-label">

                Expected Beneficiaries

            </div>

            <div class="info-value">

                👥 <%= beneficiaries %>

            </div>

        </div>

    </div>


    <!-- NGO INFORMATION -->

    <div class="section">

        <h2 class="section-title">

            NGO / Requester Information

        </h2>


        <p class="section-description">

            Verified information associated with this funding request.

        </p>


        <div class="ngo-grid">


            <div class="ngo-card">

                <div class="ngo-card-label">

                    Organization Name

                </div>

                <div class="ngo-card-value">

                    <%= ngo %>

                </div>

            </div>


            <div class="ngo-card">

                <div class="ngo-card-label">

                    Verification Status

                </div>

                <div class="ngo-card-value status-small">

                    ✓ Verified Organization

                </div>

            </div>


            <div class="ngo-card">

                <div class="ngo-card-label">

                    Project Location

                </div>

                <div class="ngo-card-value">

                    <%= location %>

                </div>

            </div>


            <div class="ngo-card">

                <div class="ngo-card-label">

                    Beneficiary Group

                </div>

                <div class="ngo-card-value">

                    <%= beneficiaries %>

                </div>

            </div>

        </div>

    </div>


    <!-- FUNDING OVERVIEW -->

    <div class="section">

        <h2 class="section-title">

            Funding Overview

        </h2>


        <div class="funding-layout">


            <div>


                <div class="fund-cards">


                    <div class="fund-card">

                        <div class="label">

                            Required Amount

                        </div>

                        <div class="amount">

                            <%= requiredAmount %>

                        </div>

                    </div>


                    <div class="fund-card">

                        <div class="label">

                            Raised Amount

                        </div>

                        <div class="amount">

                            <%= raisedAmount %>

                        </div>

                    </div>


                    <div class="fund-card">

                        <div class="label">

                            Remaining Amount

                        </div>

                        <div class="amount">

                            <%= remainingAmount %>

                        </div>

                    </div>

                </div>


                <div class="progress-header">

                    <span>
                        Funding Progress
                    </span>

                    <span>
                        <%= progress %>%
                    </span>

                </div>


                <div class="progress-bar">

                    <div class="progress-fill"></div>

                </div>


                <div class="funding-status">

                    <span class="status-label">

                        Current Funding Status

                    </span>


                    <span class="status-value">

                        <% if (progress >= 100) { %>

                            ✓ Funding Completed

                        <% } else { %>

                            ● Funding Active

                        <% } %>

                    </span>

                </div>

            </div>


            <!-- CIRCULAR CHART -->

            <div class="chart-area">

                <div class="progress-chart">

                    <svg viewBox="0 0 180 180">


                        <circle
                            class="chart-background"
                            cx="90"
                            cy="90"
                            r="80">
                        </circle>


                        <circle
                            class="chart-progress"
                            cx="90"
                            cy="90"
                            r="80">
                        </circle>


                    </svg>


                    <div class="chart-center">

                        <div class="chart-percentage">

                            <%= progress %>%

                        </div>

                        <div class="chart-label">

                            Funded

                        </div>

                    </div>

                </div>

            </div>

        </div>

    </div>


    <!-- DONATION STATISTICS -->

    <div class="section">

        <h2 class="section-title">

            Donation Statistics

        </h2>


        <p class="section-description">

            Donation activity recorded for this cause.

        </p>


        <div class="stats-grid">


            <div class="stat-card">

                <div class="stat-label">

                    Total Donations

                </div>

                <div class="stat-value">

                    <%= actualDonationCount %>

                </div>

                <div class="stat-note">

                    Recorded contributions

                </div>

            </div>


            <div class="stat-card">

                <div class="stat-label">

                    Total Donated

                </div>

                <div class="stat-value">

                    ₹<%= String.format("%,.0f", actualDonationTotal) %>

                </div>

                <div class="stat-note">

                    From donation records

                </div>

            </div>


            <div class="stat-card">

                <div class="stat-label">

                    Average Donation

                </div>

                <div class="stat-value">

                    ₹<%= String.format("%,.0f", averageDonation) %>

                </div>

                <div class="stat-note">

                    Average contribution

                </div>

            </div>


            <div class="stat-card">

                <div class="stat-label">

                    Last Donation

                </div>

                <div class="stat-value"
                     style="font-size:17px;">

                    <%= lastDonationDate %>

                </div>

                <div class="stat-note">

                    Most recent record

                </div>

            </div>


        </div>

    </div>


    <!-- RECENT DONATIONS -->

    <div class="section">

        <h2 class="section-title">

            Recent Donations

        </h2>


        <p class="section-description">

            Latest donation records associated with this cause.

        </p>


        <div class="donation-table-wrapper">


            <table class="donation-table">


                <thead>

                    <tr>

                        <th>
                            Donor
                        </th>

                        <th>
                            Amount
                        </th>

                        <th>
                            Date
                        </th>

                        <th>
                            Payment Method
                        </th>

                    </tr>

                </thead>


                <tbody>


                <%

                    boolean hasDonations = false;

                    Connection donationCon = null;

                    PreparedStatement donationPs = null;

                    ResultSet donationRs = null;


                    try {

                        donationCon =
                            DBConnection.getConnection();


                        if (donationCon != null) {


                            String recentSql =

                                "SELECT amount, donation_date, " +
                                "payment_method " +
                                "FROM donations " +
                                "WHERE purpose = ? " +
                                "ORDER BY donation_date DESC, id DESC " +
                                "LIMIT 5";


                            donationPs =
                                donationCon.prepareStatement(recentSql);


                            donationPs.setString(1, title);


                            donationRs =
                                donationPs.executeQuery();


                            while (donationRs.next()) {


                                hasDonations = true;


                                double amount =
                                    donationRs.getDouble("amount");


                                String donationDate =

                                    donationRs.getDate("donation_date") != null

                                    ? donationRs.getDate("donation_date").toString()

                                    : "-";


                                String paymentMethod =

                                    donationRs.getString("payment_method");


                                if (paymentMethod == null ||
                                    paymentMethod.trim().isEmpty()) {

                                    paymentMethod = "Not specified";

                                }

                %>


                    <tr>


                        <td>

                            <span class="donation-name">

                                Anonymous Donor

                            </span>

                        </td>


                        <td>

                            <span class="donation-amount">

                                ₹<%= String.format("%,.0f", amount) %>

                            </span>

                        </td>


                        <td>

                            <%= donationDate %>

                        </td>


                        <td>

                            <span class="payment-badge">

                                <%= paymentMethod %>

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

                            if (donationRs != null)
                                donationRs.close();

                        } catch (Exception ignored) {}


                        try {

                            if (donationPs != null)
                                donationPs.close();

                        } catch (Exception ignored) {}


                        try {

                            if (donationCon != null)
                                donationCon.close();

                        } catch (Exception ignored) {}

                    }


                    if (!hasDonations) {

                %>


                    <tr>

                        <td colspan="4">

                            <div class="no-donations">

                                No donation records yet for this cause.

                            </div>

                        </td>

                    </tr>


                <%

                    }

                %>


                </tbody>

            </table>

        </div>


        <div class="privacy-note">

            🔒 Donor identities are kept private. Recent donations are displayed anonymously to protect donor privacy.

        </div>

    </div>


    <!-- COMMUNITY SUPPORT -->

    <div class="section">


        <h2 class="section-title">

            Community Support

        </h2>


        <div class="supporter-box">


            <div class="supporter-left">


                <div class="supporter-icon">

                    👥

                </div>


                <div>

                    <div class="supporter-title">

                        People Supporting This Cause

                    </div>


                    <div class="supporter-subtitle">

                        Every contribution helps move this initiative forward.

                    </div>

                </div>

            </div>


            <div class="supporter-number">

                <%= supporterCount %>

            </div>


        </div>

    </div>


    <!-- REQUEST TIMELINE -->

    <div class="section">


        <h2 class="section-title">

            Request Timeline

        </h2>


        <div class="timeline">


            <div class="timeline-item">

                <div class="timeline-line"></div>

                <div class="timeline-dot"></div>


                <div class="timeline-content">

                    <h4>

                        Request Submitted

                    </h4>

                    <p>

                        <%= requestDate %>

                    </p>

                </div>

            </div>


            <div class="timeline-item">

                <div class="timeline-line"></div>

                <div class="timeline-dot"></div>


                <div class="timeline-content">

                    <h4>

                        Admin Verification Completed

                    </h4>

                    <p>

                        <%= verifiedDate %>

                    </p>

                </div>

            </div>


            <div class="timeline-item">

                <div class="timeline-dot"></div>


                <div class="timeline-content">

                    <h4>

                        Last Information Update

                    </h4>

                    <p>

                        <%= updatedDate %>

                    </p>

                </div>

            </div>


        </div>

    </div>


    <!-- ACTIONS -->

    <div class="actions">


        <a class="btn btn-primary"
           href="donation-form.jsp?cause=<%= causeId %>&causeName=<%= java.net.URLEncoder.encode(title, "UTF-8") %>">

            Donate Now

        </a>


        <a class="btn btn-secondary"
           href="verified-causes.jsp">

            ← Back to Causes

        </a>


    </div>


</div>


<!-- FOOTER -->

<footer>
    © 2026 Sahyog Foundation. All Rights Reserved. | Together, We Create Change.
</footer>


</body>

</html>