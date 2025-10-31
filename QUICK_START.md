# Quick Start Guide - Azure Entra Roles

## What You Have Now

✅ **4 Role-Based Pages:**
- **Dashboard** - Navigation hub
- **Reader** - View reports (all users)
- **Editor** - Create content (Editors & Admins)
- **Admin** - Manage system (Admins only)

✅ **Authentication Flow:**
- Login via Azure Entra ID
- JWT decoding with roles
- Session-based access control

## Quick Setup (5 Minutes)

### 1. Update Your App Manifest (Azure Portal)

1. Go to Azure Portal → Azure Entra ID → App Registrations → Your App
2. Click **Manifest**
3. Find `"appRoles": []`
4. Copy-paste the 3 roles from `ENTRA_APP_ROLES_SETUP.md` (lines 17-63)
5. Click **Save**

### 2. Assign Users to Roles

1. Go to **Enterprise Applications** → Your App
2. Click **Users and groups**
3. Click **+ Add user/group**
4. Select a user and assign a role (Admin, Editor, or Reader)
5. Repeat for all test users

### 3. Test Your App

1. Clear browser cache
2. Go to `http://localhost:8888/dashboard.cfm` (not logged in yet)
3. You'll be redirected to `t.cfm` → Azure login
4. Login with a test user
5. You'll see the dashboard with role-based content

## URL Reference

| URL | Purpose |
|-----|---------|
| `/dashboard.cfm` | Main dashboard (role-based nav) |
| `/reader.cfm` | Reports page (all users) |
| `/editor.cfm` | Content creation (editors+admins) |
| `/admin.cfm` | System management (admins only) |
| `/t.cfm` | Login page |
| `/callback.cfm` | OAuth callback (auto-redirect) |

## Testing Scenarios

### Test 1: Reader User
- **In Azure:** Assign "Reader" role to user
- **Expected:** ✓ Reader page, ✗ Editor page, ✗ Admin page

### Test 2: Editor User  
- **In Azure:** Assign "Editor" role to user
- **Expected:** ✓ Reader page, ✓ Editor page, ✗ Admin page

### Test 3: Admin User
- **In Azure:** Assign "Admin" role to user
- **Expected:** ✓ All pages accessible

### Test 4: No Role User
- **In Azure:** Don't assign any role (or Reader has no restriction)
- **Expected:** ✓ Reader page, ✗ Editor page, ✗ Admin page

## How to Check Your JWT Token

1. Login to the app
2. Go to `/dashboard.cfm`
3. Scroll to bottom: "Debug - User Token Data"
4. Look for `"roles": ["admin"]` or similar

## Common Errors & Solutions

| Error | Solution |
|-------|----------|
| `No matching function [PARSEJWT]` | Restart ColdFusion after updating Application.cfc |
| Roles not in JWT | Check Token Configuration → add roles claim |
| Can't access editor page | User needs Editor or Admin role assigned in Azure |
| Redirect loop | Clear browser cookies and cache |

## Customization Ideas

1. **Change role names** - Edit appRoles in manifest
2. **Add more roles** - Add new objects to appRoles array
3. **Change page styling** - Edit CSS in .cfm files
4. **Add actual content** - Replace demo content with real data
5. **Add database integration** - Query DB based on user roles
6. **Add role-based features** - Add conditional logic per role

## File Descriptions

```
dashboard.cfm        - Hub page with role-based navigation
reader.cfm          - Reports/analytics (all users)
editor.cfm          - Content creation (editors+admins)
admin.cfm           - System management (admins only)
callback.cfm        - OAuth callback handler
t.cfm               - Login initiator
Application.cfc     - JWT parsing function
```

## Next Steps

1. ✅ Add roles to manifest in Azure Portal
2. ✅ Assign users to roles
3. ✅ Test login flow
4. ✅ Verify roles appear in JWT
5. ⚠️ (Optional) Add more sophisticated access control
6. ⚠️ (Optional) Add audit logging
7. ⚠️ (Optional) Validate JWT signature

## Important Notes

- **Roles are case-sensitive** in code: "admin", not "Admin"
- **Changes to manifest take ~5 minutes** to propagate
- **Clear browser cache** after role changes
- **JWT expires** - Users need to re-login after token expiration
- **Roles are optional** - Users can have zero or multiple roles

## Support

For detailed setup instructions, see:
- `IMPLEMENTATION_COMPLETE.md` - Full guide with troubleshooting
- `ENTRA_APP_ROLES_SETUP.md` - Azure Entra configuration details
- `AZURE_ENTRA_SETUP.md` - Email/profile claims setup

Good luck! 🚀
