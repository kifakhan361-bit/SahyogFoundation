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

@WebServlet("/NGOLoginServlet")
public class NGOLoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                           HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // Basic validation
        if (email == null || email.trim().isEmpty()
                || password == null || password.trim().isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-login.jsp?error=Please enter email and password."
            );

            return;
        }

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            // Database connection
            con = DBConnection.getConnection();

            if (con == null) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/ngo-login.jsp?error=Database connection failed."
                );

                return;
            }

            // Check NGO login
            String sql =
                    "SELECT id, name, email, role "
                    + "FROM users "
                    + "WHERE email = ? "
                    + "AND password = ? "
                    + "AND role = 'NGO'";

            ps = con.prepareStatement(sql);

            ps.setString(1, email.trim());
            ps.setString(2, password);

            rs = ps.executeQuery();

            // Login successful
            if (rs.next()) {

                int userId = rs.getInt("id");
                String name = rs.getString("name");
                String userEmail = rs.getString("email");
                String role = rs.getString("role");

                HttpSession session = request.getSession();

                session.setAttribute("userId", userId);
                session.setAttribute("userName", name);
                session.setAttribute("userEmail", userEmail);
                session.setAttribute("userRole", role);

                // Go to NGO Dashboard
                response.sendRedirect(
                        request.getContextPath()
                        + "/ngo-dashboard.jsp"
                );

            } else {

                // Login failed
                response.sendRedirect(
                        request.getContextPath()
                        + "/ngo-login.jsp?error=Invalid NGO email or password."
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-login.jsp?error=Something went wrong. Please try again."
            );

        } finally {

            try {

                if (rs != null) {
                    rs.close();
                }

                if (ps != null) {
                    ps.close();
                }

                if (con != null) {
                    con.close();
                }

            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.sendRedirect(
                request.getContextPath()
                + "/ngo-login.jsp"
        );
    }
}