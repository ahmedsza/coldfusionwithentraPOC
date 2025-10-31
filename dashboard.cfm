<cfif not structKeyExists(session, "user") or not isStruct(session.user)>
    <cflocation url="/t.cfm" addtoken="false" />
</cfif>

<cfscript>
// Check if user has roles array
hasRoles = structKeyExists(session.user, "roles");
userRoles = [];

if (hasRoles) {
    if (isArray(session.user.roles)) {
        userRoles = session.user.roles;
    } else if (isSimpleValue(session.user.roles)) {
        userRoles = [session.user.roles];
    }
}

// Helper function to check if user has a specific role (case-insensitive)
function hasRole(role) {
    local.roleLower = lcase(role);
    for (local.userRole in userRoles) {
        if (lcase(local.userRole) == local.roleLower) {
            return true;
        }
    }
    return false;
}

// Helper function to display role badge
function displayRoleBadges() {
    local.html = "";
    local.roles = {
        "admin": "Admin",
        "editor": "Editor",
        "reader": "Reader"
    };
    
    for (local.roleKey in local.roles) {
        if (hasRole(local.roleKey)) {
            local.html &= "<span class=""role-badge " & local.roleKey & """>" & local.roles[local.roleKey] & "</span>";
        }
    }
    return local.html;
}
</cfscript>

<!DOCTYPE html>
<html>
<head>
    <title>Dashboard - Role Based Access</title>
    <link rel="stylesheet" type="text/css" href="<cfoutput>#cgi.context_path#</cfoutput>/assets/css/lib/bootstrap.min.css">
    <style>
        body { padding: 20px; font-family: Arial, sans-serif; background-color: ##f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; }
        .role-badge { display: inline-block; padding: 8px 12px; border-radius: 5px; margin: 5px 5px 5px 0; font-weight: bold; font-size: 0.9em; }
        .admin { background-color: ##dc3545; color: white; }
        .editor { background-color: ##ffc107; color: black; }
        .reader { background-color: ##17a2b8; color: white; }
        .card { background: white; border: 1px solid ##ddd; border-radius: 5px; padding: 20px; margin: 15px 0; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .card h3 { margin-top: 0; color: ##333; }
        .restricted { background-color: ##fff3cd; border-left: 5px solid ##dc3545; }
        .allowed { background-color: ##d4edda; border-left: 5px solid ##28a745; }
        .feature-list { list-style: none; padding: 0; }
        .feature-list li { padding: 10px 0; border-bottom: 1px solid ##eee; }
        .feature-list li:last-child { border-bottom: none; }
        .feature-list li.allowed:before { content: "✓ "; color: ##28a745; font-weight: bold; }
        .feature-list li.restricted:before { content: "✗ "; color: ##dc3545; font-weight: bold; }
        .header-card { background: linear-gradient(135deg, ##667eea 0%, ##764ba2 100%); color: white; }
        .logout-link { display: inline-block; margin-top: 20px; }
        a.logout-link { color: ##0066cc; text-decoration: none; }
        a.logout-link:hover { text-decoration: underline; }
        .section { margin-top: 30px; }
    </style>
</head>
<body>
    <div class="container">
        <!-- Header Card -->
        <div class="card header-card">
            <h1>Dashboard</h1>
            <cfoutput>
            <p style="margin: 10px 0 0 0;">Welcome, <strong>#session.user.name#</strong></p>
            <p style="margin: 5px 0 0 0;"><small>#session.user.email#</small></p>
            
            <div style="margin-top: 15px;">
                <strong>Your Roles:</strong><br>
                #displayRoleBadges()#
            </div>
            </cfoutput>
        </div>

        <!-- Role-Based Sections -->
        <div class="section">
            <h2>Available Pages</h2>
            
            <div class="card">
                <h3>🔍 Reader Page</h3>
                <p>View reports and analytics. <strong>Available to all authenticated users.</strong></p>
                <a href="/reader.cfm" class="btn btn-info">Go to Reader Page</a>
            </div>

            <cfif hasRole("editor") or hasRole("admin")>
                <div class="card">
                    <h3>✏️ Editor Page</h3>
                    <p>Create and edit content. <strong>Available to Editors and Admins.</strong></p>
                    <a href="/editor.cfm" class="btn btn-warning">Go to Editor Page</a>
                </div>
            <cfelse>
                <div class="card restricted">
                    <h3>✏️ Editor Page</h3>
                    <p>Create and edit content. <strong>You do not have access to this page.</strong></p>
                    <p><em>Required role: Editor or Admin</em></p>
                </div>
            </cfif>

            <cfif hasRole("admin")>
                <div class="card">
                    <h3>⚙️ Admin Page</h3>
                    <p>Manage users, roles, and system settings. <strong>Available to Admins only.</strong></p>
                    <a href="/admin.cfm" class="btn btn-danger">Go to Admin Page</a>
                </div>
            <cfelse>
                <div class="card restricted">
                    <h3>⚙️ Admin Page</h3>
                    <p>Manage users, roles, and system settings. <strong>You do not have access to this page.</strong></p>
                    <p><em>Required role: Admin</em></p>
                </div>
            </cfif>
        </div>

        <!-- User Data Debug Section -->
        <div class="section">
            <div class="card">
                <h3>Debug - User Token Data</h3>
                <cfoutput>
                <pre style="background: ##f8f9fa; padding: 10px; border-radius: 3px; overflow-x: auto;">#serializeJSON(session.user, true)#</pre>
                </cfoutput>
            </div>
        </div>

        <!-- Logout -->
        <div style="text-align: center; margin-top: 30px;">
            <a href="javascript:void(0);" onclick="confirmLogout();" class="logout-link">Logout</a>
        </div>
    </div>

    <script>
        function confirmLogout() {
            if (confirm("Are you sure you want to logout?")) {
                window.location.href = "/logout.cfm";
            }
        }
    </script>
</body>
</html>
