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

@WebServlet("/attendance/mark")
public class AttendanceServlet extends HttpServlet {

    private static final HttpClient CLIENT = HttpClient.newHttpClient();

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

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

        String userEmail = request.getParameter("userEmail");
        String date = request.getParameter("date");
        String status = request.getParameter("status");

        if (isBlank(userEmail) || isBlank(date) || isBlank(status)) {
            response.sendRedirect("../jsp/dashboard.jsp?error=missing");
            return;
        }

        String markedBy = String.valueOf(session.getAttribute("userEmail"));

        String jsonBody = "{"
                + "\"user_email\":\"" + escapeJson(userEmail) + "\","
                + "\"date\":\"" + escapeJson(date) + "\","
                + "\"status\":\"" + escapeJson(status) + "\","
                + "\"marked_by\":\"" + escapeJson(markedBy) + "\""
                + "}";

        HttpRequest supabaseRequest = HttpRequest.newBuilder()
                .uri(URI.create(supabaseUrl + "/rest/v1/attendance"))
                .header("apikey", serviceRoleKey)
                .header("Authorization", "Bearer " + serviceRoleKey)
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
                response.sendRedirect("../jsp/dashboard.jsp?ok=1");
                return;
            }

            response.sendRedirect(
                    "../jsp/dashboard.jsp?error=supabase");

        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
            response.sendRedirect("../jsp/dashboard.jsp?error=interrupted");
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
