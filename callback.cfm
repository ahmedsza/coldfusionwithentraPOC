<cfif structKeyExists(form, "id_token")>
    <cfset idToken = form.id_token>
    
    <!--- Try to parse the JWT --->
    <cftry>
        <cfset parsedResult = application.parseJwt(idToken)>
        
        <!--- Store individual fields in session to avoid serialization issues --->
        <cfset session.user = {}>
        <cfloop collection="#parsedResult#" item="key">
            <cfset session.user[key] = parsedResult[key]>
        </cfloop>
        
        <!--- Debug: Store the parsed result type in session for debugging --->
        <cfif isStruct(parsedResult)>
            <cfset session.debugParseResult = {
                "isStruct": true,
                "keys": structKeyList(parsedResult)
            }>
        <cfelse>
            <cfset session.debugParseResult = {
                "isStruct": false,
                "keys": "N/A"
            }>
        </cfif>
        <!--- Redirect to dashboard after successful login --->
        <cflocation url="/dashboard.cfm" addtoken="false">
        
    <cfcatch type="any">
        <!--- Store error in session for debugging --->
        <cfset session.parseError = cfcatch.message>
        <cfset session.parseErrorDetail = cfcatch.detail>
        <!--- Also just store the raw token --->
        <cfset session.user = { "rawToken": idToken, "error": true }>
        <cflocation url="/debug.cfm">
    </cfcatch>
    </cftry>
</cfif>

<cfif not structKeyExists(session, "user")>
    <!--- No session, redirect to login --->
    <cflocation url="/t.cfm">
</cfif>

<cfoutput>
<!DOCTYPE html>
<html>
<head>
    <title>Login Successful</title>
    <style>
        body { font-family: Arial, sans-serif; text-align: center; padding: 50px; }
        .container { max-width: 600px; margin: 0 auto; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Login Successful!</h1>
        <p>Welcome, #session.user.name#</p>
        <p>Redirecting to dashboard...</p>
    </div>
</body>
</html>
</cfoutput>
