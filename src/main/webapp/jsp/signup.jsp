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

<html>
<body>

<h2>Create Account</h2>

<div id="supabaseConfig" data-url="<%= supabaseUrl %>"
     data-anon="<%= supabaseAnonKey %>"></div>

<div id="signupForm">
    <label>Email:</label>
    <input id="signupEmail" type="email">
    <br>
    <label>Password:</label>
    <input id="signupPassword" type="password">
    <br>
    <button id="signupBtn" type="button">Sign Up</button>
    <div id="signupMessage"></div>
    <p>
        Already have an account? <a href="login.jsp">Sign in</a>
    </p>
</div>

<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script>
const configEl = document.getElementById("supabaseConfig");
const supabaseUrl = configEl.dataset.url;
const supabaseAnonKey = configEl.dataset.anon;

const messageEl = document.getElementById("signupMessage");

if (!supabaseUrl || !supabaseAnonKey) {
    messageEl.textContent = "Missing Supabase config. Set SUPABASE_URL and SUPABASE_ANON_KEY.";
} else {
    const supabaseClient = window.supabase.createClient(
        supabaseUrl,
        supabaseAnonKey
    );

    document.getElementById("signupBtn").addEventListener("click", async () => {
        messageEl.textContent = "";

        const email = document.getElementById("signupEmail").value.trim();
        const password = document.getElementById("signupPassword").value;

        if (!email || !password) {
            messageEl.textContent = "Email and password are required.";
            return;
        }

        const { error } = await supabaseClient.auth.signUp({
            email,
            password
        });

        if (error) {
            messageEl.textContent = error.message;
            return;
        }

        messageEl.textContent = "Check your email to confirm the account.";
    });
}
</script>

</body>
</html>
