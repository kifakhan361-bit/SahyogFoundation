package com.sahyogcontroller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ApproveRequestServlet")
public class ApproveRequestServlet extends HttpServlet {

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

        String sql = "UPDATE funding_requests "
                   + "SET status = 'APPROVED' "
                   + "WHERE id = ?";

        try {

            Connection con = DBConnection.getConnection();

            if (con == null) {
                throw new Exception("Database connection failed.");
            }

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, Integer.parseInt(id));

            ps.executeUpdate();

            ps.close();
            con.close();

            response.sendRedirect(
                    request.getContextPath()
                    + "/admin-cause-requests.jsp"
            );

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/admin-cause-requests.jsp?error=1"
            );
        }
    }
}