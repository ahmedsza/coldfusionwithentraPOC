<cfif not structKeyExists(session, "user")>
    <cflocation url="/t.cfm">
</cfif>

<cfscript>
// Helper function to check if user has a specific role (case-insensitive)
function hasRole(role) {
    if (not structKeyExists(session, "user") or not isStruct(session.user) or not structKeyExists(session.user, "roles")) {
        return false;
    }
    
    var roles = session.user.roles;
    var rolesToCheck = [];
    
    // Normalize roles to array
    if (isSimpleValue(roles)) {
        rolesToCheck = [roles];
    } else if (isArray(roles)) {
        rolesToCheck = roles;
    } else {
        return false;
    }
    
    // Case-insensitive role check
    local.roleLower = lcase(role);
    for (local.i = 1; local.i <= arrayLen(rolesToCheck); local.i++) {
        local.userRole = rolesToCheck[local.i];
        if (isSimpleValue(local.userRole) and lcase(local.userRole) == local.roleLower) {
            return true;
        }
    }
    return false;
}

// Check if user is Admin
isAdmin = hasRole("admin");

// Debug output
debugInfo = {
    "hasUser": structKeyExists(session, "user"),
    "isUserStruct": isStruct(session.user),
    "hasRoles": false,
    "rolesValue": "",
    "rolesType": "",
    "isAdmin": isAdmin,
    "rawPreview": "(none)"
};

if (isStruct(session.user)) {
    debugInfo.hasRoles = structKeyExists(session.user, "roles");
    if (debugInfo.hasRoles) {
        debugInfo.rolesValue = session.user.roles;
        if (isArray(session.user.roles)) {
            debugInfo.rolesType = "array";
        } else if (isSimpleValue(session.user.roles)) {
            debugInfo.rolesType = "simple";
        } else {
            debugInfo.rolesType = "unknown";
        }
    }

    try {
        debugInfo.rawPreview = left(serializeJSON(session.user), 200);
    } catch (any serializationError) {
        debugInfo.rawPreview = "[unserializable struct]";
    }
} else if (structKeyExists(session, "user")) {
    try {
        debugInfo.rawPreview = left(toString(session.user), 200);
    } catch (any simpleError) {
        debugInfo.rawPreview = "[unprintable value]";
    }
}
</cfscript>

<cfoutput>
<!DOCTYPE html>
<html>
<head>
    <title>Admin - System Management</title>
    <link rel="stylesheet" type="text/css" href="#cgi.context_path#/assets/css/lib/bootstrap.min.css">
    <style>
        body { padding: 20px; font-family: Arial, sans-serif; background-color: ##f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; }
        .header { background-color: ##dc3545; color: white; padding: 20px; border-radius: 5px; margin-bottom: 20px; }
        .card { background: white; border: 1px solid ##ddd; border-radius: 5px; padding: 20px; margin: 15px 0; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .card h3 { margin-top: 0; color: ##dc3545; }
        .alert { padding: 15px; border-radius: 5px; margin: 15px 0; }
        .alert-warning { background-color: ##fff3cd; border: 1px solid ##ffeeba; color: ##856404; }
        .alert-danger { background-color: ##f8d7da; border: 1px solid ##f5c6cb; color: ##721c24; }
        .stat-box { background-color: ##f8f9fa; padding: 15px; border-radius: 5px; margin: 10px 0; border-left: 4px solid ##dc3545; }
        .stat-box h4 { margin: 0 0 10px 0; color: ##dc3545; }
        .stat-box .value { font-size: 2em; font-weight: bold; color: ##dc3545; }
        .user-item { background-color: ##f8f9fa; padding: 15px; border-radius: 3px; margin: 10px 0; display: flex; justify-content: space-between; align-items: center; }
        .user-info { flex: 1; }
        .user-info h4 { margin: 0 0 5px 0; }
        .user-role { display: inline-block; padding: 5px 10px; border-radius: 3px; font-size: 0.85em; margin: 0 3px 0 0; }
        .role-admin { background-color: ##dc3545; color: white; }
        .role-editor { background-color: ##ffc107; color: ##333; }
        .role-reader { background-color: ##17a2b8; color: white; }
        .nav-links { margin-bottom: 20px; }
        .nav-links a { display: inline-block; margin-right: 10px; padding: 10px 15px; background-color: ##dc3545; color: white; border-radius: 3px; text-decoration: none; border: none; cursor: pointer; }
        .nav-links a:hover { background-color: ##c82333; }
        .nav-links a.logout { background-color: ##6c757d; }
        .table { width: 100%; border-collapse: collapse; }
        .table th { background-color: ##f8f9fa; padding: 10px; text-align: left; border-bottom: 2px solid ##ddd; }
        .table td { padding: 10px; border-bottom: 1px solid ##ddd; }
        .table tr:hover { background-color: ##f8f9fa; }
        .btn { padding: 8px 12px; border-radius: 3px; border: 1px solid ##ddd; background-color: white; cursor: pointer; margin: 0 3px; }
        .btn-danger { background-color: ##dc3545; color: white; border: none; }
        .btn-warning { background-color: ##ffc107; color: ##333; border: none; }
        .action-buttons { text-align: right; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>⚙️ Admin Dashboard</h1>
            <p>System management and user administration - Admin access required</p>
        </div>

        <div class="nav-links">
            <a href="/dashboard.cfm">← Back to Dashboard</a>
            <a href="/editor.cfm">View Editor Page</a>
            <a href="/reader.cfm">View Reader Page</a>
            <a href="javascript:void(0);" onclick="confirmLogout();" class="logout">Logout</a>
        </div>

        <!-- DEBUG INFO -->
        <div class="card" style="background: ##ffffcc; border: 1px solid ##ffcc00;">
            <h3>DEBUG INFO - ROLE CHECK</h3>
            <p><strong>isAdmin result:</strong> #isAdmin#</p>
            <p><strong>hasUser:</strong> #debugInfo.hasUser#</p>
            <p><strong>isUserStruct:</strong> #debugInfo.isUserStruct#</p>
            <p><strong>hasRoles:</strong> #debugInfo.hasRoles#</p>
            <p><strong>rolesType:</strong> #debugInfo.rolesType#</p>
            <p><strong>rolesValue:</strong> #debugInfo.rolesType eq "array" ? arrayToList(debugInfo.rolesValue, ", ") : debugInfo.rolesValue#</p>
            <cfif structKeyExists(session, "debugParseResult")>
                <hr>
                <p><strong>Parse Result isStruct:</strong> #session.debugParseResult.isStruct#</p>
                <p><strong>Parse Result Keys:</strong> #session.debugParseResult.keys#</p>
            </cfif>
            <hr>
            <p><strong>Raw session.user type:</strong> #structKeyExists(session, "user") ? "exists" : "missing"#</p>
            <p><strong>Raw session.user value (first 200 chars):</strong> #debugInfo.rawPreview#</p>
        </div>

        <cfif not isAdmin>
            <div class="alert alert-danger">
                <strong>❌ Access Denied:</strong> You do not have permission to access the Admin page.<br>
                <strong>Required role:</strong> Admin<br>
                <strong>Your roles:</strong> 
                <cfif isStruct(session.user) and structKeyExists(session.user, "roles")>
                    <cfif isArray(session.user.roles)>
                        #arrayToList(session.user.roles, ", ")#
                    <cfelse>
                        #session.user.roles#
                    </cfif>
                <cfelse>
                    No roles assigned
                </cfif>
            </div>
        <cfelse>
            <div class="alert alert-warning">
                <strong>⚠️ Admin Area:</strong> You have full system access. Handle with care.
            </div>

        <div class="card">
            <h2>Welcome, #session.user.name#</h2>
            <p>As an <strong>Admin</strong>, you have complete system access and can manage all users and settings.</p>
            <hr>
            <p><strong>Your Access Level:</strong></p>
            <ul>
                <li>✓ View all reports</li>
                <li>✓ Create and edit all content</li>
                <li>✓ Manage user roles and assignments</li>
                <li>✓ View system logs and analytics</li>
                <li>✓ Configure system settings</li>
                <li>✓ Delete users and content</li>
            </ul>
        </div>

        <!-- System Statistics -->
        <div class="card">
            <h3>📊 System Statistics</h3>
            
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 15px;">
                <div class="stat-box">
                    <h4>Total Users</h4>
                    <div class="value">12,450</div>
                    <p><small>↑ 156 this month</small></p>
                </div>

                <div class="stat-box">
                    <h4>Active Admins</h4>
                    <div class="value">3</div>
                    <p><small>All systems operational</small></p>
                </div>

                <div class="stat-box">
                    <h4>Active Editors</h4>
                    <div class="value">24</div>
                    <p><small>Creating content</small></p>
                </div>

                <div class="stat-box">
                    <h4>Active Readers</h4>
                    <div class="value">8,234</div>
                    <p><small>Viewing content</small></p>
                </div>
            </div>
        </div>

        <!-- Role Management -->
        <div class="card">
            <h3>👥 User Management</h3>
            
            <table class="table">
                <thead>
                    <tr>
                        <th>User</th>
                        <th>Email</th>
                        <th>Role</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td><strong>#session.user.name#</strong></td>
                        <td>#session.user.email#</td>
                        <td><span class="user-role role-admin">Admin</span></td>
                        <td>Active</td>
                        <td class="action-buttons"><button class="btn btn-warning">Edit</button></td>
                    </tr>
                    <tr>
                        <td><strong>Jane Editor</strong></td>
                        <td>jane@example.com</td>
                        <td><span class="user-role role-editor">Editor</span></td>
                        <td>Active</td>
                        <td class="action-buttons">
                            <button class="btn btn-warning">Change Role</button>
                            <button class="btn btn-danger">Remove</button>
                        </td>
                    </tr>
                    <tr>
                        <td><strong>Bob Reader</strong></td>
                        <td>bob@example.com</td>
                        <td><span class="user-role role-reader">Reader</span></td>
                        <td>Active</td>
                        <td class="action-buttons">
                            <button class="btn btn-warning">Change Role</button>
                            <button class="btn btn-danger">Remove</button>
                        </td>
                    </tr>
                    <tr>
                        <td><strong>Alice Admin</strong></td>
                        <td>alice@example.com</td>
                        <td><span class="user-role role-admin">Admin</span></td>
                        <td>Active</td>
                        <td class="action-buttons">
                            <button class="btn btn-warning">Edit</button>
                            <button class="btn btn-danger">Remove</button>
                        </td>
                    </tr>
                    <tr>
                        <td><strong>Charlie Reader</strong></td>
                        <td>charlie@example.com</td>
                        <td><span class="user-role role-reader">Reader</span></td>
                        <td>Inactive</td>
                        <td class="action-buttons">
                            <button class="btn btn-warning">Activate</button>
                            <button class="btn btn-danger">Delete</button>
                        </td>
                    </tr>
                </tbody>
            </table>
        </div>

        <!-- System Configuration -->
        <div class="card">
            <h3>⚙️ System Configuration</h3>
            
            <div class="stat-box">
                <h4>Application Settings</h4>
                <p>
                    <strong>App Name:</strong> Content Management System<br>
                    <strong>Version:</strong> 2.0.1<br>
                    <strong>Last Updated:</strong> #dateFormat(now(), "mmm dd, yyyy")# at #timeFormat(now(), "hh:mm tt")#<br>
                    <strong>Database:</strong> Connected and healthy<br>
                    <strong>Backup Status:</strong> Last backup: 2 hours ago
                </p>
                <p><button class="btn btn-warning">Configure Settings</button></p>
            </div>
        </div>

        <!-- System Logs -->
        <div class="card">
            <h3>📋 Recent Activity Log</h3>
            
            <table class="table">
                <thead>
                    <tr>
                        <th>Timestamp</th>
                        <th>User</th>
                        <th>Action</th>
                        <th>Details</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td>#dateFormat(now(), "mmm dd, yyyy")# #timeFormat(now(), "hh:mm tt")#</td>
                        <td>#session.user.name#</td>
                        <td>Login</td>
                        <td>Admin accessed system</td>
                    </tr>
                    <tr>
                        <td>#dateFormat(now()-1, "mmm dd, yyyy")# 14:32</td>
                        <td>Jane Editor</td>
                        <td>Content Created</td>
                        <td>Published "Best Practices for Content"</td>
                    </tr>
                    <tr>
                        <td>#dateFormat(now()-1, "mmm dd, yyyy")# 10:15</td>
                        <td>Alice Admin</td>
                        <td>User Added</td>
                        <td>New user "Bob Reader" created</td>
                    </tr>
                    <tr>
                        <td>#dateFormat(now()-3, "mmm dd, yyyy")# 09:45</td>
                        <td>System</td>
                        <td>Backup</td>
                        <td>Automated backup completed</td>
                    </tr>
                </tbody>
            </table>
        </div>

        <div class="card">
            <h3>Debug - Your User Data</h3>
            <pre style="background: ##f8f9fa; padding: 10px; border-radius: 3px; overflow-x: auto; font-size: 0.85em;">#serializeJSON(session.user, true)#</pre>
        </div>
    </div>

        </cfif>

    <script>
        function confirmLogout() {
            if (confirm("Are you sure you want to logout?")) {
                window.location.href = "/logout.cfm";
            }
        }
    </script>
</body>
</html>
</cfoutput>
