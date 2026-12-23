local scan = require(script.Parent.Scan)
local selection = game:GetService("Selection")
local editor = game:GetService("ScriptEditorService")
local http = game:GetService("HttpService")
local toggle = plugin:CreateToolbar("RoDoctor"):CreateButton("RoDoctor.Toggle","Inspect this place","","RoDoctor")
toggle.ClickableWhenViewportHidden = true
local widget = plugin:CreateDockWidgetPluginGuiAsync("Nix.RoDoctor.v1",
	DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right,false,false,405,590,340,350))
widget.Title = "RoDoctor"

local rgb = Color3.fromRGB
local bg, panel, ink, muted = rgb(15,21,32), rgb(29,40,56), rgb(240,246,255), rgb(166,187,209)
local mint = rgb(85,231,192)
local colors = {High=rgb(255,131,129), Review=rgb(255,200,107), Info=rgb(130,192,255)}
local function make(class,parent,props)
	local x = Instance.new(class)
	for k,v in props do x[k] = v end
	x.Parent = parent
	return x
end
local function rect(class,parent,x,y,w,h,color)
	local obj = make(class,parent,{
		Position=UDim2.fromOffset(x,y), Size=UDim2.new(w<=0 and 1 or 0,w,h<=0 and 1 or 0,h),
		BackgroundColor3=color or bg, BorderSizePixel=0,
	})
	if color then make("UICorner",obj,{CornerRadius=UDim.new(0,7)}) end
	return obj
end
local root = rect("Frame",widget,0,0,0,0)
local function label(parent,text,x,y,w,h,size,color,bold)
	local t = rect("TextLabel",parent,x,y,w,h)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextSize = size
	t.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	t.TextColor3 = color
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.TextXAlignment = Enum.TextXAlignment.Left
	return t
end
local function button(parent,title,x,y,w,h,accent)
	local b = rect("TextButton",parent,x,y,w,h,accent and mint or panel)
	b.Text,b.TextSize,b.Font,b.TextColor3 = title,13,Enum.Font.GothamBold,accent and bg or ink
	return b
end
label(root,"+  RoDoctor",14,9,156,30,21,mint,true)
local score = label(root,"— / 100",175,9,-190,30,20,ink,true)
score.TextXAlignment = Enum.TextXAlignment.Right
local status = label(root,"Choose a scope to start.",15,41,-30,22,13,muted)
local all = button(root,"Scan place",14,72,113,34,true)
local pick = button(root,"Selection",134,72,97,34)
local export = button(root,"JSON",238,72,-252,34)
local filter = button(root,"All",14,116,88,31)
local search = rect("TextBox",root,109,116,-123,31,panel)
search.ClearTextOnFocus = false
search.Text,search.PlaceholderText = "","Search rule, title or path"
search.TextColor3,search.PlaceholderColor3,search.TextSize,search.Font = ink,muted,13,Enum.Font.Gotham
make("UIPadding",search,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)})
local caption = label(root,"Results appear here.",15,154,-30,21,12,muted)
local list = rect("ScrollingFrame",root,14,181,-28,-188)
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.ScrollBarThickness = 4
list.ScrollBarImageColor3 = muted
make("UIListLayout",list,{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder})
local report = rect("TextBox",root,14,181,-28,-195,panel)
report.Visible,report.MultiLine,report.ClearTextOnFocus = false,true,false
report.TextWrapped,report.TextColor3,report.TextSize,report.Font = true,ink,13,Enum.Font.Code
report.TextYAlignment,report.TextXAlignment = Enum.TextYAlignment.Top,Enum.TextXAlignment.Left
local data, running, cancel = nil,false,false
local levels,mode,limit = {"All","High","Review","Info"},1,50

local function jump(item)
	if not item.target:IsDescendantOf(game) then
		status.Text = "Object moved or removed. Scan again."
		return
	end
	selection:Set({item.target})
	if item.line then
		local ok = pcall(function()
			assert(editor:OpenScriptDocumentAsync(item.target))
			local doc = editor:FindScriptDocument(item.target)
			assert(doc:RequestSetSelectionAsync(item.line,1))
		end)
		if not ok then status.Text = "Selected object. Check line "..item.line.." manually." end
	end
end

local function card(item,index)
	local b = button(list,"",0,0,-8,108)
	b.LayoutOrder = index
	label(b,item.level:upper().."   /   "..item.id,12,6,-24,16,11,colors[item.level],true)
	label(b,item.title,12,23,-24,21,15,ink,true)
	label(b,(item.line and ("L"..item.line.."   ") or "")..item.path,12,45,-24,17,12,muted)
	local fix = label(b,item.fix,12,65,-24,36,12,ink)
	fix.TextWrapped = true
	fix.TextTruncate = Enum.TextTruncate.None
	fix.AutomaticSize = Enum.AutomaticSize.Y
	b.AutomaticSize = Enum.AutomaticSize.Y
	make("UIPadding",b,{PaddingBottom=UDim.new(0,6)})
	b.Activated:Connect(function() jump(item) end)
end

local function render()
	list.Visible,report.Visible,export.Text = true,false,"JSON"
	report.Text = ""
	for _,child in list:GetChildren() do
		if child:IsA("GuiObject") then child:Destroy() end
	end
	if not data then return end
	local count = 0
	local query = search.Text:lower()
	for _,item in data.items do
		local key = item.id.." "..item.path.." "..item.title
		if (mode == 1 or item.level == levels[mode]) and key:lower():find(query,1,true) then
			count += 1
			if count <= limit then card(item,count) end
		end
	end
	caption.Text = string.format("%d matches   /   %d findings   ·   Click to inspect",count,#data.items)
	if count > limit then
		local more = button(list,"Show 50 more",0,0,-8,34)
		more.LayoutOrder = limit+1
		more.Activated:Connect(function() limit += 50 render() end)
	elseif count == 0 then
		label(list,#data.items == 0 and "No findings in scanned objects." or "No matches. Check the filters.",0,0,-10,38,14,mint,true)
	end
end
local function reset()
	limit = 50
	list.CanvasPosition = Vector2.zero
	render()
end
filter.Activated:Connect(function()
	mode = mode % #levels + 1
	filter.Text = levels[mode]
	reset()
end)
search:GetPropertyChangedSignal("Text"):Connect(reset)
export.Activated:Connect(function()
	if not data or running then return end
	if report.Visible then render() return end
	local rows = {}
	for i,item in data.items do
		local row = table.clone(item)
		row.target = nil
		rows[i] = row
	end
	local json = http:JSONEncode({version=1,scope=data.scope,score=data.score,
		total=data.total,skipped=data.skipped,findings=rows})
	if #json > 190000 then
		status.Text = "Report too large. Scan a smaller selection."
		return
	end
	report.Text,report.Visible,list.Visible,export.Text = json,true,false,"Back"
	caption.Text = "Select all and copy. Includes object paths."
	report:CaptureFocus()
	report.CursorPosition,report.SelectionStart = #json+1,1
end)
local function start(selected)
	if running then cancel = true return end
	if not game:GetService("RunService"):IsEdit() then
		status.Text = "Stop the playtest before scanning."
		return
	end
	local scope = selected and selection:Get() or nil
	if scope and #scope == 0 then status.Text = "Select objects in Explorer first." return end
	running,cancel,all.Text,pick.Text = true,false,"Cancel","Cancel"
	status.Text = "Scanning…"
	local ok,result = pcall(scan,scope,function(n)
		status.Text = string.format("Scanning %d objects…",n)
		task.wait()
		return not cancel
	end)
	running,all.Text,pick.Text = false,"Scan place","Selection"
	if not ok then status.Text = "Scan failed. Try a smaller selection." warn(result) return end
	if not result or cancel then status.Text = "Cancelled. Previous results retained." return end
	data = result
	data.scope = selected and "Selection" or "Place"
	score.Text = tostring(data.score).." / 100"
	status.Text = string.format("%s   ·   %d objects   ·   %d skipped",data.scope,data.total,data.skipped)
	mode,filter.Text,search.Text = 1,"All",""
	reset()
end
all.Activated:Connect(function() start(false) end)
pick.Activated:Connect(function() start(true) end)
toggle.Click:Connect(function() widget.Enabled = not widget.Enabled end)
widget:GetPropertyChangedSignal("Enabled"):Connect(function()
	toggle:SetActive(widget.Enabled)
	if not widget.Enabled then cancel = true end
end)
toggle:SetActive(widget.Enabled)
