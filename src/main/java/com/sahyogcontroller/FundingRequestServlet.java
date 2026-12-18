package com.sahyogcontroller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/FundingRequestServlet")
public class FundingRequestServlet extends HttpServlet {

private static final long serialVersionUID = 1L;

@Override
protected void doPost(HttpServletRequest request,
        HttpServletResponse response)
        throws ServletException, IOException {

    request.setCharacterEncoding("UTF-8");

    String ngoName = request.getParameter("ngoName");
    String registrationId = request.getParameter("registrationId");
    String contactPerson = request.getParameter("contactPerson");
    String email = request.getParameter("email");
    String mobile = request.getParameter("mobile");
    String address = request.getParameter("address");

    String causeName = request.getParameter("causeName");
    String fundingCategory = request.getParameter("fundingCategory");
    String requiredAmount = request.getParameter("requiredAmount");
    String location = request.getParameter("location");
    String startDate = request.getParameter("startDate");
    String endDate = request.getParameter("endDate");
    String beneficiaries = request.getParameter("beneficiaries");
    String priority = request.getParameter("priority");

    String purpose = request.getParameter("purpose");
    String description = request.getParameter("description");
    String fundsUsage = request.getParameter("fundsUsage");
    String expectedImpact = request.getParameter("expectedImpact");
    String previousFunding = request.getParameter("previousFunding");
    String additionalNotes = request.getParameter("additionalNotes");

    String sql =
            "INSERT INTO funding_requests "
            + "(ngo_name, cause_name, required_amount, description, location, "
            + "request_date, status, registration_id, contact_person, email, mobile, "
            + "address, funding_category, start_date, end_date, beneficiaries, "
            + "purpose, funds_usage, expected_impact, previous_funding, "
            + "priority, additional_notes) "
            + "VALUES "
            + "(?, ?, ?, ?, ?, CURDATE(), 'Pending', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

    try {

        Connection con = DBConnection.getConnection();

        if (con == null) {
            throw new Exception("Database connection failed.");
        }

        PreparedStatement ps = con.prepareStatement(sql);

        ps.setString(1, ngoName);
        ps.setString(2, causeName);
        ps.setDouble(3, Double.parseDouble(requiredAmount));
        ps.setString(4, description);
        ps.setString(5, location);

        ps.setString(6, registrationId);
        ps.setString(7, contactPerson);
        ps.setString(8, email);
        ps.setString(9, mobile);
        ps.setString(10, address);
        ps.setString(11, fundingCategory);

        if (startDate != null && !startDate.trim().isEmpty()) {
            ps.setDate(12, Date.valueOf(startDate));
        } else {
            ps.setDate(12, null);
        }

        if (endDate != null && !endDate.trim().isEmpty()) {
            ps.setDate(13, Date.valueOf(endDate));
        } else {
            ps.setDate(13, null);
        }

        if (beneficiaries != null && !beneficiaries.trim().isEmpty()) {
            ps.setInt(14, Integer.parseInt(beneficiaries));
        } else {
            ps.setInt(14, 0);
        }

        ps.setString(15, purpose);
        ps.setString(16, fundsUsage);
        ps.setString(17, expectedImpact);
        ps.setString(18, previousFunding);
        ps.setString(19, priority);
        ps.setString(20, additionalNotes);

        ps.executeUpdate();

        ps.close();
        con.close();

        response.sendRedirect(
                request.getContextPath()
                + "/ngo-dashboard.jsp?success=1"
        );

    } catch (Exception e) {

        e.printStackTrace();

        response.sendRedirect(
                request.getContextPath()
                + "/submit-funding-request.jsp?error=1"
        );
    }
}

@Override
protected void doGet(HttpServletRequest request,
        HttpServletResponse response)
        throws ServletException, IOException {

    response.sendRedirect(
            request.getContextPath()
            + "/submit-funding-request.jsp"
    );
}


}
