package com.sahyogcontroller;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/VerifyOTPServlet")
public class VerifyOTPServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String otp = request.getParameter("otp");

        if ("123456".equals(otp)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp"
            );
        } else {
            response.sendRedirect(
                    request.getContextPath()
                    + "/verify-otp.jsp?error=1"
            );
        }
    }
}