package com.sahyogcontroller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/DonationServlet")
public class DonationServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        // Login check
        if (session == null ||
                session.getAttribute("userEmail") == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
            return;
        }

        // Logged-in user details
        String sessionName =
                (String) session.getAttribute("userName");

        String sessionEmail =
                (String) session.getAttribute("userEmail");

        // Form values
        String donorName = request.getParameter("donorName");
        String amountParam = request.getParameter("amount");
        String paymentMethod = request.getParameter("paymentMethod");
        String causeName = request.getParameter("causeName");
        String purpose = request.getParameter("purpose");

        /*
         * Session ka name available hai to wahi use karo.
         * Email bhi session se hi liya jayega.
         */
        if (sessionName != null &&
                !sessionName.trim().isEmpty()) {

            donorName = sessionName;
        }

        String donorEmail = sessionEmail;

        // Basic validation
        if (donorName == null ||
                donorName.trim().isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/donation-form.jsp?error=1"
            );
            return;
        }

        if (amountParam == null ||
                amountParam.trim().isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/donation-form.jsp?error=1"
            );
            return;
        }

        if (paymentMethod == null ||
                paymentMethod.trim().isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/donation-form.jsp?error=1"
            );
            return;
        }

        if (purpose == null ||
                purpose.trim().isEmpty()) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/donation-form.jsp?error=1"
            );
            return;
        }

        double amount;

        try {

            amount = Double.parseDouble(amountParam);

        } catch (NumberFormatException e) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/donation-form.jsp?error=1"
            );
            return;
        }

        if (amount <= 0) {

            response.sendRedirect(
                    request.getContextPath()
                    + "/donation-form.jsp?error=1"
            );
            return;
        }

        Connection con = null;
        PreparedStatement ps = null;

        try {

            con = DBConnection.getConnection();

            if (con == null) {
                throw new Exception(
                        "Database connection failed."
                );
            }

            /*
             * NGO / ngoCause / request_id completely removed.
             *
             * Cause ko purpose ke saath store kar rahe hain.
             */
            String finalPurpose;

            if (causeName != null &&
                    !causeName.trim().isEmpty()) {

                finalPurpose =
                        causeName + " - " + purpose;

            } else {

                finalPurpose = purpose;
            }

            String sql =
                    "INSERT INTO donations "
                    + "(donor_name, donor_email, amount, "
                    + "donation_date, payment_method, purpose) "
                    + "VALUES (?, ?, ?, CURDATE(), ?, ?)";

            ps = con.prepareStatement(sql);

            ps.setString(1, donorName);
            ps.setString(2, donorEmail);
            ps.setDouble(3, amount);
            ps.setString(4, paymentMethod);
            ps.setString(5, finalPurpose);

            ps.executeUpdate();

            response.sendRedirect(
                    request.getContextPath()
                    + "/donation-success.jsp"
            );

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/donation-form.jsp?cause="
                    + java.net.URLEncoder.encode(
                            request.getParameter("cause"),
                            "UTF-8"
                    )
                    + "&error=1"
            );

        } finally {

            try {
                if (ps != null) {
                    ps.close();
                }
            } catch (Exception ignored) {
            }

            try {
                if (con != null) {
                    con.close();
                }
            } catch (Exception ignored) {
            }
        }
    }

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.sendRedirect(
                request.getContextPath()
                + "/donation-form.jsp"
        );
    }
}