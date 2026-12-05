-- Daishyn Zoom | Reconstrução: base de interface independente.
-- Esta etapa não carrega configurações, autenticação nem funções do jogo.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
if not player then warn("[Daishyn] Jogador local indisponível."); return end
local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)
if not playerGui then warn("[Daishyn] PlayerGui indisponível."); return end

local env = getgenv and getgenv() or _G
if type(env.__DaishynRebuildCleanup) == "function" then pcall(env.__DaishynRebuildCleanup) end
local old = playerGui:FindFirstChild("DaishynRebuildShell")
if old then old:Destroy() end
local connections, alive = {}, true
local function connect(signal, fn)
    local connection = signal:Connect(fn)
    table.insert(connections, connection)
    return connection
end
local function create(class, props, parent)
    local obj = Instance.new(class)
    for key, value in pairs(props) do obj[key] = value end
    obj.Parent = parent
    return obj
end
local function corner(parent, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius)}, parent)
end
local gui = create("ScreenGui", {Name="DaishynRebuildShell", ResetOnSpawn=false, DisplayOrder=40, ZIndexBehavior=Enum.ZIndexBehavior.Sibling}, playerGui)
local function cleanup()
    if not alive then return end
    alive = false
    for _, connection in ipairs(connections) do connection:Disconnect() end
    table.clear(connections)
    if env.__DaishynRebuildCleanup == cleanup then env.__DaishynRebuildCleanup = nil end
    gui:Destroy()
end
env.__DaishynRebuildCleanup = cleanup
local panel = create("Frame", {Name="Window", AnchorPoint=Vector2.new(.5,.5), Position=UDim2.fromScale(.5,.5), Size=UDim2.fromOffset(740,470), BackgroundColor3=Color3.fromRGB(19,20,23), BorderSizePixel=0, Active=true}, gui)
corner(panel,10)
local scale = create("UIScale", {Scale=1}, panel)
local header = create("Frame", {Name="Header", Size=UDim2.new(1,0,0,52), BackgroundTransparency=1, Active=true}, panel)
local function label(parent,text,size,pos,fontsize)
    return create("TextLabel", {BackgroundTransparency=1, Text=text, TextColor3=Color3.fromRGB(235,235,238), Font=Enum.Font.GothamMedium, TextSize=fontsize, TextXAlignment=Enum.TextXAlignment.Left, Size=size, Position=pos}, parent)
end
label(header,"DAISHYN ZOOM",UDim2.new(1,-100,1,0),UDim2.fromOffset(18,0),16)
local function button(parent,text,size,pos)
    local b=create("TextButton",{Text=text, Size=size, Position=pos, BackgroundColor3=Color3.fromRGB(37,38,43), TextColor3=Color3.fromRGB(232,232,235), Font=Enum.Font.GothamMedium, TextSize=14, BorderSizePixel=0, AutoButtonColor=true},parent)
    corner(b,7); return b
end
local close=button(header,"×",UDim2.fromOffset(34,32),UDim2.new(1,-44,0,10))
connect(close.Activated, cleanup)
local side=create("Frame",{Position=UDim2.fromOffset(12,58),Size=UDim2.new(0,156,1,-70),BackgroundTransparency=1},panel)
local layout=create("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},side)
local body=create("Frame",{Position=UDim2.fromOffset(180,58),Size=UDim2.new(1,-192,1,-70),BackgroundColor3=Color3.fromRGB(26,27,31),BorderSizePixel=0,ClipsDescendants=true},panel)
corner(body,8)
local title=label(body,"Início",UDim2.new(1,-36,0,30),UDim2.fromOffset(18,16),19)
local content=label(body,"Base da interface em reconstrução. As opções e os sistemas serão adicionados após a validação desta etapa.",UDim2.new(1,-36,0,96),UDim2.fromOffset(18,55),14)
content.TextWrapped=true;content.TextYAlignment=Enum.TextYAlignment.Top;content.TextColor3=Color3.fromRGB(170,172,180)
local pages={"Início","Jogabilidade","Visuais","Ferramentas","Configurações"}
local buttons={}
for i,name in ipairs(pages) do
    local b=button(side,name,UDim2.new(1,0,0,36),UDim2.new())
    b.LayoutOrder=i; buttons[name]=b
    connect(b.Activated,function()
        title.Text=name
        content.Text=name=="Início" and "Base da interface em reconstrução. As opções e os sistemas serão adicionados após a validação desta etapa." or "Esta seção ainda não possui opções."
        for n,item in pairs(buttons) do item.BackgroundColor3=n==name and Color3.fromRGB(55,57,64) or Color3.fromRGB(37,38,43) end
    end)
end
buttons["Início"].BackgroundColor3=Color3.fromRGB(55,57,64)
local open=button(gui,"Daishyn",UDim2.fromOffset(94,36),UDim2.new(0,14,.5,-18));open.Visible=false
connect(open.Activated,function() panel.Visible=true;open.Visible=false end)
connect(UIS.InputBegan,function(input,processed)
    if processed or UIS:GetFocusedTextBox() then return end
    if input.KeyCode==Enum.KeyCode.RightControl then panel.Visible=not panel.Visible;open.Visible=not panel.Visible end
end)
local dragging, startInput, startPosition
connect(header.InputBegan,function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=input;startInput=input.Position;startPosition=panel.Position
    end
end)
connect(UIS.InputChanged,function(input)
    if not dragging then return end
    if input==dragging or (dragging.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then
        local delta=input.Position-startInput
        panel.Position=UDim2.new(startPosition.X.Scale,startPosition.X.Offset+delta.X,startPosition.Y.Scale,startPosition.Y.Offset+delta.Y)
    end
end)
connect(UIS.InputEnded,function(input) if input==dragging then dragging=nil end end)
local function resize()
    local camera=workspace.CurrentCamera
    local viewport=camera and camera.ViewportSize or Vector2.new(740,470)
    scale.Scale=math.clamp(math.min((viewport.X-24)/740,(viewport.Y-24)/470),.35,1)
end
local cameraConnection
local function bindCamera()
    if cameraConnection then cameraConnection:Disconnect();cameraConnection=nil end
    local camera=workspace.CurrentCamera
    if camera then cameraConnection=connect(camera:GetPropertyChangedSignal("ViewportSize"),resize) end
    resize()
end
connect(workspace:GetPropertyChangedSignal("CurrentCamera"),bindCamera)
connect(gui.Destroying,function() if alive then cleanup() end end)
bindCamera()
