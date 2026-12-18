<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Edit User - Sahyog Foundation</title>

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

/* MENU BUTTON */

.menu-btn {
    position: fixed;
    top: 20px;
    left: 20px;
    z-index: 1001;
    width: 46px;
    height: 46px;
    border: none;
    border-radius: 10px;
    background: #355E3B;
    cursor: pointer;
    box-shadow: 0 5px 15px rgba(0,0,0,0.15);

    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 5px;
}

.menu-btn span {
    width: 22px;
    height: 2px;
    background: #FFFFFF;
    border-radius: 2px;
}

/* SIDEBAR */

.sidebar {
    position: fixed;
    top: 0;
    left: -280px;
    width: 280px;
    height: 100vh;

    background: linear-gradient(180deg, #355E3B, #4E765A);

    z-index: 1000;
    padding: 85px 22px 22px;

    box-shadow: 5px 0 25px rgba(0,0,0,0.18);

    transition: 0.3s ease;

    display: flex;
    flex-direction: column;
}

.sidebar.active {
    left: 0;
}

.sidebar h2 {
    color: #FFFFFF;
    margin-bottom: 7px;
    font-size: 23px;
    font-weight: 800;
}

.sidebar p {
    color: #E4EFE4;
    margin-bottom: 17px;
    font-size: 13px;
    font-weight: 500;
}

.sidebar-divider {
    width: 100%;
    height: 2px;
    background: rgba(255,255,255,0.75);
    margin-bottom: 17px;
}

.sidebar-menu {
    flex: 1;
    overflow-y: auto;
}

.sidebar a {
    display: flex;
    align-items: center;
    gap: 13px;

    text-decoration: none;
    color: #F2F7F2;

    padding: 13px 15px;
    margin: 4px 0;

    border-radius: 9px;

    font-weight: 600;
    font-size: 14px;

    transition: 0.2s;
}

.sidebar a:hover {
    background: rgba(255,255,255,0.13);
    color: #FFFFFF;
}

.sidebar a.active {
    background: #E7F1E9;
    color: #355E3B;
}

/* SIDEBAR ICON */

.menu-icon {
    width: 21px;
    height: 21px;

    border: 1.8px solid currentColor;
    border-radius: 5px;

    display: inline-flex;
    align-items: center;
    justify-content: center;

    flex-shrink: 0;

    position: relative;
}

.users-icon::before,
.users-icon::after {
    content: "";
    position: absolute;

    border: 1.5px solid currentColor;
    border-radius: 50%;
}

.users-icon::before {
    width: 7px;
    height: 7px;
    top: 4px;
    left: 5px;
}

.users-icon::after {
    width: 6px;
    height: 6px;
    top: 5px;
    left: 11px;
}

/* LOGOUT */

.logout-wrapper {
    margin-top: 10px;
    padding-top: 15px;
    border-top: 2px solid rgba(255,255,255,0.45);
}

.logout-icon {
    border: none;
}

/* OVERLAY */

.overlay {
    display: none;
    position: fixed;
    inset: 0;
    background: rgba(0,0,0,0.35);
    z-index: 999;
}

.overlay.active {
    display: block;
}

/* NAVBAR */

nav {
    width: 100%;
    min-height: 98px;

    background: #FFFFFF;

    padding: 16px 6%;

    display: flex;
    justify-content: space-between;
    align-items: center;

    border-bottom: 1px solid #DCE5DC;

    box-shadow: 0 2px 12px rgba(53,94,59,0.06);
}

.brand {
    display: flex;
    align-items: center;

    gap: 16px;

    text-decoration: none;

    margin-left: 10px;
}

.brand-icon {
    width: 60px;
    height: 60px;

    border-radius: 50%;

    background: #E8F2E8;

    display: flex;
    align-items: center;
    justify-content: center;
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

.nav-links a {
    text-decoration: none;

    color: #355E3B;

    font-weight: 600;
    font-size: 14px;

    background: #EEF4EE;

    padding: 9px 15px;

    border-radius: 8px;

    border: 1px solid #D9E5D9;
}

/* MAIN */

.container {
    width: 88%;
    max-width: 900px;

    margin: 40px auto;
}

/* GREEN HEADER */

.welcome {
    position: relative;

    background: linear-gradient(
        135deg,
        #355E3B,
        #4F7D5A,
        #5F8D6E
    );

    border-radius: 20px;

    padding: 24px 30px 22px;

    margin-bottom: 28px;

    overflow: hidden;

    box-shadow: 0 10px 28px rgba(53,94,59,0.18);

    border: 1px solid #355E3B;
}

.welcome::after {
    content: "";

    position: absolute;

    width: 190px;
    height: 190px;

    right: -65px;
    top: -90px;

    border-radius: 50%;

    background: rgba(255,255,255,0.08);
}

.welcome::before {
    content: "";

    position: absolute;

    width: 6px;
    height: calc(100% - 34px);

    left: 0;
    top: 17px;

    background: #DCEBDD;

    border-radius: 0 5px 5px 0;
}

.welcome-content {
    position: relative;
    z-index: 2;
}

.welcome h1 {
    color: white;

    font-size: 31px;
    font-weight: 800;

    line-height: 1.2;

    margin-bottom: 7px;
}

.welcome p {
    color: #EDF5ED;

    font-size: 14px;

    line-height: 1.55;

    max-width: 900px;

    font-weight: 500;
}

.welcome-line {
    position: relative;

    z-index: 2;

    height: 2px;

    width: 100%;

    background: rgba(255,255,255,0.40);

    border-radius: 5px;

    margin-top: 16px;
}

/* FORM CARD */

.form-card {
    background: rgba(255,255,255,0.97);

    border-radius: 17px;

    padding: 30px;

    box-shadow: 0 7px 22px rgba(53,94,59,0.07);

    border: 1px solid #6E746F;
}

.form-title {
    color: #26352B;

    font-size: 22px;

    font-weight: 700;

    margin-bottom: 23px;

    padding-bottom: 17px;

    border-bottom: 1px solid #BFC5BF;
}

/* FORM */

.form-group {
    margin-bottom: 21px;
}

.form-group label {
    display: block;

    color: #526057;

    font-size: 13px;

    font-weight: 700;

    margin-bottom: 8px;
}

.form-group input,
.form-group select {
    width: 100%;

    height: 46px;

    border: 1px solid #BFC8BF;

    border-radius: 9px;

    background: #FFFFFF;

    color: #26352B;

    padding: 0 14px;

    font-size: 13px;

    outline: none;
}

.form-group input:focus,
.form-group select:focus {
    border-color: #5F8D6E;

    box-shadow:
        0 0 0 3px rgba(95,141,110,0.10);
}

.user-id-box {
    background: #F1F6F0;

    border: 1px solid #DCE6DC;

    border-radius: 9px;

    padding: 12px 14px;

    color: #355E3B;

    font-size: 13px;

    font-weight: 700;

    margin-bottom: 22px;
}

/* BUTTONS */

.form-actions {
    display: flex;

    justify-content: flex-end;

    gap: 10px;

    margin-top: 27px;

    padding-top: 20px;

    border-top: 1px solid #E0E6E0;
}

.btn {
    text-decoration: none;

    border: none;

    padding: 11px 20px;

    border-radius: 8px;

    font-size: 13px;

    font-weight: 700;

    cursor: pointer;
}

.cancel-btn {
    color: #355E3B;

    background: #EEF4EE;

    border: 1px solid #D5E1D5;
}

.save-btn {
    color: #FFFFFF;

    background: #355E3B;
}

.save-btn:hover {
    background: #4E765A;
}

.cancel-btn:hover {
    background: #E3ECE3;
}

/* FOOTER */

footer {
    text-align: center;

    padding: 30px;

    color: #718077;

    font-size: 13px;
}

/* RESPONSIVE */

@media (max-width: 600px) {

    nav {
        padding: 14px 5%;
        min-height: 90px;
    }

    .brand {
        margin-left: 55px;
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

    .container {
        width: 92%;
    }

    .welcome {
        padding: 21px 22px;
    }

    .welcome h1 {
        font-size: 25px;
    }

    .welcome p {
        font-size: 13px;
    }

    .form-card {
        padding: 21px;
    }

    .form-actions {
        flex-direction: column;
    }

    .btn {
        width: 100%;
        text-align: center;
    }
}

</style>

</head>

<body>

<!-- MENU BUTTON -->

<button class="menu-btn"
        onclick="toggleMenu()"
        aria-label="Open menu">

    <span></span>
    <span></span>
    <span></span>

</button>

<div class="overlay"
     id="overlay"
     onclick="toggleMenu()">
</div>

<!-- SIDEBAR -->

<div class="sidebar" id="sidebar">

    <h2>Sahyog Foundation</h2>

    <p>
        Admin Management Portal
    </p>

    <div class="sidebar-divider"></div>

    <div class="sidebar-menu">

        <a href="admin-dashboard.jsp">

            <span class="menu-icon"></span>

            Dashboard

        </a>

        <a href="user-management.jsp"
           class="active">

            <span class="menu-icon users-icon"></span>

            User Management

        </a>

        <a href="#">

            <span class="menu-icon"></span>

            NGO Verification

        </a>

        <a href="admin-cause-requests.jsp">

            <span class="menu-icon"></span>

            Cause Requests

        </a>

        <a href="admin-donation-history.jsp">
    <span class="menu-icon donation-icon"></span>
    Donations
</a>

        <a href="admin-fund-allocation.jsp">

            <span class="menu-icon"></span>

            Fund Allocation

        </a>

        <a href="expenditure.jsp">

            <span class="menu-icon"></span>

            Expenditure

        </a>

        <a href="reports.jsp">

            <span class="menu-icon"></span>

            Reports

        </a>

        <a href="activities.jsp">

            <span class="menu-icon"></span>

            Activities

        </a>

    </div>

    <div class="logout-wrapper">

        <a href="login.jsp">

            <span class="menu-icon logout-icon"></span>

            Logout

        </a>

    </div>

</div>

<!-- NAVBAR -->

<nav>

    <a href="index.jsp"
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

        <a href="login.jsp">
            Logout
        </a>

    </div>

</nav>

<!-- MAIN -->

<div class="container">

    <!-- HEADER -->

    <div class="welcome">

        <div class="welcome-content">

            <h1>
                Edit User
            </h1>

            <p>
                Update the selected user's account information and role.
                Make sure the details are accurate before saving changes.
            </p>

        </div>

        <div class="welcome-line"></div>

    </div>

    <!-- FORM -->

    <div class="form-card">

        <div class="form-title">
            User Account Details
        </div>

        <div class="user-id-box">

            User ID:
            #USR-<%= request.getAttribute("userId") %>

        </div>

        <form action="EditUserServlet"
              method="post">

            <input type="hidden"
                   name="id"
                   value="<%= request.getAttribute("userId") %>">

            <div class="form-group">

                <label for="name">
                    Full Name
                </label>

                <input type="text"
                       id="name"
                       name="name"
                       value="<%= request.getAttribute("userName") %>"
                       required>

            </div>

            <div class="form-group">

                <label for="email">
                    Email Address
                </label>

                <input type="email"
                       id="email"
                       name="email"
                       value="<%= request.getAttribute("userEmail") %>"
                       required>

            </div>

            <div class="form-group">

                <label for="role">
                    User Role
                </label>

                <select id="role"
                        name="role"
                        required>

                    <option value="ADMIN"
                        <%= "ADMIN".equalsIgnoreCase(
                            String.valueOf(
                                request.getAttribute("userRole")
                            )
                        ) ? "selected" : "" %>>

                        Admin

                    </option>

                    <option value="DONOR"
                        <%= "DONOR".equalsIgnoreCase(
                            String.valueOf(
                                request.getAttribute("userRole")
                            )
                        ) ? "selected" : "" %>>

                        Donor

                    </option>

                    <option value="NGO"
                        <%= "NGO".equalsIgnoreCase(
                            String.valueOf(
                                request.getAttribute("userRole")
                            )
                        ) ? "selected" : "" %>>

                        NGO

                    </option>

                </select>

            </div>

            <div class="form-actions">

                <a href="user-management.jsp"
                   class="btn cancel-btn">

                    Cancel

                </a>

                <button type="submit"
                        class="btn save-btn">

                    Save Changes

                </button>

            </div>

        </form>

    </div>

</div>

<!-- FOOTER -->

<footer>
    © 2026 Sahyog Foundation. All Rights Reserved. | Together, We Create Change.
</footer>

<script>

function toggleMenu() {

    document
        .getElementById("sidebar")
        .classList
        .toggle("active");

    document
        .getElementById("overlay")
        .classList
        .toggle("active");
}

</script>

</body>
</html>