<%@ page language="java" %>
<%
String adminEmail = (String) session.getAttribute("userEmail");
if (adminEmail == null) {
    response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
    return;
}

String ok = request.getParameter("ok");
String error = request.getParameter("error");

String supabaseUrl = System.getenv("SUPABASE_URL");
String supabaseAnonKey = System.getenv("SUPABASE_ANON_KEY");
if (supabaseUrl == null || supabaseUrl.isBlank()) {
    supabaseUrl = application.getInitParameter("SUPABASE_URL");
}
if (supabaseAnonKey == null || supabaseAnonKey.isBlank()) {
    supabaseAnonKey = application.getInitParameter("SUPABASE_ANON_KEY");
}
if (supabaseUrl == null) supabaseUrl = "";
if (supabaseAnonKey == null) supabaseAnonKey = "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Admin Dashboard - Student LMS">
    <title>Admin Dashboard | Student LMS</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
<div id="supabaseConfig" data-url="<%= supabaseUrl %>" data-anon="<%= supabaseAnonKey %>" class="hidden"></div>
<div class="page-wrapper">

    <!-- Navbar -->
    <nav class="navbar">
        <div class="container">
            <a href="${pageContext.request.contextPath}/jsp/dashboard.jsp" class="navbar__brand">&#x1F393; Student LMS</a>
            <div class="navbar__user">
                <span class="navbar__email"><%= adminEmail %></span>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn--sm btn--danger">Logout</a>
            </div>
        </div>
    </nav>

    <!-- Main Content -->
    <div class="dashboard-content">
        <div class="container">

            <h1 class="page-title">Admin Dashboard</h1>
            <p class="page-subtitle">Manage students, attendance, and assignments</p>

            <!-- Flash Messages -->
            <% if ("student_added".equals(ok)) { %>
                <div class="alert alert--success animate-fade">Student added successfully!</div>
            <% } else if ("1".equals(ok)) { %>
                <div class="alert alert--success animate-fade">Attendance saved successfully!</div>
            <% } %>
            <% if (error != null) { %>
                <div class="alert alert--error animate-fade">Operation failed. Please try again. (<%= error %>)</div>
            <% } %>

            <!-- Stats Row -->
            <div class="stat-row" id="statsRow">
                <div class="stat-card">
                    <div class="stat-card__value" id="totalStudents">--</div>
                    <div class="stat-card__label">Total Students</div>
                </div>
                <div class="stat-card">
                    <div class="stat-card__value" id="totalPresent">--</div>
                    <div class="stat-card__label">Present Today</div>
                </div>
                <div class="stat-card">
                    <div class="stat-card__value" id="totalAbsent">--</div>
                    <div class="stat-card__label">Absent Today</div>
                </div>
            </div>

            <div class="grid-2">

                <!-- Add Student Card -->
                <div class="card animate-in">
                    <h2 class="section-title">Add Student</h2>
                    <form action="${pageContext.request.contextPath}/students/add" method="post" id="addStudentForm">
                        <div class="form-group">
                            <label class="form-label" for="studentName">Full Name</label>
                            <input class="form-input" id="studentName" name="name" type="text" placeholder="John Doe" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="studentEmail">Email</label>
                            <input class="form-input" id="studentEmail" name="email" type="email" placeholder="student@example.com" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="studentCourse">Course</label>
                            <input class="form-input" id="studentCourse" name="course" type="text" placeholder="e.g. Computer Science">
                        </div>
                        <button type="submit" class="btn btn--primary btn--full">Add Student</button>
                    </form>
                </div>

                <!-- Mark Attendance Card -->
                <div class="card animate-in">
                    <h2 class="section-title">Mark Attendance</h2>
                    <form action="${pageContext.request.contextPath}/attendance/mark" method="post">
                        <div class="form-group">
                            <label class="form-label" for="attendDate">Date</label>
                            <input class="form-input" id="attendDate" name="date" type="date" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Select Present Students</label>
                            <div id="attendanceStudentList" style="max-height: 250px; overflow-y: auto; border: 1px solid var(--border-color); border-radius: var(--radius-sm); padding: 12px; background: var(--bg-input);">
                                <div class="text-muted text-sm">Loading students...</div>
                            </div>
                        </div>
                        <button type="submit" class="btn btn--primary btn--full">Save Bulk Attendance</button>
                    </form>
                </div>
            </div>

            <!-- Students List -->
            <div class="card mt-3 animate-in">
                <div class="flex justify-between items-center mb-2">
                    <h2 class="section-title" style="margin-bottom:0">Student List</h2>
                    <button id="refreshBtn" type="button" class="btn btn--sm btn--secondary">&#x21BB; Refresh</button>
                </div>
                <div id="studentsMessage"></div>
                <div class="table-wrap">
                    <table id="studentsTable">
                        <thead>
                            <tr>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Course</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td colspan="3" class="text-center text-muted" style="padding:32px">Loading students...</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Assignments List -->
            <div class="card mt-3 animate-in">
                <div class="flex justify-between items-center mb-2">
                    <h2 class="section-title" style="margin-bottom:0">Submitted Assignments</h2>
                </div>
                <div id="allAssignmentsList">
                    <div class="text-muted text-sm text-center" style="padding: 32px">Loading assignments...</div>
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
let supabaseClient = null;

if (supabaseUrl && supabaseAnonKey) {
    supabaseClient = window.supabase.createClient(supabaseUrl, supabaseAnonKey);
}

// Set today's date as default for attendance
document.getElementById("attendDate").valueAsDate = new Date();

// Fetch student list from servlet
async function loadStudents() {
    const tbody = document.querySelector("#studentsTable tbody");
    const msgEl = document.getElementById("studentsMessage");
    const attendanceList = document.getElementById("attendanceStudentList");
    msgEl.innerHTML = "";

    try {
        const res = await fetch("${pageContext.request.contextPath}/students/list");

        if (res.status === 401) {
            msgEl.innerHTML = '<div class="alert alert--error">Session expired. Please login again.</div>';
            return;
        }

        if (!res.ok) {
            msgEl.innerHTML = '<div class="alert alert--error">Failed to load students.</div>';
            return;
        }

        const students = await res.json();

        // Update stat
        document.getElementById("totalStudents").textContent = students.length;

        if (!students || students.length === 0) {
            tbody.innerHTML = '<tr><td colspan="3"><div class="empty-state"><div class="empty-state__icon">&#x1F4DA;</div><div class="empty-state__text">No students added yet</div></div></td></tr>';
            attendanceList.innerHTML = '<div class="text-muted text-sm">No students found. Add a student first.</div>';
            return;
        }

        tbody.innerHTML = "";
        attendanceList.innerHTML = "";
        
        students.forEach(function(s) {
            // Build Table Row
            var tr = document.createElement("tr");

            var nameTd = document.createElement("td");
            nameTd.textContent = s.name || "";

            var emailTd = document.createElement("td");
            emailTd.textContent = s.email || "";

            var courseTd = document.createElement("td");
            courseTd.textContent = s.course || "";

            tr.appendChild(nameTd);
            tr.appendChild(emailTd);
            tr.appendChild(courseTd);
            tbody.appendChild(tr);

            // Build Attendance Checkbox
            var label = document.createElement("label");
            label.style.display = "flex";
            label.style.alignItems = "center";
            label.style.gap = "10px";
            label.style.marginBottom = "10px";
            label.style.cursor = "pointer";

            var hidden = document.createElement("input");
            hidden.type = "hidden";
            hidden.name = "allEmails";
            hidden.value = s.email;

            var checkbox = document.createElement("input");
            checkbox.type = "checkbox";
            checkbox.name = "presentEmails";
            checkbox.value = s.email;
            // Default to present for convenience
            checkbox.checked = true; 

            var span = document.createElement("span");
            span.textContent = s.name + " (" + s.email + ")";
            span.style.fontSize = "0.95rem";

            label.appendChild(hidden);
            label.appendChild(checkbox);
            label.appendChild(span);
            attendanceList.appendChild(label);
        });

    } catch (err) {
        msgEl.innerHTML = '<div class="alert alert--error">Network error: ' + err.message + '</div>';
    }
}

async function loadAllAssignments() {
    const listEl = document.getElementById("allAssignmentsList");
    if (!supabaseClient) {
        listEl.innerHTML = '<div class="alert alert--warning">Supabase not configured.</div>';
        return;
    }

    try {
        // List all folders (student emails)
        const { data: folders, error: folderErr } = await supabaseClient.storage.from("assignments").list("");
        if (folderErr) throw folderErr;

        if (!folders || folders.length === 0 || (folders.length === 1 && folders[0].name === ".emptyFolderPlaceholder")) {
            listEl.innerHTML = '<div class="empty-state" style="padding: 32px;"><div class="empty-state__icon">&#x1F4C1;</div><div class="empty-state__text">No assignments uploaded yet</div></div>';
            return;
        }

        let html = '<div class="grid-2">';
        let hasFiles = false;

        for (const folder of folders) {
            if (folder.name === ".emptyFolderPlaceholder" || !folder.id) continue; // Skip placeholders or files in root
            
            const studentEmail = folder.name;
            const { data: files, error: fileErr } = await supabaseClient.storage.from("assignments").list(studentEmail);
            
            if (fileErr || !files || files.length === 0) continue;

            let fileListHtml = '<ul style="list-style:none; padding:0; margin:0;">';
            let folderHasValidFiles = false;

            files.forEach(file => {
                if (file.name === ".emptyFolderPlaceholder") return;
                folderHasValidFiles = true;
                hasFiles = true;

                const { data: publicUrlData } = supabaseClient.storage.from("assignments").getPublicUrl(studentEmail + "/" + file.name);
                const url = publicUrlData.publicUrl;
                const dateStr = new Date(file.created_at).toLocaleString();

                fileListHtml += `
                    <li style="display:flex; justify-content:space-between; align-items:center; padding: 8px; border-bottom: 1px solid var(--border-color); margin-bottom: 4px;">
                        <div style="overflow:hidden; text-overflow:ellipsis; white-space:nowrap; max-width:70%;">
                            <a href="\${url}" target="_blank" style="color:var(--primary-color); text-decoration:none; font-size: 0.9rem">\${file.name}</a>
                            <div style="font-size:0.75rem; color:var(--text-muted); margin-top:2px;">\${dateStr}</div>
                        </div>
                        <a href="\${url}" target="_blank" class="btn btn--sm btn--secondary" download>Download</a>
                    </li>
                `;
            });
            fileListHtml += '</ul>';

            if (folderHasValidFiles) {
                html += `
                    <div style="background: var(--bg-secondary); border-radius: var(--radius-md); padding: 16px; border: 1px solid var(--border-color);">
                        <h4 style="margin-top:0; margin-bottom: 12px; font-size: 0.95rem; display:flex; align-items:center; gap: 8px;">
                            <span style="background: var(--primary-color); color: white; border-radius: 50%; width: 24px; height: 24px; display:inline-flex; align-items:center; justify-content:center; font-size: 0.7rem;">&#x1F464;</span>
                            \${studentEmail}
                        </h4>
                        \${fileListHtml}
                    </div>
                `;
            }
        }
        html += '</div>';

        if (!hasFiles) {
            listEl.innerHTML = '<div class="empty-state" style="padding: 32px;"><div class="empty-state__icon">&#x1F4C1;</div><div class="empty-state__text">No assignments uploaded yet</div></div>';
        } else {
            listEl.innerHTML = html;
        }

    } catch (err) {
        listEl.innerHTML = '<div class="alert alert--error">Failed to load assignments: ' + err.message + '</div>';
    }
}

document.getElementById("refreshBtn").addEventListener("click", () => {
    loadStudents();
    loadAllAssignments();
});

// Load on page ready
loadStudents();
loadAllAssignments();
</script>
</body>
</html>
