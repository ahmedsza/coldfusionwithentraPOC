# Azure Entra App Roles Setup Guide

## Overview
This guide walks you through setting up app roles in Azure Entra ID. Users will be assigned roles (Editor, Reader, Admin), and these roles will appear in the JWT token's `roles` claim.


## Step 1: Define App Roles in Azure Portal

1. Go to **Azure Entra ID** > **App Registrations** > Your App
2. Click on **Manifest** in the left sidebar
3. Find the `appRoles` array (or add it if it doesn't exist)
4. Replace the `appRoles` section with:

```json
"appRoles": [
    {
        "allowedMemberTypes": [
            "User"
        ],
        "description": "Admin role with full access",
        "displayName": "Admin",
        "id": "ad21aa38-fad0-4d30-b4df-c88b43cc1234",
        "isEnabled": true,
        "origin": "application",
        "value": "admin"
    },
    {
        "allowedMemberTypes": [
            "User"
        ],
        "description": "Editor role with edit permissions",
        "displayName": "Editor",
        "id": "1c73c0fe-c0b2-44a0-8ab0-c6c4c88c5678",
        "isEnabled": true,
        "origin": "application",
        "value": "editor"
    },
    {
        "allowedMemberTypes": [
            "User"
        ],
        "description": "Reader role with read-only permissions",
        "displayName": "Reader",
        "id": "4a82f2e1-c2b4-4d5e-8b9c-d7f8g9h0i1j2",
        "isEnabled": true,
        "origin": "application",
        "value": "reader"
    }
]
```

5. Click **Save**

## Step 2: Add Roles Claim to Token Configuration

1. In your app registration, go to **Token Configuration**
2. Click **+ Add groups claim**
3. Select:
   - Token Types: **ID**
   - Select group types: **Application roles**
4. Click **Save**

Alternatively, add as optional claim:
1. Click **+ Add optional claim**
2. Select **ID** token
3. Add claim: `roles`
4. Click **Save**

## Step 3: Assign Users to Roles

### Method 1: Using Enterprise Applications

1. Go to **Azure Entra ID** > **Enterprise Applications**
2. Find your application
3. Click **Users and groups**
4. Click **+ Add user/group**
5. Select a user
6. Under "Select a role", choose one of: Admin, Editor, or Reader
7. Click **Assign**

### Method 2: Using Azure Portal UI

1. Go to **Azure Entra ID** > **App Registrations** > Your App
2. Go to **App roles** (under "Manage")
3. Click on each role to assign users

## Step 4: Update Token Configuration to Include Roles

1. Go to **Token Configuration**
2. Ensure roles claim is configured:
   - Add claim type: **roles**
   - Source: **Directory** or **Application roles**
3. Click **Save**

## Step 5: Update Authorization Request

In `t.cfm`, ensure your authorization URL is still correct (it should already have the proper scopes):

```cfml
<cfset authUrl = "#authorizeEndpoint#?client_id=#clientId#&response_type=id_token&redirect_uri=#redirectUri#&response_mode=form_post&scope=openid+profile+email&state=#state#&nonce=#nonce#">
```

The `roles` claim will automatically be included in the ID token if the user has assigned roles.

## Step 6: Expected JWT Token with Roles

Your decoded JWT should now look like:

```json
{
  "aud": "074d8b6e-9fd4-4b47-8e89-dea02cff6018",
  "iss": "https://login.microsoftonline.com/fa10b9e3-442f-4fb2-bb37-1b37d38fcf32/v2.0",
  "iat": 1635789600,
  "exp": 1635793200,
  "sub": "user-object-id",
  "email": "user@example.com",
  "name": "John Doe",
  "preferred_username": "john@example.com",
  "roles": ["editor"]
}
```

## Step 7: Using Roles in Your ColdFusion Application

Check the `roles` claim in your JWT:

```cfml
<cfif arrayContains(session.user.roles, "admin")>
    <!--- Show admin features --->
</cfif>
```

## Troubleshooting

### Roles not appearing in JWT:
1. Verify roles are defined in app manifest
2. Verify users are assigned to roles in Enterprise Applications
3. Verify `roles` claim is added in Token Configuration
4. Clear browser cache and login again
5. Check that you've selected the correct token type (ID token, not Access token)

### Users not showing in Enterprise Applications:
- You may need to use Azure AD Sync or manual assignment through the portal

### JWT doesn't contain roles:
1. Go to your app in Enterprise Applications
2. Click "Users and groups" to verify assignments
3. Confirm the user has a role assigned

## Reference Links
- [Microsoft: Configure app roles](https://learn.microsoft.com/en-us/azure/active-directory/develop/howto-add-app-roles-in-azure-ad-apps)
- [Microsoft: Configure optional claims](https://learn.microsoft.com/en-us/azure/active-directory/develop/active-directory-optional-claims)
- [App manifest reference](https://learn.microsoft.com/en-us/azure/active-directory/develop/reference-app-manifest)
