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

@WebServlet("/ViewUserServlet")
public class ViewUserServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");

        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect(
                request.getContextPath() + "/user-management.jsp?error=1"
            );
            return;
        }

        try {

            Connection con = DBConnection.getConnection();

            String sql = "SELECT id, name, email, role FROM users WHERE id = ?";

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, Integer.parseInt(id));

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                request.setAttribute("userId", rs.getInt("id"));
                request.setAttribute("userName", rs.getString("name"));
                request.setAttribute("userEmail", rs.getString("email"));
                request.setAttribute("userRole", rs.getString("role"));

                rs.close();
                ps.close();
                con.close();

                request.getRequestDispatcher("view-user.jsp")
                       .forward(request, response);

            } else {

                rs.close();
                ps.close();
                con.close();

                response.sendRedirect(
                    request.getContextPath()
                    + "/user-management.jsp?error=1"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                request.getContextPath()
                + "/user-management.jsp?error=1"
            );
        }
    }
}