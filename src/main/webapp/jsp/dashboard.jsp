<%@ page language="java" %>
<%
String adminEmail = (String) session.getAttribute("userEmail");
if (adminEmail == null) {
	response.sendRedirect("login.jsp");
	return;
}

String ok = request.getParameter("ok");
String error = request.getParameter("error");
%>

<html>
<body>

<h1>Admin Dashboard</h1>

<p>Signed in as: <%= adminEmail %></p>

<a href="../logout">Logout</a>

<h2>Mark Attendance</h2>

<% if (ok != null) { %>
	<p>Attendance saved.</p>
<% } else if (error != null) { %>
	<p>Failed to save attendance.</p>
<% } %>

<form action="../attendance/mark" method="post">

Student Email:
<input name="userEmail" type="email">

Date:
<input name="date" type="date">

Status:
<select name="status">
	<option value="present">Present</option>
	<option value="absent">Absent</option>
	<option value="late">Late</option>
</select>

<button type="submit">Save</button>

</form>

</body>
</html>
