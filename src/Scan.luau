local Rules = require(script.Parent.Rules)
local editor = game:GetService("ScriptEditorService")
local roots = {
	"Workspace", "ReplicatedFirst", "ReplicatedStorage", "ServerScriptService",
	"ServerStorage", "StarterGui", "StarterPack", "StarterPlayer", "Lighting", "SoundService",
}

return function(selection, progress)
	local queue = {}
	if selection then
		queue = table.clone(selection)
	else
		for _,name in roots do
			local root = game:FindFirstChildOfClass(name)
			if root then table.insert(queue,root) end
		end
	end
	local seen, copies, items = {}, {}, {}
	local total, skipped, index = 0, 0, 1
	local function inspect(x)
		local function emit(id,level,title,fix,line)
			table.insert(items,{
				id=id,level=level,title=title,fix=fix,line=line,
				target=x,path=x:GetFullName(),
			})
		end
		Rules.instance(x,emit)
		if x:IsA("LuaSourceContainer") then
			local source = editor:GetEditorSource(x)
			if type(source) ~= "string" or #source > 512000 then
				skipped += 1
				return
			end
			Rules.source(source,emit)
			if #source >= 120 then
				local original = copies[source]
				if original then
					emit("D01","Review","Identical source","Compare with "..original.." before extracting a shared module.")
				else
					copies[source] = x:GetFullName()
				end
			end
		elseif x:IsA("Sound") or x:IsA("Animation") or x:IsA("Decal") then
			local key = x:IsA("Sound") and x.SoundId or x:IsA("Animation") and x.AnimationId or x.Texture
			if key ~= "" then
				local bucket = copies[x.Parent] or {}
				copies[x.Parent] = bucket
				local fingerprint = x.ClassName.."|"..x.Name.."|"..key
				if bucket[fingerprint] then
					emit("D02","Info","Repeated sibling asset","Compare settings and usage before removing a copy.")
				end
				bucket[fingerprint] = true
			end
		end
	end
	while index <= #queue do
		local x = queue[index]
		if not seen[x] and x.Parent then
			seen[x] = true
			total += 1
			for _,child in x:GetChildren() do table.insert(queue,child) end
			if not pcall(inspect,x) then skipped += 1 end
		end
		if index % 125 == 0 and not progress(total) then return nil end
		index += 1
	end
	local order = {High=1,Review=2,Info=3}
	table.sort(items,function(a,b)
		if a.level ~= b.level then return order[a.level] < order[b.level] end
		if a.id ~= b.id then return a.id < b.id end
		return a.path < b.path
	end)
	return {items=items,total=total,skipped=skipped,score=Rules.score(items)}
end
