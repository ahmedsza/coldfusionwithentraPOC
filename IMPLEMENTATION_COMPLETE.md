# Entra App Roles - Complete Implementation Guide

## Quick Summary

You now have 4 role-based pages set up:

1. **Dashboard** (`/dashboard.cfm`) - Shows all pages and access based on user roles
2. **Reader** (`/reader.cfm`) - View-only access (all authenticated users)
3. **Editor** (`/editor.cfm`) - Create and edit content (Editors and Admins)
4. **Admin** (`/admin.cfm`) - Full system management (Admins only)

## Step-by-Step Setup in Azure Portal

### Step 1: Define App Roles in Manifest

1. Go to **Azure Portal** > **Azure Entra ID** > **App Registrations**
2. Select your application
3. Click **Manifest** in the left sidebar
4. Find or create the `appRoles` array in the JSON
5. **Replace the entire `appRoles` array** with this:

```json
"appRoles": [
    {
        "allowedMemberTypes": [
            "User"
        ],
        "description": "Administrator with full system access",
        "displayName": "Admin",
        "id": "a18a4ba1-a7b6-4fcf-92b4-a53f3212c137",
        "isEnabled": true,
        "origin": "application",
        "value": "admin"
    },
    {
        "allowedMemberTypes": [
            "User"
        ],
        "description": "Editor can create and edit content",
        "displayName": "Editor",
        "id": "a18a4ba1-a7b6-4fcf-92b4-a53f3212c138",
        "isEnabled": true,
        "origin": "application",
        "value": "editor"
    },
    {
        "allowedMemberTypes": [
            "User"
        ],
        "description": "Reader has read-only access",
        "displayName": "Reader",
        "id": "a18a4ba1-a7b6-4fcf-92b4-a53f3212c139",
        "isEnabled": true,
        "origin": "application",
        "value": "reader"
    }
]
```

6. Click **Save**

### Step 2: Add Roles Claim to Token Configuration

1. In your app registration, go to **Token Configuration**
2. Click **+ Add groups claim**
3. Select:
   - **Token Types:** ID
   - **Groups to include:** Application roles
4. Click **Save**

Alternatively (or additionally):
1. Click **+ Add optional claim**
2. Select **ID** token type
3. Search for and add: `roles`
4. Click **Save**

### Step 3: Assign Users to Roles via Enterprise Applications

1. Go to **Azure Entra ID** > **Enterprise Applications**
2. Search for and click your application
3. Click **Users and groups** in the left sidebar
4. Click **+ Add user/group**
5. **For each user**, select them and assign a role:
   - **Admin** for administrators
   - **Editor** for content creators
   - **Reader** for viewers (or no role if you want open reader access)
6. Click **Assign**

### Step 4: Verify in Your Application

1. Clear your browser cache
2. Go to `http://localhost:8888/t.cfm` to login
3. After logging in, you'll be redirected to `callback.cfm`
4. Click on the **Debug - User Data** section to see your JWT token
5. Look for the `roles` array in the JSON

### Expected JWT Token Structure

```json
{
  "aud": "074d8b6e-9fd4-4b47-8e89-dea02cff6018",
  "iss": "https://login.microsoftonline.com/fa10b9e3-442f-4fb2-bb37-1b37d38fcf32/v2.0",
  "iat": 1635789600,
  "exp": 1635793200,
  "sub": "aabbccdd-1122-3344-5566-77889900aabb",
  "email": "user@example.com",
  "name": "John Doe",
  "preferred_username": "john@example.com",
  "roles": ["editor", "admin"]
}
```

## File Structure Overview

### New Files Created

| File | Purpose | Accessible By |
|------|---------|---------------|
| `dashboard.cfm` | Main hub showing available pages | Authenticated users |
| `reader.cfm` | Reports and analytics (read-only) | All authenticated users |
| `editor.cfm` | Content creation and editing | Editors and Admins |
| `admin.cfm` | System management | Admins only |
| `ENTRA_APP_ROLES_SETUP.md` | Setup documentation | Reference |

### Updated Files

| File | Changes |
|------|---------|
| `t.cfm` | Added `profile` and `email` scopes |
| `Application.cfc` | Contains `parseJwt()` function |
| `callback.cfm` | Stores JWT in session; updated debug output |

## How Role-Based Access Works

### 1. User Logs In
- User clicks "Login" which redirects to `t.cfm`
- `t.cfm` redirects to Azure Entra ID with OAuth parameters
- User authenticates and grants permissions

### 2. Callback Processing
- Azure returns an ID token to `callback.cfm`
- `parseJwt()` decodes the JWT
- JWT is stored in `session.user`
- JWT includes the `roles` array

### 3. Role-Based Page Access
Each page checks user roles:

```cfml
<cfif hasRole("admin")>
    <!--- Show admin features --->
</cfif>
```

### 4. Access Control
- **Reader** (`reader.cfm`) - No role check (all authenticated users)
- **Editor** (`editor.cfm`) - Redirects if not editor or admin
- **Admin** (`admin.cfm`) - Redirects if not admin

## Testing the Roles

### Test as a Reader User
1. Create a test user in Azure Entra ID
2. Assign the **Reader** role to them
3. Login and verify:
   - ✓ Can access Reader page
   - ✗ Cannot access Editor page (redirected to dashboard)
   - ✗ Cannot access Admin page (redirected to dashboard)

### Test as an Editor User
1. Create a test user
2. Assign the **Editor** role
3. Login and verify:
   - ✓ Can access Reader page
   - ✓ Can access Editor page
   - ✗ Cannot access Admin page

### Test as an Admin User
1. Create a test user
2. Assign the **Admin** role
3. Login and verify:
   - ✓ Can access all pages
   - ✓ Can see all features

## Code Example: How Role Checking Works

### In Your ColdFusion Pages

```cfml
<cfscript>
function hasRole(role) {
    if (not structKeyExists(session.user, "roles")) {
        return false;
    }
    
    var roles = session.user.roles;
    if (isString(roles)) {
        roles = [roles];
    }
    return arrayContains(roles, role);
}
</cfscript>

<!-- In your page -->
<cfif hasRole("admin")>
    <!-- Admin content here -->
</cfif>
```

## Troubleshooting

### Roles Not Appearing in JWT
1. **Verify manifest is saved** - Click Save after editing appRoles
2. **Verify users are assigned** - Go to Enterprise Applications > Users and groups
3. **Verify token configuration** - Check that roles claim is configured
4. **Clear cache** - Clear browser cache and login again
5. **Check token** - Look at debug output on callback.cfm page

### Users Can't Access Pages They Should
1. Check the `roles` in debug output on callback.cfm
2. Verify the role name is spelled correctly (lowercase: "admin", "editor", "reader")
3. Verify user is assigned to role in Enterprise Applications
4. Check that no typos exist in your ColdFusion `hasRole()` checks

### "No matching function" Error
- This means the `Application.cfc` file wasn't loaded properly
- Restart ColdFusion/Lucee
- Check that Application.cfc has the `parseJwtFunction` in `onApplicationStart()`

## Advanced Features (Optional)

### Add More Roles
Edit the `appRoles` in your manifest and add new role objects with unique IDs.

### Custom Role Descriptions
Update the "description" field for each role to match your organization.

### Multiple Roles Per User
Users can be assigned multiple roles. They will all appear in the `roles` array in the JWT.

### Conditional Navigation
Show different navigation based on user role:

```cfml
<cfif hasRole("admin")>
    <a href="/admin.cfm">Admin Panel</a>
</cfif>
<cfif hasRole("editor") or hasRole("admin")>
    <a href="/editor.cfm">Create Content</a>
</cfif>
<a href="/reader.cfm">View Reports</a>
```

## Login Flow Diagram

```
User
  ↓
[t.cfm] → Redirect to Azure Entra ID OAuth
  ↓
[Azure Login Page] → User authenticates
  ↓
[Azure Consent] → User grants permissions
  ↓
[callback.cfm] ← Azure sends ID token
  ↓
[parseJwt()] → Decode JWT
  ↓
[session.user] ← Store decoded token
  ↓
[dashboard.cfm] → Show dashboard with role-based sections
  ↓
[reader.cfm / editor.cfm / admin.cfm] ← Access based on roles
```

## Security Considerations

1. **Always validate JWT signature** (currently this is basic implementation)
2. **Use HTTPS** in production
3. **Validate nonce** to prevent replay attacks
4. **Store secrets securely** - Never hardcode client secret in production
5. **Validate redirect_uri** - Only allow trusted URLs
6. **Validate state parameter** - Included in your current code
7. **Add role-based audit logging** - Log who accessed what

## References

- [Microsoft: Add app roles](https://learn.microsoft.com/en-us/azure/active-directory/develop/howto-add-app-roles-in-azure-ad-apps)
- [Microsoft: Token configuration](https://learn.microsoft.com/en-us/azure/active-directory/develop/active-directory-optional-claims)
- [Microsoft: Assign users to roles](https://learn.microsoft.com/en-us/azure/active-directory/enterprise-users/groups-assign-member-owner)
- [OAuth 2.0 Specification](https://tools.ietf.org/html/rfc6749)

## Next Steps

1. ✅ Define app roles in manifest (Step 1 above)
2. ✅ Add roles claim to token configuration (Step 2)
3. ✅ Assign test users to roles (Step 3)
4. ✅ Test the complete flow
5. (Optional) Add more sophisticated JWT validation
6. (Optional) Add role-based audit logging
7. (Optional) Create custom role management UI
