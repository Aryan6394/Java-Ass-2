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

        String username =
                request.getParameter("username");

        String password =
                request.getParameter("password");

        // Simple hardcoded login
        if(username.equals("admin")
           && password.equals("123")) {

            // SESSION
            HttpSession session =
                    request.getSession();

            session.setAttribute(
                    "user",
                    username);

            // COOKIE
            Cookie cookie =
                    new Cookie(
                    "username",
                    username);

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