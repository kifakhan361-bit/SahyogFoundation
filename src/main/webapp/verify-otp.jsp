<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Verify OTP - Sahyog Foundation</title>

    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: Arial, sans-serif;
        }

        body {
            min-height: 100vh;
            background: linear-gradient(135deg, #F4F8F3, #FAF6EC);
            display: flex;
            justify-content: center;
            align-items: center;
            color: #26352B;
        }

        .otp-container {
            width: 420px;
            background: white;
            padding: 40px;
            border-radius: 18px;
            box-shadow: 0 12px 35px rgba(53, 94, 59, 0.12);
            text-align: center;
        }

        .logo {
            font-size: 32px;
            color: #5F8D6E;
            font-weight: bold;
            margin-bottom: 8px;
        }

        h2 {
            color: #355E3B;
            margin-bottom: 10px;
        }

        .subtitle {
            color: #6B756D;
            font-size: 14px;
            margin-bottom: 28px;
        }

        label {
            display: block;
            text-align: left;
            margin-bottom: 8px;
            font-weight: bold;
        }

        input {
            width: 100%;
            padding: 13px;
            border: 1px solid #CBD8CD;
            border-radius: 9px;
            font-size: 18px;
            text-align: center;
            letter-spacing: 5px;
            outline: none;
            margin-bottom: 20px;
        }

        input:focus {
            border-color: #5F8D6E;
        }

        button {
            width: 100%;
            padding: 13px;
            border: none;
            border-radius: 9px;
            background: #5F8D6E;
            color: white;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
        }

        button:hover {
            background: #4F795D;
        }

        .footer-text {
            margin-top: 22px;
            font-size: 13px;
            color: #777;
        }
    </style>
</head>

<body>

    <div class="otp-container">

        <div class="logo">Sahyog</div>

        <h2>Verify OTP</h2>

        <p class="subtitle">
            Enter the OTP sent to your registered email address.
        </p>

        <form action="VerifyOTPServlet" method="post">

            <label for="otp">Enter OTP</label>

            <input type="text"
                   id="otp"
                   name="otp"
                   maxlength="6"
                   placeholder="••••••"
                   required>

            <button type="submit">Verify OTP</button>

        </form>

       <footer>
    © 2026 Sahyog Foundation. All Rights Reserved. | Together, We Create Change.
</footer>

    </div>

</body>
</html>