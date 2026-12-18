
package com.sahyogcontroller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/RejectNGOFundingRequestServlet")
public class RejectNGOFundingRequestServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");

        System.out.println("REJECT SERVLET HIT - ID = " + id);

        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect(
                request.getContextPath() + "/admin-cause-requests.jsp"
            );
            return;
        }

        Connection con = null;
        PreparedStatement ps = null;

        try {

            con = DBConnection.getConnection();

            String sql =
                "UPDATE ngo_funding_requests " +
                "SET status = 'REJECTED', " +
                "admin_remark = 'Request rejected by Admin', " +
                "reviewed_date = CURDATE() " +
                "WHERE request_id = ?";

            ps = con.prepareStatement(sql);

            ps.setInt(1, Integer.parseInt(id));

            int rows = ps.executeUpdate();

            System.out.println("REJECT ROWS UPDATED = " + rows);

            response.sendRedirect(
                request.getContextPath() + "/admin-cause-requests.jsp"
            );

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                request.getContextPath() + "/admin-cause-requests.jsp"
            );

        } finally {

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