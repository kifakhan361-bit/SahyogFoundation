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

@WebServlet("/NGOFundingRequestServlet")
public class NGOFundingRequestServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        System.out.println("NGO FUNDING REQUEST SERVLET HIT");

        HttpSession session = request.getSession(false);

        if (session == null) {
            response.sendRedirect(
                request.getContextPath() + "/ngo-login.jsp"
            );
            return;
        }

        String userRole =
            (String) session.getAttribute("userRole");

        Integer userIdObj =
            (Integer) session.getAttribute("userId");

        if (userRole == null
                || !"NGO".equalsIgnoreCase(userRole)
                || userIdObj == null) {

            response.sendRedirect(
                request.getContextPath() + "/ngo-login.jsp"
            );
            return;
        }

        int userId = userIdObj;

        String purpose =
            request.getParameter("purpose");

        String amountStr =
            request.getParameter("amount");

        String description =
            request.getParameter("description");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            con = DBConnection.getConnection();

            if (con == null) {
                response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-funding-requests.jsp?error=1"
                );
                return;
            }

            // Get NGO ID
            String ngoSql =
                "SELECT ngo_id " +
                "FROM ngos " +
                "WHERE user_id = ?";

            ps = con.prepareStatement(ngoSql);
            ps.setInt(1, userId);

            rs = ps.executeQuery();

            int ngoId = 0;

            if (rs.next()) {
                ngoId = rs.getInt("ngo_id");
            }

            rs.close();
            ps.close();

            if (ngoId <= 0) {

                response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-funding-requests.jsp?error=ngo"
                );
                return;
            }

            // Validate amount
            double amount;

            try {

                amount = Double.parseDouble(amountStr);

            } catch (Exception e) {

                response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-funding-requests.jsp?error=amount"
                );
                return;
            }

            // Insert request using ACTUAL database columns
            String insertSql =
                "INSERT INTO ngo_funding_requests " +
                "(ngo_id, cause_title, cause_description, requested_amount, request_date, status) " +
                "VALUES (?, ?, ?, ?, CURDATE(), 'PENDING')";

            ps = con.prepareStatement(insertSql);

            ps.setInt(1, ngoId);
            ps.setString(2, purpose);
            ps.setString(3, description);
            ps.setDouble(4, amount);

            int rows = ps.executeUpdate();

            if (rows > 0) {

                System.out.println(
                    "FUNDING REQUEST INSERTED SUCCESSFULLY"
                );

                response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-funding-requests.jsp?success=1"
                );

            } else {

                System.out.println(
                    "FUNDING REQUEST INSERT FAILED"
                );

                response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-funding-requests.jsp?error=1"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                request.getContextPath()
                + "/ngo-funding-requests.jsp?error=1"
            );

        } finally {

            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception e) {
            }

            try {
                if (ps != null) {
                    ps.close();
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