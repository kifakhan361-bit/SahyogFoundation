package com.sahyogcontroller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.sendRedirect(
                request.getContextPath() + "/login.jsp"
        );
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // =========================
        // GET LOGIN DETAILS
        // =========================

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        // =========================
        // CHECK EMPTY FIELDS
        // =========================

        if (username == null || password == null
                || username.trim().isEmpty()
                || password.trim().isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/login.jsp?error=1"
            );
            return;
        }

        username = username.trim();
        password = password.trim();

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            // =========================
            // DATABASE CONNECTION
            // =========================

            con = DBConnection.getConnection();

            if (con == null) {

                System.out.println("LOGIN ERROR: Database connection is NULL.");

                response.sendRedirect(
                        request.getContextPath()
                        + "/login.jsp?error=db"
                );
                return;
            }

            System.out.println("LOGIN DATABASE CONNECTED");

            // =========================
            // LOGIN QUERY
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
            // There is NO username column.
            //
            // Therefore login works using:
            // Name OR Email + Password
            // =========================

            String sql =
                    "SELECT id, name, email, password, role "
                    + "FROM users "
                    + "WHERE (name = ? OR email = ?) "
                    + "AND password = ? "
                    + "LIMIT 1";

            ps = con.prepareStatement(sql);

            ps.setString(1, username);
            ps.setString(2, username);
            ps.setString(3, password);

            rs = ps.executeQuery();

            // =========================
            // LOGIN SUCCESS
            // =========================

            if (rs.next()) {

                int userId = rs.getInt("id");
                String name = rs.getString("name");
                String userEmail = rs.getString("email");
                String role = rs.getString("role");

                System.out.println("====================================");
                System.out.println("LOGIN SUCCESSFUL");
                System.out.println("USER ID : " + userId);
                System.out.println("NAME    : " + name);
                System.out.println("EMAIL   : " + userEmail);
                System.out.println("ROLE    : " + role);
                System.out.println("====================================");

                // =========================
                // CREATE SESSION
                // =========================

                HttpSession session = request.getSession();

                session.setAttribute(
                        "userId",
                        userId
                );

                session.setAttribute(
                        "userName",
                        name
                );

                session.setAttribute(
                        "userEmail",
                        userEmail
                );

                session.setAttribute(
                        "userRole",
                        role
                );

                // =========================
                // ROLE BASED REDIRECT
                // =========================

                // ADMIN
                if ("ADMIN".equalsIgnoreCase(role)) {

                    response.sendRedirect(
                            request.getContextPath()
                            + "/admin-dashboard.jsp"
                    );

                // DONOR
                } else if ("DONOR".equalsIgnoreCase(role)) {

                    response.sendRedirect(
                            request.getContextPath()
                            + "/donor-dashboard.jsp"
                    );

                // NGO
                } else if ("NGO".equalsIgnoreCase(role)) {

                    response.sendRedirect(
                            request.getContextPath()
                            + "/ngo-dashboard.jsp"
                    );

                // UNKNOWN ROLE
                } else {

                    System.out.println(
                            "LOGIN ERROR: Unknown role = " + role
                    );

                    response.sendRedirect(
                            request.getContextPath()
                            + "/login.jsp?error=role"
                    );
                }

            } else {

                // =========================
                // INVALID LOGIN
                // =========================

                System.out.println(
                        "LOGIN FAILED: Invalid name/email or password."
                );

                response.sendRedirect(
                        request.getContextPath()
                        + "/login.jsp?error=1"
                );
            }

        } catch (Exception e) {

            System.out.println("====================================");
            System.out.println("LOGIN DATABASE ERROR");
            System.out.println("====================================");

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/login.jsp?error=db"
            );

        } finally {

            // =========================
            // CLOSE RESULTSET
            // =========================

            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            // =========================
            // CLOSE STATEMENT
            // =========================

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }

            // =========================
            // CLOSE CONNECTION
            // =========================

            try {
                if (con != null) {
                    con.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}