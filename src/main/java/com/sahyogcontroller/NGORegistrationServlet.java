package com.sahyogcontroller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/NGORegistrationServlet")
public class NGORegistrationServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String ngoName = request.getParameter("ngoName");
        String registrationNumber = request.getParameter("registrationNumber");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String city = request.getParameter("city");
        String state = request.getParameter("state");
        String description = request.getParameter("description");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        /* =========================
           BASIC VALIDATION
           ========================= */

        if (ngoName == null || ngoName.trim().isEmpty()
                || registrationNumber == null || registrationNumber.trim().isEmpty()
                || email == null || email.trim().isEmpty()
                || password == null || password.trim().isEmpty()
                || confirmPassword == null || confirmPassword.trim().isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-registration.jsp?error=Please fill all required fields."
            );
            return;
        }

        if (!password.equals(confirmPassword)) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-registration.jsp?error=Passwords do not match."
            );
            return;
        }

        if (password.length() < 6) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-registration.jsp?error=Password must be at least 6 characters."
            );
            return;
        }

        Connection con = null;
        PreparedStatement checkUser = null;
        PreparedStatement checkNGO = null;
        PreparedStatement insertUser = null;
        PreparedStatement insertNGO = null;
        ResultSet rs = null;

        try {

            con = DBConnection.getConnection();

            if (con == null) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/ngo-registration.jsp?error=Database connection failed."
                );
                return;
            }

            /* =========================
               CHECK EMAIL IN USERS
               ========================= */

            String checkUserSQL =
                    "SELECT id FROM users WHERE email = ?";

            checkUser = con.prepareStatement(checkUserSQL);

            checkUser.setString(1, email.trim());

            rs = checkUser.executeQuery();

            if (rs.next()) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/ngo-registration.jsp?error=Email already registered."
                );
                return;
            }

            rs.close();
            checkUser.close();


            /* =========================
               CHECK NGO REGISTRATION NUMBER
               ========================= */

            String checkNGOSQL =
                    "SELECT ngo_id FROM ngos WHERE registration_number = ?";

            checkNGO = con.prepareStatement(checkNGOSQL);

            checkNGO.setString(1, registrationNumber.trim());

            rs = checkNGO.executeQuery();

            if (rs.next()) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/ngo-registration.jsp?error=NGO registration number already exists."
                );
                return;
            }

            rs.close();
            checkNGO.close();


            /* =========================
               START TRANSACTION
               ========================= */

            con.setAutoCommit(false);


            /* =========================
               INSERT INTO USERS
               ========================= */

            String insertUserSQL =
                    "INSERT INTO users "
                    + "(name, email, password, role) "
                    + "VALUES (?, ?, ?, ?)";

            insertUser = con.prepareStatement(
                    insertUserSQL,
                    java.sql.Statement.RETURN_GENERATED_KEYS
            );

            insertUser.setString(1, ngoName.trim());
            insertUser.setString(2, email.trim());
            insertUser.setString(3, password);
            insertUser.setString(4, "NGO");

            int userRows = insertUser.executeUpdate();

            if (userRows == 0) {

                con.rollback();

                response.sendRedirect(
                        request.getContextPath()
                        + "/ngo-registration.jsp?error=NGO registration failed."
                );
                return;
            }


            /* =========================
               GET GENERATED USER ID
               ========================= */

            rs = insertUser.getGeneratedKeys();

            int userId = 0;

            if (rs.next()) {
                userId = rs.getInt(1);
            }

            rs.close();
            insertUser.close();

            if (userId == 0) {

                con.rollback();

                response.sendRedirect(
                        request.getContextPath()
                        + "/ngo-registration.jsp?error=Unable to create user account."
                );
                return;
            }


            /* =========================
               INSERT INTO NGOS
               ========================= */

            String insertNGOSQL =
                    "INSERT INTO ngos "
                    + "(user_id, ngo_name, registration_number, email, phone, "
                    + "address, city, state, description, registration_date, "
                    + "verification_status) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

            insertNGO = con.prepareStatement(insertNGOSQL);

            insertNGO.setInt(1, userId);
            insertNGO.setString(2, ngoName.trim());
            insertNGO.setString(3, registrationNumber.trim());
            insertNGO.setString(4, email.trim());
            insertNGO.setString(5, phone);
            insertNGO.setString(6, address);
            insertNGO.setString(7, city);
            insertNGO.setString(8, state);
            insertNGO.setString(9, description);
            insertNGO.setDate(
                    10,
                    java.sql.Date.valueOf(LocalDate.now())
            );
            insertNGO.setString(11, "PENDING");

            int ngoRows = insertNGO.executeUpdate();

            if (ngoRows == 0) {

                con.rollback();

                response.sendRedirect(
                        request.getContextPath()
                        + "/ngo-registration.jsp?error=NGO registration failed."
                );
                return;
            }


            /* =========================
               COMMIT
               ========================= */

            con.commit();

            con.setAutoCommit(true);


            /* =========================
               SUCCESS
               ========================= */

            response.sendRedirect(
                    request.getContextPath()
                    + "/login.jsp?registered=1"
            );


        } catch (Exception e) {

            e.printStackTrace();

            try {

                if (con != null) {
                    con.rollback();
                }

            } catch (SQLException rollbackException) {

                rollbackException.printStackTrace();
            }

            response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-registration.jsp?error=Registration failed. Please try again."
            );


        } finally {

            try {

                if (rs != null) {
                    rs.close();
                }

                if (checkUser != null) {
                    checkUser.close();
                }

                if (checkNGO != null) {
                    checkNGO.close();
                }

                if (insertUser != null) {
                    insertUser.close();
                }

                if (insertNGO != null) {
                    insertNGO.close();
                }

                if (con != null) {
                    con.close();
                }

            } catch (SQLException e) {

                e.printStackTrace();
            }
        }
    }


    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.sendRedirect(
                request.getContextPath()
                + "/ngo-registration.jsp"
        );
    }
}