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

@WebServlet("/ViewFundingRequestServlet")
public class ViewFundingRequestServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");

        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect(
                    request.getContextPath()
                    + "/admin-cause-requests.jsp"
            );
            return;
        }

        String sql = "SELECT * FROM funding_requests WHERE id = ?";

        try {

            Connection con = DBConnection.getConnection();

            if (con == null) {
                throw new Exception("Database connection failed.");
            }

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, Integer.parseInt(id));

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                request.setAttribute("requestData", rs);

                request.getRequestDispatcher(
                        "/view-funding-request.jsp"
                ).forward(request, response);

            } else {

                response.sendRedirect(
                        request.getContextPath()
                        + "/admin-cause-requests.jsp"
                        + "?error=notfound"
                );
            }

            rs.close();
            ps.close();
            con.close();

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/admin-cause-requests.jsp?error=1"
            );
        }
    }
}
