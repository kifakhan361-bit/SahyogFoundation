<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    String selectedRole = request.getParameter("role");

    if (selectedRole == null ||
        (!"DONOR".equalsIgnoreCase(selectedRole)
        && !"NGO".equalsIgnoreCase(selectedRole))) {

        response.sendRedirect("login.jsp");
        return;
    }

    selectedRole = selectedRole.toUpperCase();
%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Register - Sahyog Foundation</title>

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

    padding: 30px;

    color: #26352B;
}


/* =========================
   REGISTER CARD
========================= */

.register-card {
    width: 900px;
    max-width: 100%;

    background: white;

    border-radius: 20px;

    overflow: hidden;

    box-shadow:
        0 12px 35px rgba(53, 94, 59, 0.12);

    display: flex;
}


/* =========================
   LEFT PANEL
========================= */

.left-panel {
    width: 40%;

    background: #5F8D6E;

    color: white;

    padding: 45px 35px;

    display: flex;
    flex-direction: column;
    justify-content: center;
}

.left-panel h1 {
    font-size: 32px;
    margin-bottom: 18px;
}

.left-panel p {
    font-size: 15px;
    line-height: 1.7;

    opacity: 0.95;
}


/* =========================
   RIGHT PANEL
========================= */

.right-panel {
    width: 60%;

    padding: 40px;
}

.right-panel h2 {
    color: #355E3B;

    margin-bottom: 8px;

    font-size: 28px;
}

.subtitle {
    color: #6B756D;

    margin-bottom: 25px;

    font-size: 14px;
}


/* =========================
   SELECTED ROLE
========================= */

.selected-role {
    background: #F4F8F3;

    border: 1px solid #D6E3D8;

    color: #355E3B;

    padding: 11px 13px;

    border-radius: 9px;

    margin-bottom: 20px;

    font-size: 14px;

    font-weight: bold;
}


/* =========================
   FORM
========================= */

.form-row {
    display: flex;

    gap: 15px;
}

.form-group {
    flex: 1;

    margin-bottom: 17px;
}

label {
    display: block;

    margin-bottom: 7px;

    font-size: 14px;

    font-weight: bold;
}

input {
    width: 100%;

    padding: 12px 13px;

    border: 1px solid #D6DED7;

    border-radius: 9px;

    font-size: 14px;

    outline: none;

    background: #FAFCFA;
}

input:focus {
    border-color: #5F8D6E;

    box-shadow:
        0 0 0 3px rgba(95, 141, 110, 0.10);
}


/* =========================
   REGISTER BUTTON
========================= */

.register-btn {
    width: 100%;

    padding: 13px;

    border: none;

    border-radius: 9px;

    background: #5F8D6E;

    color: white;

    font-size: 16px;

    font-weight: bold;

    cursor: pointer;

    margin-top: 5px;

    transition: 0.3s;
}

.register-btn:hover {
    background: #355E3B;

    transform: translateY(-1px);
}

.register-btn:disabled {
    background: #9CAF9F;

    cursor: not-allowed;

    transform: none;
}


/* =========================
   LOGIN LINK
========================= */

.login-link {
    text-align: center;

    margin-top: 18px;

    font-size: 14px;
}

.login-link a {
    color: #5F8D6E;

    text-decoration: none;

    font-weight: bold;
}

.login-link a:hover {
    color: #355E3B;
}


/* =========================
   MESSAGE
========================= */

.form-message {
    display: none;

    padding: 11px 13px;

    margin-bottom: 18px;

    border-radius: 9px;

    font-size: 13px;
}


/* =========================
   RESPONSIVE
========================= */

@media (max-width: 700px) {

    body {
        padding: 15px;
    }

    .register-card {
        flex-direction: column;
    }

    .left-panel,
    .right-panel {
        width: 100%;
    }

    .left-panel {
        padding: 35px 30px;
    }

    .right-panel {
        padding: 30px 25px;
    }

    .form-row {
        flex-direction: column;

        gap: 0;
    }

}

</style>

</head>


<body>


<div class="register-card">


    <!-- =========================
         LEFT PANEL
    ========================== -->

    <div class="left-panel">

        <h1>
            Join Sahyog
        </h1>

        <p>
            Become a part of Sahyog Foundation and contribute
            towards meaningful causes. Register your account
            to connect with verified NGOs and donation activities.
        </p>

    </div>



    <!-- =========================
         RIGHT PANEL
    ========================== -->

    <div class="right-panel">

        <h2>
            Create Account
        </h2>

        <p class="subtitle">
            Fill in your details to register with Sahyog Foundation.
        </p>



        <!-- =========================
             SELECTED ROLE
        ========================== -->

        <div class="selected-role">

            <% if ("DONOR".equals(selectedRole)) { %>

                Registering as Donor

            <% } else { %>

                Registering as NGO

            <% } %>

        </div>



        <!-- =========================
             MESSAGE
        ========================== -->

        <div id="formMessage"
             class="form-message">
        </div>



        <!-- =========================
             REGISTRATION FORM
        ========================== -->

        <form
            action="<%= request.getContextPath() %>/RegisterServlet"
            method="post"
            id="registerForm"
            onsubmit="return validateRegistration();">


            <!-- ROLE AUTOMATICALLY SENT -->

            <input
                type="hidden"
                name="role"
                value="<%= selectedRole %>">



            <!-- =========================
                 FULL NAME + USERNAME
            ========================== -->

            <div class="form-row">


                <div class="form-group">

                    <label for="fullName">
                        Full Name
                    </label>

                    <input
                        type="text"
                        id="fullName"
                        name="fullName"
                        placeholder="Enter your full name"
                        autocomplete="name"
                        required>

                </div>



                <div class="form-group">

                    <label for="username">
                        Username
                    </label>

                    <input
                        type="text"
                        id="username"
                        name="username"
                        placeholder="Choose a username"
                        autocomplete="username"
                        required>

                </div>


            </div>



            <!-- =========================
                 EMAIL + MOBILE
            ========================== -->

            <div class="form-row">


                <div class="form-group">

                    <label for="email">
                        Email
                    </label>

                    <input
                        type="email"
                        id="email"
                        name="email"
                        placeholder="Enter your email"
                        autocomplete="email"
                        required>

                </div>



                <div class="form-group">

                    <label for="mobile">
                        Mobile Number
                    </label>

                    <input
                        type="tel"
                        id="mobile"
                        name="mobile"
                        placeholder="Enter mobile number"
                        maxlength="10"
                        pattern="[0-9]{10}"
                        autocomplete="tel"
                        required>

                </div>


            </div>



            <!-- =========================
                 PASSWORD
            ========================== -->

            <div class="form-group">

                <label for="password">
                    Password
                </label>

                <input
                    type="password"
                    id="password"
                    name="password"
                    placeholder="Create password"
                    minlength="6"
                    autocomplete="new-password"
                    required>

            </div>



            <!-- =========================
                 CREATE ACCOUNT
            ========================== -->

            <button
                type="submit"
                class="register-btn"
                id="registerButton">

                Create Account

            </button>


        </form>



        <!-- =========================
             LOGIN LINK
        ========================== -->

        <div class="login-link">

            Already have an account?

            <a href="<%= request.getContextPath() %>/login.jsp">
                Login
            </a>

        </div>


    </div>

</div>



<script>

/* =========================
   REGISTRATION VALIDATION
========================= */

function validateRegistration() {

    const fullName =
        document.getElementById("fullName").value.trim();

    const username =
        document.getElementById("username").value.trim();

    const email =
        document.getElementById("email").value.trim();

    const mobile =
        document.getElementById("mobile").value.trim();

    const password =
        document.getElementById("password").value;


    if (fullName === "") {

        alert("Please enter your full name.");

        return false;
    }


    if (username === "") {

        alert("Please enter a username.");

        return false;
    }


    if (email === "") {

        alert("Please enter your email.");

        return false;
    }


    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {

        alert("Please enter a valid email address.");

        return false;
    }


    if (!/^[0-9]{10}$/.test(mobile)) {

        alert("Please enter a valid 10-digit mobile number.");

        return false;
    }


    if (password.length < 6) {

        alert("Password must contain at least 6 characters.");

        return false;
    }


    /*
     * Prevent double clicking.
     */

    const button =
        document.getElementById("registerButton");

    button.disabled = true;

    button.textContent = "Creating Account...";


    /*
     * Allow the form to submit normally
     * to RegisterServlet.
     */

    return true;
}

</script>


</body>

</html>
