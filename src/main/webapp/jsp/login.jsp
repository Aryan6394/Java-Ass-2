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

<h2>Student Login</h2>

<div id="supabaseConfig" data-url="<%= supabaseUrl %>"
	 data-anon="<%= supabaseAnonKey %>"></div>

<div id="userLogin">
	<label>Email:</label>
	<input id="userEmail" type="email">
	<br>
	<label>Password:</label>
	<input id="userPassword" type="password">
	<br>
	<button id="userLoginBtn" type="button">Sign In</button>
	<div id="userLoginMessage"></div>
	<p>
		New user? <a href="signup.jsp">Create an account</a>
	</p>
</div>

<hr>

<h2>Admin Login</h2>

<form action="../login" method="post">

Email:
<input name="email" type="email">

Password:
<input type="password" name="password">

<button>Login</button>

</form>

<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script>
const configEl = document.getElementById("supabaseConfig");
const supabaseUrl = configEl.dataset.url;
const supabaseAnonKey = configEl.dataset.anon;

const messageEl = document.getElementById("userLoginMessage");

if (!supabaseUrl || !supabaseAnonKey) {
	messageEl.textContent = "Missing Supabase config. Set SUPABASE_URL and SUPABASE_ANON_KEY.";
} else {
	const supabaseClient = window.supabase.createClient(
		supabaseUrl,
		supabaseAnonKey
	);

	document.getElementById("userLoginBtn").addEventListener("click", async () => {
		messageEl.textContent = "";

		const email = document.getElementById("userEmail").value.trim();
		const password = document.getElementById("userPassword").value;

		if (!email || !password) {
			messageEl.textContent = "Email and password are required.";
			return;
		}

		const { error } = await supabaseClient.auth.signInWithPassword({
			email,
			password
		});

		if (error) {
			messageEl.textContent = error.message;
			return;
		}

		window.location.href = "user_dashboard.jsp";
	});
}
</script>

</body>
</html>