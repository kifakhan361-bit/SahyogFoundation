<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>

<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Sahyog Foundation | Login / Register</title>

<style>

/* =========================
   RESET
========================= */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: "Segoe UI", Arial, sans-serif;
    min-height: 100vh;
    color: #26352B;
    background: linear-gradient(
        120deg,
        #F4F8F3,
        #FAF6EC
    );
    display: flex;
    flex-direction: column;
}



/* =========================
   NAVBAR
========================= */

.navbar {
    height: 78px;
    width: 100%;
    padding: 0 7%;
    display: flex;
    align-items: center;
    justify-content: space-between;
    background: rgba(255,255,255,0.70);
    border-bottom: 1px solid #DCE6DA;
    backdrop-filter: blur(10px);
}



.logo {
    display: flex;
    align-items: center;
    gap: 12px;
}



.logo-icon {
    width: 47px;
    height: 47px;
    border-radius: 50%;
    background: #E8F2EA;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #355E3B;
    font-size: 26px;
    font-weight: bold;
}



.logo-text h2 {
    color: #355E3B;
    font-size: 22px;
    line-height: 1;
}



.logo-text span {
    color: #5F8D6E;
    font-size: 13px;
    font-weight: 600;
}



.home-link {
    text-decoration: none;
    color: #355E3B;
    font-weight: 600;
    font-size: 15px;
}



.home-link:hover {
    color: #5F8D6E;
}



/* =========================
   MAIN
========================= */

.login-container {
    flex: 1;
    display: flex;
    justify-content: center;
    align-items: center;
    padding: 45px 20px;
}



/* =========================
   MAIN CARD
========================= */

.login-card {
    width: 900px;
    max-width: 100%;
    min-height: 500px;
    background: rgba(255,255,255,0.80);
    border: 1px solid #DCE5D9;
    border-radius: 22px;
    display: grid;
    grid-template-columns: 45% 55%;
    overflow: hidden;
    box-shadow:
        0 18px 45px rgba(53,94,59,0.10);
}



/* =========================
   LEFT SIDE
========================= */

.login-left {
    background: linear-gradient(
        145deg,
        #E8F2EA,
        #F3EBDD
    );
    padding: 50px 40px;
    display: flex;
    flex-direction: column;
    justify-content: center;
}



.login-left h1 {
    color: #355E3B;
    font-size: 36px;
    line-height: 1.2;
    margin-bottom: 15px;
}



.login-left p {
    color: #536057;
    line-height: 1.7;
    font-size: 15px;
    margin-bottom: 30px;
}



.login-points {
    display: flex;
    flex-direction: column;
    gap: 17px;
}



.point {
    display: flex;
    align-items: center;
    gap: 12px;
}



.point-icon {
    width: 38px;
    height: 38px;
    flex-shrink: 0;
    border-radius: 50%;
    background: #FFFFFF;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #5F8D6E;
    font-weight: bold;
}



.point span {
    color: #355E3B;
    font-size: 14px;
    font-weight: 600;
}



/* =========================
   RIGHT SIDE
========================= */

.login-right {
    padding: 50px 55px;
    display: flex;
    flex-direction: column;
    justify-content: center;
}



.login-right h2 {
    color: #26352B;
    font-size: 30px;
    margin-bottom: 7px;
}



.subtitle {
    color: #687269;
    font-size: 14px;
    margin-bottom: 28px;
}



/* =========================
   ERROR MESSAGE
========================= */

.error-message {
    background: #FCECEC;
    color: #A33A3A;
    border: 1px solid #F1CACA;
    border-radius: 8px;
    padding: 11px 13px;
    font-size: 13px;
    margin-bottom: 18px;
}



/* =========================
   SUCCESS MESSAGE
========================= */

.success-message {
    background: #EAF6EC;
    color: #355E3B;
    border: 1px solid #C8E2CC;
    border-radius: 8px;
    padding: 11px 13px;
    font-size: 13px;
    margin-bottom: 18px;
}



/* =========================
   FORM
========================= */

.form-group {
    margin-bottom: 19px;
}



.form-group label {
    display: block;
    color: #355E3B;
    font-size: 14px;
    font-weight: 600;
    margin-bottom: 8px;
}



.input-box {
    position: relative;
}



.input-box input {
    width: 100%;
    height: 48px;
    border: 1px solid #CDD9CE;
    border-radius: 9px;
    background: #FCFDFB;
    padding: 0 15px;
    color: #26352B;
    font-size: 14px;
    outline: none;
    transition: 0.3s;
}



.input-box input:focus {
    border-color: #5F8D6E;
    box-shadow:
        0 0 0 3px rgba(95,141,110,0.10);
}



/* =========================
   PASSWORD
========================= */

.password-input {
    padding-right: 55px !important;
}



.show-password {
    position: absolute;
    right: 15px;
    top: 50%;
    transform: translateY(-50%);
    border: none;
    background: transparent;
    color: #5F8D6E;
    cursor: pointer;
    font-size: 13px;
    font-weight: 600;
}



/* =========================
   OPTIONS
========================= */

.form-options {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin: 5px 0 23px;
    font-size: 13px;
}



.remember {
    display: flex;
    align-items: center;
    gap: 7px;
    color: #687269;
}



.remember input {
    accent-color: #5F8D6E;
}



.forgot {
    text-decoration: none;
    color: #5F8D6E;
    font-weight: 600;
}



.forgot:hover {
    color: #355E3B;
}



/* =========================
   LOGIN BUTTON
========================= */

.login-submit {
    width: 100%;
    height: 49px;
    border: none;
    border-radius: 9px;
    background: #5F8D6E;
    color: white;
    font-size: 15px;
    font-weight: 700;
    cursor: pointer;
    transition: 0.3s;
}



.login-submit:hover {
    background: #355E3B;
    transform: translateY(-1px);
}



/* =========================
   REGISTER TEXT
========================= */

.register-text {
    text-align: center;
    color: #687269;
    font-size: 13px;
    margin-top: 22px;
}



.register-text a {
    color: #5F8D6E;
    text-decoration: none;
    font-weight: 700;
    cursor: pointer;
}



.register-text a:hover {
    color: #355E3B;
}



/* =========================
   REGISTER OPTIONS
========================= */

.register-options {
    display: none;
    margin-top: 5px;
}



.register-options h3 {
    color: #355E3B;
    font-size: 22px;
    margin-bottom: 7px;
    text-align: center;
}



.register-options p {
    color: #687269;
    font-size: 13px;
    text-align: center;
    margin-bottom: 22px;
}



.role-card {
    width: 100%;
    min-height: 90px;
    border: 1px solid #D4DED5;
    border-radius: 12px;
    background: #FCFDFB;
    margin-bottom: 13px;
    padding: 16px;
    display: flex;
    align-items: center;
    gap: 15px;
    text-decoration: none;
    transition: 0.3s;
}



.role-card:hover {
    border-color: #5F8D6E;
    background: #F4F8F3;
    transform: translateY(-2px);
    box-shadow:
        0 8px 20px rgba(53,94,59,0.08);
}



.role-icon {
    width: 50px;
    height: 50px;
    flex-shrink: 0;
    border-radius: 50%;
    background: #E8F2EA;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #355E3B;
    font-size: 22px;
    font-weight: bold;
}



.role-content {
    flex: 1;
}



.role-content h4 {
    color: #355E3B;
    font-size: 16px;
    margin-bottom: 4px;
}



.role-content span {
    color: #687269;
    font-size: 12px;
    line-height: 1.4;
}



.role-arrow {
    color: #5F8D6E;
    font-size: 20px;
    font-weight: bold;
}



.back-login {
    display: block;
    text-align: center;
    margin-top: 18px;
    color: #5F8D6E;
    font-size: 13px;
    font-weight: 600;
    text-decoration: none;
    cursor: pointer;
}



.back-login:hover {
    color: #355E3B;
}



/* =========================
   FOOTER
========================= */

.footer {
    text-align: center;
    padding: 15px;
    color: #687269;
    font-size: 12px;
}



/* =========================
   RESPONSIVE
========================= */

@media (max-width: 750px) {

    .login-card {
        grid-template-columns: 1fr;
    }



    .login-left {
        padding: 35px 30px;
    }



    .login-right {
        padding: 40px 30px;
    }



    .login-left h1 {
        font-size: 30px;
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

        <div class="logo-icon">

            ♥

        </div>

        <div class="logo-text">

            <h2>Sahyog</h2>

            <span>Foundation</span>

        </div>

    </div>



    <a href="index.jsp"
       class="home-link">

        ← Back to Home

    </a>

</nav>





<!-- =========================
     MAIN AREA
========================= -->

<main class="login-container">



    <div class="login-card">



        <!-- =====================
             LEFT SIDE
        ====================== -->

        <div class="login-left">

            <h1>

                Welcome to Sahyog

            </h1>



            <p>

                Sign in to Sahyog Foundation and

                continue supporting verified NGOs

                and meaningful social causes.

            </p>



            <div class="login-points">



                <div class="point">

                    <div class="point-icon">

                        ✓

                    </div>

                    <span>

                        Secure User Authentication

                    </span>

                </div>



                <div class="point">

                    <div class="point-icon">

                        ♥

                    </div>

                    <span>

                        Support Verified NGOs

                    </span>

                </div>



                <div class="point">

                    <div class="point-icon">

                        ₹

                    </div>

                    <span>

                        Transparent Fund Management

                    </span>

                </div>



                <div class="point">

                    <div class="point-icon">

                        🔒

                    </div>

                    <span>

                        Protected User Information

                    </span>

                </div>



            </div>

        </div>





        <!-- =====================
             RIGHT SIDE
        ====================== -->

        <div class="login-right">



            <!-- =====================
                 LOGIN SECTION
            ====================== -->

            <div id="loginSection">



                <h2>

                    Login

                </h2>



                <p class="subtitle">

                    Enter your credentials to continue

                </p>



                <!-- SUCCESS MESSAGE -->

                <%

                    String registered = request.getParameter("registered");

                    if ("1".equals(registered)) {

                %>

                    <div class="success-message">

                        Account created successfully.

                        Please login with your username and password.

                    </div>

                <%

                    }

                %>



                <!-- ERROR -->

                <%

                    String error = request.getParameter("error");

                    if ("1".equals(error)) {

                %>

                    <div class="error-message">

                        Invalid username or password.

                        Please try again.

                    </div>

                <%

                    }

                %>



                <!-- LOGIN FORM -->

                <form action="LoginServlet"
                      method="post"
                      onsubmit="return validateLogin()">



                    <!-- USERNAME -->

                    <div class="form-group">

                        <label for="username">

                            Username

                        </label>

                        <div class="input-box">

                            <input
                                type="text"
                                id="username"
                                name="username"
                                placeholder="Enter your username"
                                autocomplete="username"
                                required>

                        </div>

                    </div>





                    <!-- PASSWORD -->

                    <div class="form-group">

                        <label for="password">

                            Password

                        </label>

                        <div class="input-box">

                            <input
                                type="password"
                                id="password"
                                name="password"
                                class="password-input"
                                placeholder="Enter your password"
                                autocomplete="current-password"
                                required>



                            <button
                                type="button"
                                class="show-password"
                                onclick="togglePassword()">

                                Show

                            </button>

                        </div>

                    </div>





                    <!-- OPTIONS -->

                    <div class="form-options">

                        <label class="remember">

                            <input
                                type="checkbox"
                                id="remember"
                                name="remember">

                            Remember me

                        </label>



                        <a href="#"
                           class="forgot"
                           onclick="forgotPassword(); return false;">

                            Forgot Password?

                        </a>

                    </div>





                    <!-- LOGIN BUTTON -->

                    <button
                        type="submit"
                        class="login-submit">

                        Login

                    </button>



                </form>





                <!-- REGISTER -->

                <div class="register-text">

                    Don't have an account?

                    <a onclick="showRegister()">

                        Create Account

                    </a>

                </div>



            </div>





            <!-- =====================
                 REGISTER SECTION
            ====================== -->

            <div id="registerSection"
                 class="register-options">



                <h3>

                    Create Your Account

                </h3>



                <p>

                    Choose the type of account you want to create.

                </p>





                <!-- DONOR -->

                <a href="register.jsp?role=DONOR"
                   class="role-card">



                    <div class="role-icon">

                        ♥

                    </div>



                    <div class="role-content">

                        <h4>

                            Register as Donor

                        </h4>

                        <span>

                            Support social causes and

                            contribute to verified NGOs.

                        </span>

                    </div>



                    <div class="role-arrow">

                        →

                    </div>



                </a>





                <!-- NGO -->

                <a href="ngo-registration.jsp"
                   class="role-card">



                    <div class="role-icon">

                        +

                    </div>



                    <div class="role-content">

                        <h4>

                            Register as NGO

                        </h4>



                        <span>

                            Register your organization and

                            submit your social causes.

                        </span>

                    </div>



                    <div class="role-arrow">

                        →

                    </div>



                </a>





                <!-- BACK TO LOGIN -->

                <a class="back-login"
                   onclick="showLogin()">

                    ← Back to Login

                </a>



            </div>



        </div>



    </div>



</main>





<!-- =========================
     FOOTER
========================= -->

<footer class="footer">

    © 2026 Sahyog Foundation.

    All Rights Reserved.

</footer>





<script>



/* =========================
   SHOW / HIDE PASSWORD
========================= */

function togglePassword() {

    const password =
        document.getElementById("password");

    const button =
        document.querySelector(".show-password");



    if (password.type === "password") {

        password.type = "text";

        button.textContent = "Hide";

    } else {

        password.type = "password";

        button.textContent = "Show";

    }

}





/* =========================
   FORM VALIDATION
========================= */

function validateLogin() {

    const username =
        document.getElementById("username").value.trim();

    const password =
        document.getElementById("password").value.trim();



    if (username === "" || password === "") {

        alert("Please enter username and password.");

        return false;

    }



    return true;

}





/* =========================
   FORGOT PASSWORD
========================= */

function forgotPassword() {

    alert(
        "Password recovery will be available soon."
    );

}





/* =========================
   SHOW REGISTER
========================= */

function showRegister() {

    document.getElementById("loginSection").style.display =
        "none";



    document.getElementById("registerSection").style.display =
        "block";

}





/* =========================
   SHOW LOGIN
========================= */

function showLogin() {

    document.getElementById("registerSection").style.display =
        "none";



    document.getElementById("loginSection").style.display =
        "block";

}



</script>



</body>

</html>