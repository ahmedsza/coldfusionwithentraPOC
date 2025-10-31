# Azure Entra ID App Registration Setup Guide

## Overview
To receive email and other claims in your ID token from Azure Entra ID, you need to properly configure your app registration and request the correct scopes.

## Step 1: App Registration Configuration

### In Azure Portal:
1. Go to **Azure Entra ID** > **App Registrations**
2. Create or select your app registration
3. Go to **Authentication** tab

### Required Settings:
- **Redirect URI**: Make sure `https://yourdomain.com/callback.cfm` is registered
- **Access token lifetime**: Set appropriately (default 1 hour)
- **ID token lifetime**: Set appropriately (default 1 hour)

## Step 2: Configure Token Claims

Go to **Token Configuration** in your app registration:

1. Click **+ Add optional claim**
2. Select **ID** token type
3. Add these claims:
   - `email` (important for email)
   - `given_name` (first name)
   - `family_name` (last name)
   - `preferred_username` (username)
   - `oid` (object ID)

## Step 3: API Permissions

Go to **API Permissions**:

1. Click **+ Add a permission**
2. Select **Microsoft Graph**
3. Select **Delegated permissions**
4. Search for and add:
   - `openid` (required)
   - `profile` (required)
   - `email` (required)
   - `User.Read` (optional)

5. Click **Grant admin consent for [Your Tenant]**

## Step 4: Update Your OAuth Configuration

When redirecting to Azure Entra ID, include these scopes:

```
scope=openid profile email
```

### Full Authorization URL Example:
```
https://login.microsoftonline.com/{tenant-id}/oauth2/v2.0/authorize?
  client_id={your-client-id}
  &redirect_uri={your-callback-url}
  &response_type=id_token
  &scope=openid profile email
  &nonce={random-nonce}
  &response_mode=form_post
```

## Step 5: Expected JWT Claims

With proper configuration, your ID token should contain:

```json
{
  "aud": "your-client-id",
  "iss": "https://login.microsoftonline.com/{tenant-id}/v2.0",
  "iat": 1635789600,
  "exp": 1635793200,
  "sub": "user-object-id",
  "oid": "user-object-id",
  "preferred_username": "user@example.com",
  "email": "user@example.com",
  "given_name": "John",
  "family_name": "Doe",
  "name": "John Doe"
}
```

## Step 6: Update ColdFusion Code

Once configured, update `callback.cfm` to use the correct claim names:

```cfml
<cfif structKeyExists(session, "user")>
    <cfoutput>
        <h1>Welcome, #session.user.preferred_username#</h1>
        <p>Email: #session.user.email#</p>
        <p>Name: #session.user.name#</p>
    </cfoutput>
</cfif>
```

## Troubleshooting

### Email not appearing:
- Verify `email` permission is added in API Permissions
- Verify `email` is added in Token Configuration as optional claim
- Ensure `scope=email` is included in authorization request
- Check that admin consent has been granted

### Missing name/given_name/family_name:
- Add them as optional claims in Token Configuration
- Include `profile` scope in authorization request

### Debug:
1. Add this debug section to `callback.cfm`:
```cfml
<cfset jwt = session.user>
<cfdump var="#jwt#">
```

2. Check the actual claims returned in the JWT payload

## Important Notes

- **Tenant ID**: Found in Azure Entra ID > Overview > Tenant ID
- **Client ID**: Found in App Registration > Overview > Application (client) ID
- **Admin Consent**: Required for the email scope in some configurations
- **Nonce**: Use a random string to prevent replay attacks
- **State**: Use a state parameter for security (not shown in ID token flow example)

## Reference
- [Microsoft Learn: Configure app registration for ID token](https://learn.microsoft.com/en-us/azure/active-directory/develop/access-tokens)
- [Azure Entra ID Protocol](https://learn.microsoft.com/en-us/azure/active-directory/develop/v2-protocols)
