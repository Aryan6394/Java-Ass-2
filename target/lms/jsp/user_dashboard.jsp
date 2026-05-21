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
    <meta name="description" content="User Dashboard - Student LMS">
    <title>My Dashboard | Student LMS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div class="page-wrapper">

    <!-- Navbar -->
    <nav class="navbar">
        <div class="container">
            <span class="navbar__brand">&#x1F393; Student LMS</span>
            <div class="navbar__user">
                <span class="navbar__email" id="navEmail"></span>
                <button id="logoutBtn" type="button" class="btn btn--sm btn--danger">Sign Out</button>
            </div>
        </div>
    </nav>

    <div id="supabaseConfig" data-url="<%= supabaseUrl %>"
         data-anon="<%= supabaseAnonKey %>" class="hidden"></div>

    <!-- Main Content -->
    <div class="dashboard-content">
        <div class="container">

            <h1 class="page-title">My Dashboard</h1>
            <p class="page-subtitle" id="welcomeText">Welcome back!</p>

            <!-- Stats Row -->
            <div class="stat-row">
                <div class="stat-card">
                    <div class="stat-card__value" id="totalClasses">--</div>
                    <div class="stat-card__label">Total Records</div>
                </div>
                <div class="stat-card">
                    <div class="stat-card__value" id="presentCount">--</div>
                    <div class="stat-card__label">Present</div>
                </div>
                <div class="stat-card">
                    <div class="stat-card__value" id="absentCount">--</div>
                    <div class="stat-card__label">Absent</div>
                </div>
            </div>

            <div class="grid-2">

                <!-- Upload Assignment Card -->
                <div class="card animate-in">
                    <h2 class="section-title">My Assignments</h2>
                    <div class="file-upload" id="fileDropArea">
                        <input id="assignmentFile" type="file">
                        <div class="file-upload__text">
                            <strong>Click to upload</strong> or drag a file here
                        </div>
                    </div>
                    <button id="uploadBtn" type="button" class="btn btn--primary btn--full mt-2">Upload New Assignment</button>
                    <div id="uploadMessage" class="mt-1"></div>
                    
                    <h3 class="section-title mt-4" style="font-size: 1rem; border-top: 1px solid var(--border-color); padding-top: 16px;">Uploaded Files</h3>
                    <div id="assignmentsList" class="mt-2">
                        <div class="text-muted text-sm text-center">Loading files...</div>
                    </div>
                </div>

                <!-- Attendance Card -->
                <div class="card animate-in">
                    <h2 class="section-title">My Attendance</h2>
                    <div id="attendanceMessage"></div>
                    <div class="table-wrap">
                        <table id="attendanceTable">
                            <thead>
                                <tr>
                                    <th>Date</th>
                                    <th>Status</th>
                                    <th>Marked By</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td colspan="3" class="text-center text-muted" style="padding:32px">
                                        Loading attendance...
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>
                </div>

            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script>
const configEl = document.getElementById("supabaseConfig");
const supabaseUrl = configEl.dataset.url;
const supabaseAnonKey = configEl.dataset.anon;

const attendanceMessage = document.getElementById("attendanceMessage");
const uploadMessage = document.getElementById("uploadMessage");

if (!supabaseUrl || !supabaseAnonKey) {
    attendanceMessage.innerHTML = '<div class="alert alert--warning">Missing Supabase config.</div>';
} else {
    const supabaseClient = window.supabase.createClient(
        supabaseUrl,
        supabaseAnonKey
    );

    const loadUser = async () => {
        const { data, error } = await supabaseClient.auth.getUser();
        if (error || !data || !data.user) {
            window.location.href = "${pageContext.request.contextPath}/jsp/login.jsp";
            return null;
        }
        document.getElementById("navEmail").textContent = data.user.email;
        document.getElementById("welcomeText").textContent = "Signed in as " + data.user.email;
        return data.user;
    };

    const loadAttendance = async (user) => {
        const { data, error } = await supabaseClient
            .from("attendance")
            .select("date,status,marked_by")
            .eq("user_email", user.email)
            .order("date", { ascending: false });

        if (error) {
            attendanceMessage.innerHTML = '<div class="alert alert--error">' + error.message + '</div>';
            return;
        }

        const tbody = document.querySelector("#attendanceTable tbody");
        tbody.innerHTML = "";

        if (!data || data.length === 0) {
            tbody.innerHTML = '<tr><td colspan="3"><div class="empty-state"><div class="empty-state__icon">&#x1F4CB;</div><div class="empty-state__text">No attendance records yet</div></div></td></tr>';
            return;
        }

        // Update stats
        document.getElementById("totalClasses").textContent = data.length;
        let present = 0, absent = 0;
        data.forEach(function(r) {
            if (r.status === "present") present++;
            else if (r.status === "absent") absent++;
        });
        document.getElementById("presentCount").textContent = present;
        document.getElementById("absentCount").textContent = absent;

        attendanceMessage.innerHTML = "";
        data.forEach((row) => {
            const tr = document.createElement("tr");

            const dateTd = document.createElement("td");
            dateTd.textContent = row.date || "";

            const statusTd = document.createElement("td");
            const badge = document.createElement("span");
            badge.className = "badge badge--" + (row.status || "present");
            badge.textContent = row.status || "";
            statusTd.appendChild(badge);

            const markedTd = document.createElement("td");
            markedTd.textContent = row.marked_by || "";

            tr.appendChild(dateTd);
            tr.appendChild(statusTd);
            tr.appendChild(markedTd);
            tbody.appendChild(tr);
        });
    };

    const loadAssignments = async (user) => {
        const listEl = document.getElementById("assignmentsList");
        const { data, error } = await supabaseClient.storage.from("assignments").list(user.email);
        
        if (error) {
            listEl.innerHTML = '<div class="alert alert--error">' + error.message + '</div>';
            return;
        }

        if (!data || data.length === 0 || (data.length === 1 && data[0].name === ".emptyFolderPlaceholder")) {
            listEl.innerHTML = '<div class="empty-state" style="padding: 16px;"><div class="empty-state__icon">&#x1F4C1;</div><div class="empty-state__text" style="font-size: 0.9rem;">No assignments uploaded</div></div>';
            return;
        }

        let html = '<ul style="list-style:none; padding:0; margin:0;">';
        data.forEach(file => {
            if (file.name === ".emptyFolderPlaceholder") return;
            const { data: publicUrlData } = supabaseClient.storage.from("assignments").getPublicUrl(user.email + "/" + file.name);
            const url = publicUrlData.publicUrl;
            const dateStr = new Date(file.created_at).toLocaleString();
            
            html += `
                <li style="display:flex; justify-content:space-between; align-items:center; padding: 10px; border: 1px solid var(--border-color); border-radius: var(--radius-sm); margin-bottom: 8px; background: var(--bg-secondary);">
                    <div style="overflow:hidden; text-overflow:ellipsis; white-space:nowrap; max-width:70%;">
                        <a href="\${url}" target="_blank" style="color:var(--primary-color); text-decoration:none; font-weight:500;">\${file.name}</a>
                        <div style="font-size:0.75rem; color:var(--text-muted); margin-top:4px;">\${dateStr}</div>
                    </div>
                    <a href="\${url}" target="_blank" class="btn btn--sm btn--secondary" download>View</a>
                </li>
            `;
        });
        html += '</ul>';
        listEl.innerHTML = html;
    };

    const setupUpload = (user) => {
        // Show file name
        document.getElementById("assignmentFile").addEventListener("change", function() {
            const textEl = document.querySelector(".file-upload__text");
            if (this.files && this.files.length > 0) {
                textEl.innerHTML = "<strong>" + this.files[0].name + "</strong> selected";
            }
        });

        document.getElementById("uploadBtn").addEventListener("click", async () => {
            uploadMessage.innerHTML = "";
            const fileInput = document.getElementById("assignmentFile");
            if (!fileInput.files || fileInput.files.length === 0) {
                uploadMessage.innerHTML = '<div class="alert alert--error">Select a file first.</div>';
                return;
            }

            const file = fileInput.files[0];
            const safeName = file.name.replace(/\s+/g, "-");
            const path = user.email + "/" + Date.now() + "-" + safeName;

            const btn = document.getElementById("uploadBtn");
            btn.disabled = true;
            btn.innerHTML = '<span class="spinner"></span> Uploading...';

            const { error } = await supabaseClient
                .storage
                .from("assignments")
                .upload(path, file);

            btn.disabled = false;
            btn.textContent = "Upload New Assignment";

            if (error) {
                uploadMessage.innerHTML = '<div class="alert alert--error">' + error.message + '</div>';
                return;
            }

            uploadMessage.innerHTML = '<div class="alert alert--success">Assignment uploaded successfully!</div>';
            fileInput.value = "";
            document.querySelector(".file-upload__text").innerHTML = '<strong>Click to upload</strong> or drag a file here';
            
            // Reload the assignments list
            await loadAssignments(user);
        });
    };

    document.getElementById("logoutBtn").addEventListener("click", async () => {
        await supabaseClient.auth.signOut();
        window.location.href = "${pageContext.request.contextPath}/jsp/login.jsp";
    });

    (async () => {
        const user = await loadUser();
        if (!user) {
            return;
        }
        await loadAttendance(user);
        await loadAssignments(user);
        setupUpload(user);
    })();
}
</script>
</body>
</html>
