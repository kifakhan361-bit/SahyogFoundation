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

@WebServlet("/ViewExpenditureServlet")
public class ViewExpenditureServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");

        if (idParam == null || idParam.trim().isEmpty()) {
            response.sendRedirect(
                    request.getContextPath() + "/expenditure.jsp?error=1");
            return;
        }

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            int id = Integer.parseInt(idParam.trim());

            con = DBConnection.getConnection();

            if (con == null) {
                throw new Exception("Database connection failed.");
            }

            /*
             * Get expenditure details + allocation details
             */
            String sql =
                    "SELECT e.id, e.ngo_name, e.cause_name, e.used_amount, " +
                    "e.expenditure_date, e.purpose, e.notes, " +
                    "e.allocation_id, e.request_id, e.status, " +
                    "COALESCE(fa.allocated_amount, 0) AS allocated_amount, " +
                    "COALESCE((" +
                    "SELECT SUM(e2.used_amount) " +
                    "FROM expenditures e2 " +
                    "WHERE e2.allocation_id = e.allocation_id" +
                    "), 0) AS total_expenditure " +
                    "FROM expenditures e " +
                    "LEFT JOIN fund_allocations fa " +
                    "ON e.allocation_id = fa.id " +
                    "WHERE e.id = ?";

            ps = con.prepareStatement(sql);
            ps.setInt(1, id);

            rs = ps.executeQuery();

            if (!rs.next()) {
                response.sendRedirect(
                        request.getContextPath() + "/expenditure.jsp?error=1");
                return;
            }

            BigDecimal allocatedAmount =
                    rs.getBigDecimal("allocated_amount");

            BigDecimal totalExpenditure =
                    rs.getBigDecimal("total_expenditure");

            if (allocatedAmount == null) {
                allocatedAmount = BigDecimal.ZERO;
            }

            if (totalExpenditure == null) {
                totalExpenditure = BigDecimal.ZERO;
            }

            BigDecimal remainingAmount =
                    allocatedAmount.subtract(totalExpenditure);

            if (remainingAmount.compareTo(BigDecimal.ZERO) < 0) {
                remainingAmount = BigDecimal.ZERO;
            }

            request.setAttribute("expenditureId", rs.getInt("id"));
            request.setAttribute("ngoName", rs.getString("ngo_name"));
            request.setAttribute("causeName", rs.getString("cause_name"));
            request.setAttribute("usedAmount",
                    rs.getBigDecimal("used_amount"));
            request.setAttribute("expenditureDate",
                    rs.getString("expenditure_date"));
            request.setAttribute("purpose",
                    rs.getString("purpose"));
            request.setAttribute("notes",
                    rs.getString("notes"));
            request.setAttribute("allocationId",
                    rs.getInt("allocation_id"));
            request.setAttribute("requestId",
                    rs.getInt("request_id"));
            request.setAttribute("status",
                    rs.getString("status"));

            request.setAttribute("allocatedAmount",
                    allocatedAmount);

            request.setAttribute("totalExpenditure",
                    totalExpenditure);

            request.setAttribute("remainingAmount",
                    remainingAmount);

            request.getRequestDispatcher(
                    "view-expenditure.jsp")
                    .forward(request, response);

        } catch (NumberFormatException e) {

            response.sendRedirect(
                    request.getContextPath() + "/expenditure.jsp?error=1");

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath() + "/expenditure.jsp?error=1");

        } finally {

            try {
                if (rs != null) rs.close();
            } catch (Exception e) {}

            try {
                if (ps != null) ps.close();
            } catch (Exception e) {}

            try {
                if (con != null) con.close();
            } catch (Exception e) {}
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        doGet(request, response);
    }
}