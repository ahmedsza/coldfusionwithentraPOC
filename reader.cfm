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
</cfscript>

<cfoutput>
<!DOCTYPE html>
<html>
<head>
    <title>Reader - View Reports</title>
    <link rel="stylesheet" type="text/css" href="#cgi.context_path#/assets/css/lib/bootstrap.min.css">
    <style>
        body { padding: 20px; font-family: Arial, sans-serif; background-color: ##f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; }
        .header { background-color: ##17a2b8; color: white; padding: 20px; border-radius: 5px; margin-bottom: 20px; }
        .card { background: white; border: 1px solid ##ddd; border-radius: 5px; padding: 20px; margin: 15px 0; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .card h3 { margin-top: 0; color: ##17a2b8; }
        .report { background-color: ##f8f9fa; padding: 15px; border-left: 4px solid ##17a2b8; margin: 10px 0; }
        .report h4 { margin: 0 0 10px 0; }
        .stat { display: inline-block; background: white; padding: 15px; margin: 10px; border-radius: 5px; text-align: center; min-width: 150px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .stat-value { font-size: 2em; font-weight: bold; color: ##17a2b8; }
        .stat-label { color: ##666; font-size: 0.9em; }
        .nav-links { margin-bottom: 20px; }
        .nav-links a { display: inline-block; margin-right: 10px; padding: 10px 15px; background-color: ##17a2b8; color: white; border-radius: 3px; text-decoration: none; }
        .nav-links a:hover { background-color: ##138496; }
        .nav-links a.logout { background-color: ##6c757d; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>📊 Reader Dashboard</h1>
            <p>View reports and analytics - Read-only access</p>
        </div>

        <div class="nav-links">
            <a href="/dashboard.cfm">← Back to Dashboard</a>
            <a href="javascript:void(0);" onclick="confirmLogout();" class="logout">Logout</a>
        </div>

        <div class="card">
            <h2>Welcome, #session.user.name#</h2>
            <p>As a <strong>Reader</strong>, you can view all reports and analytics. You have read-only access to the system.</p>
            <hr>
            <p><strong>Your Access Level:</strong></p>
            <ul>
                <li>✓ View all reports</li>
                <li>✓ Download data exports</li>
                <li>✓ Access analytics dashboards</li>
                <li>✗ Create or edit content (requires Editor role)</li>
                <li>✗ Manage users (requires Admin role)</li>
            </ul>
        </div>

        <!-- Sample Reports -->
        <div class="card">
            <h3>📈 System Reports</h3>
            
            <div class="report">
                <h4>Monthly User Activity Report</h4>
                <p>This month's user engagement metrics and activity summary.</p>
                <p><small>Generated: #dateFormat(now(), "mmm dd, yyyy")# at #timeFormat(now(), "hh:mm tt")#</small></p>
            </div>

            <div class="report">
                <h4>Content Analytics Dashboard</h4>
                <p>Overview of content performance, views, and engagement rates.</p>
                <p><small>Updated hourly</small></p>
            </div>

            <div class="report">
                <h4>System Health Report</h4>
                <p>Application performance metrics and system status.</p>
                <p><small>Last updated: 5 minutes ago</small></p>
            </div>
        </div>

        <!-- Statistics -->
        <div class="card">
            <h3>📊 Key Statistics</h3>
            <div>
                <div class="stat">
                    <div class="stat-value">12,450</div>
                    <div class="stat-label">Total Users</div>
                </div>
                <div class="stat">
                    <div class="stat-value">3,287</div>
                    <div class="stat-label">Active Today</div>
                </div>
                <div class="stat">
                    <div class="stat-value">589</div>
                    <div class="stat-label">New Content</div>
                </div>
                <div class="stat">
                    <div class="stat-value">98.9%</div>
                    <div class="stat-label">Uptime</div>
                </div>
            </div>
        </div>

        <!-- Sample Data Table -->
        <div class="card">
            <h3>📋 Recent Content</h3>
            <table class="table table-striped">
                <thead>
                    <tr>
                        <th>Title</th>
                        <th>Author</th>
                        <th>Date</th>
                        <th>Views</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td>Getting Started with the Dashboard</td>
                        <td>John Admin</td>
                        <td>#dateFormat(now(), "mmm dd, yyyy")#</td>
                        <td>245</td>
                    </tr>
                    <tr>
                        <td>Best Practices for Content</td>
                        <td>Jane Editor</td>
                        <td>#dateFormat(now()-1, "mmm dd, yyyy")#</td>
                        <td>156</td>
                    </tr>
                    <tr>
                        <td>System Updates for October</td>
                        <td>John Admin</td>
                        <td>#dateFormat(now()-3, "mmm dd, yyyy")#</td>
                        <td>89</td>
                    </tr>
                </tbody>
            </table>
        </div>

        <div class="card">
            <h3>Debug - Your User Data</h3>
            <pre style="background: ##f8f9fa; padding: 10px; border-radius: 3px; overflow-x: auto; font-size: 0.85em;">#serializeJSON(session.user, true)#</pre>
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
</cfoutput>
