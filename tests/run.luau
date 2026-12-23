local rules = require("../src/Rules")
local count = 0
local function check(source, expected)
	local results = {}
	rules.source(source,function(id,_,_,_,line)
		table.insert(results,id.."@"..tostring(line or 0))
	end)
	local actual = table.concat(results,",")
	assert(actual == expected,source.." produced "..actual.." expected "..expected)
	count += 1
end
check("", "L01@0")
check("--[=[ only a comment ]=]", "L01@0")
check('print("wait()") -- spawn()', "")
check('local a = [==[wait()\n:connect()]==]\ndelay(1,f)',"L03@3")
check("task.wait()\ntask.spawn(f)\nobj:delay()", "")
check("while true do end", "L02@1")
check("while true do task.wait() end","")
check("wait()\nwait()", "L03@1")
check("signal:connect(f)", "L04@1")
check("game.Changed:Connect(f)", "L05@1")
check("local c = signal:Connect(f)\nc:Disconnect()", "")
check("while active do\n -- update\n for _,x in root:GetDescendants() do end\nend","L06@3")
check("local s='it\\'s wait()'\nspawn(f)", "L03@2")
check("local mywait = function() end\nmywait()", "")
check("--[[\nwait()\n]]\nwait()", "L03@4")
local function instance(class, props, expected)
	props.ClassName = class
	function props:IsA(name) return name == class end
	function props:GetChildren() return self.children or {} end
	local result
	rules.instance(props,function(id) result = id end)
	assert(result == expected,class)
	count += 1
end
instance("BaseScript",{Enabled=false},"I01")
instance("Folder",{},"I02")
instance("Model",{children={1}},nil)
instance("ParticleEmitter",{Rate=200,Enabled=true},"I03")
instance("ParticleEmitter",{Rate=199,Enabled=true},nil)
instance("Sound",{SoundId=""},"I04")
instance("Beam",{Enabled=true,Attachment0=true},"I05")
instance("Trail",{Enabled=false},nil)
instance("BasePart",{Transparency=1,CanCollide=true},"I06")
instance("Animation",{AnimationId=""},"I07")
instance("Animation",{AnimationId="rbxassetid://1"},nil)
assert(rules.score({{level="High"},{level="Review"},{level="Info"}})==85)
assert(rules.score(table.create(10,{level="High"}))==0)

check("local function wait() end", "")
check("function spawn(fn) return fn end", "")
check("local function delay() end delay()", "L03@1")
check("local waitForChild = task.wait", "")
check("local f = function() wait() end", "L03@1")
check("while true do end_meeting() end", "")
check("game.Changed:Connect(f)\ncleanup:Disconnect()", "")
check("local x = obj:CustomGetDescendants() -- while", "")
check("while active do\n root:CustomGetDescendants()\nend", "")
print(count+2,"checks passed")
