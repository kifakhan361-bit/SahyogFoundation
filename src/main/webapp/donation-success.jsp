<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">

    <title>Donation Successful - Sahyog Foundation</title>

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
            display: flex;
            flex-direction: column;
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

        .nav-links a {
            text-decoration: none;
            color: #355E3B;
            margin-left: 24px;
            font-weight: 600;
            font-size: 14px;
        }

        .container {
            width: 90%;
            max-width: 700px;
            margin: auto;
            text-align: center;
        }

        .success-card {
            background: white;
            padding: 45px 40px;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(53, 94, 59, 0.10);
            border: 1px solid #EDF2EC;
        }

        .success-icon {
            width: 75px;
            height: 75px;
            margin: 0 auto 22px;
            border-radius: 50%;
            background: #E7F2E9;
            color: #355E3B;
            display: flex;
            justify-content: center;
            align-items: center;
            font-size: 38px;
            font-weight: bold;
        }

        h1 {
            color: #355E3B;
            font-size: 30px;
            margin-bottom: 12px;
        }

        .message {
            color: #68766D;
            font-size: 15px;
            line-height: 1.7;
            margin-bottom: 25px;
        }

        .confirmation {
            background: #F7FAF6;
            padding: 18px;
            border-radius: 10px;
            color: #526158;
            font-size: 13px;
            margin-bottom: 28px;
        }

        .confirmation strong {
            color: #355E3B;
        }

        .btn-row {
            display: flex;
            justify-content: center;
            gap: 12px;
        }

        .btn {
            display: inline-block;
            padding: 12px 20px;
            border-radius: 8px;
            text-decoration: none;
            font-size: 13px;
            font-weight: bold;
        }

        .btn-primary {
            background: #5F8D6E;
            color: white;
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

        footer {
            text-align: center;
            padding: 25px;
            color: #718077;
            font-size: 13px;
        }

        @media (max-width: 600px) {
            .success-card {
                padding: 35px 22px;
            }

            .btn-row {
                flex-direction: column;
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
        </div>

    </nav>

    <div class="container">

        <div class="success-card">

            <div class="success-icon">
                ✓
            </div>

            <h1>
                Donation Successful!
            </h1>

            <p class="message">
                Thank you for supporting Sahyog Foundation.
                Your contribution has been successfully recorded
                in the donation management system.
            </p>

            <div class="confirmation">
                <strong>Donation Status:</strong> Successfully Recorded
                <br><br>
                Your support can help verified causes and communities.
            </div>

            <div class="btn-row">

                <a href="donor-dashboard.jsp"
                   class="btn btn-primary">
                    Go to Dashboard
                </a>

                <a href="verified-causes.jsp"
                   class="btn btn-secondary">
                    View More Causes
                </a>

            </div>

        </div>

    </div>

   <footer>
    © 2026 Sahyog Foundation. All Rights Reserved. | Together, We Create Change.
</footer>

</body>
</html>