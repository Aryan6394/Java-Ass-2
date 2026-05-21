package com.student.controller;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/students/*")
public class StudentServlet extends HttpServlet {

    private static final HttpClient CLIENT = HttpClient.newHttpClient();

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String pathInfo = request.getPathInfo();

        if ("/add".equals(pathInfo)) {
            handleAdd(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String pathInfo = request.getPathInfo();

        if ("/list".equals(pathInfo)) {
            handleList(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void handleAdd(
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        HttpSession session = request.getSession(false);
        if (session == null
                || !"admin".equals(session.getAttribute("role"))) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String supabaseUrl = getConfigValue("SUPABASE_URL");
        String serviceRoleKey = getConfigValue("SUPABASE_SERVICE_ROLE_KEY");

        if (isBlank(supabaseUrl) || isBlank(serviceRoleKey)) {
            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Supabase configuration missing");
            return;
        }

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String course = request.getParameter("course");

        if (isBlank(name) || isBlank(email)) {
            response.sendRedirect(
                    request.getContextPath()
                    + "/jsp/dashboard.jsp?error=missing");
            return;
        }

        if (isBlank(course)) {
            course = "";
        }

        String jsonBody = "{"
                + "\"name\":\"" + escapeJson(name) + "\","
                + "\"email\":\"" + escapeJson(email) + "\","
                + "\"course\":\"" + escapeJson(course) + "\""
                + "}";

        HttpRequest supabaseRequest = HttpRequest.newBuilder()
                .uri(URI.create(
                        supabaseUrl + "/rest/v1/students"))
                .header("apikey", serviceRoleKey)
                .header("Authorization",
                        "Bearer " + serviceRoleKey)
                .header("Content-Type", "application/json")
                .header("Prefer", "return=representation")
                .POST(HttpRequest.BodyPublishers.ofString(jsonBody))
                .build();

        try {
            HttpResponse<String> supabaseResponse = CLIENT.send(
                    supabaseRequest,
                    HttpResponse.BodyHandlers.ofString());

            if (supabaseResponse.statusCode() >= 200
                    && supabaseResponse.statusCode() < 300) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/jsp/dashboard.jsp?ok=student_added");
            } else {
                System.err.println("Supabase error: "
                        + supabaseResponse.body());
                response.sendRedirect(
                        request.getContextPath()
                        + "/jsp/dashboard.jsp?error=supabase");
            }

        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
            response.sendRedirect(
                    request.getContextPath()
                    + "/jsp/dashboard.jsp?error=interrupted");
        }
    }

    private void handleList(
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        HttpSession session = request.getSession(false);
        if (session == null
                || !"admin".equals(session.getAttribute("role"))) {
            response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String supabaseUrl = getConfigValue("SUPABASE_URL");
        String serviceRoleKey = getConfigValue("SUPABASE_SERVICE_ROLE_KEY");

        if (isBlank(supabaseUrl) || isBlank(serviceRoleKey)) {
            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Supabase configuration missing");
            return;
        }

        HttpRequest supabaseRequest = HttpRequest.newBuilder()
                .uri(URI.create(
                        supabaseUrl
                        + "/rest/v1/students?select=*&order=created_at.desc"))
                .header("apikey", serviceRoleKey)
                .header("Authorization",
                        "Bearer " + serviceRoleKey)
                .header("Content-Type", "application/json")
                .GET()
                .build();

        try {
            HttpResponse<String> supabaseResponse = CLIENT.send(
                    supabaseRequest,
                    HttpResponse.BodyHandlers.ofString());

            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write(supabaseResponse.body());

        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Request interrupted");
        }
    }

    private String getConfigValue(String key) {
        String value = System.getenv(key);
        if (value == null || value.isBlank()) {
            value = getServletContext().getInitParameter(key);
        }
        return value;
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    private String escapeJson(String value) {
        if (value == null) {
            return "";
        }
        return value
                .replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\r", "")
                .replace("\n", "");
    }
}
