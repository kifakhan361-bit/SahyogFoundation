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

@WebServlet("/ApproveNGOFundingRequestServlet")
public class ApproveNGOFundingRequestServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");

        System.out.println("APPROVE SERVLET HIT - ID = " + id);

        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect(
                request.getContextPath()
                + "/admin-cause-requests.jsp"
            );
            return;
        }

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {

            int requestId = Integer.parseInt(id.trim());

            con = DBConnection.getConnection();

            if (con == null) {
                throw new Exception("Database connection failed.");
            }

            /*
             * Get NGO ID and requested amount
             */
            String requestSql =
                "SELECT ngo_id, requested_amount " +
                "FROM ngo_funding_requests " +
                "WHERE request_id = ?";

            ps = con.prepareStatement(requestSql);
            ps.setInt(1, requestId);

            rs = ps.executeQuery();

            if (!rs.next()) {
                throw new Exception(
                    "Funding request not found."
                );
            }

            int ngoId = rs.getInt("ngo_id");

            BigDecimal requestedAmount =
                rs.getBigDecimal("requested_amount");

            rs.close();
            rs = null;

            ps.close();
            ps = null;

            if (requestedAmount == null ||
                requestedAmount.compareTo(BigDecimal.ZERO) <= 0) {

                throw new Exception(
                    "Requested amount is invalid."
                );
            }

            /*
             * Approve Cause Request
             */
            String approveSql =
                "UPDATE ngo_funding_requests " +
                "SET status = 'APPROVED', " +
                "admin_remark = 'Request approved by Admin', " +
                "reviewed_date = CURDATE() " +
                "WHERE request_id = ?";

            ps = con.prepareStatement(approveSql);
            ps.setInt(1, requestId);

            int rows = ps.executeUpdate();

            System.out.println(
                "APPROVE ROWS UPDATED = " + rows
            );

            ps.close();
            ps = null;

            if (rows == 0) {
                throw new Exception(
                    "Request could not be approved."
                );
            }

            /*
             * Check whether allocation already exists
             */
            String checkSql =
                "SELECT allocation_id " +
                "FROM ngo_fund_allocations " +
                "WHERE request_id = ?";

            ps = con.prepareStatement(checkSql);
            ps.setInt(1, requestId);

            rs = ps.executeQuery();

            boolean allocationExists = rs.next();

            rs.close();
            rs = null;

            ps.close();
            ps = null;

            /*
             * Automatically create allocation
             */
            if (!allocationExists) {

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
                                    userIdObj.toString()
                                );
                        } catch (Exception ignored) {
                        }
                    }
                }

                String insertSql =
                    "INSERT INTO ngo_fund_allocations " +
                    "(request_id, ngo_id, allocated_amount, " +
                    "allocation_date, approved_by, remarks) " +
                    "VALUES (?, ?, ?, CURDATE(), ?, ?)";

                ps = con.prepareStatement(insertSql);

                ps.setInt(1, requestId);
                ps.setInt(2, ngoId);
                ps.setBigDecimal(3, requestedAmount);

                if (approvedBy != null) {
                    ps.setInt(4, approvedBy);
                } else {
                    ps.setNull(
                        4,
                        java.sql.Types.INTEGER
                    );
                }

                ps.setString(
                    5,
                    "Automatically allocated after Cause Request approval."
                );

                int allocationRows =
                    ps.executeUpdate();

                System.out.println(
                    "ALLOCATION ROWS INSERTED = "
                    + allocationRows
                );

                ps.close();
                ps = null;

                if (allocationRows == 0) {
                    throw new Exception(
                        "Allocation could not be created."
                    );
                }

            } else {

                System.out.println(
                    "Allocation already exists for Request ID = "
                    + requestId
                );
            }

            /*
             * Back to Admin Cause Requests
             */
            response.sendRedirect(
                request.getContextPath()
                + "/admin-cause-requests.jsp"
            );

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                request.getContextPath()
                + "/admin-cause-requests.jsp"
            );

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
}