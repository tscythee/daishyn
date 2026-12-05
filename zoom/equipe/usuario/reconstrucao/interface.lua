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
-- Uma única coleção de componentes: só o layout muda ao alternar o modo.
local hint=label(body,"Reconstrução visual • controles demonstrativos",UDim2.new(1,-36,0,20),UDim2.fromOffset(18,45),12)
hint.TextColor3=Color3.fromRGB(160,162,170)
local scroll=create("ScrollingFrame",{Name="Sections",Position=UDim2.fromOffset(14,72),Size=UDim2.new(1,-28,1,-84),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y},body)
local grid=create("UIGridLayout",{SortOrder=Enum.SortOrder.LayoutOrder,CellPadding=UDim2.fromOffset(10,10)},scroll)
local state={page="Início", mode="Cards", examples={}}
local groups={}
local modeButton
local function section(page,name,description,items,order)
    local frame=create("Frame",{Name=name, BackgroundColor3=Color3.fromRGB(32,33,38),BorderSizePixel=0,LayoutOrder=order,Visible=false},scroll)
    corner(frame,8)
    local stroke=create("UIStroke",{Color=Color3.fromRGB(62,63,70),Thickness=1,Transparency=.28},frame)
    local heading=label(frame,name,UDim2.new(1,-28,0,24),UDim2.fromOffset(14,10),15)
    local desc=label(frame,description,UDim2.new(1,-28,0,25),UDim2.fromOffset(14,34),12)
    desc.TextColor3=Color3.fromRGB(155,157,165);desc.TextTruncate=Enum.TextTruncate.AtEnd
    local rows={}
    for i,item in ipairs(items) do
        local row=button(frame,item,UDim2.new(1,-28,0,29),UDim2.fromOffset(14,60+(i-1)*34))
        row.TextXAlignment=Enum.TextXAlignment.Left
        local pad=create("UIPadding",{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)},row)
        rows[#rows+1]=row
        if page=="Configurações" and item=="Organização" then
            modeButton=row
            connect(row.Activated,function()
                state.mode=state.mode=="Cards" and "Compacta" or "Cards"
                if state.refresh then state.refresh() end
            end)
        else
            state.examples[page..name..item]=false
            connect(row.Activated,function()
                local key=page..name..item
                state.examples[key]=not state.examples[key]
                row.Text=item..(state.examples[key] and "   • On" or "   • Off")
            end)
            row.Text=item.."   • Off"
        end
    end
    groups[#groups+1]={frame=frame,stroke=stroke,page=page}
end
section("Início","Visão geral","Interface em reconstrução; sem funções do jogo.",{"Exemplo visual"},1)
section("Jogabilidade","Movimento","Controles demonstrativos; não alteram o jogo.",{"Pés de Chumbo","Auto Shift"},1)
section("Jogabilidade","Habilidades","Organização de opções relacionadas.",{"Carga Máxima","Saque Máximo"},2)
section("Visuais","Efeitos","Exemplos sem efeitos aplicados.",{"RGB","Gradiente"},1)
section("Visuais","Bola","Espaço reservado para personalização.",{"Visual da bola"},2)
section("Ferramentas","Sessão","Os botões desta etapa são ilustrativos.",{"Rejoin","Rollback"},1)
section("Configurações","Interface","Altere a organização da mesma janela.",{"Organização"},1)
section("Configurações","Exemplos","As seleções são temporárias nesta etapa.",{"Controle demonstrativo"},2)
local pages={"Início","Jogabilidade","Visuais","Ferramentas","Configurações"}
local buttons={}
local function refresh()
    title.Text=state.page
    modeButton.Text="Organização: "..state.mode.."   (toque para mudar)"
    local available=scroll.AbsoluteSize.X / math.max(scale.Scale,.01)
    local columns=state.mode=="Cards" and available>=430 and 2 or 1
    grid.CellSize=UDim2.new(1/columns,columns==2 and -5 or 0,0,138)
    for _,group in ipairs(groups) do
        group.frame.Visible=group.page==state.page
        group.frame.BackgroundTransparency=state.mode=="Compacta" and 1 or 0
        group.stroke.Transparency=state.mode=="Compacta" and 1 or .28
    end
    for n,item in pairs(buttons) do item.BackgroundColor3=n==state.page and Color3.fromRGB(55,57,64) or Color3.fromRGB(37,38,43) end
end
state.refresh=refresh
for i,name in ipairs(pages) do
    local b=button(side,name,UDim2.new(1,0,0,36),UDim2.new())
    b.LayoutOrder=i; buttons[name]=b
    connect(b.Activated,function() state.page=name;scroll.CanvasPosition=Vector2.zero;refresh() end)
end
connect(scroll:GetPropertyChangedSignal("AbsoluteSize"),refresh)
refresh()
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
