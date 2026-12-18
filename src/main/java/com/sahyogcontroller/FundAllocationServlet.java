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
import jakarta.servlet.http.HttpSession;

@WebServlet("/FundAllocationServlet")
public class FundAllocationServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request,
                           HttpServletResponse response)
            throws ServletException, IOException {

        String requestIdStr = request.getParameter("requestId");
        String allocatedAmountStr = request.getParameter("allocationAmount");
        String purpose = request.getParameter("purpose");
        String notes = request.getParameter("notes");

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            // -----------------------------
            // 1. Validate Request ID
            // -----------------------------
            if (requestIdStr == null
                    || requestIdStr.trim().isEmpty()) {

                throw new Exception("Request ID is missing.");
            }

            // -----------------------------
            // 2. Validate Allocation Amount
            // -----------------------------
            if (allocatedAmountStr == null
                    || allocatedAmountStr.trim().isEmpty()) {

                throw new Exception("Allocation amount is missing.");
            }

            int requestId =
                    Integer.parseInt(requestIdStr.trim());

            BigDecimal allocatedAmount =
                    new BigDecimal(allocatedAmountStr.trim());

            if (allocatedAmount.compareTo(BigDecimal.ZERO) <= 0) {

                throw new Exception(
                        "Allocation amount must be greater than zero.");
            }

            // -----------------------------
            // 3. Database Connection
            // -----------------------------
            con = DBConnection.getConnection();

            if (con == null) {
                throw new Exception(
                        "Database connection failed.");
            }

            // -----------------------------
            // 4. Get APPROVED NGO Funding Request
            // -----------------------------
            int ngoId = 0;
            String ngoName = "";
            String causeTitle = "";
            BigDecimal requestedAmount = BigDecimal.ZERO;

            String requestSql =
                    "SELECT fr.ngo_id, " +
                    "       n.ngo_name, " +
                    "       fr.cause_title, " +
                    "       fr.requested_amount " +
                    "FROM ngo_funding_requests fr " +
                    "INNER JOIN ngos n " +
                    "ON fr.ngo_id = n.ngo_id " +
                    "WHERE fr.request_id = ? " +
                    "AND UPPER(fr.status) = 'APPROVED'";

            ps = con.prepareStatement(requestSql);
            ps.setInt(1, requestId);

            rs = ps.executeQuery();

            if (!rs.next()) {

                throw new Exception(
                        "Approved NGO funding request not found for ID: "
                        + requestId);
            }

            ngoId =
                    rs.getInt("ngo_id");

            ngoName =
                    rs.getString("ngo_name");

            causeTitle =
                    rs.getString("cause_title");

            requestedAmount =
                    rs.getBigDecimal("requested_amount");

            rs.close();
            rs = null;

            ps.close();
            ps = null;

            if (requestedAmount == null) {
                requestedAmount = BigDecimal.ZERO;
            }

            // -----------------------------
            // 5. Find Already Allocated Amount
            // -----------------------------
            BigDecimal alreadyAllocated =
                    BigDecimal.ZERO;

            String allocatedSql =
                    "SELECT COALESCE(SUM(allocated_amount), 0) " +
                    "FROM ngo_fund_allocations " +
                    "WHERE request_id = ?";

            ps = con.prepareStatement(allocatedSql);
            ps.setInt(1, requestId);

            rs = ps.executeQuery();

            if (rs.next()) {

                alreadyAllocated =
                        rs.getBigDecimal(1);
            }

            rs.close();
            rs = null;

            ps.close();
            ps = null;

            if (alreadyAllocated == null) {
                alreadyAllocated = BigDecimal.ZERO;
            }

            // -----------------------------
            // 6. Calculate Remaining Amount
            // -----------------------------
            BigDecimal remainingAmount =
                    requestedAmount.subtract(alreadyAllocated);

            if (remainingAmount.compareTo(BigDecimal.ZERO) <= 0) {

                throw new Exception(
                        "This funding request has already been fully allocated.");
            }

            // -----------------------------
            // 7. Prevent Over Allocation
            // -----------------------------
            if (allocatedAmount.compareTo(remainingAmount) > 0) {

                throw new Exception(
                        "Allocation amount exceeds remaining request amount. "
                        + "Remaining amount: Rs. "
                        + remainingAmount);
            }

            // -----------------------------
            // 8. Get Admin User ID
            // -----------------------------
            Integer approvedBy = null;

            HttpSession session =
                    request.getSession(false);

            if (session != null) {

                Object userIdObj =
                        session.getAttribute("userId");

                if (userIdObj != null) {

                    try {
                        approvedBy =
                                Integer.parseInt(
                                        userIdObj.toString());
                    } catch (Exception ignored) {
                        approvedBy = null;
                    }
                }
            }

            // -----------------------------
            // 9. Prepare Remarks
            // -----------------------------
            String remarks = "";

            if (purpose != null && !purpose.trim().isEmpty()) {

                remarks =
                        "Purpose: "
                        + purpose.trim();
            }

            if (notes != null && !notes.trim().isEmpty()) {

                if (!remarks.isEmpty()) {
                    remarks += " | ";
                }

                remarks +=
                        "Notes: "
                        + notes.trim();
            }

            if (remarks.isEmpty()) {

                remarks =
                        "Fund allocated by Admin for "
                        + causeTitle;
            }

            // -----------------------------
            // 10. Insert into NGO Fund Allocations
            // -----------------------------
            String insertSql =
                    "INSERT INTO ngo_fund_allocations " +
                    "(request_id, ngo_id, allocated_amount, " +
                    "allocation_date, approved_by, remarks) " +
                    "VALUES (?, ?, ?, CURDATE(), ?, ?)";

            ps = con.prepareStatement(insertSql);

            ps.setInt(1, requestId);
            ps.setInt(2, ngoId);
            ps.setBigDecimal(3, allocatedAmount);

            if (approvedBy != null) {
                ps.setInt(4, approvedBy);
            } else {
                ps.setNull(
                        4,
                        java.sql.Types.INTEGER);
            }

            ps.setString(5, remarks);

            int rows =
                    ps.executeUpdate();

            ps.close();
            ps = null;

            // -----------------------------
            // 11. Success
            // -----------------------------
            if (rows > 0) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/admin-fund-allocation.jsp?success=1");

            } else {

                throw new Exception(
                        "Fund allocation INSERT did not create any record.");
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.setContentType(
                    "text/html;charset=UTF-8");

            response.getWriter().println(
                    "<html><body "
                    + "style='font-family:Arial;padding:40px;'>");

            response.getWriter().println(
                    "<h2 style='color:#355E3B;'>"
                    + "Fund Allocation Error"
                    + "</h2>");

            response.getWriter().println(
                    "<p><strong>Actual Error:</strong></p>");

            response.getWriter().println(
                    "<pre style='background:#f5f5f5;"
                    + "padding:20px;border-radius:8px;'>"
                    + escapeHtml(e.toString())
                    + "</pre>");

            response.getWriter().println(
                    "<p>Please go back and try again.</p>");

            response.getWriter().println(
                    "</body></html>");

        } finally {

            try {
                if (rs != null) {
                    rs.close();
                }
            } catch (Exception ignored) {
            }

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
                + "/admin-fund-allocation.jsp");
    }

    private String escapeHtml(String text) {

        if (text == null) {
            return "";
        }

        return text
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
}