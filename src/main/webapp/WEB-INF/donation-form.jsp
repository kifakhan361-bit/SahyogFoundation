<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    String cause = request.getParameter("cause");

    if (cause == null || cause.trim().isEmpty()) {
        cause = "education";
    }

    String causeName = "Education Support";
    String ngoName = "Sahyog Education Initiative";
    String purpose = "Educational support for students";

    if ("healthcare".equals(cause)) {
        causeName = "Healthcare Support";
        ngoName = "Sahyog Health Initiative";
        purpose = "Medical and healthcare support";

    } else if ("community".equals(cause)) {
        causeName = "Community Development";
        ngoName = "Sahyog Community Initiative";
        purpose = "Community development and support";

    } else if ("food".equals(cause)) {
        causeName = "Food Support";
        ngoName = "Sahyog Food Relief";
        purpose = "Food distribution for families";

    } else if ("digital".equals(cause)) {
        causeName = "Digital Education";
        ngoName = "Sahyog Digital Learning";
        purpose = "Digital learning facilities";

    } else if ("women".equals(cause)) {
        causeName = "Women Empowerment";
        ngoName = "Sahyog Women Support";
        purpose = "Skill development and empowerment";
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Make a Donation - Sahyog Foundation</title>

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

        nav {
            background: rgba(255, 255, 255, 0.96);
            padding: 18px 6%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 12px rgba(53, 94, 59, 0.08);
        }

        .logo {
            font-size: 25px;
            font-weight: bold;
            color: #355E3B;
        }

        .nav-links {
            display: flex;
            align-items: center;
        }

        .nav-links a {
            text-decoration: none;
            color: #355E3B;
            margin-left: 24px;
            font-weight: 600;
            font-size: 14px;
        }

        .nav-links a:hover {
            color: #5F8D6E;
        }

        .logout {
            background: #EEF4EE;
            padding: 9px 15px;
            border-radius: 8px;
        }

        .container {
            width: 88%;
            max-width: 1050px;
            margin: 45px auto;
        }

        .page-header {
            margin-bottom: 28px;
        }

        .page-header h1 {
            color: #355E3B;
            font-size: 31px;
            margin-bottom: 8px;
        }

        .page-header p {
            color: #68766D;
            font-size: 15px;
        }

        .donation-layout {
            display: grid;
            grid-template-columns: 0.9fr 1.1fr;
            gap: 25px;
        }

        .cause-card,
        .form-card {
            background: white;
            border-radius: 17px;
            box-shadow: 0 7px 22px rgba(53, 94, 59, 0.07);
            border: 1px solid #EDF2EC;
        }

        .cause-card {
            padding: 28px;
            height: fit-content;
        }

        .verified {
            display: inline-block;
            background: #E7F2E9;
            color: #355E3B;
            padding: 6px 11px;
            border-radius: 18px;
            font-size: 11px;
            font-weight: bold;
            margin-bottom: 17px;
        }

        .cause-card h2 {
            color: #355E3B;
            font-size: 23px;
            margin-bottom: 10px;
        }

        .ngo {
            color: #5F8D6E;
            font-size: 14px;
            font-weight: bold;
            margin-bottom: 20px;
        }

        .cause-info {
            background: #F7FAF6;
            border-radius: 11px;
            padding: 17px;
            margin-top: 20px;
        }

        .cause-info p {
            color: #68766D;
            font-size: 13px;
            line-height: 1.6;
            margin-bottom: 8px;
        }

        .cause-info p:last-child {
            margin-bottom: 0;
        }

        .cause-info strong {
            color: #355E3B;
        }

        .form-card {
            padding: 30px;
        }

        .form-card h2 {
            color: #355E3B;
            font-size: 22px;
            margin-bottom: 22px;
        }

        .form-group {
            margin-bottom: 17px;
        }

        label {
            display: block;
            color: #355E3B;
            font-size: 13px;
            font-weight: bold;
            margin-bottom: 7px;
        }

        input,
        select,
        textarea {
            width: 100%;
            padding: 12px 13px;
            border: 1px solid #DCE6DC;
            border-radius: 8px;
            font-size: 14px;
            color: #26352B;
            background: #FCFDFC;
            outline: none;
        }

        input:focus,
        select:focus,
        textarea:focus {
            border-color: #5F8D6E;
        }

        textarea {
            min-height: 90px;
            resize: vertical;
        }

        .amount-input {
            font-size: 18px;
            font-weight: bold;
        }

        .btn-row {
            display: flex;
            gap: 12px;
            margin-top: 22px;
        }

        .btn {
            display: inline-block;
            text-decoration: none;
            border: none;
            cursor: pointer;
            padding: 12px 20px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: bold;
        }

        .btn-primary {
            background: #5F8D6E;
            color: white;
            flex: 1;
        }

        .btn-primary:hover {
            background: #4F7B5D;
        }

        .btn-secondary {
            background: #EEF4EE;
            color: #355E3B;
        }

        .btn-secondary:hover {
            background: #E1EBE1;
        }

        .note {
            margin-top: 17px;
            padding: 12px;
            background: #F7FAF6;
            border-radius: 8px;
            color: #718077;
            font-size: 12px;
            line-height: 1.5;
        }

        footer {
            text-align: center;
            padding: 30px;
            color: #718077;
            font-size: 13px;
        }

        @media (max-width: 800px) {
            .donation-layout {
                grid-template-columns: 1fr;
            }

            .container {
                width: 92%;
            }

            nav {
                padding: 15px 4%;
            }

            .nav-links a {
                margin-left: 12px;
            }
        }
    </style>
</head>

<body>

    <nav>
        <div class="logo">
            Sahyog Foundation
        </div>

        <div class="nav-links">
            <a href="index.jsp">Home</a>
            <a href="donor-dashboard.jsp">Dashboard</a>
            <a href="login.jsp" class="logout">Logout</a>
        </div>
    </nav>

    <div class="container">

        <div class="page-header">
            <h1>Make a Donation</h1>
            <p>
                Your contribution can help support verified causes and communities.
            </p>
        </div>

        <div class="donation-layout">

            <!-- CAUSE DETAILS -->
            <div class="cause-card">

                <span class="verified">
                    ✓ VERIFIED CAUSE
                </span>

                <h2>
                    <%= causeName %>
                </h2>

                <div class="ngo">
                    <%= ngoName %>
                </div>

                <div class="cause-info">

                    <p>
                        <strong>Purpose:</strong>
                        <%= purpose %>
                    </p>

                    <p>
                        <strong>Cause ID:</strong>
                        <%= cause %>
                    </p>

                    <p>
                        Your donation will be recorded in the
                        Sahyog Foundation donation management system.
                    </p>

                </div>

            </div>

            <!-- DONATION FORM -->
            <div class="form-card">

                <h2>Donation Details</h2>

                <form action="DonationServlet"
                      method="post"
                      onsubmit="return validateDonation()">

                    <input type="hidden"
                           name="cause"
                           value="<%= cause %>">

                    <input type="hidden"
                           name="causeName"
                           value="<%= causeName %>">

                    <div class="form-group">

                        <label for="donorName">
                            Donor Name
                        </label>

                        <input type="text"
                               id="donorName"
                               name="donorName"
                               placeholder="Enter your full name"
                               required>

                    </div>

                    <div class="form-group">

                        <label for="email">
                            Email Address
                        </label>

                        <input type="email"
                               id="email"
                               name="email"
                               placeholder="Enter your email"
                               required>

                    </div>

                    <div class="form-group">

                        <label for="mobile">
                            Mobile Number
                        </label>

                        <input type="text"
                               id="mobile"
                               name="mobile"
                               placeholder="Enter 10-digit mobile number"
                               maxlength="10"
                               required>

                    </div>

                    <div class="form-group">

                        <label for="amount">
                            Donation Amount (₹)
                        </label>

                        <input type="number"
                               id="amount"
                               name="amount"
                               class="amount-input"
                               placeholder="Enter donation amount"
                               min="1"
                               step="1"
                               required>

                    </div>

                    <div class="form-group">

                        <label for="paymentMethod">
                            Payment Method
                        </label>

                        <select id="paymentMethod"
                                name="paymentMethod"
                                required>

                            <option value="">
                                Select payment method
                            </option>

                            <option value="UPI">
                                UPI
                            </option>

                            <option value="CARD">
                                Debit / Credit Card
                            </option>

                            <option value="NET_BANKING">
                                Net Banking
                            </option>

                        </select>

                    </div>

                    <div class="form-group">

                        <label for="message">
                            Message (Optional)
                        </label>

                        <textarea id="message"
                                  name="message"
                                  placeholder="Write a short message"></textarea>

                    </div>

                    <div class="btn-row">

                        <a href="cause-details.jsp?cause=<%= cause %>"
                           class="btn btn-secondary">
                            Back
                        </a>

                        <button type="submit"
                                class="btn btn-primary">
                            Donate Now
                        </button>

                    </div>

                    <div class="note">
                        This is currently a project/demo donation system.
                        Payment gateway integration can be added later.
                    </div>

                </form>

            </div>

        </div>

    </div>

    <footer>
        © 2026 Sahyog Foundation.
        Secure Donation Management System.
    </footer>

    <script>
        function validateDonation() {

            var amount = document.getElementById("amount").value;
            var mobile = document.getElementById("mobile").value;

            if (amount === "" || Number(amount) <= 0) {
                alert("Please enter a valid donation amount.");
                return false;
            }

            if (!/^[0-9]{10}$/.test(mobile)) {
                alert("Please enter a valid 10-digit mobile number.");
                return false;
            }

            return true;
        }
    </script>

</body>
</html>