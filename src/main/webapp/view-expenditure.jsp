<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>View Expenditure | Sahyog Foundation</title>

<style>
    * {
        box-sizing: border-box;
        margin: 0;
        padding: 0;
        font-family: Arial, sans-serif;
    }

    body {
        background: linear-gradient(135deg, #f4f8f3, #faf6ec);
        color: #26352b;
        min-height: 100vh;
    }

    .topbar {
        background: #355e3b;
        color: white;
        padding: 18px 30px;
        display: flex;
        justify-content: space-between;
        align-items: center;
    }

    .topbar h1 {
        font-size: 22px;
    }

    .back-btn {
        text-decoration: none;
        background: white;
        color: #355e3b;
        padding: 10px 18px;
        border-radius: 8px;
        font-weight: bold;
    }

    .container {
        max-width: 1000px;
        margin: 35px auto;
        padding: 0 20px;
    }

    .page-title {
        margin-bottom: 20px;
    }

    .page-title h2 {
        color: #355e3b;
        font-size: 28px;
        margin-bottom: 6px;
    }

    .page-title p {
        color: #66756a;
    }

    .card {
        background: rgba(255, 255, 255, 0.95);
        border-radius: 16px;
        padding: 30px;
        box-shadow: 0 8px 25px rgba(53, 94, 59, 0.10);
        border: 1px solid #e3ebe2;
    }

    .details-grid {
        display: grid;
        grid-template-columns: repeat(2, 1fr);
        gap: 22px;
    }

    .detail-box {
        background: #f7faf6;
        border: 1px solid #e1e9df;
        border-radius: 10px;
        padding: 17px;
    }

    .detail-box.full {
        grid-column: 1 / -1;
    }

    .label {
        color: #6b786d;
        font-size: 13px;
        margin-bottom: 7px;
        font-weight: bold;
        text-transform: uppercase;
        letter-spacing: 0.4px;
    }

    .value {
        color: #26352b;
        font-size: 16px;
        font-weight: 600;
        word-break: break-word;
    }

    .amount {
        color: #355e3b;
        font-size: 22px;
        font-weight: bold;
    }

    .remaining {
        color: #2f6f3e;
        font-size: 22px;
        font-weight: bold;
    }

    .status {
        display: inline-block;
        background: #e7f2e8;
        color: #355e3b;
        padding: 7px 14px;
        border-radius: 20px;
        font-size: 13px;
        font-weight: bold;
    }

    .actions {
        margin-top: 28px;
        display: flex;
        gap: 12px;
    }

    .btn {
        text-decoration: none;
        padding: 11px 20px;
        border-radius: 8px;
        font-weight: bold;
        display: inline-block;
    }

    .btn-back {
        background: #355e3b;
        color: white;
    }

    .btn-edit {
        background: #edf3ec;
        color: #355e3b;
        border: 1px solid #d7e3d5;
    }

    .footer {
        text-align: center;
        padding: 25px;
        color: #718075;
        font-size: 13px;
    }

    @media (max-width: 700px) {
        .details-grid {
            grid-template-columns: 1fr;
        }

        .detail-box.full {
            grid-column: auto;
        }

        .topbar {
            padding: 15px;
        }

        .topbar h1 {
            font-size: 18px;
        }

        .card {
            padding: 20px;
        }
    }
</style>
</head>

<body>

<div class="topbar">
    <h1>Sahyog Foundation - Expenditure Management</h1>

    <a href="expenditure.jsp" class="back-btn">
        ← Back
    </a>
</div>

<div class="container">

    <div class="page-title">
        <h2>Expenditure Details</h2>
        <p>View complete details of the selected expenditure record.</p>
    </div>

    <div class="card">

        <div class="details-grid">

            <div class="detail-box">
                <div class="label">Expenditure ID</div>

                <div class="value">
                    #EXP-<%= request.getAttribute("expenditureId") %>
                </div>
            </div>

            <div class="detail-box">
                <div class="label">Status</div>

                <div class="value">
                    <span class="status">
                        <%= request.getAttribute("status") %>
                    </span>
                </div>
            </div>

            <div class="detail-box">
                <div class="label">NGO Name</div>

                <div class="value">
                    <%= request.getAttribute("ngoName") %>
                </div>
            </div>

            <div class="detail-box">
                <div class="label">Cause / Project</div>

                <div class="value">
                    <%= request.getAttribute("causeName") %>
                </div>
            </div>

            <div class="detail-box">
                <div class="label">Allocated Amount</div>

                <div class="value amount">
                    ₹<%= String.format("%.2f",
                        ((java.math.BigDecimal)
                            request.getAttribute("allocatedAmount"))
                            .doubleValue()) %>
                </div>
            </div>

            <div class="detail-box">
                <div class="label">Current Expenditure</div>

                <div class="value amount">
                    ₹<%= String.format("%.2f",
                        ((java.math.BigDecimal)
                            request.getAttribute("usedAmount"))
                            .doubleValue()) %>
                </div>
            </div>

            <div class="detail-box">
                <div class="label">Total Expenditure</div>

                <div class="value amount">
                    ₹<%= String.format("%.2f",
                        ((java.math.BigDecimal)
                            request.getAttribute("totalExpenditure"))
                            .doubleValue()) %>
                </div>
            </div>

            <div class="detail-box">
                <div class="label">Remaining Amount</div>

                <div class="value remaining">
                    ₹<%= String.format("%.2f",
                        ((java.math.BigDecimal)
                            request.getAttribute("remainingAmount"))
                            .doubleValue()) %>
                </div>
            </div>

            <div class="detail-box">
                <div class="label">Expenditure Date</div>

                <div class="value">
                    <%= request.getAttribute("expenditureDate") %>
                </div>
            </div>

            <div class="detail-box">
                <div class="label">Allocation ID</div>

                <div class="value">
                    #ALLOC-<%= request.getAttribute("allocationId") %>
                </div>
            </div>

            <div class="detail-box">
                <div class="label">Funding Request ID</div>

                <div class="value">
                    #REQ-<%= request.getAttribute("requestId") %>
                </div>
            </div>

            <div class="detail-box full">
                <div class="label">Purpose</div>

                <div class="value">
                    <%= request.getAttribute("purpose") %>
                </div>
            </div>

            <div class="detail-box full">
                <div class="label">Notes / Description</div>

                <div class="value">
                    <%= request.getAttribute("notes") %>
                </div>
            </div>

        </div>

        <div class="actions">

            <a href="expenditure.jsp" class="btn btn-back">
                ← Back to Expenditure
            </a>

            <a href="#" class="btn btn-edit">
                Edit Expenditure
            </a>

        </div>

    </div>

</div>

<div class="footer">
    © 2026 Sahyog Foundation. All Rights Reserved. |
    Together, We Create Change.
</div>

</body>
</html>