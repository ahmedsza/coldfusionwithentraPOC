<cfset authSettings = structKeyExists(application, "settings") ? application.settings : {}>
<cfset clientId = structKeyExists(authSettings, "clientId") ? authSettings.clientId : "">
<cfset clientSecret = structKeyExists(authSettings, "clientSecret") ? authSettings.clientSecret : "">
<cfset tenantId = structKeyExists(authSettings, "tenantId") ? authSettings.tenantId : "">
<cfset redirectUri = structKeyExists(authSettings, "redirectUri") ? authSettings.redirectUri : "http://localhost:8888/callback.cfm">

<cfif not len(clientId)>
	<cfthrow message="Azure Client ID configuration missing" detail="Set AZURE_CLIENT_ID in environment variables or config/local.env.json">
</cfif>

<cfif not len(tenantId)>
	<cfthrow message="Azure Tenant ID configuration missing" detail="Set AZURE_TENANT_ID in environment variables or config/local.env.json">
</cfif>

<cfset authority = "https://login.microsoftonline.com/#tenantId#">
<cfset authorizeEndpoint = "#authority#/oauth2/v2.0/authorize">

<cfset state = createUUID()>
<cfset nonce = createUUID()>
<cfset authUrl = "#authorizeEndpoint#?client_id=#clientId#&response_type=id_token&redirect_uri=#redirectUri#&response_mode=form_post&scope=openid+profile+email&state=#state#&nonce=#nonce#">

<cfoutput>
<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<title>Sign In</title>
	<style>
		body { font-family: Arial, sans-serif; background: ##f4f4f4; margin: 0; padding: 0; }
		.container { max-width: 480px; margin: 6rem auto; padding: 2rem; background: ##ffffff; border-radius: 8px; box-shadow: 0 2px 12px rgba(0,0,0,0.1); text-align: center; }
		h1 { margin-bottom: 1rem; }
		p { color: ##555555; }
		.btn { display: inline-block; padding: 0.75rem 1.5rem; margin-top: 1.5rem; background: ##0078d4; color: ##ffffff; text-decoration: none; border-radius: 4px; font-weight: bold; }
		.btn:hover { background: ##005fa3; }
	</style>
</head>
<body>
	<div class="container">
		<h1>Sign in with Microsoft Entra</h1>
	<p>Click the button below to authenticate and return to the application.</p>
	<p style="margin-top: 1rem; font-size: 0.9rem; color: ##777777;">Using tenant <code>#tenantId#</code> and redirect URI <code>#redirectUri#</code>.</p>
	<a href="#authUrl#" class="btn">Continue to Microsoft Login</a>
	</div>
</body>
</html>
</cfoutput>


