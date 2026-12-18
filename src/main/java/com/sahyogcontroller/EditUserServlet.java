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

@WebServlet("/EditUserServlet")
public class EditUserServlet extends HttpServlet {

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

                request.getRequestDispatcher("edit-user.jsp")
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

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String id = request.getParameter("id");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String role = request.getParameter("role");

        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect(
                request.getContextPath() + "/user-management.jsp?error=1"
            );
            return;
        }

        try {

            Connection con = DBConnection.getConnection();

            String sql =
                "UPDATE users SET name = ?, email = ?, role = ? WHERE id = ?";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, role);
            ps.setInt(4, Integer.parseInt(id));

            int result = ps.executeUpdate();

            ps.close();
            con.close();

            if (result > 0) {

                response.sendRedirect(
                    request.getContextPath()
                    + "/user-management.jsp?updated=1"
                );

            } else {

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