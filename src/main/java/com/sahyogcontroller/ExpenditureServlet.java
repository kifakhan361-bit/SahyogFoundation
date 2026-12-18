package com.sahyogcontroller;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ExpenditureServlet")
public class ExpenditureServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String ngoName = request.getParameter("ngo_name");
        String causeName = request.getParameter("cause_name");
        String amount = request.getParameter("amount");
        String expenditureDate = request.getParameter("expenditure_date");
        String purpose = request.getParameter("purpose");
        String description = request.getParameter("description");

        Connection con = null;
        PreparedStatement allocationPs = null;
        PreparedStatement expenditurePs = null;
        ResultSet rs = null;

        try {

            // Get database connection
            con = DBConnection.getConnection();

            if (con == null) {
                throw new Exception("Database connection failed.");
            }

            // Validate required fields
            if (ngoName == null || ngoName.trim().isEmpty()
                    || causeName == null || causeName.trim().isEmpty()
                    || amount == null || amount.trim().isEmpty()
                    || expenditureDate == null || expenditureDate.trim().isEmpty()
                    || purpose == null || purpose.trim().isEmpty()) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/expenditure.jsp?error=1"
                );

                return;
            }

            BigDecimal expenditureAmount =
                    new BigDecimal(amount.trim());

            if (expenditureAmount.compareTo(BigDecimal.ZERO) <= 0) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/expenditure.jsp?error=1"
                );

                return;
            }

            /*
             * Find matching fund allocation.
             *
             * Keep the original working logic:
             * match using NGO name + cause name.
             */
            String allocationSql =
                    "SELECT id, request_id, allocated_amount " +
                    "FROM fund_allocations " +
                    "WHERE LOWER(TRIM(ngo_name)) = LOWER(TRIM(?)) " +
                    "AND LOWER(TRIM(cause_name)) = LOWER(TRIM(?)) " +
                    "AND UPPER(TRIM(status)) = 'ALLOCATED' " +
                    "ORDER BY id DESC " +
                    "LIMIT 1";

            allocationPs = con.prepareStatement(allocationSql);

            allocationPs.setString(1, ngoName);
            allocationPs.setString(2, causeName);

            rs = allocationPs.executeQuery();

            if (!rs.next()) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/expenditure.jsp?error=noallocation"
                );

                return;
            }

            int allocationId = rs.getInt("id");
            int requestId = rs.getInt("request_id");

            BigDecimal allocatedAmount =
                    rs.getBigDecimal("allocated_amount");

            rs.close();
            rs = null;

            allocationPs.close();
            allocationPs = null;

            /*
             * Check how much has already been spent
             * from this allocation.
             */
            String usedSql =
                    "SELECT COALESCE(SUM(used_amount), 0) AS used_amount " +
                    "FROM expenditures " +
                    "WHERE allocation_id = ?";

            PreparedStatement usedPs =
                    con.prepareStatement(usedSql);

            usedPs.setInt(1, allocationId);

            ResultSet usedRs =
                    usedPs.executeQuery();

            BigDecimal alreadyUsed =
                    BigDecimal.ZERO;

            if (usedRs.next()) {

                alreadyUsed =
                        usedRs.getBigDecimal("used_amount");

                if (alreadyUsed == null) {
                    alreadyUsed = BigDecimal.ZERO;
                }
            }

            usedRs.close();
            usedPs.close();

            /*
             * Calculate remaining allocation.
             */
            BigDecimal remainingAmount =
                    allocatedAmount.subtract(alreadyUsed);

            /*
             * Do not allow expenditure greater than
             * the remaining allocated fund.
             */
            if (expenditureAmount.compareTo(remainingAmount) > 0) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/expenditure.jsp?error=exceed"
                );

                return;
            }

            /*
             * Insert expenditure.
             */
            String expenditureSql =
                    "INSERT INTO expenditures " +
                    "(allocation_id, request_id, ngo_name, cause_name, " +
                    "used_amount, expenditure_date, purpose, notes, status) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'RECORDED')";

            expenditurePs =
                    con.prepareStatement(expenditureSql);

            expenditurePs.setInt(1, allocationId);
            expenditurePs.setInt(2, requestId);
            expenditurePs.setString(3, ngoName.trim());
            expenditurePs.setString(4, causeName.trim());
            expenditurePs.setBigDecimal(5, expenditureAmount);
            expenditurePs.setString(6, expenditureDate);
            expenditurePs.setString(7, purpose.trim());

            if (description != null) {
                expenditurePs.setString(8, description.trim());
            } else {
                expenditurePs.setString(8, "");
            }

            expenditurePs.executeUpdate();

            /*
             * Successfully saved.
             */
            response.sendRedirect(
                    request.getContextPath()
                    + "/expenditure.jsp?success=1"
            );

        } catch (NumberFormatException e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/expenditure.jsp?error=1"
            );

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/expenditure.jsp?error=1"
            );

        } finally {

            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception e) {
            }

            try {
                if (allocationPs != null) {
                    allocationPs.close();
                }
            } catch (Exception e) {
            }

            try {
                if (expenditurePs != null) {
                    expenditurePs.close();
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

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.sendRedirect(
                request.getContextPath()
                + "/expenditure.jsp"
        );
    }
}