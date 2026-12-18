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

@WebServlet("/ViewNGOServlet")
public class ViewNGOServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("id");

        if (id == null || id.trim().isEmpty()) {
            response.sendRedirect(
                request.getContextPath()
                + "/ngo-verification.jsp?error=1"
            );
            return;
        }

        try {

            Connection con = DBConnection.getConnection();

            if (con == null) {
                throw new Exception("Database connection failed.");
            }

            String sql =
                "SELECT * FROM funding_requests WHERE id = ?";

            PreparedStatement ps = con.prepareStatement(sql);

            ps.setInt(1, Integer.parseInt(id));

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                request.setAttribute("ngoId", rs.getInt("id"));
                request.setAttribute("ngoName", rs.getString("ngo_name"));
                request.setAttribute("registrationId", rs.getString("registration_id"));
                request.setAttribute("contactPerson", rs.getString("contact_person"));
                request.setAttribute("email", rs.getString("email"));
                request.setAttribute("mobile", rs.getString("mobile"));
                request.setAttribute("address", rs.getString("address"));
                request.setAttribute("location", rs.getString("location"));
                request.setAttribute("causeName", rs.getString("cause_name"));
                request.setAttribute("fundingCategory", rs.getString("funding_category"));
                request.setAttribute("requiredAmount", rs.getBigDecimal("required_amount"));
                request.setAttribute("beneficiaries", rs.getInt("beneficiaries"));
                request.setAttribute("purpose", rs.getString("purpose"));
                request.setAttribute("description", rs.getString("description"));
                request.setAttribute("fundsUsage", rs.getString("funds_usage"));
                request.setAttribute("expectedImpact", rs.getString("expected_impact"));
                request.setAttribute("previousFunding", rs.getString("previous_funding"));
                request.setAttribute("priority", rs.getString("priority"));
                request.setAttribute("additionalNotes", rs.getString("additional_notes"));
                request.setAttribute("status", rs.getString("status"));

                rs.close();
                ps.close();
                con.close();

                request.getRequestDispatcher("view-ngo.jsp")
                       .forward(request, response);

            } else {

                rs.close();
                ps.close();
                con.close();

                response.sendRedirect(
                    request.getContextPath()
                    + "/ngo-verification.jsp?error=1"
                );
            }

        } catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
                request.getContextPath()
                + "/ngo-verification.jsp?error=1"
            );
        }
    }
}