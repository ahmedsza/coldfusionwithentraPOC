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

// Check if user is Editor only
isEditor = hasRole("editor");
isAdmin = hasRole("admin");

// Handle form submission
if (structKeyExists(form, "action") and form.action eq "save") {
    // Simulate saving content
    session.successMessage = "Content saved successfully!";
}
</cfscript>

<cfoutput>
<!DOCTYPE html>
<html>
<head>
    <title>Editor - Create & Edit Content</title>
    <link rel="stylesheet" type="text/css" href="#cgi.context_path#/assets/css/lib/bootstrap.min.css">
    <style>
        body { padding: 20px; font-family: Arial, sans-serif; background-color: ##f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; }
        .header { background-color: ##ffc107; color: ##333; padding: 20px; border-radius: 5px; margin-bottom: 20px; }
        .card { background: white; border: 1px solid ##ddd; border-radius: 5px; padding: 20px; margin: 15px 0; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .card h3 { margin-top: 0; color: ##ffc107; }
        .alert { padding: 15px; border-radius: 5px; margin: 15px 0; }
        .alert-success { background-color: ##d4edda; border: 1px solid ##c3e6cb; color: ##155724; }
        .form-group { margin: 20px 0; }
        .form-group label { display: block; font-weight: bold; margin-bottom: 5px; }
        .form-group input[type="text"],
        .form-group textarea,
        .form-group select { width: 100%; padding: 10px; border: 1px solid ##ddd; border-radius: 3px; font-family: Arial; }
        .form-group textarea { resize: vertical; min-height: 200px; }
        .nav-links { margin-bottom: 20px; }
        .nav-links a { display: inline-block; margin-right: 10px; padding: 10px 15px; background-color: ##ffc107; color: ##333; border-radius: 3px; text-decoration: none; border: none; cursor: pointer; }
        .nav-links a:hover { background-color: ##e0a800; }
        .nav-links a.logout { background-color: ##6c757d; color: white; }
        .content-item { background-color: ##f8f9fa; padding: 15px; margin: 10px 0; border-radius: 3px; border-left: 4px solid ##ffc107; }
        .content-item h4 { margin: 0 0 5px 0; }
        .content-item .meta { font-size: 0.85em; color: ##666; }
        .btn { padding: 10px 20px; border-radius: 3px; border: none; cursor: pointer; font-weight: bold; }
        .btn-primary { background-color: ##ffc107; color: ##333; }
        .btn-primary:hover { background-color: ##e0a800; }
        .btn-secondary { background-color: ##6c757d; color: white; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>✏️ Editor Dashboard</h1>
            <p>Create and edit content - Editor access required</p>
        </div>

        <div class="nav-links">
            <a href="/dashboard.cfm">← Back to Dashboard</a>
            <a href="/reader.cfm">View Reader Page</a>
            <a href="javascript:void(0);" onclick="confirmLogout();" class="logout">Logout</a>
        </div>

        <cfif structKeyExists(session, "successMessage")>
            <div class="alert alert-success">
                #session.successMessage#
                <cfset structDelete(session, "successMessage")>
            </div>
        </cfif>

        <cfif not isEditor>
            <div class="alert" style="background-color: ##fff3cd; border: 1px solid ##ffeeba; color: ##856404; padding: 15px; border-radius: 5px; margin: 15px 0;">
                <strong>❌ Access Denied:</strong> You do not have permission to access the Editor page.<br>
                <strong>Required role:</strong> Editor<br>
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
            <div class="card">
                <h2>Welcome, #session.user.name#</h2>
                <p>As an <strong>Editor</strong>, you can create and edit content. You have write access to the system.</p>
                <hr>
                <p><strong>Your Access Level:</strong></p>
                <ul>
                    <li>✓ View all reports</li>
                    <li>✓ Create new content</li>
                    <li>✓ Edit content you created</li>
                    <li>✓ Publish content</li>
                    <li>✗ Manage all users (requires Admin role)</li>
            </ul>
        </div>

        <!-- Create New Content Form -->
        <div class="card">
            <h3>📝 Create New Content</h3>
            <form method="post">
                <input type="hidden" name="action" value="save">
                
                <div class="form-group">
                    <label for="title">Content Title</label>
                    <input type="text" id="title" name="title" placeholder="Enter a title for your content" required>
                </div>

                <div class="form-group">
                    <label for="category">Category</label>
                    <select id="category" name="category" required>
                        <option value="">-- Select a category --</option>
                        <option value="tutorial">Tutorial</option>
                        <option value="guide">Guide</option>
                        <option value="news">News</option>
                        <option value="documentation">Documentation</option>
                        <option value="other">Other</option>
                    </select>
                </div>

                <div class="form-group">
                    <label for="content">Content</label>
                    <textarea id="content" name="content" placeholder="Enter your content here..." required></textarea>
                </div>

                <div class="form-group">
                    <label for="tags">Tags (comma-separated)</label>
                    <input type="text" id="tags" name="tags" placeholder="e.g. tutorial, guide, how-to">
                </div>

                <div style="margin: 20px 0;">
                    <button type="submit" class="btn btn-primary">Save Content</button>
                    <button type="reset" class="btn btn-secondary">Clear Form</button>
                </div>
            </form>
        </div>

        <!-- Your Recent Content -->
        <div class="card">
            <h3>📚 Your Recent Content</h3>
            
            <div class="content-item">
                <h4>Getting Started with the Dashboard</h4>
                <div class="meta">
                    <strong>Category:</strong> Tutorial | <strong>Status:</strong> Published | <strong>Created:</strong> #dateFormat(now(), "mmm dd, yyyy")#
                </div>
                <p>A comprehensive guide to understanding and using the dashboard system...</p>
                <p>
                    <a href="javascript:void(0);">Edit</a> | 
                    <a href="javascript:void(0);">View</a> | 
                    <a href="javascript:void(0);">Delete</a>
                </p>
            </div>

            <div class="content-item">
                <h4>Best Practices for Content</h4>
                <div class="meta">
                    <strong>Category:</strong> Guide | <strong>Status:</strong> Published | <strong>Created:</strong> #dateFormat(now()-7, "mmm dd, yyyy")#
                </div>
                <p>Tips and best practices for creating high-quality content in our system...</p>
                <p>
                    <a href="javascript:void(0);">Edit</a> | 
                    <a href="javascript:void(0);">View</a> | 
                    <a href="javascript:void(0);">Delete</a>
                </p>
            </div>

            <div class="content-item">
                <h4>API Integration Guide</h4>
                <div class="meta">
                    <strong>Category:</strong> Documentation | <strong>Status:</strong> Draft | <strong>Created:</strong> #dateFormat(now()-14, "mmm dd, yyyy")#
                </div>
                <p>Learn how to integrate with our API endpoints...</p>
                <p>
                    <a href="javascript:void(0);">Edit</a> | 
                    <a href="javascript:void(0);">View</a> | 
                    <a href="javascript:void(0);">Delete</a>
                </p>
            </div>
        </div>

        <div class="card">
            <h3>Debug - Your User Data</h3>
            <pre style="background: ##f8f9fa; padding: 10px; border-radius: 3px; overflow-x: auto; font-size: 0.85em;">#serializeJSON(session.user, true)#</pre>
        </div>
        </cfif>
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
