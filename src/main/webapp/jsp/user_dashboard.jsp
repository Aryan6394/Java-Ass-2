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

<h1>User Dashboard</h1>

<div id="supabaseConfig" data-url="<%= supabaseUrl %>"
     data-anon="<%= supabaseAnonKey %>"></div>

<p id="userEmail"></p>

<button id="logoutBtn" type="button">Sign Out</button>

<h2>Submit Assignment</h2>
<input id="assignmentFile" type="file">
<button id="uploadBtn" type="button">Upload</button>
<div id="uploadMessage"></div>

<h2>Your Attendance</h2>
<div id="attendanceMessage"></div>
<table border="1" id="attendanceTable">
    <thead>
        <tr>
            <th>Date</th>
            <th>Status</th>
            <th>Marked By</th>
        </tr>
    </thead>
    <tbody></tbody>
</table>

<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script>
const configEl = document.getElementById("supabaseConfig");
const supabaseUrl = configEl.dataset.url;
const supabaseAnonKey = configEl.dataset.anon;

const attendanceMessage = document.getElementById("attendanceMessage");
const uploadMessage = document.getElementById("uploadMessage");

if (!supabaseUrl || !supabaseAnonKey) {
    attendanceMessage.textContent = "Missing Supabase config. Set SUPABASE_URL and SUPABASE_ANON_KEY.";
} else {
    const supabaseClient = window.supabase.createClient(
        supabaseUrl,
        supabaseAnonKey
    );

    const loadUser = async () => {
        const { data, error } = await supabaseClient.auth.getUser();
        if (error || !data || !data.user) {
            window.location.href = "login.jsp";
            return null;
        }
        document.getElementById("userEmail").textContent = "Signed in as: " + data.user.email;
        return data.user;
    };

    const loadAttendance = async (user) => {
        const { data, error } = await supabaseClient
            .from("attendance")
            .select("date,status,marked_by")
            .eq("user_email", user.email)
            .order("date", { ascending: false });

        if (error) {
            attendanceMessage.textContent = error.message;
            return;
        }

        const tbody = document.querySelector("#attendanceTable tbody");
        tbody.innerHTML = "";
        if (!data || data.length === 0) {
            attendanceMessage.textContent = "No attendance records yet.";
            return;
        }

        attendanceMessage.textContent = "";
        data.forEach((row) => {
            const tr = document.createElement("tr");
            const dateTd = document.createElement("td");
            const statusTd = document.createElement("td");
            const markedTd = document.createElement("td");
            dateTd.textContent = row.date || "";
            statusTd.textContent = row.status || "";
            markedTd.textContent = row.marked_by || "";
            tr.appendChild(dateTd);
            tr.appendChild(statusTd);
            tr.appendChild(markedTd);
            tbody.appendChild(tr);
        });
    };

    const setupUpload = (user) => {
        document.getElementById("uploadBtn").addEventListener("click", async () => {
            uploadMessage.textContent = "";
            const fileInput = document.getElementById("assignmentFile");
            if (!fileInput.files || fileInput.files.length === 0) {
                uploadMessage.textContent = "Select a file first.";
                return;
            }

            const file = fileInput.files[0];
            const safeName = file.name.replace(/\s+/g, "-");
            const path = user.id + "/" + Date.now() + "-" + safeName;

            const { error } = await supabaseClient
                .storage
                .from("assignments")
                .upload(path, file);

            if (error) {
                uploadMessage.textContent = error.message;
                return;
            }

            uploadMessage.textContent = "Assignment uploaded.";
            fileInput.value = "";
        });
    };

    document.getElementById("logoutBtn").addEventListener("click", async () => {
        await supabaseClient.auth.signOut();
        window.location.href = "login.jsp";
    });

    (async () => {
        const user = await loadUser();
        if (!user) {
            return;
        }
        await loadAttendance(user);
        setupUpload(user);
    })();
}
</script>

</body>
</html>
