<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>View User - Sahyog Foundation</title>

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
}

.sidebar a:hover {
    background: rgba(255,255,255,0.13);
}

.sidebar a.active {
    background: #E7F1E9;
    color: #355E3B;
}

.menu-icon {
    width: 21px;
    height: 21px;
    border: 1.8px solid currentColor;
    border-radius: 5px;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    flex-shrink: 0;
}

.users-icon {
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

.logout-wrapper {
    margin-top: 10px;
    padding-top: 15px;
    border-top: 2px solid rgba(255,255,255,0.45);
}

.logout-icon {
    border: none;
}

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

nav {
    width: 100%;
    min-height: 98px;
    background: #FFFFFF;
    padding: 16px 6%;
    display: flex;
    justify-content: space-between;
    align-items: center;
    border-bottom: 1px solid #DCE5DC;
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
    transform: rotate(-45deg);
    border-radius: 3px;
    position: relative;
}

.brand-heart::before,
.brand-heart::after {
    content: "";
    position: absolute;
    width: 18px;
    height: 18px;
    background: #355E3B;
    border-radius: 50%;
}

.brand-heart::before {
    top: -9px;
    left: 0;
}

.brand-heart::after {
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
}

.container {
    width: 88%;
    max-width: 900px;
    margin: 40px auto;
}

.welcome {
    background: linear-gradient(135deg, #355E3B, #4F7D5A, #5F8D6E);
    border-radius: 20px;
    padding: 24px 30px 22px;
    margin-bottom: 28px;
    box-shadow: 0 10px 28px rgba(53,94,59,0.18);
    position: relative;
    overflow: hidden;
}

.welcome h1 {
    color: white;
    font-size: 31px;
    font-weight: 800;
    margin-bottom: 7px;
}

.welcome p {
    color: #EDF5ED;
    font-size: 14px;
    line-height: 1.55;
}

.welcome-line {
    height: 2px;
    background: rgba(255,255,255,0.4);
    margin-top: 16px;
}

.user-card {
    background: #FFFFFF;
    border: 1px solid #6E746F;
    border-radius: 17px;
    padding: 30px;
    box-shadow: 0 7px 22px rgba(53,94,59,0.07);
}

.card-title {
    font-size: 21px;
    color: #26352B;
    font-weight: 700;
    margin-bottom: 22px;
    padding-bottom: 15px;
    border-bottom: 1px solid #BFC5BF;
}

.detail-row {
    display: grid;
    grid-template-columns: 180px 1fr;
    gap: 20px;
    padding: 17px 0;
    border-bottom: 1px solid #E0E6E0;
}

.detail-label {
    color: #66736A;
    font-size: 13px;
    font-weight: 700;
}

.detail-value {
    color: #26352B;
    font-size: 14px;
    font-weight: 600;
}

.role-badge,
.status-badge {
    display: inline-block;
    padding: 7px 12px;
    border-radius: 15px;
    background: #E7F2E9;
    color: #355E3B;
    border: 1px solid #CFE1D1;
    font-size: 11px;
    font-weight: bold;
}

.actions {
    margin-top: 25px;
    display: flex;
    gap: 10px;
}

.btn {
    text-decoration: none;
    padding: 11px 18px;
    border-radius: 8px;
    font-size: 13px;
    font-weight: 700;
}

.back-btn {
    background: #EEF4EE;
    color: #355E3B;
    border: 1px solid #D5E1D5;
}

.edit-btn {
    background: #355E3B;
    color: #FFFFFF;
}

footer {
    text-align: center;
    padding: 30px;
    color: #718077;
    font-size: 13px;
}

@media (max-width: 600px) {
    .container {
        width: 92%;
    }

    .detail-row {
        grid-template-columns: 1fr;
        gap: 6px;
    }

    .brand-name {
        font-size: 24px;
    }
}
</style>
</head>

<body>

<button class="menu-btn" onclick="toggleMenu()">
    <span></span>
    <span></span>
    <span></span>
</button>

<div class="overlay" id="overlay" onclick="toggleMenu()"></div>

<div class="sidebar" id="sidebar">

    <h2>Sahyog Foundation</h2>
    <p>Admin Management Portal</p>

    <div class="sidebar-divider"></div>

    <div class="sidebar-menu">

        <a href="admin-dashboard.jsp">
            <span class="menu-icon"></span>
            Dashboard
        </a>

        <a href="user-management.jsp" class="active">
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

        <a href="donation-history.jsp">
            <span class="menu-icon"></span>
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

<nav>

    <a href="index.jsp" class="brand">

        <div class="brand-icon">
            <div class="brand-heart"></div>
        </div>

        <div class="brand-text">
            <div class="brand-name">Sahyog</div>
            <div class="brand-subtitle">Foundation</div>
        </div>

    </a>

    <div class="nav-links">
        <a href="login.jsp">Logout</a>
    </div>

</nav>

<div class="container">

    <div class="welcome">

        <h1>View User</h1>

        <p>
            View complete information of the selected Sahyog Foundation user account.
        </p>

        <div class="welcome-line"></div>

    </div>

    <div class="user-card">

        <div class="card-title">
            User Information
        </div>

        <div class="detail-row">
            <div class="detail-label">User ID</div>
            <div class="detail-value">
                #USR-<%= request.getAttribute("userId") %>
            </div>
        </div>

        <div class="detail-row">
            <div class="detail-label">Full Name</div>
            <div class="detail-value">
                <%= request.getAttribute("userName") %>
            </div>
        </div>

        <div class="detail-row">
            <div class="detail-label">Email Address</div>
            <div class="detail-value">
                <%= request.getAttribute("userEmail") %>
            </div>
        </div>

        <div class="detail-row">
            <div class="detail-label">Role</div>
            <div class="detail-value">
                <span class="role-badge">
                    <%= request.getAttribute("userRole") %>
                </span>
            </div>
        </div>

        <div class="detail-row">
            <div class="detail-label">Account Status</div>
            <div class="detail-value">
                <span class="status-badge">
                    Active
                </span>
            </div>
        </div>

        <div class="actions">

            <a href="user-management.jsp" class="btn back-btn">
                Back to User Management
            </a>

            <a href="EditUserServlet?id=<%= request.getAttribute("userId") %>"
               class="btn edit-btn">
                Edit User
            </a>

        </div>

    </div>

</div>

<footer>
    © 2026 Sahyog Foundation. All Rights Reserved. | Together, We Create Change.
</footer>

<script>
function toggleMenu() {
    document.getElementById("sidebar").classList.toggle("active");
    document.getElementById("overlay").classList.toggle("active");
}
</script>

</body>
</html>