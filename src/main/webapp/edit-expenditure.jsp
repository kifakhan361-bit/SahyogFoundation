<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Edit Expenditure | Sahyog Foundation</title>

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
        max-width: 900px;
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

    .form-grid {
        display: grid;
        grid-template-columns: repeat(2, 1fr);
        gap: 20px;
    }

    .form-group {
        display: flex;
        flex-direction: column;
    }

    .form-group.full {
        grid-column: 1 / -1;
    }

    label {
        color: #4f6254;
        font-weight: bold;
        margin-bottom: 8px;
        font-size: 14px;
    }

    input,
    textarea {
        width: 100%;
        padding: 12px 14px;
        border: 1px solid #d5e0d3;
        border-radius: 8px;
        outline: none;
        font-size: 15px;
        background: #fbfdfb;
        color: #26352b;
    }

    input:focus,
    textarea:focus {
        border-color: #5f8d6e;
    }

    input[readonly] {
        background: #eef4ed;
        color: #66756a;
    }

    textarea {
        min-height: 110px;
        resize: vertical;
    }

    .actions {
        margin-top: 28px;
        display: flex;
        gap: 12px;
    }

    .btn {
        border: none;
        padding: 12px 22px;
        border-radius: 8px;
        font-weight: bold;
        cursor: pointer;
        text-decoration: none;
        font-size: 14px;
    }

    .btn-save {
        background: #355e3b;
        color: white;
    }

    .btn-cancel {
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
        .form-grid {
            grid-template-columns: 1fr;
        }

        .form-group.full {
            grid-column: auto;
        }

        .card {
            padding: 20px;
        }

        .topbar {
            padding: 15px;
        }

        .topbar h1 {
            font-size: 18px;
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

        <h2>Edit Expenditure</h2>

        <p>
            Update the selected expenditure record.
        </p>

    </div>

    <div class="card">

        <form action="EditExpenditureServlet" method="post">

            <input type="hidden"
                   name="id"
                   value="<%= request.getAttribute("expenditureId") %>">

            <div class="form-grid">

                <div class="form-group">

                    <label>Expenditure ID</label>

                    <input type="text"
                           value="#EXP-<%= request.getAttribute("expenditureId") %>"
                           readonly>

                </div>

                <div class="form-group">

                    <label>Status</label>

                    <input type="text"
                           value="<%= request.getAttribute("status") %>"
                           readonly>

                </div>

                <div class="form-group">

                    <label>NGO Name</label>

                    <input type="text"
                           value="<%= request.getAttribute("ngoName") %>"
                           readonly>

                </div>

                <div class="form-group">

                    <label>Cause / Project</label>

                    <input type="text"
                           value="<%= request.getAttribute("causeName") %>"
                           readonly>

                </div>

                <div class="form-group">

                    <label>Allocation ID</label>

                    <input type="text"
                           value="#ALLOC-<%= request.getAttribute("allocationId") %>"
                           readonly>

                </div>

                <div class="form-group">

                    <label>Funding Request ID</label>

                    <input type="text"
                           value="#REQ-<%= request.getAttribute("requestId") %>"
                           readonly>

                </div>

                <div class="form-group">

                    <label>Amount Used (₹)</label>

                    <input type="number"
                           name="amount"
                           min="0"
                           step="0.01"
                           value="<%= request.getAttribute("usedAmount") %>"
                           required>

                </div>

                <div class="form-group">

                    <label>Expenditure Date</label>

                    <input type="date"
                           name="expenditure_date"
                           value="<%= request.getAttribute("expenditureDate") %>"
                           required>

                </div>

                <div class="form-group full">

                    <label>Purpose</label>

                    <input type="text"
                           name="purpose"
                           value="<%= request.getAttribute("purpose") %>"
                           required>

                </div>

                <div class="form-group full">

                    <label>Description / Notes</label>

                    <textarea name="description"><%= request.getAttribute("notes") %></textarea>

                </div>

            </div>

            <div class="actions">

                <button type="submit" class="btn btn-save">
                    Save Changes
                </button>

                <a href="expenditure.jsp"
                   class="btn btn-cancel">
                    Cancel
                </a>

            </div>

        </form>

    </div>

</div>

<div class="footer">
    © 2026 Sahyog Foundation. All Rights Reserved. |
    Together, We Create Change.
</div>

</body>
</html>