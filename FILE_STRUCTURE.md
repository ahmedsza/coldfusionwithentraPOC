# File Structure & Overview

## Complete Project Structure

```
d:\coldfusion\webapps\ROOT\
│
├── 🔐 Authentication & Core
│   ├── Application.cfc                (JWT parsing, app config)
│   ├── t.cfm                         (Login initiator)
│   └── callback.cfm                  (OAuth callback handler)
│
├── 📊 Role-Based Pages
│   ├── dashboard.cfm                 (Main hub - all users)
│   ├── reader.cfm                    (Reports - all users)
│   ├── editor.cfm                    (Create content - editors+admins)
│   └── admin.cfm                     (System management - admins only)
│
├── 📖 Documentation
│   ├── README.md                     (This file - complete summary)
│   ├── QUICK_START.md               (5-minute setup guide ⭐ START HERE)
│   ├── IMPLEMENTATION_COMPLETE.md   (Detailed implementation)
│   ├── ENTRA_APP_ROLES_SETUP.md     (Azure role configuration)
│   └── AZURE_ENTRA_SETUP.md         (Email/profile setup)
│
├── 🎨 Assets
│   └── css/
│       ├── lib/
│       │   └── bootstrap.min.css     (Bootstrap framework)
│       └── core/
│           ├── _ed07b761.core.min.css
│           └── ie8.css
│
├── 📁 Default/Demo Files
│   ├── index.cfm                    (Default Lucee homepage)
│   ├── demo.cfm                     (Simple demo)
│   └── test.json                    (Test file)
│
└── 🖼️ Other Assets
    └── js/, img/, etc.
```

## File Descriptions

### 🔐 Core Authentication Files

#### **Application.cfc** (UPDATED)
```cfml
- Lucee application configuration
- onApplicationStart() - Initializes app
- parseJwtFunction() - Decodes JWT tokens
- Stores parseJwt in application scope
```

#### **t.cfm** (UPDATED)
```cfml
- Login initiator page
- Builds OAuth authorization URL
- Includes scopes: openid, profile, email
- Redirects to Azure Entra ID
- YOUR CLIENT ID & TENANT ID HERE
```

#### **callback.cfm** (UPDATED)
```cfml
- OAuth callback handler
- Receives id_token from Azure
- Calls application.parseJwt() to decode
- Stores user data in session
- Redirects to dashboard.cfm
- Shows welcome message and redirects after 2 seconds
```

---

### 📊 Role-Based Application Pages

#### **dashboard.cfm** (NEW)
```
Purpose: Main navigation hub
Role Check: None (all authenticated users)
Features:
  - Welcome message with user info
  - Role badges showing user's roles
  - Links to all available pages
  - Conditional display of restricted pages
  - Debug section showing JWT token data
```

**Access Control:**
- ✓ All authenticated users can access
- Shows available pages based on role
- Shows restricted pages as "unavailable"

**Sample Content:**
- Navigation to Reader, Editor, Admin pages
- User information display
- Role assignment badges
- Debug JWT output

---

#### **reader.cfm** (NEW)
```
Purpose: View reports and analytics
Role Check: NONE (open to all authenticated users)
Features:
  - Sample reports and analytics
  - System statistics
  - Recent content table
  - Read-only information
  - Links to other pages
```

**Access Control:**
- ✓ All authenticated users
- ✓ Readers
- ✓ Editors  
- ✓ Admins

**Sample Content:**
- Monthly reports
- System health metrics
- User activity stats
- Content analytics dashboard

---

#### **editor.cfm** (NEW)
```
Purpose: Create and edit content
Role Check: REQUIRED (Editor or Admin)
Features:
  - Access restricted to editors+admins
  - Form to create new content
  - List of user's recent content
  - Edit/view/delete actions
  - Category and tag selection
```

**Access Control:**
- ✓ Editors (Editor role)
- ✓ Admins (Admin role)
- ✗ Readers (redirected to dashboard)
- ✗ Unauthenticated (redirected to login)

**Redirect Logic:**
```cfml
if (not (hasRole("editor") or hasRole("admin"))) {
    cflocation url="/dashboard.cfm";
}
```

**Sample Content:**
- Content creation form
- Recent content with edit options
- Category dropdown
- Tags input field

---

#### **admin.cfm** (NEW)
```
Purpose: System management and administration
Role Check: REQUIRED (Admin only)
Features:
  - Access restricted to admins only
  - User management table
  - System statistics
  - Role assignments
  - Activity logs
  - System configuration
```

**Access Control:**
- ✓ Admins only (Admin role)
- ✗ All other users (redirected to dashboard)

**Redirect Logic:**
```cfml
if (not hasRole("admin")) {
    cflocation url="/dashboard.cfm";
}
```

**Sample Content:**
- Total users, active admins/editors/readers
- User management interface
- Activity logs
- System configuration section

---

### 📖 Documentation Files

#### **README.md** (THIS FILE)
- Complete project overview
- Setup instructions
- Technical details
- Troubleshooting guide

#### **QUICK_START.md** ⭐ **START HERE**
- 5-minute quick setup
- Essential steps only
- Common error solutions
- URL reference

#### **IMPLEMENTATION_COMPLETE.md**
- Detailed step-by-step guide
- Azure Portal configuration
- Testing scenarios
- Advanced features
- Security considerations

#### **ENTRA_APP_ROLES_SETUP.md**
- Define app roles in manifest
- Token configuration
- Assign users to roles
- Expected JWT structure
- Troubleshooting tips

#### **AZURE_ENTRA_SETUP.md** (EXISTING)
- Email/profile claims setup
- API permissions
- OAuth configuration

---

## User Flow Diagram

```
┌─────────────────┐
│   Start Page    │ (any .cfm page)
└────────┬────────┘
         │
         ↓
    Not Logged In?
         │
    YES │ Redirect to /t.cfm
         ↓
    ┌─────────────────┐
    │    t.cfm        │ (Login Initiator)
    │  Build OAuth    │ Shows OAuth URL
    │    Redirect     │ Redirects to Azure
    └────────┬────────┘
             │
             ↓
    ┌─────────────────────────────────────┐
    │    Azure Entra ID Login Page        │
    │  User enters credentials            │
    │  User grants permission             │
    │  Azure includes "roles" in token    │
    └────────┬────────────────────────────┘
             │
             ↓ POST with id_token
    ┌─────────────────────────────────────┐
    │      callback.cfm                   │
    │  Receive id_token in form           │
    │  Call application.parseJwt()        │
    │  Store decoded JWT in session       │
    │  Redirect to /dashboard.cfm         │
    └────────┬────────────────────────────┘
             │
             ↓
    ┌─────────────────────────────────────┐
    │     dashboard.cfm                   │
    │  Welcome user                       │
    │  Show available pages by role       │
    │  Display user info & roles          │
    │  Show debug JWT data                │
    └────────┬────────────────────────────┘
             │
    ┌────────┴──────────┬─────────────┬──────────────┐
    │                   │             │              │
    ↓                   ↓             ↓              ↓
┌────────┐          ┌────────┐   ┌────────┐     ┌────────┐
│Reader  │          │Editor  │   │ Admin  │     │Logout  │
│        │          │        │   │        │     │        │
│All     │          │Edit    │   │Manage  │     │Clear   │
│Users   │          │Only    │   │All     │     │Session │
│        │          │        │   │        │     │        │
└────────┘          └────────┘   └────────┘     └────────┘
```

---

## Role-Based Access Matrix

```
╔══════════════╦════════╦════════╦═══════╗
║    Page      ║ Reader ║ Editor ║ Admin ║
╠══════════════╬════════╬════════╬═══════╣
║ dashboard    ║   ✓    ║   ✓    ║   ✓   ║
║ reader       ║   ✓    ║   ✓    ║   ✓   ║
║ editor       ║   ✗    ║   ✓    ║   ✓   ║
║ admin        ║   ✗    ║   ✗    ║   ✓   ║
║ Login (t)    ║   ✓    ║   ✓    ║   ✓   ║
╚══════════════╩════════╩════════╩═══════╝

Legend:
✓ = Accessible
✗ = Redirected to dashboard
```

---

## Key Implementation Details

### JWT Token Structure in Session

```cfml
session.user = {
    "aud": "074d8b6e-9fd4-4b47-8e89-dea02cff6018",
    "iss": "https://login.microsoftonline.com/...",
    "iat": 1635789600,
    "exp": 1635793200,
    "sub": "user-object-id",
    "email": "user@example.com",
    "name": "John Doe",
    "preferred_username": "john@example.com",
    "oid": "user-object-id",
    "roles": ["editor", "admin"]
}
```

### Role Checking Function (in each page)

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
```

### Access Control Pattern

```cfml
<!--- Option 1: Redirect if access denied --->
<cfif not hasRole("admin")>
    <cflocation url="/dashboard.cfm">
</cfif>

<!--- Option 2: Show/hide based on role --->
<cfif hasRole("admin")>
    <div>Admin content here</div>
</cfif>
```

---

## Setup Sequence

```
1. Azure Portal Configuration
   └── Add roles to app manifest
   └── Configure token claims
   └── Assign users to roles

2. Test Application Locally
   └── Clear browser cache
   └── Go to /dashboard.cfm
   └── Redirected to login
   └── Login with test user
   └── Verify roles in JWT

3. Verify Access Control
   └── Test with Reader role
   └── Test with Editor role
   └── Test with Admin role
   └── Test access restrictions
```

---

## How to Use Each Page

### For End Users
1. **Navigate to `/dashboard.cfm`**
2. **System redirects to Azure login** (if not logged in)
3. **After login, see role-based dashboard**
4. **Click links to available pages**
5. **Restricted pages show "Access Denied"**
6. **Click Logout to clear session**

### For Developers
1. **Modify `/t.cfm`** to change OAuth configuration
2. **Modify `/Application.cfc`** for JWT parsing logic
3. **Modify role-based pages** to add features
4. **Update `/dashboard.cfm`** for navigation
5. **Check `/QUICK_START.md`** for setup

---

## Deployment Checklist

- [ ] Update client ID and tenant ID in `t.cfm`
- [ ] Update redirect URI in Azure Portal
- [ ] Test with production Azure app registration
- [ ] Use HTTPS in production
- [ ] Move secrets to environment variables
- [ ] Add JWT signature validation
- [ ] Add audit logging
- [ ] Test all role scenarios
- [ ] Document custom changes
- [ ] Set up monitoring and alerts

---

**Ready to get started?** 
📖 Go to **QUICK_START.md** for the 5-minute setup guide!
