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

        String[] allEmails = request.getParameterValues("allEmails");
        String[] presentEmails = request.getParameterValues("presentEmails");
        String date = request.getParameter("date");

        if (allEmails == null || allEmails.length == 0 || isBlank(date)) {
            response.sendRedirect(
                    request.getContextPath()
                    + "/jsp/dashboard.jsp?error=missing");
            return;
        }

        String markedBy = String.valueOf(session.getAttribute("userEmail"));

        // Build a JSON array for bulk insert
        StringBuilder jsonBuilder = new StringBuilder();
        jsonBuilder.append("[");
        
        for (int i = 0; i < allEmails.length; i++) {
            String email = allEmails[i];
            
            // Check if this email is in the presentEmails array
            String status = "absent";
            if (presentEmails != null) {
                for (String present : presentEmails) {
                    if (present.equals(email)) {
                        status = "present";
                        break;
                    }
                }
            }

            jsonBuilder.append("{")
                    .append("\"user_email\":\"").append(escapeJson(email)).append("\",")
                    .append("\"date\":\"").append(escapeJson(date)).append("\",")
                    .append("\"status\":\"").append(status).append("\",")
                    .append("\"marked_by\":\"").append(escapeJson(markedBy)).append("\"")
                    .append("}");
            
            if (i < allEmails.length - 1) {
                jsonBuilder.append(",");
            }
        }
        jsonBuilder.append("]");

        HttpRequest supabaseRequest = HttpRequest.newBuilder()
                .uri(URI.create(supabaseUrl + "/rest/v1/attendance"))
                .header("apikey", serviceRoleKey)
                .header("Authorization", "Bearer " + serviceRoleKey)
                .header("Content-Type", "application/json")
                .header("Prefer", "return=representation")
                .POST(HttpRequest.BodyPublishers.ofString(jsonBuilder.toString()))
                .build();

        try {
            HttpResponse<String> supabaseResponse = CLIENT.send(
                    supabaseRequest,
                    HttpResponse.BodyHandlers.ofString());

            if (supabaseResponse.statusCode() >= 200
                    && supabaseResponse.statusCode() < 300) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/jsp/dashboard.jsp?ok=1");
                return;
            }

            response.sendRedirect(
                    request.getContextPath()
                    + "/jsp/dashboard.jsp?error=supabase");

        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
            response.sendRedirect(
                    request.getContextPath()
                    + "/jsp/dashboard.jsp?error=interrupted");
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
