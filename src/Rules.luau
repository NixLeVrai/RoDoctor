-- Pure checks. Preserve line breaks while masking literal text and comments.
local Rules = {}

local function mask(s)
	local out, i = {}, 1
	while i <= #s do
		local c = s:sub(i,i)
		local comment = s:sub(i,i+1) == "--"
		local start = comment and i+2 or i
		local eq = s:match("^%[(=*)%[", start)
		local last
		if eq then
			local _, stop = s:find("]"..eq.."]", start+#eq+2, true)
			last = stop or #s
		elseif comment then
			last = (s:find("\n", i, true) or (#s+1))-1
		elseif c == '"' or c == "'" or c == "\x60" then
			last = i+1
			while last <= #s and s:sub(last,last) ~= c do
				last += s:sub(last,last) == "\\" and 2 or 1
			end
		end
		if last then
			table.insert(out, (s:sub(i,last):gsub("[^\n]", " ")))
			i = last+1
		else
			local stop = s:find("[%'\"%[%-%z\x60]",i+1) or #s+1
			table.insert(out,s:sub(i,stop-1))
			i = stop
		end
	end
	return table.concat(out)
end

function Rules.source(source, emit)
	local code = mask(source)
	if not code:find("%S") then
		emit("L01","Info","Empty script","Check for a placeholder before removing it.")
		return
	end
	local seen = {}
	local hasDisconnect = code:find(":Disconnect%s*%(") ~= nil
	local previousLoop = false
	for n,line in ipairs(code:split("\n")) do
		local function once(id,level,title,fix)
			if not seen[id] then
				seen[id] = true
				emit(id,level,title,fix,n)
			end
		end
		if line:find("while%s+true%s+do%s*end%f[^%w_]") then
			once("L02","High","Empty infinite loop","Remove the loop or add a terminating condition and yield.")
		end
		local calls = line:gsub("%f[%w_]function%s+[%a_][%w_]*%s*%(", " (")
		for _,name in {"wait","spawn","delay"} do
			if (" "..calls):find("[^%w_%.:]"..name.."%s*%(") then
				once("L03","Review","Legacy scheduler call","Review timing before switching to task."..name..".")
			end
		end
		if line:find(":connect%s*%(") then
			once("L04","Review","Legacy connection syntax","Use :Connect() and plan when to disconnect.")
		end
		if line:match("^%s*[%w_%.]+%s*:Connect%s*%(") and not hasDisconnect then
			once("L05","Review","Check listener lifetime","If the signal outlives its owner, keep the connection and disconnect on cleanup.")
		end
		if line:find("%f[%w_]GetDescendants%s*%(") and (previousLoop or line:find("while%s+")) then
			once("L06","Review","Traversal in a loop","Cache the needed objects or update a set when children change.")
		end
		if line:find("%S") then previousLoop = line:find("while%s+.-do%s*$") ~= nil end
	end
end

function Rules.instance(x, emit)
	if x:IsA("BaseScript") and not x.Enabled then
		emit("I01","Info","Disabled script","Confirm this script is enabled at runtime or keep it as a template.")
	elseif (x:IsA("Folder") or x.ClassName == "Model") and #x:GetChildren() == 0 then
		emit("I02","Info","Empty container","Check runtime references before removing this container.")
	elseif x:IsA("ParticleEmitter") and x.Enabled and x.Rate >= 200 then
		emit("I03","Review","High particle rate","Test on mobile and reduce Rate or use short bursts.")
	elseif x:IsA("Sound") and x.SoundId == "" then
		emit("I04","Info","Missing sound ID","Assign a sound or confirm a script sets it.")
	elseif x:IsA("Animation") and x.AnimationId == "" then
		emit("I07","Info","Missing animation ID","Assign an animation or confirm a script sets it.")
	elseif x:IsA("Beam") or x:IsA("Trail") then
		if x.Enabled and (not x.Attachment0 or not x.Attachment1) then
			emit("I05","Review","Incomplete effect","Set both attachments or disable until configured.")
		end
	elseif x:IsA("BasePart") and x.Transparency == 1 and x.CanCollide then
		emit("I06","Info","Invisible collider","Keep intentional barriers. Check CanCollide on decorative parts.")
	end
end

function Rules.score(items)
	local penalty = 0
	for _,item in items do
		penalty += ({High=12,Review=3,Info=0})[item.level]
	end
	return math.max(0,100-penalty)
end

return Rules
