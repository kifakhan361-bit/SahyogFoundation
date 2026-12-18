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

@WebServlet("/NGOExpenditureServlet")
public class NGOExpenditureServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                           HttpServletResponse response)
            throws ServletException, IOException {

        String ngoIdStr =
            request.getParameter("ngoId");

        String allocationIdStr =
            request.getParameter("allocationId");

        String amountStr =
            request.getParameter("amount");

        String expenseDate =
            request.getParameter("expenseDate");

        String description =
            request.getParameter("description");

        System.out.println("NGO EXPENDITURE SERVLET HIT");
        System.out.println("NGO ID = " + ngoIdStr);
        System.out.println("ALLOCATION ID = " + allocationIdStr);
        System.out.println("AMOUNT = " + amountStr);
        System.out.println("DATE = " + expenseDate);

        if (ngoIdStr == null ||
            allocationIdStr == null ||
            amountStr == null ||
            expenseDate == null ||
            description == null ||
            ngoIdStr.trim().isEmpty() ||
            allocationIdStr.trim().isEmpty() ||
            amountStr.trim().isEmpty() ||
            expenseDate.trim().isEmpty() ||
            description.trim().isEmpty()) {

            response.sendRedirect(
                request.getContextPath()
                + "/ngo-expenditure.jsp"
            );

            return;
        }

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            int ngoId =
                Integer.parseInt(
                    ngoIdStr.trim()
                );

            int allocationId =
                Integer.parseInt(
                    allocationIdStr.trim()
                );

            BigDecimal amount =
                new BigDecimal(
                    amountStr.trim()
                );

            if (amount.compareTo(BigDecimal.ZERO) <= 0) {

                throw new Exception(
                    "Expenditure amount must be greater than zero."
                );
            }

            con =
                DBConnection.getConnection();

            if (con == null) {

                throw new Exception(
                    "Database connection failed."
                );
            }


            /*
             * Check selected allocation belongs to this NGO
             * and calculate its remaining amount.
             */

            String allocationSql =
                "SELECT fa.allocated_amount, " +
                "       COALESCE(SUM(e.amount), 0) AS used_amount " +
                "FROM ngo_fund_allocations fa " +
                "LEFT JOIN ngo_expenditures e " +
                "ON fa.allocation_id = e.allocation_id " +
                "WHERE fa.allocation_id = ? " +
                "AND fa.ngo_id = ? " +
                "GROUP BY fa.allocation_id, fa.allocated_amount";

            ps =
                con.prepareStatement(
                    allocationSql
                );

            ps.setInt(1, allocationId);
            ps.setInt(2, ngoId);

            rs =
                ps.executeQuery();

            if (!rs.next()) {

                throw new Exception(
                    "Selected fund allocation was not found."
                );
            }

            BigDecimal allocatedAmount =
                rs.getBigDecimal(
                    "allocated_amount"
                );

            BigDecimal usedAmount =
                rs.getBigDecimal(
                    "used_amount"
                );

            rs.close();
            rs = null;

            ps.close();
            ps = null;

            if (allocatedAmount == null) {
                allocatedAmount =
                    BigDecimal.ZERO;
            }

            if (usedAmount == null) {
                usedAmount =
                    BigDecimal.ZERO;
            }

            BigDecimal remainingAmount =
                allocatedAmount.subtract(
                    usedAmount
                );


            /*
             * Allocation already fully used.
             */

            if (remainingAmount.compareTo(
                    BigDecimal.ZERO) <= 0) {

                throw new Exception(
                    "This allocation has no remaining funds."
                );
            }


            /*
             * Prevent expenditure greater than
             * remaining allocation amount.
             */

            if (amount.compareTo(
                    remainingAmount) > 0) {

                throw new Exception(
                    "Expenditure amount exceeds remaining allocation amount. "
                    + "Remaining amount: Rs. "
                    + remainingAmount
                );
            }


            /*
             * Save expenditure against the selected
             * real allocation.
             */

            String sql =
                "INSERT INTO ngo_expenditures " +
                "(ngo_id, allocation_id, amount, " +
                "expenditure_date, description) " +
                "VALUES (?, ?, ?, ?, ?)";

            ps =
                con.prepareStatement(sql);

            ps.setInt(1, ngoId);
            ps.setInt(2, allocationId);
            ps.setBigDecimal(3, amount);
            ps.setString(4, expenseDate);
            ps.setString(5, description.trim());

            int rows =
                ps.executeUpdate();

            System.out.println(
                "NGO EXPENDITURE ROWS INSERTED = "
                + rows
            );

            response.sendRedirect(
                request.getContextPath()
                + "/ngo-expenditure.jsp"
            );

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                request.getContextPath()
                + "/ngo-expenditure.jsp"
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