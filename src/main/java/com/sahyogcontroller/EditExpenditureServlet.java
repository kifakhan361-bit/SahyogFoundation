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

@WebServlet("/EditExpenditureServlet")
public class EditExpenditureServlet extends HttpServlet {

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

            String sql =
                    "SELECT id, ngo_name, cause_name, used_amount, " +
                    "expenditure_date, purpose, notes, allocation_id, " +
                    "request_id, status " +
                    "FROM expenditures WHERE id = ?";

            ps = con.prepareStatement(sql);
            ps.setInt(1, id);

            rs = ps.executeQuery();

            if (!rs.next()) {
                response.sendRedirect(
                        request.getContextPath() + "/expenditure.jsp?error=1");
                return;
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

            request.getRequestDispatcher(
                    "edit-expenditure.jsp")
                    .forward(request, response);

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

        String idParam = request.getParameter("id");
        String amountStr = request.getParameter("amount");
        String expenditureDate =
                request.getParameter("expenditure_date");
        String purpose = request.getParameter("purpose");
        String notes = request.getParameter("description");

        Connection con = null;
        PreparedStatement ps = null;

        try {

            int id = Integer.parseInt(idParam.trim());

            BigDecimal newAmount =
                    new BigDecimal(amountStr.trim());

            con = DBConnection.getConnection();

            /*
             * Get allocation ID and current expenditure amount
             */
            String allocationSql =
                    "SELECT allocation_id, used_amount " +
                    "FROM expenditures WHERE id = ?";

            ps = con.prepareStatement(allocationSql);
            ps.setInt(1, id);

            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/expenditure.jsp?error=1");
                return;
            }

            int allocationId =
                    rs.getInt("allocation_id");

            BigDecimal oldAmount =
                    rs.getBigDecimal("used_amount");

            rs.close();
            ps.close();

            /*
             * Get allocated amount
             */
            String allocatedSql =
                    "SELECT allocated_amount " +
                    "FROM fund_allocations " +
                    "WHERE id = ?";

            ps = con.prepareStatement(allocatedSql);
            ps.setInt(1, allocationId);

            rs = ps.executeQuery();

            if (!rs.next()) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/expenditure.jsp?error=1");
                return;
            }

            BigDecimal allocatedAmount =
                    rs.getBigDecimal("allocated_amount");

            rs.close();
            ps.close();

            /*
             * Total expenditure excluding current record
             */
            String totalSql =
                    "SELECT COALESCE(SUM(used_amount), 0) " +
                    "FROM expenditures " +
                    "WHERE allocation_id = ? AND id <> ?";

            ps = con.prepareStatement(totalSql);
            ps.setInt(1, allocationId);
            ps.setInt(2, id);

            rs = ps.executeQuery();

            BigDecimal otherExpenditure = BigDecimal.ZERO;

            if (rs.next()) {
                otherExpenditure =
                        rs.getBigDecimal(1);
            }

            rs.close();
            ps.close();

            BigDecimal remainingAmount =
                    allocatedAmount.subtract(otherExpenditure);

            if (newAmount.compareTo(remainingAmount) > 0) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/expenditure.jsp?error=amount");
                return;
            }

            /*
             * Update expenditure
             */
            String updateSql =
                    "UPDATE expenditures SET " +
                    "used_amount = ?, " +
                    "expenditure_date = ?, " +
                    "purpose = ?, " +
                    "notes = ? " +
                    "WHERE id = ?";

            ps = con.prepareStatement(updateSql);

            ps.setBigDecimal(1, newAmount);
            ps.setString(2, expenditureDate);
            ps.setString(3, purpose);
            ps.setString(4, notes);
            ps.setInt(5, id);

            int updated = ps.executeUpdate();

            if (updated > 0) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/expenditure.jsp?success=updated");

            } else {

                response.sendRedirect(
                        request.getContextPath()
                        + "/expenditure.jsp?error=1");
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/expenditure.jsp?error=1");

        } finally {

            try {
                if (ps != null) ps.close();
            } catch (Exception e) {}

            try {
                if (con != null) con.close();
            } catch (Exception e) {}
        }
    }
}