<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Submit Funding Request - Sahyog Foundation</title>

<style>

* {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
}

body {
    font-family: Arial, Helvetica, sans-serif;
    background: linear-gradient(135deg, #F4F8F3, #FAF6EC);
    color: #26352B;
    min-height: 100vh;
}

/* =========================
   HAMBURGER BUTTON
   ========================= */

.menu-btn {
    position: fixed;
    top: 22px;
    left: 22px;
    width: 44px;
    height: 44px;
    border: none;
    border-radius: 12px;
    background: #355E3B;
    color: white;
    cursor: pointer;
    z-index: 1100;
    font-size: 22px;
    box-shadow: 0 5px 16px rgba(53, 94, 59, 0.20);
}

.menu-btn:hover {
    background: #294B2F;
}

/* =========================
   SIDEBAR
   ========================= */

.sidebar {
    position: fixed;
    top: 0;
    left: -280px;
    width: 260px;
    height: 100vh;
    background: #355E3B;
    color: white;
    padding: 28px 18px;
    z-index: 1000;
    transition: left 0.3s ease;
    box-shadow: 5px 0 25px rgba(0,0,0,0.12);
}

.sidebar.active {
    left: 0;
}

.brand {
    padding: 5px 12px 24px 12px;
}

.brand h2 {
    font-size: 21px;
    margin-bottom: 7px;
}

.brand p {
    font-size: 13px;
    color: #DCEBDD;
}

.divider {
    height: 1px;
    background: rgba(255,255,255,0.20);
    margin-bottom: 18px;
}

.nav-item {
    display: flex;
    align-items: center;
    gap: 13px;
    text-decoration: none;
    color: #EEF6EE;
    padding: 13px 12px;
    margin-bottom: 7px;
    border-radius: 10px;
    font-size: 14px;
    transition: 0.2s;
}

.nav-item:hover,
.nav-item.active {
    background: rgba(255,255,255,0.13);
    color: white;
}

.nav-icon {
    width: 26px;
    height: 26px;
    border-radius: 8px;
    background: rgba(255,255,255,0.12);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 13px;
    font-weight: bold;
}

/* =========================
   MAIN CONTENT
   ========================= */

.main {
    padding: 32px 55px 45px 85px;
    max-width: 1450px;
    margin: auto;
}

/* =========================
   HIGHLIGHTED PAGE HEADER
   ========================= */

.page-header {
    position: relative;
    background: linear-gradient(
        135deg,
        #E5F0E5 0%,
        #F4F7F0 55%,
        #FAF6EC 100%
    );
    border: 1px solid #D4E2D3;
    border-radius: 20px;
    padding: 30px 32px 27px 32px;
    margin: 15px 0 25px 0;
    overflow: hidden;
    box-shadow: 0 8px 25px rgba(53, 94, 59, 0.08);
}

/* Decorative background shape */

.page-header::after {
    content: "";
    position: absolute;
    width: 190px;
    height: 190px;
    border-radius: 50%;
    background: rgba(95, 141, 110, 0.08);
    right: -70px;
    top: -80px;
}

.page-header::before {
    content: "";
    position: absolute;
    width: 6px;
    height: calc(100% - 42px);
    left: 0;
    top: 21px;
    background: #355E3B;
    border-radius: 0 6px 6px 0;
}

.page-header-content {
    position: relative;
    z-index: 2;
}

.page-header h1 {
    font-size: 38px;
    line-height: 1.2;
    color: #355E3B;
    margin-bottom: 11px;
    font-weight: 800;
    letter-spacing: -0.6px;
}

.page-header p {
    color: #46564B;
    font-size: 16px;
    line-height: 1.7;
    max-width: 900px;
    font-weight: 500;
}

/* Strong line below main title */

.page-header-line {
    height: 3px;
    background: #355E3B;
    border-radius: 5px;
    margin-top: 22px;
    width: 100%;
    position: relative;
    z-index: 2;
}

/* =========================
   INFORMATION BANNER
   ========================= */

.info-banner {
    background: linear-gradient(135deg, #E5F0E5, #F7F2E6);
    border: 1px solid #D4E3D4;
    border-radius: 16px;
    padding: 19px 21px;
    margin-bottom: 25px;
    display: flex;
    gap: 15px;
    align-items: flex-start;
}

.info-symbol {
    width: 35px;
    height: 35px;
    border-radius: 10px;
    background: #5F8D6E;
    color: white;
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: bold;
    flex-shrink: 0;
}

.info-banner h3 {
    font-size: 16px;
    color: #355E3B;
    margin-bottom: 6px;
}

.info-banner p {
    font-size: 14px;
    color: #526157;
    line-height: 1.6;
}

/* =========================
   FORM SECTIONS
   ========================= */

.form-section {
    background: rgba(255,255,255,0.88);
    border: 1px solid #DCE6DA;
    border-radius: 18px;
    padding: 27px;
    margin-bottom: 23px;
    box-shadow: 0 7px 24px rgba(53, 94, 59, 0.06);
}

/* =========================
   SECTION HEADER
   ========================= */

.section-header {
    display: flex;
    align-items: flex-start;
    gap: 13px;
    margin-bottom: 24px;
    padding-bottom: 18px;
    border-bottom: 2px solid #355E3B;
}

.section-number {
    width: 38px;
    height: 38px;
    border-radius: 11px;
    background: #E3EFE3;
    color: #355E3B;
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: bold;
    font-size: 14px;
    flex-shrink: 0;
}

.section-header h2 {
    font-size: 21px;
    color: #2F5235;
    margin-bottom: 6px;
    font-weight: 700;
}

.section-header p {
    color: #4F5E54;
    font-size: 14px;
    line-height: 1.5;
    font-weight: 500;
}

/* =========================
   FORM GRID
   ========================= */

.form-grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 20px 23px;
}

.form-group {
    display: flex;
    flex-direction: column;
}

.form-group.full {
    grid-column: 1 / -1;
}

label {
    font-size: 13px;
    font-weight: bold;
    color: #3F5145;
    margin-bottom: 8px;
}

.required {
    color: #A44D42;
}

input,
select,
textarea {
    width: 100%;
    border: 1px solid #D2DED1;
    background: #FCFDFC;
    border-radius: 10px;
    padding: 12px 13px;
    font-family: Arial, Helvetica, sans-serif;
    font-size: 14px;
    color: #26352B;
    outline: none;
    transition: 0.2s;
}

input:focus,
select:focus,
textarea:focus {
    border-color: #5F8D6E;
    box-shadow: 0 0 0 3px rgba(95,141,110,0.10);
    background: white;
}

textarea {
    min-height: 115px;
    resize: vertical;
    line-height: 1.5;
}

textarea.large {
    min-height: 145px;
}

.help-text {
    font-size: 11px;
    color: #7A857D;
    margin-top: 6px;
}

/* =========================
   AMOUNT FIELD
   ========================= */

.amount-wrapper {
    position: relative;
}

.amount-prefix {
    position: absolute;
    left: 13px;
    top: 12px;
    color: #55715D;
    font-weight: bold;
    font-size: 14px;
}

.amount-wrapper input {
    padding-left: 42px;
}

/* =========================
   PRIORITY
   ========================= */

.priority-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 12px;
}

.priority-option {
    position: relative;
}

.priority-option input {
    position: absolute;
    opacity: 0;
}

.priority-option label {
    display: block;
    padding: 13px;
    border: 1px solid #D2DED1;
    border-radius: 10px;
    background: #FCFDFC;
    text-align: center;
    cursor: pointer;
    font-size: 13px;
    transition: 0.2s;
}

.priority-option input:checked + label {
    border-color: #5F8D6E;
    background: #EAF3EA;
    color: #355E3B;
}

/* =========================
   REQUEST SUMMARY
   ========================= */

.summary-section {
    background: #F7FAF5;
    color: #26352B;
    border: 1px solid #D7E3D5;
    border-radius: 18px;
    padding: 26px;
    margin-bottom: 23px;
    box-shadow: 0 7px 22px rgba(53, 94, 59, 0.05);
}

.summary-section h2 {
    font-size: 21px;
    color: #355E3B;
    margin-bottom: 7px;
    font-weight: 700;
}

.summary-section > p {
    color: #58665D;
    font-size: 14px;
    margin-bottom: 20px;
    line-height: 1.5;
}

.summary-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 14px;
}

.summary-card {
    background: #FFFFFF;
    border: 1px solid #DDE6DA;
    border-radius: 12px;
    padding: 16px;
}

.summary-card span {
    display: block;
    font-size: 11px;
    color: #718077;
    margin-bottom: 7px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.3px;
}

.summary-card strong {
    font-size: 15px;
    color: #304C36;
}

/* =========================
   DECLARATION
   ========================= */

.declaration {
    background: #FFFDF7;
    border: 1px solid #E3DDCA;
    border-radius: 17px;
    padding: 28px;
    margin-bottom: 24px;
    box-shadow: 0 6px 20px rgba(90, 80, 50, 0.04);
}

.declaration h3 {
    font-size: 22px;
    font-weight: 700;
    color: #355E3B;
    margin-bottom: 13px;
}

.declaration p {
    font-size: 15px;
    font-weight: 500;
    color: #4A584E;
    line-height: 1.7;
    margin-bottom: 20px;
    max-width: 1100px;
}

.checkbox-row {
    display: flex;
    align-items: flex-start;
    gap: 11px;
    padding-top: 4px;
}

.checkbox-row input {
    width: 18px;
    height: 18px;
    margin-top: 3px;
    accent-color: #5F8D6E;
    flex-shrink: 0;
}

.checkbox-row label {
    margin: 0;
    font-size: 14px;
    line-height: 1.6;
    color: #3F4D43;
    font-weight: 500;
}

/* =========================
   ACTION BUTTONS
   ========================= */

.action-bar {
    display: flex;
    justify-content: flex-end;
    gap: 12px;
    padding-bottom: 15px;
}

.btn {
    border: none;
    border-radius: 11px;
    padding: 13px 21px;
    font-size: 14px;
    font-weight: bold;
    cursor: pointer;
    text-decoration: none;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    transition: 0.2s;
}

.btn-secondary {
    background: #E8EEE7;
    color: #3E5143;
}

.btn-secondary:hover {
    background: #DDE7DC;
}

.btn-primary {
    background: #355E3B;
    color: white;
    box-shadow: 0 5px 14px rgba(53,94,59,0.18);
}

.btn-primary:hover {
    background: #294B2F;
    transform: translateY(-1px);
}

/* =========================
   FOOTER
   ========================= */

.footer {
    text-align: center;
    color: #78837B;
    font-size: 12px;
    padding: 25px 0 5px 0;
}

/* =========================
   RESPONSIVE
   ========================= */

@media (max-width: 900px) {

    .main {
        padding: 28px 25px 40px 80px;
    }

    .form-grid {
        grid-template-columns: 1fr;
    }

    .form-group.full {
        grid-column: auto;
    }

    .summary-grid {
        grid-template-columns: 1fr;
    }

    .priority-grid {
        grid-template-columns: 1fr;
    }

}

@media (max-width: 600px) {

    .main {
        padding: 25px 16px 35px 70px;
    }

    .page-header {
        padding: 25px 22px 23px 22px;
    }

    .page-header h1 {
        font-size: 29px;
    }

    .page-header p {
        font-size: 14px;
    }

    .form-section {
        padding: 20px;
    }

    .declaration {
        padding: 21px;
    }

    .declaration h3 {
        font-size: 20px;
    }

    .declaration p {
        font-size: 14px;
    }

    .action-bar {
        flex-direction: column;
    }

    .btn {
        width: 100%;
    }

}

</style>
</head>

<body>


<!-- =========================
     HAMBURGER
     ========================= -->

<button class="menu-btn" onclick="toggleSidebar()">&#9776;</button>


<!-- =========================
     SIDEBAR
     ========================= -->

<div class="sidebar" id="sidebar">

    <div class="brand">

        <h2>Sahyog Foundation</h2>

        <p>NGO Management Portal</p>

    </div>

    <div class="divider"></div>


    <a href="ngo-dashboard.jsp" class="nav-item">

        <span class="nav-icon">D</span>

        Dashboard

    </a>


    <a href="#" class="nav-item">

        <span class="nav-icon">P</span>

        Organization Profile

    </a>


    <a href="submit-funding-request.jsp" class="nav-item active">

        <span class="nav-icon">F</span>

        Submit Funding Request

    </a>


    <a href="#" class="nav-item">

        <span class="nav-icon">R</span>

        Request History

    </a>


    <a href="#" class="nav-item">

        <span class="nav-icon">A</span>

        Fund Allocation

    </a>


    <a href="#" class="nav-item">

        <span class="nav-icon">E</span>

        Expenditure

    </a>


    <a href="#" class="nav-item">

        <span class="nav-icon">T</span>

        Reports

    </a>


    <a href="#" class="nav-item">

        <span class="nav-icon">S</span>

        Account Settings

    </a>


    <a href="login.jsp" class="nav-item">

        <span class="nav-icon">L</span>

        Logout

    </a>

</div>


<!-- =========================
     MAIN CONTENT
     ========================= -->

<div class="main">


    <!-- =========================
         HIGHLIGHTED PAGE TITLE
         ========================= -->

    <div class="page-header">

        <div class="page-header-content">

            <h1>Submit Funding Request</h1>

            <p>
                Present your project, funding requirements, and expected impact
                clearly for review by the Sahyog Foundation administration team.
                Please provide complete and accurate information in every section.
            </p>

        </div>

        <div class="page-header-line"></div>

    </div>


    <!-- =========================
         INFORMATION BANNER
         ========================= -->

    <div class="info-banner">

        <div class="info-symbol">i</div>

        <div>

            <h3>Before submitting your request</h3>

            <p>
                Please make sure all information is accurate and complete.
                Every funding request will be reviewed by the administration
                team before approval. After submission, your request will
                initially remain in Pending status.
            </p>

        </div>

    </div>


    <!-- =========================
         FORM
         ========================= -->

    <form action="FundingRequestServlet"
          method="post"
          id="fundingForm">


        <!-- =========================
             SECTION 1
             ========================= -->

        <div class="form-section">

            <div class="section-header">

                <div class="section-number">
                    01
                </div>

                <div>

                    <h2>Organization Information</h2>

                    <p>
                        Enter the basic information of the NGO submitting this request.
                    </p>

                </div>

            </div>


            <div class="form-grid">


                <div class="form-group">

                    <label>
                        NGO Name <span class="required">*</span>
                    </label>

                    <input
                        type="text"
                        name="ngoName"
                        placeholder="Enter NGO or organization name"
                        required>

                </div>


                <div class="form-group">

                    <label>
                        Registration ID
                    </label>

                    <input
                        type="text"
                        name="registrationId"
                        placeholder="Enter registration or organization ID">

                    <span class="help-text">
                        Enter your official NGO registration reference if available.
                    </span>

                </div>


                <div class="form-group">

                    <label>
                        Contact Person <span class="required">*</span>
                    </label>

                    <input
                        type="text"
                        name="contactPerson"
                        placeholder="Enter contact person's full name"
                        required>

                </div>


                <div class="form-group">

                    <label>
                        Email Address <span class="required">*</span>
                    </label>

                    <input
                        type="email"
                        name="email"
                        placeholder="Enter official email address"
                        required>

                </div>


                <div class="form-group">

                    <label>
                        Mobile Number <span class="required">*</span>
                    </label>

                    <input
                        type="tel"
                        name="mobile"
                        placeholder="Enter contact mobile number"
                        required>

                </div>


                <div class="form-group">

                    <label>
                        Location
                    </label>

                    <input
                        type="text"
                        name="location"
                        placeholder="City / District / State">

                </div>


                <div class="form-group full">

                    <label>
                        Complete Address
                    </label>

                    <textarea
                        name="address"
                        placeholder="Enter the complete organization address"></textarea>

                </div>

            </div>

        </div>


        <!-- =========================
             SECTION 2
             ========================= -->

        <div class="form-section">

            <div class="section-header">

                <div class="section-number">
                    02
                </div>

                <div>

                    <h2>Funding Request Details</h2>

                    <p>
                        Provide the main details of the funding you are requesting.
                    </p>

                </div>

            </div>


            <div class="form-grid">


                <div class="form-group">

                    <label>
                        Cause / Project Name <span class="required">*</span>
                    </label>

                    <input
                        type="text"
                        name="causeName"
                        placeholder="Example: Education Support Program"
                        required>

                </div>


                <div class="form-group">

                    <label>
                        Funding Category <span class="required">*</span>
                    </label>

                    <select name="fundingCategory" required>

                        <option value="">
                            Select funding category
                        </option>

                        <option value="Education">
                            Education
                        </option>

                        <option value="Healthcare">
                            Healthcare
                        </option>

                        <option value="Food and Nutrition">
                            Food and Nutrition
                        </option>

                        <option value="Child Welfare">
                            Child Welfare
                        </option>

                        <option value="Women Empowerment">
                            Women Empowerment
                        </option>

                        <option value="Community Development">
                            Community Development
                        </option>

                        <option value="Emergency Support">
                            Emergency Support
                        </option>

                        <option value="Other">
                            Other
                        </option>

                    </select>

                </div>


                <div class="form-group">

                    <label>
                        Required Amount <span class="required">*</span>
                    </label>

                    <div class="amount-wrapper">

                        <span class="amount-prefix">
                            Rs.
                        </span>

                        <input
                            type="number"
                            name="requiredAmount"
                            placeholder="Enter required amount"
                            min="1"
                            step="0.01"
                            required>

                    </div>

                </div>


                <div class="form-group">

                    <label>
                        Number of Beneficiaries <span class="required">*</span>
                    </label>

                    <input
                        type="number"
                        name="beneficiaries"
                        placeholder="Approximate number of beneficiaries"
                        min="1"
                        required>

                </div>


                <div class="form-group">

                    <label>
                        Expected Start Date
                    </label>

                    <input
                        type="date"
                        name="startDate">

                </div>


                <div class="form-group">

                    <label>
                        Expected End Date
                    </label>

                    <input
                        type="date"
                        name="endDate">

                </div>

            </div>

        </div>


        <!-- =========================
             SECTION 3
             ========================= -->

        <div class="form-section">

            <div class="section-header">

                <div class="section-number">
                    03
                </div>

                <div>

                    <h2>Project Details</h2>

                    <p>
                        Explain why funding is required and how it will create impact.
                    </p>

                </div>

            </div>


            <div class="form-grid">


                <div class="form-group full">

                    <label>
                        Purpose of Funding <span class="required">*</span>
                    </label>

                    <textarea
                        name="purpose"
                        placeholder="Clearly explain why your organization requires this funding."
                        required></textarea>

                </div>


                <div class="form-group full">

                    <label>
                        Detailed Project Description <span class="required">*</span>
                    </label>

                    <textarea
                        class="large"
                        name="description"
                        placeholder="Describe the project, the problem being addressed, target beneficiaries and planned activities."
                        required></textarea>

                </div>


                <div class="form-group full">

                    <label>
                        How Funds Will Be Used <span class="required">*</span>
                    </label>

                    <textarea
                        class="large"
                        name="fundsUsage"
                        placeholder="Explain how the requested amount will be utilized, such as materials, services, program activities or other project expenses."
                        required></textarea>

                </div>


                <div class="form-group full">

                    <label>
                        Expected Impact / Outcomes <span class="required">*</span>
                    </label>

                    <textarea
                        class="large"
                        name="expectedImpact"
                        placeholder="Describe the expected results and positive impact of the project."
                        required></textarea>

                </div>

            </div>

        </div>


        <!-- =========================
             SECTION 4
             ========================= -->

        <div class="form-section">

            <div class="section-header">

                <div class="section-number">
                    04
                </div>

                <div>

                    <h2>Additional Information</h2>

                    <p>
                        Add previous funding details, priority and any other
                        information that may help during review.
                    </p>

                </div>

            </div>


            <div class="form-grid">


                <div class="form-group">

                    <label>
                        Previous Funding Received
                    </label>

                    <input
                        type="text"
                        name="previousFunding"
                        placeholder="Example: None / Rs. 50000">

                </div>


                <div class="form-group">

                    <label>
                        Request Priority <span class="required">*</span>
                    </label>


                    <div class="priority-grid">


                        <div class="priority-option">

                            <input
                                type="radio"
                                id="normal"
                                name="priority"
                                value="Normal"
                                checked>

                            <label for="normal">
                                Normal
                            </label>

                        </div>


                        <div class="priority-option">

                            <input
                                type="radio"
                                id="high"
                                name="priority"
                                value="High">

                            <label for="high">
                                High
                            </label>

                        </div>


                        <div class="priority-option">

                            <input
                                type="radio"
                                id="urgent"
                                name="priority"
                                value="Urgent">

                            <label for="urgent">
                                Urgent
                            </label>

                        </div>

                    </div>

                </div>


                <div class="form-group full">

                    <label>
                        Additional Notes
                    </label>

                    <textarea
                        name="additionalNotes"
                        placeholder="Add any other relevant information about the project or funding requirement."></textarea>

                </div>

            </div>

        </div>


        <!-- =========================
             REQUEST SUMMARY
             ========================= -->

        <div class="summary-section">

            <h2>Request Summary</h2>

            <p>
                Review the important details before submitting your funding request.
            </p>


            <div class="summary-grid">


                <div class="summary-card">

                    <span>
                        Cause / Project
                    </span>

                    <strong id="summaryCause">
                        Not entered
                    </strong>

                </div>


                <div class="summary-card">

                    <span>
                        Requested Amount
                    </span>

                    <strong id="summaryAmount">
                        Rs. 0
                    </strong>

                </div>


                <div class="summary-card">

                    <span>
                        Initial Status
                    </span>

                    <strong>
                        Pending
                    </strong>

                </div>

            </div>

        </div>


        <!-- =========================
             DECLARATION
             ========================= -->

        <div class="declaration">

            <h3>
                Declaration and Verification
            </h3>

            <p>
                Please review the information provided in this funding request
                carefully. By submitting this form, the organization confirms
                that all details, project information, funding requirements,
                and other information provided are accurate and complete to
                the best of its knowledge. The Sahyog Foundation administration
                team may verify the submitted information before making a final
                funding decision.
            </p>


            <div class="checkbox-row">

                <input
                    type="checkbox"
                    id="declaration"
                    name="declaration"
                    value="Yes"
                    required>

                <label for="declaration">

                    I confirm that the information provided in this funding
                    request is accurate and complete, and I understand that
                    the request will be reviewed and verified by the
                    administration team.

                </label>

            </div>

        </div>


        <!-- =========================
             ACTION BUTTONS
             ========================= -->

        <div class="action-bar">

            <a href="ngo-dashboard.jsp"
               class="btn btn-secondary">

                Back to Dashboard

            </a>


            <button
                type="submit"
                class="btn btn-primary">

                Submit Funding Request

            </button>

        </div>


    </form>


    <!-- =========================
         FOOTER
         ========================= -->

   <footer>
    © 2026 Sahyog Foundation. All Rights Reserved. | Together, We Create Change.
</footer>

</div>


<script>

/* =========================
   SIDEBAR
   ========================= */

function toggleSidebar() {

    var sidebar = document.getElementById("sidebar");

    sidebar.classList.toggle("active");

}


/* =========================
   LIVE REQUEST SUMMARY
   ========================= */

var causeInput = document.querySelector(
    'input[name="causeName"]'
);

var amountInput = document.querySelector(
    'input[name="requiredAmount"]'
);

var summaryCause = document.getElementById(
    "summaryCause"
);

var summaryAmount = document.getElementById(
    "summaryAmount"
);


causeInput.addEventListener("input", function() {

    if (this.value.trim() === "") {

        summaryCause.textContent = "Not entered";

    } else {

        summaryCause.textContent = this.value;

    }

});


amountInput.addEventListener("input", function() {

    var amount = parseFloat(this.value);

    if (isNaN(amount) || amount <= 0) {

        summaryAmount.textContent = "Rs. 0";

    } else {

        summaryAmount.textContent =
            "Rs. " +
            amount.toLocaleString("en-IN");

    }

});


/* =========================
   DATE VALIDATION
   ========================= */

var form = document.getElementById("fundingForm");

form.addEventListener("submit", function(event) {

    var startDate = document.querySelector(
        'input[name="startDate"]'
    ).value;

    var endDate = document.querySelector(
        'input[name="endDate"]'
    ).value;


    if (startDate !== "" && endDate !== "") {

        if (new Date(endDate) < new Date(startDate)) {

            alert(
                "Expected End Date cannot be earlier than Expected Start Date."
            );

            event.preventDefault();

        }

    }

});

</script>

</body>
</html>
