package com.student.controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String email =
                request.getParameter("email");

        String password =
                request.getParameter("password");

        if (email == null || password == null) {
            response.getWriter()
                    .println("Invalid Login");
            return;
        }

        // Simple hardcoded admin login
        if (email.equals("admin@gmail.com")
                && password.equals("admin123")) {

            // SESSION
            HttpSession session =
                    request.getSession();

            session.setAttribute(
                    "userEmail",
                    email);

            session.setAttribute(
                    "role",
                    "admin");

            // COOKIE
            Cookie cookie =
                    new Cookie(
                    "adminEmail",
                    email);

            cookie.setMaxAge(3600);

            response.addCookie(cookie);

            response.sendRedirect(
                    "jsp/dashboard.jsp");

        }
        else {

            response.getWriter()
                    .println("Invalid Login");

        }
    }
}