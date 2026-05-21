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
    <meta name="description" content="Student Management System - Login">
    <title>Login | Student LMS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="page-wrapper">
    <div class="center-page">
        <div class="card card--auth animate-in">
            <h1 class="page-title text-center">Student LMS</h1>
            <p class="page-subtitle text-center">Sign in to your account</p>

            <!-- Student / User Login (Supabase) -->
            <div id="supabaseConfig" data-url="<%= supabaseUrl %>"
                 data-anon="<%= supabaseAnonKey %>" class="hidden"></div>

            <div id="userLogin">
                <div class="form-group">
                    <label class="form-label" for="userEmail">Email</label>
                    <input class="form-input" id="userEmail" type="email" placeholder="you@example.com">
                </div>
                <div class="form-group">
                    <label class="form-label" for="userPassword">Password</label>
                    <input class="form-input" id="userPassword" type="password" placeholder="Enter your password">
                </div>
                <button id="userLoginBtn" type="button" class="btn btn--primary btn--full">Sign In</button>
                <div id="userLoginMessage" class="mt-2"></div>
                <p class="text-center mt-2 text-sm text-muted">
                    New user? <a href="${pageContext.request.contextPath}/jsp/signup.jsp">Create an account</a>
                </p>
            </div>

            <div class="divider--text">or</div>

            <!-- Admin Login (Server-side) -->
            <h3 class="section-title">Admin Login</h3>
            <form action="${pageContext.request.contextPath}/login" method="post">
                <div class="form-group">
                    <label class="form-label" for="adminEmail">Admin Email</label>
                    <input class="form-input" id="adminEmail" name="email" type="email" placeholder="admin@gmail.com">
                </div>
                <div class="form-group">
                    <label class="form-label" for="adminPassword">Password</label>
                    <input class="form-input" id="adminPassword" type="password" name="password" placeholder="Admin password">
                </div>
                <button class="btn btn--secondary btn--full" type="submit">Admin Login</button>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script>
const configEl = document.getElementById("supabaseConfig");
const supabaseUrl = configEl.dataset.url;
const supabaseAnonKey = configEl.dataset.anon;

const messageEl = document.getElementById("userLoginMessage");

if (!supabaseUrl || !supabaseAnonKey) {
	messageEl.innerHTML = '<div class="alert alert--warning">Missing Supabase config. Set SUPABASE_URL and SUPABASE_ANON_KEY.</div>';
} else {
	const supabaseClient = window.supabase.createClient(
		supabaseUrl,
		supabaseAnonKey
	);

	document.getElementById("userLoginBtn").addEventListener("click", async () => {
		messageEl.innerHTML = "";

		const email = document.getElementById("userEmail").value.trim();
		const password = document.getElementById("userPassword").value;

		if (!email || !password) {
			messageEl.innerHTML = '<div class="alert alert--error">Email and password are required.</div>';
			return;
		}

		const btn = document.getElementById("userLoginBtn");
		btn.disabled = true;
		btn.innerHTML = '<span class="spinner"></span> Signing in...';

		const { error } = await supabaseClient.auth.signInWithPassword({
			email,
			password
		});

		btn.disabled = false;
		btn.textContent = "Sign In";

		if (error) {
			messageEl.innerHTML = '<div class="alert alert--error">' + error.message + '</div>';
			return;
		}

		window.location.href = "${pageContext.request.contextPath}/jsp/user_dashboard.jsp";
	});
}
</script>
</body>
</html>