<cfif not structKeyExists(session, "user")>
    <p>No session.user found. <a href="/t.cfm">Login here</a></p>
    <cfabort>
</cfif>

<h1>DEBUG PAGE</h1>

<cfif structKeyExists(session, "parseError")>
    <h2 style="color: red;">PARSE ERROR DETECTED!</h2>
    <p><strong>Error Message:</strong> #session.parseError#</p>
    <p><strong>Error Detail:</strong> #session.parseErrorDetail#</p>
    <hr>
</cfif>

<h2>Session User Info</h2>
<p><strong>isStruct(session.user):</strong> #isStruct(session.user)#</p>
<p><strong>session.user type (simple check):</strong> 
<cfif isStruct(session.user)>STRUCT<cfelseif isSimpleValue(session.user)>SIMPLE_VALUE<cfelseif isArray(session.user)>ARRAY<cfelse>UNKNOWN</cfif></p>

<p><strong>structKeyList(session.user):</strong> 
<cfif isStruct(session.user)>
    #structKeyList(session.user)#
<cfelse>
    N/A (not a struct)
</cfif>
</p>

<p><strong>session.user value (first 500 chars):</strong></p>
<pre>#left(toString(session.user), 500)#</pre>

<h2>Application Parse Debug</h2>
<cfif structKeyExists(application, "lastParseDebug")>
    <p><strong>Type:</strong> #application.lastParseDebug.type#</p>
    <p><strong>isStruct:</strong> #application.lastParseDebug.isStruct#</p>
    <p><strong>Decoded String Length:</strong> #application.lastParseDebug.decodedStringLen#</p>
    <p><strong>First 100 chars:</strong> #application.lastParseDebug.decodedStringFirst100#</p>
<cfelse>
    <p style="color: red;"><strong>No parse debug info available - parseJwt may not have been called!</strong></p>
</cfif>

<h2>Session User Keys</h2>
<cfif isStruct(session.user)>
    <table border="1">
    <cfloop collection="#session.user#" item="key">
        <tr>
            <td><strong>#key#</strong></td>
            <td>#left(toString(session.user[key]), 100)#</td>
        </tr>
    </cfloop>
    </table>
<cfelse>
    <p>Cannot iterate - session.user is not a struct</p>
</cfif>

<h2>Raw session.user object</h2>
<pre>
<cfdump var="#session.user#" expand="false">
</pre>
