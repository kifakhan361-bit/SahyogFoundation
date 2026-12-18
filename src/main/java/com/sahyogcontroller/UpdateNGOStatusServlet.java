package com.sahyogcontroller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/UpdateNGOStatusServlet")
public class UpdateNGOStatusServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");
        String status = request.getParameter("status");

        if (id == null || id.trim().isEmpty()
                || status == null || status.trim().isEmpty()) {

            response.sendRedirect(
                request.getContextPath()
                + "/ngo-verification.jsp?error=1"
            );
            return;
        }

        status = status.trim().toUpperCase();

        if (!status.equals("APPROVED")
                && !status.equals("REJECTED")) {

            response.sendRedirect(
                request.getContextPath()
                + "/ngo-verification.jsp?error=1"
            );
            return;
        }

        int userId;

        try {

            userId = Integer.parseInt(id);

        } catch (NumberFormatException e) {

            response.sendRedirect(
                request.getContextPath()
                + "/ngo-verification.jsp?error=1"
            );
            return;
        }

        Connection con = null;
        PreparedStatement updateUser = null;
        PreparedStatement updateNGO = null;

        try {

            con = DBConnection.getConnection();

            if (con == null) {
                throw new Exception("Database connection failed.");
            }

            /*
             * Transaction start
             */
            con.setAutoCommit(false);

            /*
             * 1. Update users table
             *
             * NGO ID shown on verification page is users.id
             */
            String userSql =
                "UPDATE users " +
                "SET verification_status = ? " +
                "WHERE id = ? " +
                "AND UPPER(role) = 'NGO'";

            updateUser = con.prepareStatement(userSql);

            updateUser.setString(1, status);
            updateUser.setInt(2, userId);

            int userResult = updateUser.executeUpdate();

            /*
             * If no NGO user found, rollback
             */
            if (userResult == 0) {

                con.rollback();

                response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-verification.jsp?error=1"
                );

                return;
            }

            /*
             * 2. Update ngos table also
             *
             * Some older NGO records may not exist in ngos table.
             * So this UPDATE is allowed to affect 0 rows.
             */
            String ngoSql =
                "UPDATE ngos " +
                "SET verification_status = ? " +
                "WHERE user_id = ?";

            updateNGO = con.prepareStatement(ngoSql);

            updateNGO.setString(1, status);
            updateNGO.setInt(2, userId);

            updateNGO.executeUpdate();

            /*
             * Both updates successful
             */
            con.commit();

            con.setAutoCommit(true);

            response.sendRedirect(
                request.getContextPath()
                + "/ngo-verification.jsp?updated=1"
            );

        } catch (Exception e) {

            e.printStackTrace();

            try {

                if (con != null) {
                    con.rollback();
                }

            } catch (Exception rollbackException) {

                rollbackException.printStackTrace();
            }

            response.sendRedirect(
                request.getContextPath()
                + "/ngo-verification.jsp?error=1"
            );

        } finally {

            try {

                if (updateUser != null) {
                    updateUser.close();
                }

            } catch (Exception e) {
            }

            try {

                if (updateNGO != null) {
                    updateNGO.close();
                }

            } catch (Exception e) {
            }

            try {

                if (con != null) {
                    con.close();
                }

            } catch (Exception e) {
            }
        }
    }
}