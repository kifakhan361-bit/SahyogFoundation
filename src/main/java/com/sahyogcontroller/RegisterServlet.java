package com.sahyogcontroller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // DEBUG
        System.out.println("====================================");
        System.out.println("===== REGISTER SERVLET CALLED =====");
        System.out.println("====================================");

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("fullName");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        // =========================
        // BASIC VALIDATION
        // =========================

        if (name == null || name.trim().isEmpty()
                || email == null || email.trim().isEmpty()
                || password == null || password.trim().isEmpty()
                || role == null || role.trim().isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/register.jsp?role="
                    + (role == null ? "" : role)
                    + "&error=missing"
            );
            return;
        }

        name = name.trim();
        email = email.trim();
        password = password.trim();
        role = role.trim().toUpperCase();

        // =========================
        // ROLE VALIDATION
        // =========================

        if (!"DONOR".equals(role) && !"NGO".equals(role)) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/login.jsp?error=invalidrole"
            );
            return;
        }

        Connection con = null;
        PreparedStatement checkPs = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            // =========================
            // DATABASE CONNECTION
            // =========================

            System.out.println("Connecting to database...");

            con = DBConnection.getConnection();

            if (con == null) {

                System.out.println("DATABASE CONNECTION FAILED");

                response.sendRedirect(
                        request.getContextPath()
                        + "/register.jsp?role="
                        + role
                        + "&error=db"
                );
                return;
            }

            System.out.println("Database connection successful.");

            // =========================
            // CHECK EMAIL
            // =========================

            String checkSql =
                    "SELECT id FROM users WHERE email = ? LIMIT 1";

            checkPs = con.prepareStatement(checkSql);
            checkPs.setString(1, email);

            rs = checkPs.executeQuery();

            if (rs.next()) {

                System.out.println("EMAIL ALREADY EXISTS: " + email);

                response.sendRedirect(
                        request.getContextPath()
                        + "/register.jsp?role="
                        + role
                        + "&error=email"
                );

                return;
            }

            // =========================
            // INSERT USER
            // =========================
            //
            // DATABASE COLUMNS:
            //
            // id
            // name
            // email
            // password
            // role
            //
            // username and mobile are NOT
            // stored because they are not
            // present in the users table.
            // =========================

            String sql =
                    "INSERT INTO users "
                    + "(name, email, password, role) "
                    + "VALUES (?, ?, ?, ?)";

            ps = con.prepareStatement(sql);

            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, password);
            ps.setString(4, role);

            System.out.println("Inserting user...");
            System.out.println("Name  : " + name);
            System.out.println("Email : " + email);
            System.out.println("Role  : " + role);

            int result = ps.executeUpdate();

            System.out.println("====================================");
            System.out.println("REGISTRATION RESULT: " + result);
            System.out.println("====================================");

            // =========================
            // SUCCESS
            // =========================

            if (result > 0) {

                System.out.println("REGISTRATION SUCCESSFUL");

                response.sendRedirect(
                        request.getContextPath()
                        + "/login.jsp?registered=1"
                );

                return;
            }

            // =========================
            // INSERT FAILED
            // =========================

            System.out.println("REGISTRATION INSERT FAILED");

            response.sendRedirect(
                    request.getContextPath()
                    + "/register.jsp?role="
                    + role
                    + "&error=insert"
            );

        } catch (SQLException e) {

            System.out.println("====================================");
            System.out.println("REGISTRATION DATABASE ERROR");
            System.out.println("====================================");

            System.out.println("Name  : " + name);
            System.out.println("Email : " + email);
            System.out.println("Role  : " + role);
            System.out.println("SQL Error: " + e.getMessage());

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/register.jsp?role="
                    + role
                    + "&error=1"
            );

        } catch (Exception e) {

            System.out.println("====================================");
            System.out.println("REGISTRATION FAILED");
            System.out.println("====================================");

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/register.jsp?role="
                    + role
                    + "&error=1"
            );

        } finally {

            // Close ResultSet
            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            // Close PreparedStatement
            try {
                if (checkPs != null) {
                    checkPs.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            // Close Connection
            try {
                if (con != null) {
                    con.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    // =========================
    // GET REQUEST
    // =========================

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.sendRedirect(
                request.getContextPath()
                + "/login.jsp"
        );
    }
}