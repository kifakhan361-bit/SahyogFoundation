<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>

<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>NGO Registration - Sahyog Foundation</title>


<style>

/* =========================
   GLOBAL
   ========================= */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
    font-family: Arial, sans-serif;
}

body {
    min-height: 100vh;
    background: #F7FAF7;
}


/* =========================
   NAVBAR
   SAME AS ADMIN DASHBOARD
   ========================= */

nav {
    width: 100%;
    min-height: 98px;
    background: #FFFFFF;
    padding: 16px 6%;
    display: flex;
    justify-content: space-between;
    align-items: center;
    border-bottom: 1px solid #DCE5DC;
    box-shadow: 0 2px 12px rgba(53, 94, 59, 0.06);
}

.brand {
    display: flex;
    align-items: center;
    gap: 16px;
    text-decoration: none;
}

.brand-icon {
    width: 60px;
    height: 60px;
    border-radius: 50%;
    background: #E8F2E8;
    display: flex;
    align-items: center;
    justify-content: center;
    position: relative;
    flex-shrink: 0;
}

.brand-heart {
    width: 18px;
    height: 18px;
    background: #355E3B;
    position: relative;
    transform: rotate(-45deg);
    border-radius: 3px;
}

.brand-heart::before {
    content: "";
    position: absolute;
    width: 18px;
    height: 18px;
    background: #355E3B;
    border-radius: 50%;
    top: -9px;
    left: 0;
}

.brand-heart::after {
    content: "";
    position: absolute;
    width: 18px;
    height: 18px;
    background: #355E3B;
    border-radius: 50%;
    top: 0;
    left: 9px;
}

.brand-text {
    display: flex;
    flex-direction: column;
}

.brand-name {
    color: #355E3B;
    font-size: 29px;
    font-weight: 800;
    line-height: 1;
}

.brand-subtitle {
    color: #5F8D6E;
    font-size: 15px;
    font-weight: 600;
    margin-top: 6px;
}

.nav-links {
    display: flex;
    align-items: center;
    gap: 25px;
}

.nav-links a {
    text-decoration: none;
    color: #355E3B;
    font-weight: 600;
    font-size: 14px;
}

.nav-links a:hover {
    color: #4E765A;
}

.nav-links .ngo-login {
    padding: 10px 18px;
    border-radius: 8px;
    background: #355E3B;
    color: white;
}

.nav-links .ngo-login:hover {
    background: #2E5133;
    color: white;
}


/* =========================
   PAGE AREA
   ========================= */

.page-wrapper {
    width: 100%;
    display: flex;
    justify-content: center;
    padding: 40px 15px 50px;
}


/* =========================
   REGISTRATION CONTAINER
   ========================= */

.container {
    width: 100%;
    max-width: 850px;
    background: white;
    border-radius: 18px;
    box-shadow: 0 10px 35px rgba(0, 0, 0, 0.10);
    overflow: hidden;
}


/* =========================
   FORM HEADER
   SAME DARK GREEN AS HEART
   ========================= */

.form-header {
    background: #355E3B;
    color: white;
    padding: 28px 35px;
    text-align: center;
}

.form-header h1 {
    font-size: 30px;
    margin-bottom: 8px;
}

.form-header p {
    font-size: 14px;
    opacity: 0.95;
}


/* =========================
   FORM CONTAINER
   ========================= */

.form-container {
    padding: 35px;
}


/* =========================
   SECTION TITLE
   ========================= */

.section-title {
    color: #355E3B;
    font-size: 19px;
    font-weight: bold;
    margin-bottom: 20px;
    border-bottom: 2px solid #e0eee1;
    padding-bottom: 10px;
}


/* =========================
   FORM ROW
   ========================= */

.form-row {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
    margin-bottom: 18px;
}

.form-group {
    display: flex;
    flex-direction: column;
}

.form-group.full {
    grid-column: 1 / -1;
}


/* =========================
   LABEL
   ========================= */

label {
    font-size: 14px;
    font-weight: bold;
    color: #333;
    margin-bottom: 7px;
}

.required {
    color: #d32f2f;
}


/* =========================
   INPUTS
   ========================= */

input,
textarea {
    width: 100%;
    padding: 12px 13px;
    border: 1px solid #d5ddd6;
    border-radius: 8px;
    font-size: 14px;
    outline: none;
    transition: 0.2s;
}

input:focus,
textarea:focus {
    border-color: #355E3B;
    box-shadow: 0 0 0 3px rgba(53, 94, 59, 0.10);
}

textarea {
    min-height: 100px;
    resize: vertical;
}


/* =========================
   BUTTON
   ========================= */

.button-container {
    margin-top: 10px;
    text-align: center;
}

.register-btn {
    border: none;
    background: #355E3B;
    color: white;
    padding: 13px 35px;
    border-radius: 8px;
    font-size: 15px;
    font-weight: bold;
    cursor: pointer;
    transition: 0.2s;
}

.register-btn:hover {
    background: #2E5133;
}


/* =========================
   LOGIN TEXT
   ========================= */

.login-text {
    text-align: center;
    margin-top: 20px;
    color: #666;
    font-size: 14px;
}

.login-text a {
    color: #355E3B;
    text-decoration: none;
    font-weight: bold;
}

.login-text a:hover {
    text-decoration: underline;
}


/* =========================
   ERROR MESSAGE
   ========================= */

.message {
    margin-bottom: 20px;
    padding: 12px;
    border-radius: 8px;
    text-align: center;
    font-size: 14px;
}

.error {
    background: #ffebee;
    color: #c62828;
}


/* =========================
   RESPONSIVE
   ========================= */

@media (max-width: 650px) {

    nav {
        padding: 14px 5%;
        min-height: 90px;
    }

    .brand-icon {
        width: 50px;
        height: 50px;
    }

    .brand-name {
        font-size: 24px;
    }

    .brand-subtitle {
        font-size: 13px;
    }

    .nav-links {
        gap: 10px;
    }

    .nav-links a {
        font-size: 12px;
    }

    .nav-links .ngo-login {
        padding: 8px 10px;
    }

    .form-row {
        grid-template-columns: 1fr;
    }

    .form-group.full {
        grid-column: auto;
    }

    .form-container {
        padding: 25px 20px;
    }

    .form-header {
        padding: 24px 20px;
    }

    .form-header h1 {
        font-size: 25px;
    }

    .page-wrapper {
        padding: 25px 12px 40px;
    }

}

</style>

</head>


<body>


<!-- =========================
     NAVBAR
     ========================= -->

<nav>

    <a href="<%= request.getContextPath() %>/index.jsp"
       class="brand">

        <div class="brand-icon">

            <div class="brand-heart"></div>

        </div>


        <div class="brand-text">

            <div class="brand-name">
                Sahyog
            </div>

            <div class="brand-subtitle">
                Foundation
            </div>

        </div>

    </a>


    <div class="nav-links">

        <a href="<%= request.getContextPath() %>/index.jsp">
            Home
        </a>

        <a href="<%= request.getContextPath() %>/ngo-login.jsp"
           class="ngo-login">
            NGO Login
        </a>

    </div>

</nav>


<!-- =========================
     PAGE WRAPPER
     ========================= -->

<div class="page-wrapper">


    <!-- =========================
         REGISTRATION CARD
         ========================= -->

    <div class="container">


        <!-- FORM HEADER -->

        <div class="form-header">

            <h1>
                NGO Registration
            </h1>

            <p>
                Register your NGO with Sahyog Foundation
            </p>

        </div>


        <!-- FORM -->

        <div class="form-container">


            <%

                String error = request.getParameter("error");

                if (error != null && !error.trim().isEmpty()) {

            %>

                <div class="message error">

                    <%= error %>

                </div>

            <%

                }

            %>


            <form action="<%= request.getContextPath() %>/NGORegistrationServlet"
                  method="post">


                <!-- =========================
                     NGO INFORMATION
                     ========================= -->

                <div class="section-title">

                    NGO Information

                </div>


                <!-- NGO NAME + REGISTRATION NUMBER -->

                <div class="form-row">


                    <!-- NGO NAME -->

                    <div class="form-group">

                        <label>

                            NGO Name

                            <span class="required">*</span>

                        </label>

                        <input
                            type="text"
                            name="ngoName"
                            placeholder="Enter NGO name"
                            required>

                    </div>


                    <!-- REGISTRATION NUMBER -->

                    <div class="form-group">

                        <label>

                            Registration Number

                            <span class="required">*</span>

                        </label>

                        <input
                            type="text"
                            name="registrationNumber"
                            placeholder="Enter registration number"
                            required>

                    </div>

                </div>


                <!-- EMAIL + PHONE -->

                <div class="form-row">


                    <!-- EMAIL -->

                    <div class="form-group">

                        <label>

                            Email

                            <span class="required">*</span>

                        </label>

                        <input
                            type="email"
                            name="email"
                            placeholder="Enter NGO email"
                            required>

                    </div>


                    <!-- PHONE -->

                    <div class="form-group">

                        <label>

                            Phone Number

                        </label>

                        <input
                            type="tel"
                            name="phone"
                            placeholder="Enter phone number">

                    </div>

                </div>


                <!-- CITY + STATE -->

                <div class="form-row">


                    <!-- CITY -->

                    <div class="form-group">

                        <label>
                            City
                        </label>

                        <input
                            type="text"
                            name="city"
                            placeholder="Enter city">

                    </div>


                    <!-- STATE -->

                    <div class="form-group">

                        <label>
                            State
                        </label>

                        <input
                            type="text"
                            name="state"
                            placeholder="Enter state">

                    </div>

                </div>


                <!-- ADDRESS -->

                <div class="form-row">

                    <div class="form-group full">

                        <label>
                            Address
                        </label>

                        <input
                            type="text"
                            name="address"
                            placeholder="Enter complete address">

                    </div>

                </div>


                <!-- NGO DESCRIPTION -->

                <div class="form-row">

                    <div class="form-group full">

                        <label>
                            NGO Description
                        </label>

                        <textarea
                            name="description"
                            placeholder="Tell us about your NGO"></textarea>

                    </div>

                </div>


                <!-- =========================
                     LOGIN INFORMATION
                     ========================= -->

                <div class="section-title"
                     style="margin-top: 25px;">

                    Login Information

                </div>


                <!-- PASSWORD + CONFIRM PASSWORD -->

                <div class="form-row">


                    <!-- PASSWORD -->

                    <div class="form-group">

                        <label>

                            Password

                            <span class="required">*</span>

                        </label>

                        <input
                            type="password"
                            name="password"
                            placeholder="Create password"
                            minlength="6"
                            required>

                    </div>


                    <!-- CONFIRM PASSWORD -->

                    <div class="form-group">

                        <label>

                            Confirm Password

                            <span class="required">*</span>

                        </label>

                        <input
                            type="password"
                            name="confirmPassword"
                            placeholder="Confirm password"
                            minlength="6"
                            required>

                    </div>

                </div>


                <!-- =========================
                     REGISTER BUTTON
                     ========================= -->

                <div class="button-container">

                    <button
                        type="submit"
                        class="register-btn">

                        Register NGO

                    </button>

                </div>


            </form>


            <!-- =========================
                 LOGIN LINK
                 ========================= -->

            <div class="login-text">

                Already registered?

                <a href="<%= request.getContextPath() %>/ngo-login.jsp">

                    NGO Login

                </a>

            </div>


        </div>

    </div>

</div>

<div class="footer">

     © 2026 Sahyog Foundation. All Rights Reserved. | Together, We Create Change.

</div>


</body>

</html>