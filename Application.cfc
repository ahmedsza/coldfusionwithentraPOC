<cfcomponent displayName="Application" hint="Handle the application.">
	<cfset this.Name = "Lucee">
	
	<cffunction name="onApplicationStart" returntype="boolean">
		<!--- Store the parseJwt function in the application scope --->
		<cfset application.settings = loadSettings()>
		<cfset application.parseJwt = variables.parseJwtFunction>
		<cfreturn true>
	</cffunction>

	<cffunction name="onRequestStart" returntype="boolean">
		<cfargument name="targetPage" type="string" required="true">

		<!--- Allow reinitialising the application via ?reinit=1 --->
		<cfif structKeyExists(url, "reinit") and url.reinit eq "1">
			<cfset applicationStop()>
		</cfif>

		<cfreturn true>
	</cffunction>
	
	<cffunction name="parseJwtFunction" access="public" returntype="any">
		<cfargument name="token" type="string" required="true">
		
		<cfset var parts = listToArray(arguments.token, ".")>
		
		<cfif arrayLen(parts) neq 3>
			<cfthrow type="InvalidJWT" message="Invalid JWT format">
		</cfif>
		
		<!--- Decode the payload (second part) --->
		<cfset var payload = parts[2]>
		
		<!--- Add padding if needed (Base64 padding must be multiple of 4) --->
		<cfset var payloadLen = len(payload)>
		<cfset var padNeeded = 4 - (payloadLen mod 4)>
		<cfif padNeeded lt 4>
			<cfset payload = payload & repeatString("=", padNeeded)>
		</cfif>
		
		<!--- Decode from base64 --->
		<cfset var decoded = binaryDecode(payload, "base64")>
		<cfset var decodedString = charsetDecode(decoded, "UTF-8")>
		<cfset var jsonData = deserializeJSON(decodedString)>
		
		<!--- Debug: Log what we got from deserializeJSON --->
		<cfset var debugType = "">
		<cfif isStruct(jsonData)>
			<cfset debugType = "STRUCT">
		<cfelseif isArray(jsonData)>
			<cfset debugType = "ARRAY">
		<cfelseif isSimpleValue(jsonData)>
			<cfset debugType = "SIMPLE_VALUE">
		<cfelse>
			<cfset debugType = "UNKNOWN_OBJECT">
		</cfif>
		
		<!--- Store debug info in application scope for inspection --->
		<cfset application.lastParseDebug = {
			"type": debugType,
			"isStruct": isStruct(jsonData),
			"decodedStringLen": len(decodedString),
			"decodedStringFirst100": left(decodedString, 100)
		}>
		
		<!--- Ensure we have a proper ColdFusion struct --->
		<cfset var resultStruct = structNew()>
		<cfif isStruct(jsonData)>
			<cfset structAppend(resultStruct, jsonData)>
			<cfreturn resultStruct>
		<cfelse>
			<!--- If it's not a struct, throw an error --->
			<cfthrow type="InvalidJWTPayload" message="JWT payload did not deserialize to a struct. Got type: #debugType#">
		</cfif>
	</cffunction>

	<cffunction name="loadSettings" access="private" returntype="struct">
		<cfset var config = {}>
		<cfset var configPath = expandPath("./config/local.env.json")>
		<cfif fileExists(configPath)>
			<cfset var fileContent = trim(fileRead(configPath))>
			<cfif len(fileContent)>
				<cfset var parsed = deserializeJSON(fileContent)>
				<cfif isStruct(parsed)>
					<cfset config = parsed>
				</cfif>
			</cfif>
		</cfif>

		<cfset var settings = {
			"clientId": getSettingFromSources("AZURE_CLIENT_ID", config, ""),
			"clientSecret": getSettingFromSources("AZURE_CLIENT_SECRET", config, ""),
			"tenantId": getSettingFromSources("AZURE_TENANT_ID", config, ""),
			"redirectUri": getSettingFromSources("AZURE_REDIRECT_URI", config, "http://localhost:8888/callback.cfm")
		}>

		<cfreturn settings>
	</cffunction>

	<cffunction name="getSettingFromSources" access="private" returntype="string">
		<cfargument name="key" type="string" required="true">
		<cfargument name="config" type="struct" required="true">
		<cfargument name="fallback" type="string" required="false" default="">
		<cfset var value = "">
		<cfif structKeyExists(server.system.environment, arguments.key)>
			<cfset value = server.system.environment[arguments.key]>
		<cfelseif structKeyExists(server.system.properties, arguments.key)>
			<cfset value = server.system.properties[arguments.key]>
		<cfelseif structKeyExists(arguments.config, arguments.key)>
			<cfset value = arguments.config[arguments.key]>
		<cfelseif structKeyExists(arguments.config, lcase(arguments.key))>
			<cfset value = arguments.config[lcase(arguments.key)]>
		<cfelse>
			<cfset value = arguments.fallback>
		</cfif>
		<cfreturn value>
	</cffunction>
</cfcomponent>