<cfif structKeyExists(session, "user")>
    <cfset structDelete(session, "user")>
</cfif>
<cfset sessionInvalidate()>
<cflocation url="/t.cfm" addToken="false">
