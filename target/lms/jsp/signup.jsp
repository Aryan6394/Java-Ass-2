<%@ page language="java" %>
<%
String supabaseUrl = System.getenv("SUPABASE_URL");
String supabaseAnonKey = System.getenv("SUPABASE_ANON_KEY");
if (supabaseUrl == null || supabaseUrl.isBlank()) {
    supabaseUrl = application.getInitParameter("SUPABASE_URL");
}
if (supabaseAnonKey == null || supabaseAnonKey.isBlank()) {
    supabaseAnonKey = application.getInitParameter("SUPABASE_ANON_KEY");
}
if (supabaseUrl == null) {
    supabaseUrl = "";
}
if (supabaseAnonKey == null) {
    supabaseAnonKey = "";
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Student Management System - Create Account">
    <title>Sign Up | Student LMS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="page-wrapper">
    <div class="center-page">
        <div class="card card--auth animate-in">
            <h1 class="page-title text-center">Create Account</h1>
            <p class="page-subtitle text-center">Join the Student LMS platform</p>

            <div id="supabaseConfig" data-url="<%= supabaseUrl %>"
                 data-anon="<%= supabaseAnonKey %>" class="hidden"></div>

            <div id="signupForm">
                <div class="form-group">
                    <label class="form-label" for="signupEmail">Email</label>
                    <input class="form-input" id="signupEmail" type="email" placeholder="you@example.com">
                </div>
                <div class="form-group">
                    <label class="form-label" for="signupPassword">Password</label>
                    <input class="form-input" id="signupPassword" type="password" placeholder="Choose a password (min 6 chars)">
                </div>
                <button id="signupBtn" type="button" class="btn btn--primary btn--full">Sign Up</button>
                <div id="signupMessage" class="mt-2"></div>
                <p class="text-center mt-2 text-sm text-muted">
                    Already have an account? <a href="${pageContext.request.contextPath}/jsp/login.jsp">Sign in</a>
                </p>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script>
const configEl = document.getElementById("supabaseConfig");
const supabaseUrl = configEl.dataset.url;
const supabaseAnonKey = configEl.dataset.anon;

const messageEl = document.getElementById("signupMessage");

if (!supabaseUrl || !supabaseAnonKey) {
    messageEl.innerHTML = '<div class="alert alert--warning">Missing Supabase config. Set SUPABASE_URL and SUPABASE_ANON_KEY.</div>';
} else {
    const supabaseClient = window.supabase.createClient(
        supabaseUrl,
        supabaseAnonKey
    );

    document.getElementById("signupBtn").addEventListener("click", async () => {
        messageEl.innerHTML = "";

        const email = document.getElementById("signupEmail").value.trim();
        const password = document.getElementById("signupPassword").value;

        if (!email || !password) {
            messageEl.innerHTML = '<div class="alert alert--error">Email and password are required.</div>';
            return;
        }

        if (password.length < 6) {
            messageEl.innerHTML = '<div class="alert alert--error">Password must be at least 6 characters.</div>';
            return;
        }

        const btn = document.getElementById("signupBtn");
        btn.disabled = true;
        btn.innerHTML = '<span class="spinner"></span> Creating account...';

        const { error } = await supabaseClient.auth.signUp({
            email,
            password
        });

        btn.disabled = false;
        btn.textContent = "Sign Up";

        if (error) {
            messageEl.innerHTML = '<div class="alert alert--error">' + error.message + '</div>';
            return;
        }

        messageEl.innerHTML = '<div class="alert alert--success">Account created! Check your email to confirm, then sign in.</div>';
    });
}
</script>
</body>
</html>
