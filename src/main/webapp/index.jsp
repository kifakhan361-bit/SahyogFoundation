<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Sahyog Foundation | Together We Can</title>

<style>

/* =========================================================
   BASIC RESET
========================================================= */

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

html {
    scroll-behavior: smooth;
    scroll-padding-top: 95px;
}

body {
    font-family: "Segoe UI", Arial, sans-serif;
    color: #26352B;
    background: linear-gradient(
        135deg,
        #F4F8F3 0%,
        #FAF6EC 100%
    );
    line-height: 1.6;
}


/* =========================================================
   NAVBAR
========================================================= */

.navbar {
    width: 100%;
    height: 82px;

    background: rgba(255, 255, 255, 0.94);

    border-bottom: 1px solid #DCE6DA;

    display: flex;
    align-items: center;
    justify-content: space-between;

    padding: 0 7%;

    position: sticky;
    top: 0;
    z-index: 1000;

    backdrop-filter: blur(12px);
}


/* =========================================================
   LOGO
========================================================= */

.logo {
    display: flex;
    align-items: center;
    gap: 12px;
}

.logo-icon {
    width: 48px;
    height: 48px;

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
    font-size: 23px;
    line-height: 1;
    font-weight: 700;
}

.logo-text span {
    display: block;

    font-size: 13px;
    color: #5F8D6E;

    font-weight: 600;

    margin-top: 5px;
}


/* =========================================================
   NAVIGATION
========================================================= */

.nav-links {
    display: flex;
    align-items: center;
    gap: 30px;
}

.nav-links a {
    text-decoration: none;

    color: #26352B;

    font-size: 15px;
    font-weight: 600;

    transition: 0.3s;
}

.nav-links a:hover {
    color: #5F8D6E;
}

.nav-links a.active {
    color: #355E3B;
    position: relative;
}

.nav-links a.active::after {
    content: "";

    position: absolute;

    left: 0;
    right: 0;

    bottom: -8px;

    height: 2px;

    background: #5F8D6E;

    border-radius: 5px;
}


/* =========================================================
   LOGIN BUTTON
========================================================= */

.login-btn {
    background: #5F8D6E;

    color: white !important;

    padding: 12px 20px;

    border-radius: 9px;

    box-shadow:
        0 5px 12px rgba(95, 141, 110, 0.20);
}

.login-btn:hover {
    background: #355E3B !important;

    transform: translateY(-1px);
}


/* =========================================================
   HERO / HOME
========================================================= */

.hero {
    width: 86%;

    margin: 35px auto 55px;

    min-height: 500px;

    border-radius: 22px;

    background: linear-gradient(
        110deg,
        #EDF6EE 0%,
        #FBF5E8 100%
    );

    border: 1px solid #D8E3D5;

    display: flex;
    align-items: center;
    justify-content: space-between;

    padding: 55px 60px;

    overflow: hidden;

    position: relative;

    box-shadow:
        0 10px 35px rgba(53, 94, 59, 0.06);
}


/* =========================================================
   HERO CONTENT
========================================================= */

.hero-content {
    width: 53%;
    z-index: 2;
}

.badge {
    display: inline-block;

    background: #E1EFE2;

    color: #355E3B;

    padding: 9px 18px;

    border-radius: 25px;

    font-size: 13px;

    font-weight: 700;

    margin-bottom: 20px;

    letter-spacing: 0.5px;
}

.hero h1 {
    font-size: 48px;

    line-height: 1.17;

    color: #355E3B;

    margin-bottom: 8px;

    font-weight: 750;
}

.hero h1 .dark {
    color: #26352B;
}

.hero p {
    font-size: 16px;

    line-height: 1.8;

    color: #536057;

    max-width: 570px;

    margin: 20px 0 28px;
}


/* =========================================================
   HERO BUTTONS
========================================================= */

.hero-buttons {
    display: flex;

    gap: 15px;

    align-items: center;
}

.btn-primary {
    text-decoration: none;

    background: #5F8D6E;

    color: white;

    padding: 14px 27px;

    border-radius: 9px;

    font-weight: 700;

    transition: 0.3s;

    box-shadow:
        0 5px 12px rgba(95, 141, 110, 0.18);
}

.btn-primary:hover {
    background: #355E3B;

    transform: translateY(-2px);
}

.btn-secondary {
    text-decoration: none;

    background: transparent;

    color: #355E3B;

    border: 1.5px solid #5F8D6E;

    padding: 13px 27px;

    border-radius: 9px;

    font-weight: 700;

    transition: 0.3s;
}

.btn-secondary:hover {
    background: #E8F2EA;
}


/* =========================================================
   HERO VISUAL
========================================================= */

.hero-visual {
    width: 42%;

    display: flex;

    justify-content: center;
    align-items: center;

    min-height: 390px;

    position: relative;
}

.hero-visual img {
    width: 420px;

    max-width: 100%;

    height: auto;

    display: block;

    object-fit: contain;

    filter:
        drop-shadow(
            0 12px 20px rgba(53, 94, 59, 0.08)
        );
}


/* =========================================================
   ABOUT SECTION
========================================================= */

.about-section {
    width: 86%;

    margin: 0 auto 55px;

    padding: 55px 50px;

    background: #FFFFFF;

    border: 2px solid #222222;

    border-radius: 18px;

    display: grid;

    grid-template-columns: 1.2fr 0.8fr;

    gap: 45px;

    align-items: center;

    box-shadow:
        0 8px 25px rgba(0, 0, 0, 0.05);
}

.section-label {
    display: inline-block;

    font-size: 13px;

    font-weight: 700;

    letter-spacing: 2px;

    color: #56705A;

    margin-bottom: 10px;
}

.about-section h2 {
    font-size: 35px;

    line-height: 1.25;

    color: #26352B;

    margin-bottom: 18px;
}

.about-section p {
    color: #68736B;

    font-size: 15px;

    line-height: 1.8;

    margin-bottom: 12px;
}

.about-box {
    background: #F4F8F3;

    border: 1px solid #D8DED8;

    border-radius: 15px;

    padding: 30px;
}

.about-box h3 {
    color: #355E3B;

    font-size: 21px;

    margin-bottom: 12px;
}


/* =========================================================
   STATS SECTION
========================================================= */

.stats-section {
    width: 86%;

    margin: 0 auto 55px;

    display: grid;

    grid-template-columns: repeat(3, 1fr);

    gap: 20px;
}

.stat-card {
    background: #FFFFFF;

    border: 1px solid #D8DED8;

    border-radius: 15px;

    padding: 28px 20px;

    text-align: center;

    box-shadow:
        0 5px 18px rgba(53, 94, 59, 0.04);
}

.stat-number {
    font-size: 32px;

    font-weight: 750;

    color: #355E3B;

    margin-bottom: 5px;
}

.stat-card p {
    color: #68736B;

    font-size: 14px;
}


/* =========================================================
   WHAT WE OFFER - OUTER SECTION
========================================================= */

.features-section {
    width: 86%;

    margin: 0 auto 55px;

    padding: 55px 45px;

    background: #FFFFFF;

    /* BLACK OUTER BORDER */
    border: 2px solid #222222;

    border-radius: 18px;

    box-shadow:
        0 8px 25px rgba(0, 0, 0, 0.05);
}


/* =========================================================
   SECTION HEADING
========================================================= */

.section-heading {
    text-align: center;

    margin-bottom: 40px;
}

.section-heading h2 {
    font-size: 34px;

    color: #26352B;

    margin-bottom: 12px;
}

.section-heading p {
    max-width: 680px;

    margin: auto;

    color: #68736B;

    font-size: 15px;
}


/* =========================================================
   FEATURE CARDS
========================================================= */

.features {
    display: grid;

    grid-template-columns: repeat(4, 1fr);

    gap: 18px;
}

.feature-card {
    background: #F7F9F6;

    border: 1px solid #D8DED8;

    border-radius: 15px;

    padding: 27px 22px;

    min-height: 190px;

    transition: 0.3s;

    box-shadow:
        0 5px 15px rgba(53, 94, 59, 0.03);
}

.feature-card:hover {
    transform: translateY(-5px);

    border-color: #9CAF9D;

    box-shadow:
        0 12px 28px rgba(53, 94, 59, 0.10);
}

.feature-icon {
    width: 53px;
    height: 53px;

    background: #E8F2EA;

    border-radius: 50%;

    display: flex;

    align-items: center;
    justify-content: center;

    font-size: 25px;

    margin-bottom: 15px;

    color: #355E3B;
}

.feature-card h3 {
    color: #355E3B;

    font-size: 18px;

    margin-bottom: 9px;
}

.feature-card p {
    color: #657068;

    line-height: 1.6;

    font-size: 14px;
}


/* =========================================================
   HOW IT WORKS SECTION
========================================================= */

.how-section {
    width: 86%;

    margin: 0 auto 55px;

    padding: 55px 45px;

    background: #FFFFFF;

    /* BLACK OUTER BORDER */
    border: 2px solid #222222;

    border-radius: 18px;

    box-shadow:
        0 8px 25px rgba(0, 0, 0, 0.05);
}

.how-section .section-heading {
    margin-bottom: 40px;
}


/* =========================================================
   HOW IT WORKS STEPS
========================================================= */

.steps {
    display: grid;

    grid-template-columns: repeat(3, 1fr);

    gap: 25px;
}

.step {
    background: #F7F9F6;

    border: 1px solid #D8DED8;

    border-radius: 15px;

    padding: 30px 22px;

    text-align: center;

    transition: 0.3s;
}

.step:hover {
    transform: translateY(-5px);

    box-shadow:
        0 10px 24px rgba(53, 94, 59, 0.08);
}

.step-number {
    width: 48px;
    height: 48px;

    margin: 0 auto 18px;

    border-radius: 50%;

    background: #26352B;

    color: #FFFFFF;

    display: flex;

    align-items: center;
    justify-content: center;

    font-weight: 700;

    font-size: 17px;
}

.step h3 {
    color: #355E3B;

    font-size: 19px;

    margin-bottom: 10px;
}

.step p {
    color: #68736B;

    font-size: 14px;

    line-height: 1.7;
}


/* =========================================================
   CTA SECTION
========================================================= */

.cta-section {
    width: 86%;

    margin: 0 auto 55px;

    padding: 55px 45px;

    text-align: center;

    background: linear-gradient(
        110deg,
        #355E3B 0%,
        #5F8D6E 100%
    );

    border-radius: 18px;

    color: white;

    box-shadow:
        0 10px 30px rgba(53, 94, 59, 0.12);
}

.cta-section h2 {
    font-size: 32px;

    margin-bottom: 12px;
}

.cta-section p {
    max-width: 700px;

    margin: 0 auto 25px;

    color: #EAF2EB;

    font-size: 15px;

    line-height: 1.7;
}

.cta-btn {
    display: inline-block;

    text-decoration: none;

    background: white;

    color: #355E3B;

    padding: 13px 28px;

    border-radius: 9px;

    font-weight: 700;

    transition: 0.3s;
}

.cta-btn:hover {
    transform: translateY(-2px);

    background: #F4F8F3;
}


/* =========================================================
   FOOTER / CONTACT
========================================================= */

.footer {
    width: 86%;

    margin: 0 auto 20px;

    background: #355E3B;

    color: white;

    border-radius: 17px;

    padding: 35px 42px 25px;

    box-shadow:
        0 10px 30px rgba(53, 94, 59, 0.12);
}

.footer-content {
    display: grid;

    grid-template-columns:
        1.3fr
        1.2fr
        1.2fr;

    gap: 35px;
}

.footer h3 {
    margin-bottom: 13px;

    font-size: 17px;
}

.footer p {
    color: #DCE9DD;

    font-size: 13px;

    line-height: 1.8;
}

.footer-brand h2 {
    font-size: 23px;

    margin-bottom: 7px;
}

.footer-bottom {
    margin-top: 28px;

    padding-top: 17px;

    border-top:
        1px solid rgba(255,255,255,0.20);

    display: flex;

    justify-content: center;

    text-align: center;

    font-size: 12px;

    color: #DCE9DD;
}


/* =========================================================
   RESPONSIVE - TABLET
========================================================= */

@media (max-width: 1100px) {

    .navbar {
        padding: 0 5%;
    }

    .nav-links {
        gap: 17px;
    }

    .hero {
        padding: 45px;
    }

    .hero h1 {
        font-size: 40px;
    }

    .features {
        grid-template-columns: repeat(2, 1fr);
    }

    .steps {
        grid-template-columns: repeat(2, 1fr);
    }

    .footer-content {
        grid-template-columns: repeat(2, 1fr);
    }
}


/* =========================================================
   RESPONSIVE - MOBILE
========================================================= */

@media (max-width: 800px) {

    .navbar {
        height: auto;

        min-height: 75px;

        padding: 15px 5%;
    }

    .nav-links {
        gap: 10px;
    }

    .nav-links a:not(.login-btn) {
        display: none;
    }

    .hero {
        flex-direction: column;

        text-align: center;

        padding: 40px 25px;

        min-height: auto;
    }

    .hero-content {
        width: 100%;
    }

    .hero h1 {
        font-size: 35px;
    }

    .hero p {
        margin-left: auto;
        margin-right: auto;
    }

    .hero-buttons {
        justify-content: center;
    }

    .hero-visual {
        width: 100%;

        min-height: 330px;

        margin-top: 15px;
    }

    .hero-visual img {
        width: 360px;
    }

    .about-section {
        grid-template-columns: 1fr;

        padding: 40px 25px;
    }

    .about-section h2 {
        font-size: 30px;
    }

    .stats-section {
        grid-template-columns: 1fr;
    }

    .features-section,
    .how-section {
        padding: 40px 20px;
    }

    .steps {
        grid-template-columns: 1fr;
    }

    .cta-section {
        padding: 45px 25px;
    }

    .footer-content {
        grid-template-columns: 1fr;
    }
}


/* =========================================================
   RESPONSIVE - SMALL MOBILE
========================================================= */

@media (max-width: 550px) {

    .logo-text h2 {
        font-size: 19px;
    }

    .logo-icon {
        width: 42px;
        height: 42px;
    }

    .login-btn {
        padding: 10px 14px;

        font-size: 13px !important;
    }

    .hero h1 {
        font-size: 30px;
    }

    .hero-buttons {
        flex-direction: column;

        width: 100%;
    }

    .btn-primary,
    .btn-secondary {
        width: 100%;

        text-align: center;
    }

    .features {
        grid-template-columns: 1fr;
    }

    .section-heading h2 {
        font-size: 28px;
    }

    .about-section {
        padding: 35px 20px;
    }

    .about-section h2 {
        font-size: 27px;
    }

    .footer {
        padding: 30px 25px 22px;
    }

    .footer-bottom {
        flex-direction: column;

        gap: 8px;

        text-align: center;
    }
}

</style>

</head>


<body>


<!-- =======================================================
     NAVBAR
======================================================== -->

<nav class="navbar">


    <!-- BRAND -->

    <div class="logo">

        <div class="logo-icon">
            ♥
        </div>

        <div class="logo-text">

            <h2>Sahyog</h2>

            <span>Foundation</span>

        </div>

    </div>


    <!-- NAVIGATION -->

    <div class="nav-links">


        <!-- HOME -->

        <a href="#home" class="active">
            Home
        </a>


        <!-- ABOUT -->

        <a href="#about-content">
            About
        </a>


        <!-- FEATURES -->

        <a href="#features">
            Features
        </a>


        <!-- CONTACT -->

        <a href="#contact">
            Contact
        </a>


        <!-- LOGIN -->

        <a href="login.jsp" class="login-btn">
            Login / Register
        </a>

    </div>

</nav>



<!-- =======================================================
     HOME / HERO
======================================================== -->

<section class="hero" id="home">


    <!-- LEFT SIDE -->

    <div class="hero-content">


        <span class="badge">
            TOGETHER WE CAN
        </span>


        <h1>

            Building a Better Tomorrow

            <br>

            <span class="dark">
                Through Transparency and Trust
            </span>

        </h1>


        <p>

            Sahyog Foundation is dedicated to connecting
            donors with verified NGOs and genuine social
            causes while ensuring transparent fund allocation,
            secure donations and responsible management.

        </p>


        <div class="hero-buttons">


            <a href="login.jsp" class="btn-primary">

                ♥ &nbsp; Donate Now

            </a>


            <a href="#about-content" class="btn-secondary">

                Learn More

            </a>


        </div>

    </div>



    <!-- RIGHT SIDE HERO IMAGE -->

    <div class="hero-visual">

        <img
            src="hero_visual.png"
            alt="Sahyog Foundation - Supporting People and NGOs">

    </div>


</section>



<!-- =======================================================
     ABOUT SECTION
======================================================== -->

<section class="about-section" id="about-content">


    <div>


        <span class="section-label">
            ABOUT SAHYOG
        </span>


        <h2>
            Connecting People With Purpose
        </h2>


        <p>

            Sahyog Foundation is designed to create
            a trusted platform where donors, NGOs and
            administrators can work together towards
            meaningful social causes.

        </p>


        <p>

            Our platform brings donation management,
            NGO participation and fund allocation
            together through a simple and transparent
            digital system.

        </p>


    </div>



    <div class="about-box">


        <h3>
            Our Commitment
        </h3>


        <p>

            We believe that every contribution should
            be managed responsibly. Sahyog brings donors
            and genuine organizations together while
            encouraging transparency, accountability
            and meaningful social impact.

        </p>


    </div>


</section>



<!-- =======================================================
     STATS
======================================================== -->

<section class="stats-section">


    <div class="stat-card">

        <div class="stat-number">
            100%
        </div>

        <p>
            Transparency Focus
        </p>

    </div>


    <div class="stat-card">

        <div class="stat-number">
            3
        </div>

        <p>
            Connected User Roles
        </p>

    </div>


    <div class="stat-card">

        <div class="stat-number">
            24/7
        </div>

        <p>
            Platform Accessibility
        </p>

    </div>


</section>



<!-- =======================================================
     WHAT WE OFFER
======================================================== -->

<section class="features-section" id="features">


    <div class="section-heading">


        <span class="section-label">
            WHAT WE OFFER
        </span>


        <h2>
            Everything Built Around Trust
        </h2>


        <p>

            A simple digital platform designed to connect
            donors, NGOs and administrators in one place.

        </p>


    </div>



    <div class="features">


        <!-- CARD 1 -->

        <div class="feature-card">


            <div class="feature-icon">
                ♥
            </div>


            <h3>
                Easy Donations
            </h3>


            <p>

                Simple and secure donation process
                to support genuine social causes.

            </p>


        </div>



        <!-- CARD 2 -->

        <div class="feature-card">


            <div class="feature-icon">
                ♟
            </div>


            <h3>
                Verified NGOs
            </h3>


            <p>

                NGO profiles and funding requests
                are reviewed for authenticity and
                transparency.

            </p>


        </div>



        <!-- CARD 3 -->

        <div class="feature-card">


            <div class="feature-icon">
                ◔
            </div>


            <h3>
                Fund Allocation
            </h3>


            <p>

                Available funds can be allocated
                to approved NGOs and social causes.

            </p>


        </div>



        <!-- CARD 4 -->

        <div class="feature-card">


            <div class="feature-icon">
                🔒
            </div>


            <h3>
                Secure & Safe
            </h3>


            <p>

                Authentication and controlled access
                help protect users and donation data.

            </p>


        </div>


    </div>


</section>



<!-- =======================================================
     HOW IT WORKS
======================================================== -->

<section class="how-section">


    <div class="section-heading">


        <span class="section-label">
            HOW IT WORKS
        </span>


        <h2>
            Simple Steps. Meaningful Impact.
        </h2>


        <p>

            Sahyog makes the process of connecting
            with social causes simple and transparent.

        </p>


    </div>



    <div class="steps">


        <!-- STEP 1 -->

        <div class="step">


            <div class="step-number">
                1
            </div>


            <h3>
                Register
            </h3>


            <p>

                Create an account as a donor or NGO
                and become part of the Sahyog Foundation
                platform.

            </p>


        </div>



        <!-- STEP 2 -->

        <div class="step">


            <div class="step-number">
                2
            </div>


            <h3>
                Connect
            </h3>


            <p>

                Donors can explore causes and NGOs
                can participate in meaningful social
                activities.

            </p>


        </div>



        <!-- STEP 3 -->

        <div class="step">


            <div class="step-number">
                3
            </div>


            <h3>
                Make an Impact
            </h3>


            <p>

                Donations and funds are managed
                through a transparent and responsible
                process.

            </p>


        </div>


    </div>


</section>



<!-- =======================================================
     CTA
======================================================== -->

<section class="cta-section">


    <h2>
        Be a Part of Positive Change
    </h2>


    <p>

        Whether you want to support a cause or
        represent an organization, Sahyog Foundation
        provides a platform where people can come
        together for meaningful social impact.

    </p>


    <a href="login.jsp" class="cta-btn">
        Get Started
    </a>


</section>



<!-- =======================================================
     FOOTER / CONTACT
======================================================== -->

<footer class="footer" id="contact">


    <div class="footer-content">


        <!-- BRAND -->

        <div class="footer-brand">


            <h2>
                Sahyog Foundation
            </h2>


            <p>

                Together we can build a better tomorrow
                through transparency, trust and responsible
                fund management.

            </p>


        </div>



        <!-- CONTACT -->

        <div>


            <h3>
                Connect With Us
            </h3>


            <p>
                ✉ info@sahyogfoundation.org
            </p>


            <p>
                ☎ +91 98765 43210
            </p>


            <p>
                📍 Mumbai, Maharashtra, India
            </p>


        </div>



        <!-- MISSION -->

        <div>


            <h3>
                Our Mission
            </h3>


            <p>

                Supporting genuine causes and promoting
                transparent donation and fund allocation
                for greater social impact.

            </p>


        </div>


    </div>



    <!-- FOOTER BOTTOM -->

    <div class="footer-bottom">

        © 2026 Sahyog Foundation.
        All Rights Reserved.
        &nbsp; | &nbsp;
        Together, We Create Change.

    </div>


</footer>


</body>

</html>