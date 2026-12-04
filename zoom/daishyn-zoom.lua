-- Ciclo de vida inicia antes da escolha de idioma e da autenticação.
local bootstrapEnv = getgenv()
local previousBootstrap = bootstrapEnv.__DaishynBootstrap
if previousBootstrap and type(previousBootstrap.cancel)=="function" then pcall(previousBootstrap.cancel) end
local previousState = bootstrapEnv.__DaishynState
if previousState and type(previousState.teardown)=="function" then pcall(previousState.teardown) end
local bootstrap = {cancelled=false, shell=nil}
function bootstrap.cancel()
    if bootstrap.cancelled then return end
    bootstrap.cancelled=true
    local state=bootstrapEnv.__DaishynState
    if state and type(state.teardown)=="function" then pcall(state.teardown) end
    if bootstrap.shell then pcall(function() bootstrap.shell:Destroy() end);bootstrap.shell=nil end
    if bootstrapEnv.__DaishynBootstrap==bootstrap then bootstrapEnv.__DaishynBootstrap=nil end
end
bootstrapEnv.__DaishynBootstrap=bootstrap
-- GUI nova carregada antes do sistema de acesso; controles reais só são ligados após autorização.
    local function buildV2Shell()
-- Daishyn Zoom | Laboratório de interface independente
-- Demonstração visual para execução no cliente. Dados demonstrativos.
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local HttpService = game:GetService('HttpService')
local RunService = game:GetService('RunService')
local TweenService = game:GetService('TweenService')
local player = Players.LocalPlayer
if not player then error('Daishyn Demo: jogador local indisponível; execute no cliente.') end
local playerGui = player:WaitForChild('PlayerGui')
local existing = playerGui:FindFirstChild('DaishynZoomDemo')
if existing then existing:Destroy() end

local theme = {bg=Color3.fromRGB(12,12,14), side=Color3.fromRGB(17,17,19), panel=Color3.fromRGB(22,22,24), field=Color3.fromRGB(32,32,35), selected=Color3.fromRGB(43,43,48), text=Color3.fromRGB(241,241,243), muted=Color3.fromRGB(160,160,169), accent=Color3.fromRGB(230,230,235)}
local semantic={discord=Color3.fromRGB(88,101,242),discordHover=Color3.fromRGB(111,123,250),error=Color3.fromRGB(239,83,80),warning=Color3.fromRGB(234,181,79),success=Color3.fromRGB(70,201,139),accent=Color3.fromRGB(232,232,237),muted=Color3.fromRGB(128,128,135)}
local connections, bindings, index, pages, navs = {}, {}, {}, {}, {}
local descriptions = {}
local state = {descriptions=true, compact=false, animations=true, scale=100, color='Graphite', sessionOverlay=false, homeTheme=true, showFPS=true, showPing=true, showPlayers=true, showTime=true, notifyEnabled=true}
local refreshControls = {}
local shellAnimations = true
local currentPage = 'Home'
local destroyed = false
local function connect(signal, callback) local c=signal:Connect(callback); table.insert(connections,c); return c end
local function create(class, props, parent)
 local object=Instance.new(class)
 for k,v in pairs(props or {}) do object[k]=v end
 object.Parent=parent
 return object
end
local function bind(o, property, token) table.insert(bindings,{o,property,token}); o[property]=theme[token]; return o end
local shellCorners = {}
local function round(o,r) local c=create('UICorner',{CornerRadius=UDim.new(0,r)},o);table.insert(shellCorners,{corner=c,radius=r}) end
local function padding(o,l,t,r,b) create('UIPadding',{PaddingLeft=UDim.new(0,l),PaddingTop=UDim.new(0,t),PaddingRight=UDim.new(0,r),PaddingBottom=UDim.new(0,b)},o) end
local function frame(parent,token,props) local o=create('Frame',props,parent); o.BorderSizePixel=0; return bind(o,'BackgroundColor3',token) end
local function label(parent,text,size,token,props)
 local o=create('TextLabel',props,parent); o.BackgroundTransparency=1; if not props or not props.Font then o.Font=Enum.Font.BuilderSans end; o.TextSize=size; o.Text=text; if not props or not props.TextXAlignment then o.TextXAlignment=Enum.TextXAlignment.Left end; return bind(o,'TextColor3',token or 'text')
end
local function button(parent,text,token,props)
 local o=create('TextButton',props,parent); o.AutoButtonColor=false; o.BorderSizePixel=0; if not props or not props.Font then o.Font=Enum.Font.BuilderSans end; if not props or not props.TextSize then o.TextSize=14 end; o.Text=text; bind(o,'TextColor3','text'); if token then bind(o,'BackgroundColor3',token) else o.BackgroundTransparency=1 end; return o
end
local gui=create('ScreenGui',{Name='DaishynZoomDemo',ResetOnSpawn=false,DisplayOrder=998,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},playerGui)
local root=create('CanvasGroup',{Name='Window',AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(1,-24,1,-24),ClipsDescendants=true,BorderSizePixel=0},gui);bind(root,'BackgroundColor3','bg')
create('UISizeConstraint',{MaxSize=Vector2.new(860,540)},root); round(root,12)
local side=frame(root,'side',{Name='Sidebar',Size=UDim2.new(0,160,1,0)})
local brand=label(side,'DAISHYN\nZOOM',15,'text',{Position=UDim2.fromOffset(49,12),Size=UDim2.new(1,-55,0,42),Font=Enum.Font.BuilderSansBold})
local logo=create('ImageLabel',{Name='Logo',BackgroundTransparency=1,Position=UDim2.fromOffset(13,17),Size=UDim2.fromOffset(29,29),Image='rbxthumb://type=Asset&id=93183238335305&w=150&h=150',ScaleType=Enum.ScaleType.Fit},side)
local sidebar= create('ScrollingFrame',{Name='Navigation',BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(8,70),Size=UDim2.new(1,-16,1,-80),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=2,ScrollBarImageColor3=Color3.fromRGB(65,65,70)},side)
create('UIListLayout',{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},sidebar)
local main=frame(root,'bg',{Name='Main',Position=UDim2.fromOffset(160,0),Size=UDim2.new(1,-160,1,0)})
local header=frame(main,'bg',{Size=UDim2.new(1,0,0,52)})
local titleIcon=create('ImageLabel',{Name='PageIcon',BackgroundTransparency=1,Position=UDim2.fromOffset(16,17),Size=UDim2.fromOffset(18,18),Image='rbxassetid://98755624629571',ScaleType=Enum.ScaleType.Fit},header);bind(titleIcon,'ImageColor3','text')
local title=label(header,'Início',17,'text',{Position=UDim2.fromOffset(44,0),Size=UDim2.new(1,-220,1,0),Font=Enum.Font.BuilderSansMedium})
local function headButton(text,x) return button(header,text,'field',{Position=UDim2.new(1,x,0,10),Size=UDim2.fromOffset(32,32)}) end
local closePending=false
local closeHandler
local searchButton=headButton('',-152); local searchIcon=create('ImageLabel',{BackgroundTransparency=1,Position=UDim2.fromOffset(8,8),Size=UDim2.fromOffset(16,16),Image='rbxassetid://121018724060431',ScaleType=Enum.ScaleType.Fit},searchButton);bind(searchIcon,'ImageColor3','text'); local collapse=headButton('≡',-114); local minimize=headButton('−',-76); local close=headButton('×',-38)
for _,b in ipairs({searchButton,collapse,minimize,close}) do
 round(b,7)
 connect(b.MouseEnter,function() local color=if b==close then semantic.error else theme.selected;if shellAnimations then TweenService:Create(b,TweenInfo.new(.15),{BackgroundColor3=color}):Play() else b.BackgroundColor3=color end end)
 connect(b.MouseLeave,function() local color=if b==close and closePending then Color3.fromRGB(98,78,30) else theme.field;if shellAnimations then TweenService:Create(b,TweenInfo.new(.15),{BackgroundColor3=color}):Play() else b.BackgroundColor3=color end end)
end
local content=frame(main,'bg',{Name='Content',Position=UDim2.fromOffset(0,52),Size=UDim2.new(1,0,1,-52)})
local restore=button(gui,'Daishyn Zoom','field',{Position=UDim2.fromOffset(12,90),Size=UDim2.fromOffset(140,36),Visible=false}); round(restore,8)
local beforeAction=function() end
local closeSearch=function() end
local setWindowVisible=function(visible) root.Visible=visible;restore.Visible=not visible end
local pageTitlesPT={Home='Início',Main='Principal',Character='Personagem',Visuals='Visuais',Ball='Bola',Skin='Aparência',Tools='Ferramentas',Protect='Personalização',Keybinds='Atalhos',Config='Configurações',Credits='Créditos'}
local pageTitlesEN={Home='Home',Main='Main',Character='Character',Visuals='Visuals',Ball='Ball',Skin='Appearance',Tools='Tools',Protect='Customization',Keybinds='Keybinds',Config='Settings',Credits='Credits'}
local pageTitles=pageTitlesPT
local shellTranslate=function(value) return value end
local function selectPage(name)
 beforeAction();closeSearch()
 currentPage=name
 for n,p in pairs(pages) do p.Visible=n==name;navs[n].BackgroundTransparency=if n==name then 0 else 1;local mark=navs[n]:FindFirstChild('ActiveMark');if mark then mark.Visible=n==name end end
 title.Text=pageTitles[name] or name
 local icon=navs[name] and navs[name]:FindFirstChild('Icon');if icon then
  titleIcon.Image=icon.Image
  local old=titleIcon:FindFirstChild('BallOutline');if old then old:Destroy() end
  local ball=icon:FindFirstChild('BallOutline');if ball then ball:Clone().Parent=titleIcon end
 end
end
local navOrder=0
local function page(name,group)
 local groupNames={Home='VISÃO GERAL',Main='JOGABILIDADE',Visuals='VISUAL',Tools='FERRAMENTAS',Config='INTERFACE'}
 if groupNames[name] then navOrder+=1;local h=label(sidebar,groupNames[name],10,'muted',{Name='CategoryHeading',LayoutOrder=navOrder,Size=UDim2.new(1,0,0,22)});h:SetAttribute('CategoryKey',name);padding(h,10,0,0,0) end
 navOrder+=1
 local nav=button(sidebar,pageTitles[name] or name,'selected',{LayoutOrder=navOrder,Size=UDim2.new(1,-2,0,32),TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1}); padding(nav,38,0,4,0);round(nav,7);navs[name]=nav
 local mark=frame(nav,'accent',{Name='ActiveMark',Visible=false,Position=UDim2.fromOffset(-38,6),Size=UDim2.fromOffset(3,20)});round(mark,2)
 connect(nav.MouseEnter,function() if currentPage~=name then if shellAnimations then TweenService:Create(nav,TweenInfo.new(.15),{BackgroundTransparency=.35}):Play() else nav.BackgroundTransparency=.35 end end end)
 connect(nav.MouseLeave,function() if currentPage~=name then if shellAnimations then TweenService:Create(nav,TweenInfo.new(.15),{BackgroundTransparency=1}):Play() else nav.BackgroundTransparency=1 end end end)
 local icons={Home='98755624629571', Main='81344910161871', Character='81589895647169', Visuals='100033680381365', Ball='7733720755', Skin='81973586053257', Tools='85538382643347', Protect='137986121120732', Keybinds='121474456068237', Config='80758916183665', Credits='124560466474914'}
 local icon=create('ImageLabel',{Name='Icon',BackgroundTransparency=1,Size=UDim2.fromOffset(17,17),Position=UDim2.fromOffset(-27,7),Image=if name=='Ball' then '' else 'rbxassetid://'..(icons[name] or icons.Tools),ScaleType=Enum.ScaleType.Fit},nav);bind(icon,'ImageColor3','text')
 if name=='Ball' then
  local circle=create('Frame',{Name='BallOutline',Size=UDim2.fromScale(1,1),BackgroundTransparency=1},icon);round(circle,9)
  local stroke=create('UIStroke',{Thickness=1.4},circle);bind(stroke,'Color','muted')
  local function seam(x1,y1,x2,y2)
   local dx,dy=x2-x1,y2-y1
   local line=frame(circle,'muted',{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2),Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),1.2),Rotation=math.deg(math.atan2(dy,dx))});round(line,1)
  end
  seam(3,6,8,8);seam(8,8,13,3);seam(8,8,7,15);seam(8,8,15,11)
 end
 local scroll=create('ScrollingFrame',{Name=name,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Visible=false,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3},content)
 padding(scroll,16,8,16,20);create('UIListLayout',{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder},scroll);pages[name]=scroll
 connect(nav.Activated,function() selectPage(name) end)
 return scroll
end
local function section(parent,name)
 local box=frame(parent,'panel',{Name=name,Size=UDim2.new(1,-2,0,0),AutomaticSize=Enum.AutomaticSize.Y});round(box,9); padding(box,14,10,14,12)
 create('UIListLayout',{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},box)
 local heading=button(box,name,nil,{Size=UDim2.new(1,0,0,28),TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSansMedium,TextSize=15})
 local body=frame(box,'panel',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y});create('UIListLayout',{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},body)
 connect(heading.Activated,function() body.Visible=not body.Visible end)
 return body,heading
end
local function addIndex(pageName,sectionName,name,row,heading,body)
 table.insert(index,{page=pageName,section=sectionName,name=name,row=row,heading=heading,body=body})
end
local function toggle(parent,pageName,sectionName,name,key,heading)
 local row=frame(parent,'panel',{Size=UDim2.new(1,0,0,38)})
 label(row,name,14,'text',{Size=UDim2.new(1,-72,1,0)})
 local btn=button(row,'','field',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,0,.5,0),Size=UDim2.fromOffset(40,22)});round(btn,11)
 local knob=frame(btn,'text',{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(16,16)});round(knob,8)
 local function refresh() knob.Position=UDim2.fromOffset(if state[key] then 21 else 3,3); btn.BackgroundColor3=if state[key] then theme.accent else theme.field;knob.BackgroundColor3=if state[key] and theme.bg.R > .5 then Color3.fromRGB(255,255,255) else theme.text end
 table.insert(refreshControls, refresh)
 connect(btn.Activated,function() state[key]=not state[key];for _,update in ipairs(refreshControls) do update() end end);refresh(); addIndex(pageName,sectionName,name,row,heading,parent)
end
local home=page('Home'); local mainPage=page('Main'); local character=page('Character'); local visual=page('Visuals'); local skin=page('Skin'); local tools=page('Tools'); local protect=page('Protect'); local keys=page('Keybinds'); local config=page('Config'); local credits=page('Credits')
local welcome,welcomeHeading=section(home,'Visão geral')
label(welcome,'Bem-vindo ao Daishyn Zoom',18,'text',{Size=UDim2.new(1,0,0,30),Font=Enum.Font.BuilderSansMedium})
label(welcome,'Interface • versão visual',13,'muted',{Size=UDim2.new(1,0,0,22)})
local session,sessionHeading=section(home,'Sessão')
local metrics=frame(session,'panel',{Size=UDim2.new(1,0,0,58)})
local metricsLayout=create('UIGridLayout',{CellSize=UDim2.new(.25,-6,0,50),CellPadding=UDim2.fromOffset(8,8),SortOrder=Enum.SortOrder.LayoutOrder},metrics)
local function metric(name,order)
 local cell=frame(metrics,'panel',{LayoutOrder=order,Size=UDim2.fromOffset(100,50)})
 local value=label(cell,'—',20,'text',{Size=UDim2.new(1,0,0,26),Font=Enum.Font.BuilderSansMedium,TextTruncate=Enum.TextTruncate.AtEnd})
 label(cell,name,12,'muted',{Position=UDim2.fromOffset(0,29),Size=UDim2.new(1,0,0,18)})
 return value
end
local fpsValue=metric('FPS',1);local pingValue=metric('Ping',2);local playersValue=metric('Jogadores',3);local timeValue=metric('Sessão',4)
toggle(session,'Home','Sessão','Mostrar sessão no topo','sessionOverlay',sessionHeading)
local sessionHud=create('Frame',{Name='SessionOverlay',AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,8),Size=UDim2.fromOffset(0,30),AutomaticSize=Enum.AutomaticSize.X,BackgroundTransparency=1,Visible=false},gui)
local hudScale=create('UIScale',{Scale=1},sessionHud)
create('UIListLayout',{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},sessionHud)
local hudValues,hudCells,hudIcons={},{},{}
for index,entry in ipairs({{'FPS','showFPS','◉'},{'Ping','showPing','⌁'},{'Jogadores','showPlayers','●'},{'Sessão','showTime','◷'}}) do
 local cell=frame(sessionHud,'panel',{Size=UDim2.new(0,0,0,30),AutomaticSize=Enum.AutomaticSize.X,BackgroundTransparency=.3,LayoutOrder=index})
 round(cell,7);padding(cell,8,0,8,0)
 create('UIListLayout',{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},cell)
 local icon=label(cell,entry[3],14,'muted',{Size=UDim2.fromOffset(15,30),TextXAlignment=Enum.TextXAlignment.Center,LayoutOrder=1})
 local text=label(cell,entry[1]..' —',14,'text',{Size=UDim2.new(0,0,1,0),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=2,Font=Enum.Font.BuilderSansMedium})
 hudValues[entry[2]]=text;hudCells[entry[2]]=cell;hudIcons[entry[2]]=icon
end
local function setHudPreference(key,value)
 if key=='size' then hudScale.Scale=math.clamp((tonumber(value) or 100)/100,.7,1.5)
 elseif key=='transparency' then for _,cell in pairs(hudCells) do cell.BackgroundTransparency=math.clamp((tonumber(value) or 30)/100,0,.85) end
 elseif key=='icons' then for _,icon in pairs(hudIcons) do icon.Visible=value==true end
 elseif key=='position' then
  if value=='Esquerda' then sessionHud.AnchorPoint=Vector2.new(0,0);sessionHud.Position=UDim2.fromOffset(10,8)
  elseif value=='Direita' then sessionHud.AnchorPoint=Vector2.new(1,0);sessionHud.Position=UDim2.new(1,-10,0,8)
  else sessionHud.AnchorPoint=Vector2.new(.5,0);sessionHud.Position=UDim2.new(.5,0,0,8) end
 end
end
local options=frame(session,'panel',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,Visible=false})
create('UIListLayout',{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder},options)
for index,entry in ipairs({{'FPS','showFPS'},{'Ping','showPing'},{'Jogadores','showPlayers'},{'Sessão','showTime'}}) do
 local row=frame(options,'panel',{Size=UDim2.new(1,0,0,29),LayoutOrder=index})
 local check=button(row,'','field',{Position=UDim2.fromOffset(2,4),Size=UDim2.fromOffset(20,20)});round(check,4)
 label(row,entry[1],13,'text',{Position=UDim2.fromOffset(30,0),Size=UDim2.new(1,-30,1,0)})
 local function refreshCheck() check.Text=if state[entry[2]] then '✓' else '';check.BackgroundColor3=if state[entry[2]] then theme.selected else theme.field;hudCells[entry[2]].Visible=state[entry[2]] end
 table.insert(refreshControls,refreshCheck)
 connect(check.Activated,function() state[entry[2]]=not state[entry[2]];refreshCheck() end);refreshCheck()
end
table.insert(refreshControls,function() sessionHud.Visible=state.sessionOverlay;options.Visible=state.sessionOverlay end)
toggle(welcome,'Home','Visão geral','Personalização colorida','homeTheme',welcomeHeading)
local function metricsFit()
 local narrow=metrics.AbsoluteSize.X<390;metricsLayout.CellSize=if narrow then UDim2.new(.5,-4,0,50) else UDim2.new(.25,-6,0,50);metrics.Size=UDim2.new(1,0,0,if narrow then 112 else 58)
end
connect(metrics:GetPropertyChangedSignal('AbsoluteSize'),metricsFit);metricsFit()
local sessionStart=os.clock();local samples=0;local elapsed=0;local fps=0
local pingHighSamples,pingNormalSamples,lastPingNotice=0,0,-math.huge
local pingNotice=create('CanvasGroup',{Name='LatencyNotice',AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-12,0,72),Size=UDim2.new(1,-24,0,94),BackgroundColor3=Color3.fromRGB(42,36,22),BackgroundTransparency=.12,BorderSizePixel=0,GroupTransparency=1,Visible=false,ZIndex=80},gui)
round(pingNotice,8);create('UISizeConstraint',{MaxSize=Vector2.new(310,94)},pingNotice)
local pingBorder=create('UIStroke',{Color=semantic.warning,Transparency=.4,Thickness=1},pingNotice)
local pingTitle=label(pingNotice,'Latência elevada',15,'text',{Position=UDim2.fromOffset(12,5),Size=UDim2.new(1,-50,0,22),Font=Enum.Font.BuilderSansBold,ZIndex=81});pingTitle.TextColor3=semantic.warning
local pingBody=label(pingNotice,'',12,'text',{Position=UDim2.fromOffset(12,30),Size=UDim2.new(1,-24,0,55),TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=81})
local pingClose=button(pingNotice,'×',nil,{Position=UDim2.new(1,-35,0,5),Size=UDim2.fromOffset(28,28),TextSize=20,ZIndex=82})
local noticeGeneration,noticeOpened=0,0
local function hidePingNotice()
 if not pingNotice.Visible then return end
 noticeGeneration+=1;local generation=noticeGeneration
 local animation=TweenService:Create(pingNotice,TweenInfo.new(.15),{GroupTransparency=1});animation:Play()
 task.delay(.16,function() if not destroyed and generation==noticeGeneration then pingNotice.Visible=false end end)
end
local function showPingNotice(ms)
 noticeGeneration+=1;local generation=noticeGeneration;noticeOpened=os.clock()
 local english=pageTitles==pageTitlesEN
 pingTitle.Text=english and 'High latency' or 'Latência elevada'
 pingBody.Text=english and ('High latency detected: '..ms..' ms. Your connection to the server may be unstable.') or ('Latência elevada detectada: '..ms..' ms. Sua conexão com o servidor pode apresentar instabilidade.')
 pingNotice.Visible=true;pingNotice.GroupTransparency=1
 TweenService:Create(pingNotice,TweenInfo.new(.16),{GroupTransparency=0}):Play()
 task.delay(5,function() if not destroyed and generation==noticeGeneration then hidePingNotice() end end)
end
connect(pingClose.Activated,hidePingNotice)
connect(UIS.InputBegan,function(input)
 if not pingNotice.Visible or os.clock()-noticeOpened<.25 then return end
 if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
 local pos,size=pingNotice.AbsolutePosition,pingNotice.AbsoluteSize;local p=input.Position
 if p.X<pos.X or p.Y<pos.Y or p.X>pos.X+size.X or p.Y>pos.Y+size.Y then hidePingNotice() end
end)
connect(RunService.RenderStepped,function(dt) if not sessionHud.Visible and not (root.Visible and currentPage=='Home') then samples=0;elapsed=0;return end;samples+=1;elapsed+=dt;if elapsed>=1 then fps=math.floor(samples/elapsed+.5);elapsed=0;samples=0 end end)
task.spawn(function() while not destroyed do
 local ok,ping=false,nil
 ok,ping=pcall(function() return player:GetNetworkPing() end)
 local minutes=math.floor((os.clock()-sessionStart)/60)
 if ok and type(ping)=='number' then
  if ping>.1 then pingHighSamples+=1;pingNormalSamples=0
  elseif ping<.09 then pingNormalSamples+=1;if pingNormalSamples>=3 then pingHighSamples=0 end end
 end
 if state.notifyEnabled and ok and type(ping)=='number' and ping>.1 and pingHighSamples>=3 and os.clock()-lastPingNotice>=120 then
  lastPingNotice=os.clock();showPingNotice(tostring(math.floor(ping*1000+.5)))
 end
 if sessionHud.Visible or (root.Visible and currentPage=='Home') then
  local fpsText=if fps>0 then tostring(fps) else '—'
  local pingText=if ok and type(ping)=='number' then tostring(math.floor(ping*1000+.5))..' ms' else '—'
  local playerText=tostring(#Players:GetPlayers());local timeText=tostring(minutes)..' min'
  local okColor=Color3.fromRGB(70,201,139);local badColor=Color3.fromRGB(239,83,80)
  local warningColor=Color3.fromRGB(234,181,79)
  local fpsColor=if fps<30 then badColor elseif fps<50 then warningColor else okColor
  local pingColor=if ping and ping>=.1 then badColor elseif ping and ping>=.05 then warningColor else okColor
  if root.Visible and currentPage=='Home' then
   fpsValue.Text=fpsText;pingValue.Text=pingText;playersValue.Text=playerText;timeValue.Text=timeText
   fpsValue.TextColor3=if state.homeTheme and fps>0 then fpsColor else theme.text
   pingValue.TextColor3=if state.homeTheme and ok then pingColor else theme.text
   playersValue.TextColor3=if state.homeTheme then okColor else theme.text;timeValue.TextColor3=if state.homeTheme then okColor else theme.text
  end
  if sessionHud.Visible then
   hudValues.showFPS.Text='FPS '..fpsText;hudValues.showFPS.TextColor3=if fps>0 then fpsColor else theme.muted
   hudValues.showPing.Text='Ping '..pingText;hudValues.showPing.TextColor3=if ok then pingColor else theme.muted
   hudValues.showPlayers.Text='Jogadores '..playerText;hudValues.showPlayers.TextColor3=okColor
   hudValues.showTime.Text='Sessão '..timeText;hudValues.showTime.TextColor3=okColor
  end
 end
 task.wait(1)
 end end)
local community=section(home,'Comunidade');label(community,'Entre no Discord da comunidade',14,'muted',{Size=UDim2.new(1,0,0,25)})
local discord=button(community,'Copiar convite',nil,{Size=UDim2.fromOffset(170,34),BackgroundTransparency=0,BackgroundColor3=semantic.discord,TextColor3=Color3.new(1,1,1)});discord.BackgroundTransparency=0;discord.TextColor3=Color3.new(1,1,1);round(discord,7)
local discordIcon=create('ImageLabel',{Name='DiscordIcon',BackgroundTransparency=1,Position=UDim2.fromOffset(10,8),Size=UDim2.fromOffset(18,18),Image='rbxthumb://type=Asset&id=18505728250&w=150&h=150'},discord)
discord.Text='    Copiar convite'
local discordHovered,discordResult=false,nil
local function paintDiscord()
 local color=discordResult or (discordHovered and semantic.discordHover or semantic.discord)
 TweenService:Create(discord,TweenInfo.new(.12),{BackgroundColor3=color}):Play()
end
connect(discord.MouseEnter,function() discordHovered=true;paintDiscord() end);connect(discord.MouseLeave,function() discordHovered=false;paintDiscord() end)
local discordInfo=label(community,'',12,'muted',{Size=UDim2.new(1,0,0,20)})
local inviteBox=create('TextBox',{Text='https://discord.gg/VCqxYy6e6',ClearTextOnFocus=false,TextEditable=false,Visible=false,Size=UDim2.new(1,0,0,30),Font=Enum.Font.BuilderSans,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0},community);bind(inviteBox,'BackgroundColor3','field');bind(inviteBox,'TextColor3','text');padding(inviteBox,8,0,8,0);round(inviteBox,6)
local function refreshHomeTheme()
 if not state.homeTheme then
  fpsValue.TextColor3=theme.text;pingValue.TextColor3=theme.text;playersValue.TextColor3=theme.text;timeValue.TextColor3=theme.text
 end
end
table.insert(refreshControls,refreshHomeTheme);refreshHomeTheme()
connect(discord.Activated,function()
 local copier=setclipboard or toclipboard
 local ok=type(copier)=='function' and pcall(copier,inviteBox.Text)
 discordResult=ok and Color3.fromRGB(35,115,75) or Color3.fromRGB(130,46,46);paintDiscord()
 if ok then discordInfo.Text='✓ Convite copiado.';discordInfo.TextColor3=semantic.success;inviteBox.Visible=false
 else discordInfo.Text='Não foi possível copiar. Use o link abaixo:';discordInfo.TextColor3=semantic.error;inviteBox.Visible=true end
 local result=discordResult;task.delay(2,function() if not destroyed and discordResult==result then discordResult=nil;paintDiscord() end end)
end)

local vb,vh=section(visual,'Aparência da interface');toggle(vb,'Visuals','Aparência da interface','Mostrar descrições','descriptions',vh);toggle(vb,'Visuals','Aparência da interface','Reduzir animações','animations',vh)
local function note(parent,text)
 local n=label(parent,text,12,'muted',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true});table.insert(descriptions,n);return n
end
local function demoField(parent,placeholder)
 local input=create('TextBox',{Text='',PlaceholderText=placeholder,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,TextSize=13,Font=Enum.Font.BuilderSans,Size=UDim2.new(1,0,0,34),BorderSizePixel=0},parent);bind(input,'BackgroundColor3','field');bind(input,'TextColor3','text');bind(input,'PlaceholderColor3','muted');padding(input,10,0,8,0);round(input,6);return input
end
local function demoAction(parent,text)
 local a=button(parent,text,'field',{Size=UDim2.new(1,0,0,34)});round(a,6);return a
end
local function selector(parent,name,values)
 local row=frame(parent,'panel',{Size=UDim2.new(1,0,0,38)});label(row,name,14,'text',{Size=UDim2.new(.48,0,1,0)})
 local b=button(row,values[1]..'  ▾','field',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,0,.5,0),Size=UDim2.new(.48,0,0,30),TextTruncate=Enum.TextTruncate.AtEnd});round(b,6)
 local i=1;connect(b.Activated,function() i=i%#values+1;b.Text=values[i]..'  ▾' end)
end
local function demoSlider(parent,name,initial)
 local row=frame(parent,'panel',{Size=UDim2.new(1,0,0,55)});label(row,name,14,'text',{Size=UDim2.new(1,-45,0,24)});local val=label(row,tostring(initial)..'%',12,'muted',{Position=UDim2.new(1,-42,0,0),Size=UDim2.fromOffset(42,24),TextXAlignment=Enum.TextXAlignment.Right})
 local track=button(row,'','field',{Position=UDim2.fromOffset(0,34),Size=UDim2.new(1,0,0,7)});round(track,4);local fill=frame(track,'text',{Size=UDim2.fromScale(initial/100,1)});round(fill,4)
 local function move(x) local n=math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1);fill.Size=UDim2.fromScale(n,1);val.Text=tostring(math.floor(n*100+.5))..'%' end
 connect(track.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then move(i.Position.X) end end)
end
local mains=section(mainPage,'Visão geral');note(mains,'Controles desta página serão conectados em uma etapa futura.')
local chars=section(character,'Personagem');selector(chars,'Aparência',{'Padrão','Personalizado'});note(chars,'Prévia visual: nenhuma alteração é aplicada ao jogo.')
local bs,bh=section(visual,'Bola');selector(bs,'Visual',{'Padrão','Personalizado'});demoSlider(bs,'Tamanho',50);note(bs,'Controles de demonstração.')
local skins=section(skin,'Aparência');local preview=frame(skins,'field',{Size=UDim2.new(1,0,0,150)});round(preview,8);label(preview,'Prévia indisponível',14,'muted',{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center});selector(skins,'Preset',{'Padrão','Nenhum'});note(skins,'Presets visuais estarão disponíveis após conectar o sistema de configurações.')
local tb=section(tools,'Ferramentas da interface');note(tb,'Preferências visuais e utilitários serão conectados posteriormente.')
local ps=section(protect,'Personalização');demoField(ps,'Texto de demonstração');selector(ps,'Estilo',{'Padrão','Alternativo'});note(ps,'Prévia local, sem ligação com funções do jogo.')
local ks=section(keys,'Atalhos da interface');note(ks,'A captura de atalhos será disponibilizada após integração.')
local cb,ch=section(config,'Interface');toggle(cb,'Config','Interface','Modo compacto','compact',ch)
local themeButton=button(cb,'Tema: Graphite','field',{Size=UDim2.new(1,0,0,34),TextXAlignment=Enum.TextXAlignment.Left});round(themeButton,6);padding(themeButton,10,0,10,0)
local themes={
 Graphite={bg=Color3.fromRGB(12,12,14),side=Color3.fromRGB(17,17,19),panel=Color3.fromRGB(22,22,24),field=Color3.fromRGB(32,32,35),selected=Color3.fromRGB(43,43,48),text=Color3.fromRGB(241,241,243),muted=Color3.fromRGB(160,160,169),accent=Color3.fromRGB(230,230,235)},
 Light={bg=Color3.fromRGB(237,237,239),side=Color3.fromRGB(226,226,229),panel=Color3.fromRGB(248,248,249),field=Color3.fromRGB(218,218,222),selected=Color3.fromRGB(198,198,204),text=Color3.fromRGB(26,26,30),muted=Color3.fromRGB(85,85,92),accent=Color3.fromRGB(38,38,44)}}
local currentTheme='Graphite'
local function setTheme(name)
 if not themes[name] then return end
 currentTheme=name;state.color=name;theme=themes[name];themeButton.Text='Tema: '..name
 for _,binding in ipairs(bindings) do local object=binding[1];if object.Parent then object[binding[2]]=theme[binding[3]] end end
 for _,refresh in ipairs(refreshControls) do refresh() end
end
connect(themeButton.Activated,function() setTheme(if currentTheme=='Graphite' then 'Light' else 'Graphite') end)
local colors=section(config,'Cores')
local colorText=label(colors,'Cor de destaque',14,'text',{Size=UDim2.new(1,0,0,26)})
local palette=frame(colors,'panel',{Size=UDim2.new(1,0,0,38)})
create('UIListLayout',{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,10)},palette)
for _,c in ipairs({Color3.fromRGB(230,230,235),Color3.fromRGB(95,165,130),Color3.fromRGB(101,139,224),Color3.fromRGB(191,135,215),Color3.fromRGB(226,178,95)}) do
 local swatch=button(palette,'',nil,{Size=UDim2.fromOffset(32,32),BackgroundTransparency=0,BackgroundColor3=c});round(swatch,16)
 connect(swatch.Activated,function() theme.accent=c;for _,binding in ipairs(bindings) do if binding[3]=='accent' and binding[1].Parent then binding[1][binding[2]]=c end end end)
end
local accentPreview=frame(cb,'accent',{Size=UDim2.new(1,0,0,3)});round(accentPreview,2)
local accessibility=section(config,'Acessibilidade')
local scaleLabel=label(accessibility,'Tamanho da janela',14,'text',{Size=UDim2.new(1,0,0,25)})
local scaleButton=demoAction(accessibility,'Escala: 100%')
local uiScale=create('UIScale',{Scale=1},root)
local scaleValues={.75,1,1.25};local scaleIndex=2
connect(scaleButton.Activated,function() scaleIndex=scaleIndex%#scaleValues+1;uiScale.Scale=scaleValues[scaleIndex];state.scale=scaleValues[scaleIndex]*100;scaleButton.Text='Escala: '..state.scale..'%' end)
local descButton=demoAction(accessibility,'Descrições: visíveis')
local function refreshDescriptions() for _,obj in ipairs(descriptions) do if obj.Parent then obj.Visible=state.descriptions end end;descButton.Text=if state.descriptions then 'Descrições: visíveis' else 'Descrições: ocultas' end
connect(descButton.Activated,function() state.descriptions=not state.descriptions;refreshDescriptions();for _,refresh in ipairs(refreshControls) do refresh() end end)
table.insert(refreshControls,refreshDescriptions)

local exportSection=section(config,'Export & Import')
local box=create('TextBox',{Name='JSON',Text='',PlaceholderText='Cole as preferências JSON aqui',ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,TextSize=13,Font=Enum.Font.Code,Size=UDim2.new(1,0,0,36),BorderSizePixel=0},exportSection);bind(box,'BackgroundColor3','field');bind(box,'TextColor3','text');bind(box,'PlaceholderColor3','muted');round(box,6);padding(box,8,0,8,0)
local export=button(exportSection,'→ Exportar JSON','field',{Size=UDim2.new(1,0,0,34)});round(export,6)
local import=button(exportSection,'Importar JSON','field',{Size=UDim2.new(1,0,0,34)});round(import,6)
local feedback=label(exportSection,'Preferências apenas nesta sessão.',12,'muted',{Size=UDim2.new(1,0,0,24)})
connect(export.Activated,function() box.Text=HttpService:JSONEncode({version=1,preferences=state});local copy=setclipboard or toclipboard;if type(copy)=='function' and pcall(copy,box.Text) then feedback.Text='JSON copiado para a área de transferência.' else feedback.Text='JSON gerado; selecione e copie o texto.' end end)
connect(import.Activated,function()
 if #box.Text>4096 then feedback.Text='JSON excede o tamanho permitido.';return end
 local ok,data=pcall(function() return HttpService:JSONDecode(box.Text) end)
 if not ok or type(data)~='table' or data.version~=1 or type(data.preferences)~='table' then feedback.Text='JSON inválido ou versão incompatível.';return end
 local validated={};for k,v in pairs(data.preferences) do if state[k]==nil or type(v)~=type(state[k]) or (k=='scale' and v~=75 and v~=100 and v~=125) or (k=='color' and not themes[v]) then feedback.Text='Preferência inválida: '..tostring(k);return end;validated[k]=v end
 for k,v in pairs(validated) do state[k]=v end
 setTheme(state.color);uiScale.Scale=state.scale/100;scaleButton.Text='Escala: '..state.scale..'%'
 for _,refresh in ipairs(refreshControls) do refresh() end
 feedback.Text='Preferências importadas nesta sessão.'
end)
local changes=section(home,'Atualizações');label(changes,'Interface reorganizada • temas e pesquisa',13,'muted',{Size=UDim2.new(1,0,0,26)})
local cr=section(credits,'Daishyn Zoom');label(cr,'Protótipo independente de interface.',14,'muted',{Size=UDim2.new(1,0,0,30)})
selectPage('Home')
local search=frame(root,'panel',{Name='Search',AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,56),Size=UDim2.new(1,-32,0,250),Visible=false,ZIndex=10});create('UISizeConstraint',{MaxSize=Vector2.new(400,250)},search);round(search,10)
local input=create('TextBox',{Text='',PlaceholderText='Pesquisar opções...',ClearTextOnFocus=false,Position=UDim2.fromOffset(12,12),Size=UDim2.new(1,-24,0,36),Font=Enum.Font.BuilderSans,TextSize=14,TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0,ZIndex=11},search);bind(input,'BackgroundColor3','field');bind(input,'TextColor3','text');bind(input,'PlaceholderColor3','muted');round(input,6);padding(input,10,0,10,0)
local results=create('ScrollingFrame',{Position=UDim2.fromOffset(12,56),Size=UDim2.new(1,-24,1,-68),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ZIndex=11},search);create('UIListLayout',{Padding=UDim.new(0,4)},results)
local resultConnections={}
local function updateSearch()
 for _,c in ipairs(resultConnections) do c:Disconnect() end; table.clear(resultConnections)
 for _,child in ipairs(results:GetChildren()) do if child:IsA('GuiObject') then child:Destroy() end end
 for i=#bindings,1,-1 do if not bindings[i][1].Parent then table.remove(bindings,i) end end
 local function normalize(value) value=string.lower(value);for a,b in pairs({['á']='a',['à']='a',['ã']='a',['â']='a',['é']='e',['ê']='e',['í']='i',['ó']='o',['ô']='o',['õ']='o',['ú']='u',['ç']='c'}) do value=value:gsub(a,b) end;return value end
 local query=normalize(input.Text)
 if query=='' then return end
 local found=0
 for _,item in ipairs(index) do
  local itemTitle=type(item.name)=='function' and item.name() or item.name
  local itemRoute=type(item.section)=='function' and item.section() or item.section
  if string.find(normalize((item.search or itemTitle)..' '..itemRoute..' '..item.page),query,1,true) then
   found+=1
   local b=button(results,'','field',{Size=UDim2.new(1,-4,0,0),AutomaticSize=Enum.AutomaticSize.Y,ZIndex=12});round(b,5);padding(b,8,5,8,5)
   create('UIListLayout',{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder},b)
   label(b,itemTitle,13,'text',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,LayoutOrder=1,ZIndex=13})
   label(b,(pageTitles[item.page] or item.page)..' > '..itemRoute,11,'muted',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,LayoutOrder=2,ZIndex=13})
   table.insert(resultConnections,b.Activated:Connect(function() selectPage(item.page);item.body.Visible=true;search.Visible=false;task.defer(function() if item.row.Parent then local sc=pages[item.page];sc.CanvasPosition=Vector2.new(0,math.max(0,item.row.AbsolutePosition.Y-sc.AbsolutePosition.Y+sc.CanvasPosition.Y-12)) end end) end))
  end
 end
 if found==0 then label(results,'Nenhum resultado encontrado.',13,'muted',{Size=UDim2.new(1,0,0,34),ZIndex=12}) end
end
connect(input:GetPropertyChangedSignal('Text'),updateSearch)
closeSearch=function() if search.Visible then search.Visible=false;input:ReleaseFocus() end end
connect(searchButton.Activated,function() local opening=not search.Visible;beforeAction();closeSearch();search.Visible=opening;if opening then input:CaptureFocus() end end)
local function updateSidebar()
 local compact=state.compact
 side.Size=UDim2.new(0,if compact then 52 else 160,1,0)
 main.Position=UDim2.fromOffset(if compact then 52 else 160,0)
 main.Size=UDim2.new(1,if compact then -52 else -160,1,0)
 brand.Visible=not compact;logo.Position=UDim2.fromOffset(if compact then 12 else 13,17)
 for _,item in ipairs(sidebar:GetChildren()) do if item.Name=='CategoryHeading' then item.Visible=not compact end end
 for name,b in pairs(navs) do b.Text=if compact then '' else (pageTitles[name] or name) end
end
connect(collapse.Activated,function() state.compact=not state.compact;for _,refresh in ipairs(refreshControls) do refresh() end end)
table.insert(refreshControls,updateSidebar);updateSidebar()
connect(minimize.Activated,function() beforeAction();closeSearch();setWindowVisible(false) end);connect(restore.Activated,function() setWindowVisible(true) end)
connect(close.Activated,function() if closeHandler then closeHandler();return end;if closePending then gui:Destroy() else closePending=true;close.Text='?';close.BackgroundColor3=Color3.fromRGB(98,78,30);task.delay(3,function() if not destroyed then closePending=false;close.Text='×';close.BackgroundColor3=theme.field end end) end end)
local dragging,dragStart,startPosition=false,nil,nil
connect(header.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=true;dragStart=i.Position;startPosition=root.AbsolutePosition;root.AnchorPoint=Vector2.new(0,0);root.Position=UDim2.fromOffset(startPosition.X,startPosition.Y) end end)
connect(UIS.InputChanged,function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local delta=i.Position-dragStart;local view=workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(860,540);root.Position=UDim2.fromOffset(math.clamp(startPosition.X+delta.X,0,math.max(0,view.X-root.AbsoluteSize.X)),math.clamp(startPosition.Y+delta.Y,0,math.max(0,view.Y-root.AbsoluteSize.Y))) end end)
connect(UIS.InputEnded,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
connect(UIS.InputBegan,function(inputObject,processed)
 if inputObject.KeyCode==Enum.KeyCode.Escape then beforeAction();closeSearch() end
 if closePending and (inputObject.UserInputType==Enum.UserInputType.MouseButton1 or inputObject.UserInputType==Enum.UserInputType.Touch) then
  local pos,size=close.AbsolutePosition,close.AbsoluteSize;local point=inputObject.Position
  if point.X<pos.X or point.Y<pos.Y or point.X>pos.X+size.X or point.Y>pos.Y+size.Y then closePending=false;close.Text='×';close.BackgroundColor3=theme.field end
 end
end)
connect(gui.Destroying,function() destroyed=true;for _,c in ipairs(resultConnections) do c:Disconnect() end;for _,c in ipairs(connections) do c:Disconnect() end end)

local shellBorder=create('UIStroke',{Color=theme.muted,Thickness=1,Transparency=.35},root)
local shellGradients={}
for _,surface in ipairs({root,side,main,content}) do
 local gradient=create('UIGradient',{Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(.58,.58,.58)),Rotation=90,Enabled=true},surface)
 table.insert(shellGradients,gradient)
end
local openingTween, openingTarget
local function showShell(visible)
 if openingTween then local previous=openingTween;local target=openingTarget;openingTween=nil;openingTarget=nil;previous:Cancel();if target then uiScale.Scale=target end end
 root.Visible=visible
 if visible and shellAnimations then
  local target=uiScale.Scale
  openingTarget=target
  uiScale.Scale=target*.94
  openingTween=TweenService:Create(uiScale,TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=target})
  local activeTween=openingTween
  activeTween.Completed:Once(function() if openingTween==activeTween then openingTween=nil;openingTarget=nil end end)
  activeTween:Play()
 end
end
local gate=frame(content,'bg',{Name='LoadingGate',Size=UDim2.fromScale(1,1),ZIndex=90})
local gateText=label(gate,'Verificando acesso e carregando a interface...',14,'muted',{Position=UDim2.fromOffset(18,16),Size=UDim2.new(1,-36,0,80),TextWrapped=true,ZIndex=91})
return {gui=gui,root=root,restore=restore,content=content,pages=pages,index=index,select=selectPage,gate=gate,gateText=gateText,scale=uiScale,sidebar=sidebar,title=title,titleIcon=titleIcon,searchButton=searchButton,collapse=collapse,minimize=minimize,
 setBeforeAction=function(fn) beforeAction=fn end,closeSearch=function() closeSearch() end,setCloseHandler=function(fn) closeHandler=fn end,
 setVisibilityHandler=function(fn) setWindowVisible=fn end,setVisible=showShell,
 setLanguage=function(lang,translate)
  pageTitles=if lang=='English' then pageTitlesEN else pageTitlesPT;shellTranslate=translate
  local groups=if lang=='English' then {Home='OVERVIEW',Main='GAMEPLAY',Visuals='VISUALS',Tools='TOOLS',Config='INTERFACE'} else {Home='VISÃO GERAL',Main='JOGABILIDADE',Visuals='VISUAL',Tools='FERRAMENTAS',Config='INTERFACE'}
  for name,nav in pairs(navs) do nav.Text=if state.compact then '' else (pageTitles[name] or name) end
  for _,child in ipairs(sidebar:GetChildren()) do if child.Name=='CategoryHeading' then child.Text=groups[child:GetAttribute('CategoryKey')] or child.Text end end
  title.Text=pageTitles[currentPage] or currentPage
  input.PlaceholderText=shellTranslate('Pesquisar opções...')
  if search.Visible then updateSearch() end
 end,
 setNotifications=function(enabled) state.notifyEnabled=enabled;if not enabled then hidePingNotice() end end,
 setHudPreference=setHudPreference,
 setAnimations=function(enabled)
  shellAnimations=enabled
  if not enabled and openingTween then local previous=openingTween;local target=openingTarget;openingTween=nil;openingTarget=nil;previous:Cancel();if target then uiScale.Scale=target end end
 end,
 setScale=function(value)
  if openingTween then local previous=openingTween;openingTween=nil;openingTarget=nil;previous:Cancel() end
  uiScale.Scale=value
 end,
 getPreference=function(key) return state[key] end,
 setPreference=function(key,value) if type(state[key])=='boolean' and type(value)=='boolean' then state[key]=value;for _,refresh in ipairs(refreshControls) do refresh() end end end,
 setAppearance=function(soft,mode,radius)
  for _,gradient in ipairs(shellGradients) do gradient.Enabled=(mode=='Gradiente' or (mode=='Automático' and soft)) end
  for _,entry in ipairs(shellCorners) do if entry.corner.Parent then entry.corner.CornerRadius=UDim.new(0,math.max(2,entry.radius+(radius-8))) end end
 end,
 syncPalette=function(p)
  theme.bg=p.bg;theme.side=p.side;theme.panel=p.card;theme.field=p.field;theme.selected=p.btn;theme.text=p.text;theme.muted=p.sub;theme.accent=p.accent;shellBorder.Color=p.line
  for _,record in ipairs(bindings) do if record[1].Parent then record[1][record[2]]=theme[record[3]] end end
  refreshHomeTheme()
 end}
    end

local shellOk, v2Shell = pcall(buildV2Shell)
if not shellOk then bootstrap.cancel();warn('[Daishyn V2] Falha ao abrir GUI: '..tostring(v2Shell)); return end
bootstrap.shell=v2Shell.gui
if bootstrap.cancelled then v2Shell.gui:Destroy();return end
task.delay(25,function() if v2Shell.gate and v2Shell.gate.Parent then v2Shell.gateText.Text='Ainda carregando. Verifique a conexão e o console do executor.' end end)
-- A escolha de idioma ocorre antes da tela de verificação.
local introLanguage = nil
if type(isfile)=="function" and type(readfile)=="function" then
 local ok,value=pcall(function() if isfile("Daishyn/language.txt") then return readfile("Daishyn/language.txt") end end)
 if ok and (value=="Português" or value=="English") then introLanguage=value end
end
local function chooseIntroLanguage()
 if introLanguage then return introLanguage end
 local screen=v2Shell.gui
 local shade=Instance.new("TextButton");shade.Text="";shade.AutoButtonColor=false;shade.Name="LanguageIntro";shade.Size=UDim2.fromScale(1,1);shade.BackgroundColor3=Color3.new(0,0,0);shade.BackgroundTransparency=.25;shade.ZIndex=100;shade.Parent=screen
 local panel=Instance.new("Frame");panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.new(1,-24,1,-24);panel.BackgroundColor3=Color3.fromRGB(18,18,20);panel.BorderSizePixel=0;panel.ZIndex=101;panel.Parent=shade
 local limit=Instance.new("UISizeConstraint");limit.MaxSize=Vector2.new(620,420);limit.Parent=panel
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,12);corner.Parent=panel
 local function label(text,pos,size,font,order,parent)
  local x=Instance.new("TextLabel");x.BackgroundTransparency=1;x.Text=text;x.TextColor3=Color3.fromRGB(240,240,242);x.Font=font;x.TextSize=size;x.TextWrapped=true;x.Position=pos;x.Size=UDim2.new(1,-16,0,order);x.ZIndex=103;x.Parent=parent;return x
 end
 label("Escolha seu idioma / Choose your language",UDim2.fromOffset(8,10),19,Enum.Font.BuilderSansBold,40,panel)
 local holder=Instance.new("Frame");holder.BackgroundTransparency=1;holder.Position=UDim2.fromOffset(16,56);holder.Size=UDim2.new(1,-32,1,-72);holder.ZIndex=102;holder.Parent=panel
 local finished=Instance.new("BindableEvent");local resolved=false
 local function finish(value) if resolved then return end;resolved=true;finished:Fire(value) end
 local destroyed=screen.Destroying:Connect(function() finish(nil) end)
 local cards={}
 local function addCard(language,flag,description,buttonText)
  local card=Instance.new("Frame");card.BackgroundColor3=Color3.fromRGB(34,34,38);card.BorderSizePixel=0;card.ZIndex=102;card.Parent=holder
  local r=Instance.new("UICorner");r.CornerRadius=UDim.new(0,8);r.Parent=card
  local languageLabel=label(language,UDim2.fromOffset(8,3),16,Enum.Font.BuilderSansBold,30,card);languageLabel.Name="LanguageName"
  local flagLabel=Instance.new("Frame");flagLabel.Name="LanguageFlag";flagLabel.AnchorPoint=Vector2.new(.5,0);flagLabel.Position=UDim2.new(.5,0,.2,0);flagLabel.Size=UDim2.fromOffset(76,42);flagLabel.BorderSizePixel=0;flagLabel.ClipsDescendants=true;flagLabel.ZIndex=103;flagLabel.Parent=card
  local flagCorner=Instance.new("UICorner");flagCorner.CornerRadius=UDim.new(0,4);flagCorner.Parent=flagLabel
  if flag=="BR" then
   flagLabel.BackgroundColor3=Color3.fromRGB(0,140,65)
   local diamond=Instance.new("Frame");diamond.AnchorPoint=Vector2.new(.5,.5);diamond.Position=UDim2.fromScale(.5,.5);diamond.Size=UDim2.fromOffset(28,28);diamond.Rotation=45;diamond.BackgroundColor3=Color3.fromRGB(255,220,0);diamond.BorderSizePixel=0;diamond.ZIndex=104;diamond.Parent=flagLabel
   local circle=Instance.new("Frame");circle.AnchorPoint=Vector2.new(.5,.5);circle.Position=UDim2.fromScale(.5,.5);circle.Size=UDim2.fromOffset(17,17);circle.BackgroundColor3=Color3.fromRGB(30,65,145);circle.BorderSizePixel=0;circle.ZIndex=105;circle.Parent=flagLabel
   local c=Instance.new("UICorner");c.CornerRadius=UDim.new(1,0);c.Parent=circle
  else
   flagLabel.BackgroundColor3=Color3.new(1,1,1)
   for i=0,12 do local stripe=Instance.new("Frame");stripe.Position=UDim2.fromScale(0,i/13);stripe.Size=UDim2.fromScale(1,1/13);stripe.BackgroundColor3=(i%2==0) and Color3.fromRGB(180,40,52) or Color3.new(1,1,1);stripe.BorderSizePixel=0;stripe.ZIndex=104;stripe.Parent=flagLabel end
   local canton=Instance.new("Frame");canton.Size=UDim2.fromScale(.42,.54);canton.BackgroundColor3=Color3.fromRGB(36,55,115);canton.BorderSizePixel=0;canton.ZIndex=105;canton.Parent=flagLabel
  end
  local descriptionLabel=label(description,UDim2.new(0,8,.49,0),13,Enum.Font.BuilderSans,40,card);descriptionLabel.Name="LanguageDescription"
  local choose=Instance.new("TextButton");choose.AnchorPoint=Vector2.new(.5,1);choose.Position=UDim2.new(.5,0,1,-8);choose.Size=UDim2.new(1,-20,0,34);choose.BackgroundColor3=Color3.fromRGB(32,75,48);choose.TextColor3=Color3.new(1,1,1);choose.Text=buttonText;choose.Font=Enum.Font.BuilderSans;choose.TextSize=14;choose.ZIndex=104;choose.Parent=card
  local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,6);c.Parent=choose
  choose.Activated:Connect(function() finish(language) end);table.insert(cards,card)
 end
 addCard("Português","BR","Use a interface do Daishyn Zoom em português.","Selecionar")
 addCard("English","US","Use the Daishyn Zoom interface in English.","Select")
 local function layout()
  local wide=holder.AbsoluteSize.X>=400
  for i,card in ipairs(cards) do
   card.Size=wide and UDim2.new(.5,-5,1,0) or UDim2.new(1,0,.5,-5)
   card.Position=wide and UDim2.new((i-1)*.5,(i-1)*10,0,0) or UDim2.new(0,0,(i-1)*.5,(i-1)*10)
   local flag=card:FindFirstChild("LanguageFlag");local description=card:FindFirstChild("LanguageDescription")
   flag.Position=UDim2.new(.5,0,wide and .2 or .18,0);flag.Size=UDim2.fromOffset(wide and 76 or 56,wide and 42 or 30)
   description.Position=UDim2.new(0,8,wide and .49 or .43,0);description.Size=UDim2.new(1,-16,0,wide and 40 or 30)
  end
 end
 local resize=holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout);layout()
 local result=finished.Event:Wait();destroyed:Disconnect();resize:Disconnect();finished:Destroy();shade:Destroy()
 if result and type(writefile)=="function" and type(isfolder)=="function" and type(makefolder)=="function" then pcall(function() if not isfolder("Daishyn") then makefolder("Daishyn") end;writefile("Daishyn/language.txt",result) end) end
 introLanguage=result;return result
end
if not chooseIntroLanguage() then bootstrap.cancel();return end
if bootstrap.cancelled then return end

-- Zoom Access conserva a verificação e utiliza a janela principal como apresentação.
local function zoomAccessCheck()
local API_URL = "https://zoom-auth-q78r.onrender.com"
local DISCORD_URL = "https://discord.gg/VCqxYy6e6"
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
if not game:IsLoaded() then game.Loaded:Wait() end
local player = Players.LocalPlayer
while not player do Players:GetPropertyChangedSignal("LocalPlayer"):Wait(); player = Players.LocalPlayer end
local en=introLanguage=="English"
local function L(pt,eng) return en and eng or pt end
local gui=v2Shell.gui
local sidebar=v2Shell.sidebar
local hidden={}
for _,page in pairs(v2Shell.pages) do hidden[page]=page.Visible;page.Visible=false end
for _,child in ipairs(sidebar:GetChildren()) do if child:IsA("GuiObject") then hidden[child]=child.Visible;child.Visible=false end end
for _,child in ipairs({v2Shell.searchButton,v2Shell.collapse,v2Shell.minimize}) do hidden[child]=child.Visible;child.Visible=false end
v2Shell.title.Text=L("Verificação","Verification");v2Shell.gate.Visible=true
v2Shell.gateText.Text=L("Verificando acesso...","Checking access...")
local tab=Instance.new("TextButton");tab.Text=L("Verificação","Verification");tab.Font=Enum.Font.BuilderSansMedium;tab.TextSize=14;tab.TextColor3=Color3.new(1,1,1);tab.BackgroundColor3=Color3.fromRGB(43,43,48);tab.BorderSizePixel=0;tab.Size=UDim2.new(1,-2,0,34);tab.LayoutOrder=-1;tab.Parent=sidebar
local tabRound=Instance.new("UICorner");tabRound.CornerRadius=UDim.new(0,6);tabRound.Parent=tab
tab.Visible=false
local frame=Instance.new("Frame");frame.Visible=false;frame.Name="AccessPanel";frame.AnchorPoint=Vector2.new(.5,.5);frame.Position=UDim2.fromScale(.5,.5);frame.Size=UDim2.new(1,-20,1,-20);frame.BackgroundColor3=Color3.fromRGB(31,31,35);frame.BorderSizePixel=0;frame.Parent=v2Shell.content
local constraint=Instance.new("UISizeConstraint");constraint.MaxSize=Vector2.new(500,400);constraint.Parent=frame
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,10);corner.Parent=frame
local function text(value,y,height,fontSize,color)
 local l=Instance.new("TextLabel");l.BackgroundTransparency=1;l.Position=UDim2.new(0,12,y,0);l.Size=UDim2.new(1,-24,0,height);l.Font=Enum.Font.BuilderSans;l.TextSize=fontSize;l.TextColor3=color or Color3.fromRGB(245,245,245);l.Text=value;l.TextWrapped=true;l.TextXAlignment=Enum.TextXAlignment.Center;l.Parent=frame;return l
end
local logo=Instance.new("ImageLabel");logo.BackgroundTransparency=1;logo.AnchorPoint=Vector2.new(.5,0);logo.Position=UDim2.new(.5,0,.04,0);logo.Size=UDim2.fromOffset(62,62);logo.Image="rbxthumb://type=Asset&id=18505728250&w=150&h=150";logo.Parent=frame
local title=text(L("Verifique sua conta","Verify your account"),.23,32,19);title.Font=Enum.Font.BuilderSansBold
text(L("Para acessar o Daishyn Zoom, entre no Discord da comunidade e verifique seu nick pelo bot.","To access Daishyn Zoom, join the community Discord and verify your username through the bot."),.34,55,14)
local account=text("",.51,35,13,Color3.fromRGB(200,200,205));local showing=true
local function updateAccount() account.Text=showing and (player.Name.."  ·  ID: "..tostring(player.UserId)) or "••••••••  ·  ID: ••••••••" end;updateAccount()
local status=text(L("Verificando acesso...","Checking access..."),.62,34,12,Color3.fromRGB(195,195,202))
local function button(label,x,y,color)
 local b=Instance.new("TextButton");b.Position=UDim2.new(x,6,y,0);b.Size=UDim2.new(.5,-12,0,36);b.BackgroundColor3=color or Color3.fromRGB(45,45,50);b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.BuilderSans;b.TextSize=13;b.Text=label;b.Parent=frame;local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,7);c.Parent=b;return b
end
local copy=button(L("Entrar no Discord","Join Discord"),0,.74,Color3.fromRGB(75,92,180))
local copyNick=button(L("Copiar nick","Copy username"),.5,.74)
local check=button(L("Verificar novamente","Check again"),0,.87)
local eye=button(L("Ocultar / mostrar","Hide / show"),.5,.87)
local function copyText(value)
 local f=setclipboard or toclipboard
 if type(f)=="function" then local ok=pcall(f,value);return ok end
 return false
end
copy.Activated:Connect(function()
 local copied=copyText(DISCORD_URL)
 local requester=request or http_request or (syn and syn.request)
 if type(requester)=="function" then
  task.spawn(function() pcall(requester,{Url="http://127.0.0.1:6463/rpc?v=1",Method="POST",Headers={["Content-Type"]="application/json",Origin="https://discord.com"},Body=HttpService:JSONEncode({cmd="INVITE_BROWSER",args={code="VCqxYy6e6"},nonce=HttpService:GenerateGUID(false)})}) end)
 end
 status.Text=copied and L("Convite copiado. Abra no Discord.","Invite copied. Open it in Discord.") or DISCORD_URL
end)
copyNick.Activated:Connect(function() status.Text=copyText(player.Name) and L("Nick copiado.","Username copied.") or L("Não foi possível copiar o nick.","Could not copy username.") end)
eye.Activated:Connect(function() showing=not showing;updateAccount() end)
local function showVerification()
 v2Shell.gate.Visible=false;tab.Visible=true;frame.Visible=true
end
local sequence=0
local pending=false
local finished = Instance.new("BindableEvent")
local screenClosed=gui.Destroying:Connect(function() sequence+=1;finished:Fire(false) end)
local function verify()
 if pending then return end
 pending=true
 sequence+=1;local current=sequence;status.Text=L("Verificando acesso...","Checking access...")
 task.delay(75,function()
  if current==sequence and pending and gui.Parent then pending=false;sequence+=1;showVerification();status.Text=L("A API demorou a responder. Tente novamente.","The API timed out. Please try again.") end
 end)
 task.spawn(function()
  local requester=request or http_request or (syn and syn.request)
  if type(requester)~="function" then if current==sequence then pending=false;showVerification(); status.Text=L("Executor sem suporte a requisições HTTP.","HTTP requests are not supported.") end;return end
  local ok,response=pcall(requester,{Url=API_URL.."/v1/access/"..tostring(player.UserId),Method="GET"})
  if current~=sequence or not gui.Parent then return end
  pending=false
  local code=type(response)=="table" and tonumber(response.StatusCode or response.Status) or nil
  if not ok or not code or code~=200 then showVerification(); status.Text=L("API indisponível","API unavailable")..(code and " (HTTP "..code..")" or ".")..L(" Tente novamente."," Please try again.");return end
  local decoded,data=pcall(HttpService.JSONDecode,HttpService,response.Body or response.body or "")
  if not decoded or type(data)~="table" or tostring(data.userId)~=tostring(player.UserId) or type(data.authorized)~="boolean" then showVerification(); status.Text=L("Resposta inválida da API.","Invalid API response.");return end
  if data.authorized then
   finished:Fire(true)
  else
   showVerification()
   status.Text=L("Conta não cadastrada. Use /access no Discord.","Account not registered. Use /access on Discord.")
  end
 end)
end
check.MouseButton1Click:Connect(verify)
verify()
local authorized = finished.Event:Wait()
sequence += 1
screenClosed:Disconnect();finished:Destroy()
if frame.Parent then frame:Destroy() end;if tab.Parent then tab:Destroy() end
for child,visible in pairs(hidden) do if child.Parent then child.Visible=visible end end
return authorized == true
end


print("[Daishyn V2] Verificando acesso...")
local okAccess, authorized = xpcall(zoomAccessCheck, function(e) return tostring(e) end)
if bootstrap.cancelled then return end
if not okAccess then v2Shell.gateText.Text="Falha ao iniciar a verificação de acesso. Veja o console."; warn("[Daishyn V2] Erro ao iniciar acesso: " .. tostring(authorized)); return end
if not authorized then bootstrap.cancel(); warn("[Daishyn V2] Acesso não autorizado ou verificação cancelada."); return end
print("[Daishyn V2] Acesso autorizado; iniciando...")

-- DAISHYN ZOOM | Interface inspirada
-- Base consolidada: source Codex mais recente + DaishynV8_Atualizado.
-- Validacao estatica; integracoes VBL dependem de teste autorizado.
-- Configuracoes e favoritos preservam o diretorio Daishyn.

--[[ Daishyn - Volleyball Legends
     Hub com recursos locais e integrações existentes. Pílula ou tecla do painel abre/fecha. Erros: console (F9), prefixo [Daishyn]. ]]

print("[Daishyn Zoom] 1.0.0-beta.1 iniciando...")

local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local THEMES = {
    Halloween = {
        accent = rgb(255, 138, 36), glow2 = rgb(255, 200, 70),
        tint = { win = rgb(255, 215, 180), side = rgb(255, 200, 150), card = rgb(255, 225, 200), btn = rgb(255, 205, 150) },
        Clean = { bg = rgb(9, 8, 7), side = rgb(14, 12, 10), card = rgb(20, 17, 15), field = rgb(12, 10, 9), btn = rgb(34, 29, 25), line = rgb(52, 44, 38) },
        Soft = { bg = rgb(16, 10, 8), side = rgb(22, 14, 10), card = rgb(32, 20, 13), field = rgb(20, 13, 9), btn = rgb(52, 32, 18), line = rgb(96, 58, 28) },
    },
    Roxo = {
        accent = rgb(210, 210, 216), glow2 = rgb(232, 232, 235),
        tint = { win = rgb(32, 32, 36), side = rgb(25, 25, 29), card = rgb(37, 37, 42), btn = rgb(43, 43, 48) },
        Clean = { bg = rgb(11, 11, 13), side = rgb(16, 16, 18), card = rgb(24, 24, 27), field = rgb(16, 16, 19), btn = rgb(33, 33, 37), line = rgb(75, 75, 80) },
        Soft = { bg = rgb(12, 12, 14), side = rgb(17, 17, 20), card = rgb(27, 27, 31), field = rgb(17, 17, 21), btn = rgb(37, 37, 42), line = rgb(78, 78, 84) },
    },
}
local function resolveTheme(mode)
    return THEMES[mode] and mode or "Roxo"
end
local VGRAD_BOTTOM = { Roxo = rgb(26, 26, 30), Halloween = rgb(255, 200, 70) }

local DISCORD_CODE = "nr4s923GXN"
local DISCORD_URL = "https://discord.gg/" .. DISCORD_CODE
-- Thumbnail do decal público da logo do Discord (asset 18505728250).
local DISCORD_ICON = "rbxthumb://type=Asset&id=18505728250&w=150&h=150"

local function discordJoin()
    local copied = false
    for _, fnName in ipairs({ "setclipboard", "toclipboard", "set_clipboard" }) do
        local fn = getgenv()[fnName]
        if type(fn) == "function" and pcall(fn, DISCORD_URL) then
            copied = true
            break
        end
    end
    local req = (syn and syn.request) or request or http_request
    if req then
        pcall(function()
            req({
                Url = "http://127.0.0.1:6463/rpc?v=1", Method = "POST",
                Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
                Body = HttpService:JSONEncode({
                    cmd = "INVITE_BROWSER", args = { code = DISCORD_CODE }, nonce = HttpService:GenerateGUID(false),
                }),
            })
        end)
    end
    return copied
end

local function showError(msg)
    warn("[Daishyn] " .. msg)
    pcall(function()
        local g = Instance.new("ScreenGui")
        g.Name = "DaishynError"
        g.ResetOnSpawn = false
        g.IgnoreGuiInset = true
        g.DisplayOrder = 1000
        g.Parent = (gethui and gethui()) or game:GetService("CoreGui")
        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -20, 0, 150)
        l.Position = UDim2.new(0, 10, 0, 50)
        l.BackgroundColor3 = Color3.fromRGB(25, 0, 0)
        l.TextColor3 = Color3.new(1, 1, 1)
        l.TextWrapped = true
        l.TextSize = 12
        l.Font = Enum.Font.Code
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextYAlignment = Enum.TextYAlignment.Top
        l.Text = "Daishyn - erro ao iniciar:\n" .. string.sub(msg, 1, 700)
        l.Parent = g
        task.delay(45, function() g:Destroy() end)
    end)
end

-- ============================================================
-- 01 | Bootstrap e ciclo de vida
-- ============================================================
local function main()
print("[Daishyn] main iniciado")
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")

if not game:IsLoaded() then game.Loaded:Wait() end

local LP = Players.LocalPlayer
while not LP do
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LP = Players.LocalPlayer
end

local GEN = (getgenv().__DaishynGen or 0) + 1
getgenv().__DaishynGen = GEN
local function mine() return getgenv().__DaishynGen == GEN end

local STATE
do
    local legacy = getgenv().__ScyFeState
    if legacy then pcall(legacy.teardown) end
    local prev = getgenv().__DaishynState
    if prev then pcall(prev.teardown) end

    local conns, cleanups, beforeCleanups = {}, {}, {}
    local stopped = false
    STATE = {
        connect = function(signal, fn)
            local c = signal:Connect(fn)
            table.insert(conns, c)
            return c
        end,
        onCleanup = function(fn) table.insert(cleanups, fn) end,
        onBeforeCleanup = function(fn) table.insert(beforeCleanups, fn) end,
        teardown = function()
            if stopped then return end
            stopped = true
            -- Desativa os toggles de forma síncrona antes de destruir a GUI.
            for i = #beforeCleanups, 1, -1 do
                local ok, err = pcall(beforeCleanups[i])
                if not ok then warn("[Daishyn] Erro ao desativar função: " .. tostring(err)) end
            end
            if getgenv().__DaishynGen == GEN then getgenv().__DaishynGen = GEN + 1 end
            for i = #cleanups, 1, -1 do
                local ok, err = pcall(cleanups[i])
                if not ok then warn("[Daishyn] Erro na limpeza: " .. tostring(err)) end
            end
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            table.clear(beforeCleanups)
            table.clear(conns)
            table.clear(cleanups)
            if getgenv().__DaishynState == STATE then getgenv().__DaishynState = nil end
            _G.DaishynUI = nil
            _G.__DaishynUI = nil
        end,
    }
    getgenv().__DaishynState = STATE
    _G.__DaishynState = STATE
    STATE.onCleanup(function() if v2Shell.gui.Parent then v2Shell.gui:Destroy() end;if bootstrapEnv.__DaishynBootstrap==bootstrap then bootstrap.cancelled=true;bootstrapEnv.__DaishynBootstrap=nil end end)
    STATE.onCleanup(function() if _G.__DaishynState == STATE then _G.__DaishynState = nil end end)
end

-- ============================================================
-- 02 | Interface e componentes
-- ============================================================
local UI
do

local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local THEME = {
    bg     = Color3.fromRGB(8, 8, 8),
    side   = Color3.fromRGB(12, 12, 12),
    card   = Color3.fromRGB(17, 17, 18),
    field  = Color3.fromRGB(10, 10, 10),
    btn    = Color3.fromRGB(28, 28, 30),
    line   = Color3.fromRGB(40, 40, 44),
    accent = Color3.fromRGB(168, 120, 255),
    text   = Color3.fromRGB(255, 255, 255),
    sub    = Color3.fromRGB(150, 150, 158),
    off    = Color3.fromRGB(56, 56, 62),
    warn   = Color3.fromRGB(255, 112, 112),
}

local themeMode = "Roxo"
local themeName = resolveTheme(themeMode)
local PALETTE = THEMES[themeName]
local TINT = PALETTE.tint
local glow2 = PALETTE.glow2
local isSoft = true
for k, v in pairs(PALETTE.Soft) do THEME[k] = v end
THEME.accent = PALETTE.accent

local FONT = { reg = Enum.Font.SourceSans, bold = Enum.Font.SourceSansBold }
local FONTSETS, FONT_NAMES = {}, {}
for _, def in ipairs({
    { "Gotham", "GothamMedium", "GothamBold" }, { "Source Sans", "SourceSans", "SourceSansBold" },
    { "Roboto", "Roboto", "Roboto" }, { "Nunito", "Nunito", "Nunito" }, { "Ubuntu", "Ubuntu", "Ubuntu" },
    { "Oswald", "Oswald", "Oswald" }, { "Jura", "Jura", "Jura" }, { "Titillium", "TitilliumWeb", "TitilliumWeb" },
    { "Fredoka", "FredokaOne", "FredokaOne" }, { "Código", "Code", "Code" }, { "Arial", "Arial", "ArialBold" },
}) do
    local okA, reg = pcall(function() return Enum.Font[def[2]] end)
    local okB, bold = pcall(function() return Enum.Font[def[3]] end)
    if okA and okB and reg and bold then
        FONTSETS[def[1]] = { reg, bold }
        table.insert(FONT_NAMES, def[1])
    end
end
local animLevel = 1
local gradMode = "Automático"
local radiusExtra = 0
local custom = { accent = nil, bg = nil, border = nil }
local binds = {}
local statusToggles, bindTitles = {}, {}
local DEFAULT_ACCENT = PALETTE.accent

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if props and props.Font == FONT.bold then o:SetAttribute("sfb", true) end
    if parent then o.Parent = parent end
    return o
end
local function round(o, r)
    new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
    return o
end
local function outline(o, color, thickness)
    return new("UIStroke", {
        Color = color, Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, o)
end
local function pad(o, l, t, r, b)
    new("UIPadding", {
        PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t),
        PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b),
    }, o)
end
local function label(props, parent)
    props.BackgroundTransparency = 1
    props.Font = props.Font or FONT.reg
    props.TextColor3 = props.TextColor3 or THEME.text
    props.TextSize = props.TextSize or 13
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return new("TextLabel", props, parent)
end
local function tween(inst, goal, t)
    if animLevel == 0 then
        for k, v in pairs(goal) do inst[k] = v end
        return
    end
    TweenService:Create(inst, TweenInfo.new(t or 0.12), goal):Play()
end
local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end
local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

UI = { controls = {}, lang = "Português", EN = {} }

local function tr(key)
    if UI.lang == "English" then return UI.EN[key] or key end
    return key
end
UI.tr = tr

function UI.call(fn, ...)
    if not fn or not mine() then return end
    local args = table.pack(...)
    local function invoke()
        if not mine() then return end
        local ok, err = xpcall(fn, debug.traceback, table.unpack(args, 1, args.n))
        if not ok then
            warn("[Daishyn] " .. tostring(err))
            UI.notify("Erro", string.sub(tostring(err):match("^[^\n]+") or "erro", 1, 90))
        end
    end
    if UI.restoring then invoke() else task.spawn(invoke) end
end
function UI.trf(fmt, ...)
    return string.format(tr(fmt), ...)
end
local langLabels, langHooks = {}, {}
local function reg(inst, key)
    inst.Text = tr(key)
    table.insert(langLabels, { inst = inst, key = key })
    return inst
end
local function tlabel(props, parent, key)
    local l = label(props, parent)
    return reg(l, key)
end

local gui = new("ScreenGui", {
    Name = "DaishynGUI", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
})
do
    pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(gui) end
    end)
    local ok = pcall(function()
        local host = (gethui and gethui()) or game:GetService("CoreGui")
        gui.Parent = host
    end)
    if not ok or not gui.Parent then
        gui.Parent = LP:WaitForChild("PlayerGui")
    end
end
STATE.onCleanup(function() gui:Destroy() end)

-- camada única por cima de tudo: aqui dropdowns abrem sem vazar pra dentro de outros cards
local overlayLayer = new("Frame", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 50,
}, gui)
local overlayCatcher = new("TextButton", {
    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
    Visible = false, ZIndex = 49,
}, overlayLayer)
local openDropdowns = {}
local dropdownPlacers = {}
STATE.connect(RunService.RenderStepped, function()
    if not next(dropdownPlacers) then return end
    for update in pairs(dropdownPlacers) do update() end
end)
local openCount = 0
local function overlayNotifyOpen(nowOpen)
    openCount = math.max(0, openCount + (nowOpen and 1 or -1))
    overlayCatcher.Visible = openCount > 0
end
local function closeDropdowns()
    for _, close in ipairs(openDropdowns) do
        local ok, err = pcall(close, false)
        if not ok then warn("[Daishyn] Falha ao fechar menu: " .. tostring(err)) end
    end
    openCount = 0
    overlayCatcher.Visible = false
    table.clear(dropdownPlacers)
end
overlayCatcher.Activated:Connect(closeDropdowns)

local surfaces, lineStrokes, styleHooks = {}, {}, {}
local opacityGroup

local function track(frame)
    return frame
end
local function surface(frame, key)
    table.insert(surfaces, { frame = frame, key = key })
    return frame
end
local function skin(frame, key)
    surface(frame, key)
    return track(frame)
end
local function onStyle(fn)
    table.insert(styleHooks, fn)
    fn(isSoft)
end
local function lineStroke(o)
    local stroke = outline(o, THEME.line, 1)
    table.insert(lineStrokes, stroke)
    return stroke
end
local gradients = {}
local function cornerStyle(obj, clean, soft)
    local corner = obj:FindFirstChildOfClass("UICorner")
    if corner then
        onStyle(function(sf) corner.CornerRadius = UDim.new(0, math.max((sf and soft or clean) + radiusExtra, 2)) end)
    end
end
local function gradientsOn()
    if gradMode == "Gradiente" then return true end
    if gradMode == "Sólido" then return false end
    return isSoft
end
local function gradient(frame, c0, c1, rotation)
    local key = type(c1) == "string" and c1 or nil
    local g = new("UIGradient", {
        Color = ColorSequence.new(c0, key and TINT[key] or c1), Rotation = rotation or 90, Enabled = gradientsOn(),
    }, frame)
    table.insert(gradients, { g = g, key = key })
    return g
end

function UI.setTransparency(percent)
    -- Composição única da janela evita acumular transparência nas superfícies aninhadas.
    local amount = math.clamp((tonumber(percent) or 0) / 100, 0, 0.9)
    -- Frame evita o redimensionamento de textura do CanvasGroup que borrava o texto.
    if opacityGroup then opacityGroup.BackgroundTransparency = amount end
    -- Os menus flutuantes ficam em uma camada nítida, independente da janela.
end
local function applyPalette()
    for k, v in pairs(PALETTE[isSoft and "Soft" or "Clean"]) do THEME[k] = v end
    if custom.bg then
        local bg = custom.bg
        THEME.bg = bg
        THEME.side = bg:Lerp(rgb(255, 255, 255), 0.04)
        THEME.card = bg:Lerp(rgb(255, 255, 255), 0.08)
        THEME.field = bg:Lerp(rgb(0, 0, 0), 0.3)
        THEME.btn = bg:Lerp(rgb(255, 255, 255), 0.16)
    end
    if custom.border then THEME.line = custom.border end
    THEME.accent = custom.accent or DEFAULT_ACCENT
end
local function refreshSurfaces()
    for _, item in ipairs(surfaces) do
        if item.frame.Parent then item.frame.BackgroundColor3 = THEME[item.key] end
    end
    for _, stroke in ipairs(lineStrokes) do stroke.Color = THEME.line end
    local on = gradientsOn()
    for _, e in ipairs(gradients) do
        if e.g.Parent then
            e.g.Enabled = on
            if e.key then e.g.Color = ColorSequence.new(rgb(255, 255, 255), TINT[e.key]) end
        end
    end
    for _, fn in ipairs(styleHooks) do pcall(fn, isSoft) end
end
function UI.setStyle(name)
    isSoft = (name == "Soft")
    applyPalette()
    refreshSurfaces()
end
function UI.setBackground(color)
    custom.bg = color
    applyPalette()
    refreshSurfaces()
end
function UI.setBorder(color)
    custom.border = color
    applyPalette()
    refreshSurfaces()
end
function UI.setGradient(mode)
    gradMode = mode
    refreshSurfaces()
end
function UI.setRadius(value)
    radiusExtra = (tonumber(value) or 8) - 8
    refreshSurfaces()
end
function UI.setAccent(color)
    local old = THEME.accent
    custom.accent = color
    local new_ = color or DEFAULT_ACCENT
    THEME.accent = new_
    if old ~= new_ then
        for _, d in ipairs(gui:GetDescendants()) do
            pcall(function()
                if d:IsA("GuiObject") and d.BackgroundColor3 == old then d.BackgroundColor3 = new_ end
                if (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox")) and d.TextColor3 == old then
                    d.TextColor3 = new_
                end
                if d:IsA("UIStroke") and d.Color == old then d.Color = new_ end
            end)
        end
    end
    refreshSurfaces()
end
function UI.setFont(name)
    local set = FONTSETS[name]
    if not set then return end
    FONT.reg, FONT.bold = set[1], set[2]
    for _, d in ipairs(gui:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
            d.Font = d:GetAttribute("sfb") and FONT.bold or FONT.reg
        end
    end
end
function UI.setAnim(mode)
    animLevel = (mode == "Desligadas") and 0 or (mode == "Suaves") and 1 or 2
end
function UI.setTheme(mode)
    themeMode = mode
    themeName = resolveTheme(mode)
    PALETTE = THEMES[themeName]
    TINT = PALETTE.tint
    glow2 = PALETTE.glow2
    DEFAULT_ACCENT = PALETTE.accent
    applyPalette()
    UI.setAccent(custom.accent)
end
UI.fontNames = FONT_NAMES

local function makeDraggable(target, handle, onTap)
    local dragging, moved, dragStart, startPos = false, false, nil, nil
    handle.InputBegan:Connect(function(input)
        if isPress(input) then
            dragging, moved = true, false
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    STATE.connect(UIS.InputChanged, function(input)
        if dragging and isMove(input) then
            local d = input.Position - dragStart
            if d.Magnitude > 6 then moved = true end
            if moved then
                target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                    startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end)
    if onTap then
        handle.Activated:Connect(function()
            if not moved then onTap() end
        end)
    end
end

local SIDE_W = 170
local win = new("Frame", {
    Name = "Window", Visible = false, AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.82, 0.84),
    BackgroundColor3 = THEME.bg, BorderSizePixel = 0,
}, gui)
opacityGroup = win
round(win, 14)
local winStroke = outline(win, THEME.accent, 2)
skin(win, "bg")
-- O fundo permanece sólido: um UIGradient no CanvasGroup colore também
-- os elementos filhos e escurece texto, botões e imagens da janela inteira.
local winGlow = new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, THEME.accent),
        ColorSequenceKeypoint.new(0.5, glow2),
        ColorSequenceKeypoint.new(1, THEME.accent),
    }),
}, winStroke)
local glowRings = {}
for _, cfg in ipairs({ { 5, 0.78 }, { 10, 0.88 }, { 16, 0.94 } }) do
    local ring = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, win)
    round(ring, 14)
    outline(ring, THEME.accent, cfg[1]).Transparency = cfg[2]
    table.insert(glowRings, ring)
end
onStyle(function(sf)
    local c = custom.border or THEME.accent
    winStroke.Color = c
    winGlow.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c),
        ColorSequenceKeypoint.new(0.5, custom.border and c or glow2),
        ColorSequenceKeypoint.new(1, c),
    })
    winGlow.Enabled = sf
    for _, ring in ipairs(glowRings) do ring.Visible = sf end
end)
local glowClock = 0
STATE.connect(RunService.Heartbeat, function(dt)
    glowClock += dt
    if glowClock < 0.04 then return end
    glowClock = 0
    if animLevel == 2 and isSoft and win.Visible then winGlow.Rotation = (os.clock() * 40) % 360 end
end)
new("UISizeConstraint", { MinSize = Vector2.new(460, 280), MaxSize = Vector2.new(1220, 760) }, win)
local winScale = new("UIScale", { Scale = 1 }, win)
local uiScaleValue, requestedScale = 1, 1
local function fitWindowToViewport()
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize
    if not viewport or viewport.X <= 0 or viewport.Y <= 0 then return end
    local baseWidth = math.clamp(viewport.X * 0.82, 460, 1220)
    local baseHeight = math.clamp(viewport.Y * 0.84, 280, 760)
    local maxFit = math.min((viewport.X - 20) / baseWidth, (viewport.Y - 20) / baseHeight)
    uiScaleValue = math.max(0.2, math.min(requestedScale, maxFit))
    winScale.Scale = uiScaleValue
end
local cameraSizeConnection
local function watchViewport()
    if cameraSizeConnection then cameraSizeConnection:Disconnect(); cameraSizeConnection = nil end
    local camera = workspace.CurrentCamera
    if camera then cameraSizeConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitWindowToViewport) end
    fitWindowToViewport()
end
STATE.connect(workspace:GetPropertyChangedSignal("CurrentCamera"), watchViewport)
STATE.onCleanup(function() if cameraSizeConnection then cameraSizeConnection:Disconnect() end end)
watchViewport()
local winOpen = true
local function showWindow(on)
    if not on then
        closeDropdowns()
        if UI.closeWeightPalette then UI.closeWeightPalette() end
    end
    winOpen = on
    if animLevel == 0 then
        win.Visible = on
        winScale.Scale = uiScaleValue
        return
    end
    if on then
        winScale.Scale = uiScaleValue * 0.9
        win.Visible = true
        TweenService:Create(winScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Scale = uiScaleValue }):Play()
    else
        TweenService:Create(winScale, TweenInfo.new(0.14), { Scale = uiScaleValue * 0.92 }):Play()
        task.delay(0.15, function()
            if not winOpen then
                win.Visible = false
                winScale.Scale = uiScaleValue
            end
        end)
    end
end
function UI.toggle() showWindow(not winOpen) end
function UI.isOpen() return winOpen end

local side = new("Frame", {
    Size = UDim2.new(0, SIDE_W, 1, 0), BackgroundColor3 = THEME.side, BorderSizePixel = 0,
}, win)
round(side, 14)
skin(side, "side")
gradient(side, rgb(255, 255, 255), "side", 90)
local sideCover = new("Frame", {
    Size = UDim2.new(0, 14, 1, 0), Position = UDim2.new(1, -14, 0, 0),
    BackgroundColor3 = THEME.side, BorderSizePixel = 0,
}, side)
skin(sideCover, "side")
gradient(sideCover, rgb(255, 255, 255), "side", 90)
local sideEdge = new("Frame", {
    Size = UDim2.new(0, 1, 1, -30), Position = UDim2.new(1, -1, 0, 15),
    BackgroundColor3 = THEME.accent, BorderSizePixel = 0,
}, side)
new("UIGradient", {
    Rotation = 90,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(1, 1),
    }),
}, sideEdge)
onStyle(function(s) sideEdge.Visible = s end)
local hint = label({
    Text = "", TextSize = 9, TextColor3 = THEME.sub, TextWrapped = true, Visible = false,
    Position = UDim2.new(0, 12, 1, -14), Size = UDim2.new(1, -16, 0, 1),
}, side)

local brandLogo = new("ImageLabel", {
    Image = "rbxassetid://72958300093031", BackgroundTransparency = 1,
    Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(47, 47), ScaleType = Enum.ScaleType.Fit,
}, side)
label({Text = "DAISHYN", Font = FONT.bold, TextSize = 19, TextColor3 = THEME.text,
    Position = UDim2.fromOffset(62, 9), Size = UDim2.fromOffset(118, 21)}, side)
label({Text = "ZOOM", Font = FONT.bold, TextSize = 19, TextColor3 = THEME.accent,
    Position = UDim2.fromOffset(62, 29), Size = UDim2.fromOffset(118, 21)}, side)

local nav = new("ScrollingFrame", {
    Position = UDim2.new(0, 14, 0, 66), Size = UDim2.new(1, -28, 1, -76), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, side)
new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, nav)

local main = new("Frame", {
    Position = UDim2.new(0, SIDE_W, 0, 0), Size = UDim2.new(1, -SIDE_W, 1, 0), BackgroundTransparency = 1,
}, win)

local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 72), BackgroundTransparency = 1, Active = true,
}, main)
lineStroke(new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1 }, header))

local logoBadge = new("Frame", {
    Visible = false, Size = UDim2.fromOffset(50, 50), Position = UDim2.new(0, 14, 0.5, -25),
    BackgroundColor3 = Color3.fromRGB(12, 15, 22), BorderSizePixel = 0, ClipsDescendants = true,
}, header)
round(logoBadge, 10)
local logoImage = new("ImageLabel", {
    Name = "DaishynLogo", AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1,
    Image = "rbxassetid://72958300093031", ScaleType = Enum.ScaleType.Fit, ZIndex = 3,
}, logoBadge)
round(logoImage, 10)
new("UIAspectRatioConstraint", {AspectRatio = 1, AspectType = Enum.AspectType.FitWithinMaxSize}, logoImage)
local titleKey = ""
local titleLabel = label({
    Text = "DAISHYN ZOOM", Font = FONT.bold, TextSize = 22, TextTruncate = Enum.TextTruncate.AtEnd,
    Position = UDim2.new(0, 16, 0.5, -12), Size = UDim2.new(1, -250, 0, 24),
}, header)
local headerSubtitle = label({
    Visible = false, Text = "", TextSize = 10, TextColor3 = THEME.sub,
    Position = UDim2.new(0, 82, 0, 38), Size = UDim2.new(0, 190, 0, 16),
}, header)

local function headerButton(text, fromRight, y)
    local b = new("TextButton", {
        Text = text, Font = FONT.bold, TextSize = 14, TextColor3 = THEME.sub,
        Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, fromRight, 0.5, -15),
        BackgroundColor3 = THEME.btn, AutoButtonColor = false,
    }, header)
    round(b, 8)
    skin(b, "btn")
    return b
end
local closeBtn = headerButton("X", -36, 8)
local minBtn = headerButton("-", -72, 8)
closeBtn.Activated:Connect(function() showWindow(false) end)

local discordBtn = new("TextButton", {
    Text = "", Size = UDim2.new(0, 104, 0, 34), Position = UDim2.new(1, -226, 0.5, -17),
    BackgroundColor3 = rgb(255, 255, 255), AutoButtonColor = false,
}, header)
round(discordBtn, 8)
new("UIGradient", { Color = ColorSequence.new(rgb(90, 115, 200), rgb(54, 65, 130)) }, discordBtn)
outline(discordBtn, THEME.accent, 1)
local discordIconFrame = new("Frame", {BackgroundTransparency=1, ClipsDescendants=true,
    Position=UDim2.new(0,12,0.5,-10), Size=UDim2.fromOffset(20,20), ZIndex=2}, discordBtn)
round(discordIconFrame,10)
new("ImageLabel", {Image=DISCORD_ICON, BackgroundTransparency=1, Size=UDim2.fromScale(1,1),
    ScaleType=Enum.ScaleType.Fit, ZIndex=2}, discordIconFrame)
label({
    Text = "Discord", Font = FONT.bold, TextSize = 13, TextColor3 = rgb(255, 255, 255),
    Position = UDim2.new(0, 39, 0, 0), Size = UDim2.new(1, -43, 1, 0),
}, discordBtn)
discordBtn.Activated:Connect(function()
    UI.call(function()
        local copied = discordJoin()
        UI.notify("Discord", string.format(tr(copied and "Convite copiado: %s" or "Não consegui copiar. Convite: %s"), DISCORD_URL))
    end)
end)

-- O cabeçalho desta versão não exibe apelido, usuário ou avatar.

local searchBox = new("TextBox", {
    Text = "", PlaceholderColor3 = THEME.sub, TextColor3 = THEME.text,
    Font = FONT.reg, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false, Position = UDim2.new(0, 56, 0, 44), Size = UDim2.new(0, 240, 0, 1),
    BackgroundTransparency = 1, Visible = false,
}, header)
searchBox.PlaceholderText = "Pesquisar opções..."
local searchButton = headerButton("", -108, 8)
-- Lupa vetorial: círculo e haste utilizam a mesma espessura dos ícones laterais.
local searchLens = new("Frame", {BackgroundTransparency=1, Position=UDim2.fromOffset(7,6), Size=UDim2.fromOffset(13,13)}, searchButton)
round(searchLens, 7)
local searchOutline = outline(searchLens, rgb(235,235,239), 1.7)
local searchHandle = new("Frame", {BackgroundColor3=rgb(235,235,239), BorderSizePixel=0,
    AnchorPoint=Vector2.new(.5,.5), Position=UDim2.fromOffset(21,21), Size=UDim2.fromOffset(7,1.7), Rotation=45}, searchButton)
round(searchHandle, 1)
searchBox.Position = UDim2.new(0, 14, 0.5, -15)
searchBox.Size = UDim2.new(1, -132, 0, 30)
searchBox.BackgroundTransparency = 0
searchBox.BackgroundColor3 = THEME.field
round(searchBox, 6); pad(searchBox, 10, 0, 10, 0)
local searchOpen = false
searchButton.Activated:Connect(function()
    searchOpen = not searchOpen
    searchBox.Visible = searchOpen
    titleLabel.Visible = not searchOpen
    discordBtn.Visible = not searchOpen
    if searchOpen then searchBox:CaptureFocus() else searchBox.Text = ""; searchBox:ReleaseFocus() end
end)

local pages = new("Frame", {
    Position = UDim2.new(0, 0, 0, 72), Size = UDim2.new(1, 0, 1, -72),
    BackgroundTransparency = 1, ClipsDescendants = true,
}, main)

minBtn.Text = "-"
minBtn.Activated:Connect(function() UI.minimizeToBubble() end)

makeDraggable(win, header, nil)

local pill = new("TextButton", {
    Text = "Daishyn Zoom", Font = FONT.bold, TextSize = 13, TextColor3 = THEME.text,
    AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 54), Size = UDim2.new(0, 140, 0, 30),
    BackgroundColor3 = THEME.bg, AutoButtonColor = false,
}, gui)
round(pill, 15)
surface(pill, "bg")
local pillStroke = outline(pill, THEME.accent, 2)
onStyle(function() pillStroke.Color = custom.border or THEME.accent end)
local pillRing = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, pill)
round(pillRing, 15)
outline(pillRing, THEME.accent, 5).Transparency = 0.8
onStyle(function(s) pillRing.Visible = s end)

makeDraggable(pill, pill, function() UI.toggle() end)

local bubble = new("TextButton", {
    Text = "", Font = FONT.bold, TextSize = 15, TextColor3 = THEME.text,
    AnchorPoint = Vector2.new(0.5, 0), Position = pill.Position, Size = UDim2.new(0, 46, 0, 46),
    BackgroundColor3 = THEME.bg, AutoButtonColor = false, Visible = false,
}, gui)
round(bubble, 23)
surface(bubble, "bg")
local bubbleFallback = label({
    Text = "D", Font = FONT.bold, TextSize = 18, TextColor3 = THEME.accent,
    TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 1, 0),
}, bubble)
local bubbleImage = new("ImageLabel", {
    Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = "rbxassetid://85248221293474",
    ScaleType = Enum.ScaleType.Crop, ZIndex = 2,
}, bubble)
round(bubbleImage, 23)
gradient(bubble, rgb(255, 255, 255), "win", 90)
local bubbleStroke = outline(bubble, THEME.accent, 2)
onStyle(function() bubbleStroke.Color = custom.border or THEME.accent end)
local bubbleRing = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, bubble)
round(bubbleRing, 23)
outline(bubbleRing, THEME.accent, 6).Transparency = 0.78
onStyle(function(sf) bubbleRing.Visible = sf end)
makeDraggable(bubble, bubble, function() UI.toggle() end)
local openerMode = "Bolha"
local revealed = false
local function applyOpener()
    pill.Visible = revealed and openerMode == "Pílula"
    bubble.Visible = revealed and openerMode == "Bolha"
end
function UI.setOpener(mode)
    if mode == "Nenhum" then
        local b = binds["menu"]
        if not (b and b.key) then
            UI.alert("Aviso", tr("Defina a tecla do painel antes de usar Nenhum."))
            mode = "Bolha"
        end
    end
    if mode == "Bolha" and openerMode ~= "Bolha" then
        bubble.Position = pill.Position
    elseif mode == "Pílula" and openerMode == "Bolha" then
        pill.Position = bubble.Position
    end
    openerMode = mode
    applyOpener()
end
function UI.reveal()
    revealed = true
    applyOpener()
end
function UI.minimizeToBubble()
    showWindow(false)
    if openerMode == "Nenhum" then
        applyOpener()
    end
end
function UI.setPillTransparency(percent)
    local t = math.clamp((tonumber(percent) or 0) / 100, 0, 0.9)
    pill.BackgroundTransparency = t
    pillStroke.Transparency = t * 0.6
end
function UI.setBubbleTransparency(percent)
    local t = math.clamp((tonumber(percent) or 0) / 100, 0, 0.9)
    bubble.BackgroundTransparency = t
    bubbleImage.ImageTransparency = t
    bubbleFallback.TextTransparency = t
    bubbleStroke.Transparency = t * 0.6
end
win.Visible = false
winOpen = false
pill.Visible = false

local modalQueue, modalActive = {}, false
local modalLayer = new("Frame", {Name="DaishynDialogs", Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Visible=false, ZIndex=200}, gui)
local modalShade = new("TextButton", {Text="", AutoButtonColor=false, Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.new(0,0,0), BackgroundTransparency=.5, ZIndex=200}, modalLayer)
local modal = new("Frame", {AnchorPoint=Vector2.new(.5,.5), Position=UDim2.fromScale(.5,.5), Size=UDim2.new(1,-40,0,170), BackgroundColor3=Color3.fromRGB(24,24,27), BorderSizePixel=0, ZIndex=201}, modalLayer)
new("UISizeConstraint",{MaxSize=Vector2.new(410,170)},modal);round(modal,10);outline(modal,Color3.fromRGB(70,70,76),1)
local modalScale=new("UIScale",{Scale=1},modal)
local modalDivider=new("Frame",{Position=UDim2.fromOffset(0,43),Size=UDim2.new(1,0,0,1),BackgroundColor3=Color3.fromRGB(61,61,66),BorderSizePixel=0,ZIndex=202},modal)
local modalTitle=label({Font=Enum.Font.BuilderSansBold,TextSize=16,TextColor3=Color3.new(1,1,1),Position=UDim2.fromOffset(16,5),Size=UDim2.new(1,-64,0,34),ZIndex=202},modal)
local modalMessage=label({Font=Enum.Font.BuilderSans,TextSize=14,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center,Position=UDim2.fromOffset(16,48),Size=UDim2.new(1,-32,1,-98),ZIndex=202},modal)
local modalClose=new("TextButton",{Text="×",Font=FONT.reg,TextSize=22,TextColor3=THEME.sub,BackgroundTransparency=1,Position=UDim2.new(1,-42,0,6),Size=UDim2.fromOffset(32,32),ZIndex=203},modal)
local modalNo=new("TextButton",{Text="Não",Font=FONT.reg,TextSize=14,TextColor3=THEME.text,BackgroundColor3=Color3.fromRGB(55,55,60),Position=UDim2.new(0,12,1,-44),Size=UDim2.new(.5,-18,0,32),ZIndex=203},modal);round(modalNo,6)
local modalYes=new("TextButton",{Text="Sim",Font=FONT.reg,TextSize=14,TextColor3=THEME.text,BackgroundColor3=Color3.fromRGB(37,83,54),Position=UDim2.new(.5,6,1,-44),Size=UDim2.new(.5,-18,0,32),ZIndex=203},modal);round(modalYes,6)
local modalCurrent, modalGeneration = nil, 0
local modalButtonColor=Color3.fromRGB(37,83,54)
local showNextModal
local function finishModal(accepted)
    if not modalCurrent then return end
    local current=modalCurrent;modalCurrent=nil;modalGeneration+=1;modalActive=false;modalLayer.Visible=false
    if accepted and current.callback then UI.call(current.callback) end
    showNextModal()
end
showNextModal=function()
    if modalActive or #modalQueue==0 or not mine() then return end
    modalCurrent=table.remove(modalQueue,1);modalActive=true;modalGeneration+=1
    local generation=modalGeneration;local item=modalCurrent
    modalTitle.Text=tr(tostring(item.title or ""));modalMessage.Text=tr(tostring(item.message or ""))
    modalNo.Visible=item.confirm==true
    modalYes.Text=item.confirm and (UI.lang=="English" and "Yes" or "Sim") or "OK"
    modalNo.Text=UI.lang=="English" and "No" or "Não"
    modalYes.Position=item.confirm and UDim2.new(.5,6,1,-44) or UDim2.new(0,12,1,-44)
    modalYes.Size=item.confirm and UDim2.new(.5,-18,0,32) or UDim2.new(1,-24,0,32)
    local category=string.lower(tostring(item.title or ""))
    local warning=string.find(category,"aviso",1,true) or string.find(category,"atenção",1,true) or string.find(category,"warning",1,true)
    local failure=string.find(category,"erro",1,true) or string.find(category,"error",1,true) or string.find(category,"falha",1,true)
    modalButtonColor=(item.destructive or failure) and Color3.fromRGB(100,43,43) or (warning and Color3.fromRGB(105,82,32) or Color3.fromRGB(37,83,54))
    modalYes.BackgroundColor3=modalButtonColor
    modalLayer.Visible=true
    if animLevel>0 then
        modalScale.Scale=.96
        TweenService:Create(modalScale,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=1}):Play()
    else modalScale.Scale=1 end
    if not item.confirm then task.delay(4,function() if modalActive and modalGeneration==generation then finishModal(false) end end) end
end
local function enqueueModal(item)
    if not mine() then return end
    if #modalQueue>=10 then
        local removable
        for i,queued in ipairs(modalQueue) do if not queued.confirm then removable=i;break end end
        if removable then table.remove(modalQueue,removable) elseif not item.confirm then return end
    end
    if item.confirm then table.insert(modalQueue,1,item) else table.insert(modalQueue,item) end
    showNextModal()
end
local function modalHover(button, baseColor)
    STATE.connect(button.MouseEnter,function()
        local base=type(baseColor)=="function" and baseColor() or baseColor
        tween(button,{BackgroundColor3=base:Lerp(Color3.new(1,1,1),.12)},.12)
    end)
    STATE.connect(button.MouseLeave,function()
        local base=type(baseColor)=="function" and baseColor() or baseColor
        tween(button,{BackgroundColor3=base},.12)
    end)
end
modalHover(modalYes,function() return modalButtonColor end)
modalHover(modalNo,Color3.fromRGB(55,55,60))
STATE.connect(modalShade.Activated,function() finishModal(false) end)
STATE.connect(modalClose.Activated,function() finishModal(false) end)
STATE.connect(modalNo.Activated,function() finishModal(false) end)
STATE.connect(modalYes.Activated,function() finishModal(true) end)
STATE.onCleanup(function() table.clear(modalQueue);modalCurrent=nil;modalActive=false end)
-- Avisos de jogabilidade nunca capturam cliques nem abrem a camada modal.
UI.notificationsEnabled=true
local toastHolder=new("Frame",{Name="DaishynSideNotifications",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-12,0,72),Size=UDim2.new(1,-24,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Active=false,ZIndex=180},gui)
new("UISizeConstraint",{MaxSize=Vector2.new(280,300)},toastHolder)
new("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},toastHolder)
local toastOrder=0
function UI.setNotifications(value)
    UI.notificationsEnabled=value==true
    v2Shell.setNotifications(UI.notificationsEnabled)
    if not UI.notificationsEnabled then
        for _,child in ipairs(toastHolder:GetChildren()) do if child:IsA("Frame") then child:Destroy() end end
        for i=#modalQueue,1,-1 do if not modalQueue[i].confirm then table.remove(modalQueue,i) end end
        if modalCurrent and not modalCurrent.confirm then finishModal(false) end
    end
end
function UI.notify(title, content, enabled)
    if not UI.notificationsEnabled or not mine() then return end
    local cards={}
    for _,child in ipairs(toastHolder:GetChildren()) do if child:IsA("Frame") then cards[#cards+1]=child end end
    table.sort(cards,function(a,b) return a.LayoutOrder<b.LayoutOrder end)
    if #cards>=3 then cards[1]:Destroy() end
    toastOrder+=1
    local card=new("Frame",{Name="Notice",Size=UDim2.new(1,0,0,58),BackgroundColor3=Color3.fromRGB(26,26,29),BackgroundTransparency=.14,BorderSizePixel=0,Active=false,LayoutOrder=toastOrder,ZIndex=181},toastHolder)
    round(card,8);local border=outline(card,Color3.fromRGB(90,90,96),1);border.Transparency=.4
    local accent=new("Frame",{Size=UDim2.new(0,3,1,-16),Position=UDim2.fromOffset(7,8),BackgroundColor3=type(enabled)=="boolean" and (enabled and Color3.fromRGB(70,201,139) or Color3.fromRGB(160,160,169)) or Color3.fromRGB(184,184,190),BorderSizePixel=0,Active=false,ZIndex=182},card);round(accent,2)
    label({Text=tr(tostring(title or "")),Font=Enum.Font.BuilderSansBold,TextSize=13,TextColor3=Color3.fromRGB(241,241,243),Position=UDim2.fromOffset(17,6),Size=UDim2.new(1,-25,0,19),TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=182},card)
    local message=tr(tostring(content or ""))
    local status=type(enabled)=="boolean" and tr(enabled and "Ativado" or "Desativado") or nil
    local suffix=status and message~=status and (" · "..status) or ""
    label({Text=message..suffix,Font=Enum.Font.BuilderSans,TextSize=12,TextColor3=Color3.fromRGB(199,199,206),Position=UDim2.fromOffset(17,26),Size=UDim2.new(1,-25,0,26),TextWrapped=true,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=182},card)
    if animLevel>0 then card.BackgroundTransparency=1;TweenService:Create(card,TweenInfo.new(.15),{BackgroundTransparency=.14}):Play() end
    task.delay(3.5,function() if card.Parent then card:Destroy() end end)
end
function UI.alert(title, content)
    if UI.notificationsEnabled then enqueueModal({title=title,message=content}) end
end
function UI.confirm(title, message, callback, destructive)
    enqueueModal({title=title,message=message,callback=callback,confirm=true,destructive=destructive})
end
function UI.setNotifySide(sideName)
    -- As notificações e confirmações são centralizadas.
end
function UI.setScale(percent)
    requestedScale = math.clamp((tonumber(percent) or 100) / 100, 0.5, 1.5)
    fitWindowToViewport()
end

local KEYNAMES = {
    RightControl = "RCtrl", LeftControl = "LCtrl", RightShift = "RShift", LeftShift = "LShift",
    Return = "Enter", Backspace = "Bksp", Space = "Espaço", RightAlt = "RAlt", LeftAlt = "LAlt",
}
local capturing = nil

local function makeHotkey(row, id, defaultKey, fn, rightOffset, alwaysShown, onResize)
    local b = { key = nil, fn = fn }
    binds[id] = b
    local shown = alwaysShown and true or false

    local plus
    if not alwaysShown then
        plus = new("TextButton", {
            Text = "+", Font = FONT.bold, TextSize = 14, TextColor3 = THEME.accent,
            Size = UDim2.new(0, 20, 0, 20), Position = UDim2.new(1, -(rightOffset + 20), 0.5, -10),
            BackgroundColor3 = THEME.btn, AutoButtonColor = false,
        }, row)
        round(plus, 5)
        skin(plus, "btn")
        lineStroke(plus)
    end
    local chipRight = alwaysShown and rightOffset or (rightOffset + 24)
    local chip = new("TextButton", {
        Size = UDim2.new(0, 54, 0, 22), Position = UDim2.new(1, -(chipRight + 54), 0.5, -11),
        BackgroundColor3 = THEME.field, Text = "—", Font = FONT.reg, TextSize = 11,
        TextColor3 = THEME.sub, AutoButtonColor = false, Visible = shown,
    }, row)
    round(chip, 5)
    skin(chip, "field")
    lineStroke(chip)

    local function show()
        chip.Visible = shown
        if plus then plus.Text = shown and "-" or "+" end
        chip.Text = b.key and (KEYNAMES[b.key.Name] or b.key.Name) or "—"
        chip.TextColor3 = b.key and THEME.accent or THEME.sub
        if onResize then onResize(shown) end
    end
    local function setKey(name)
        if name and name ~= "" then
            for otherId, other in pairs(binds) do
                if otherId ~= id and other.key and other.key.Name == name
                    and (id == "hide_all_ui" or otherId == "hide_all_ui") then
                    if capturing and capturing.owner == b then capturing = nil end
                    UI.alert("Atalho", "Essa tecla já está em uso. Escolha outra.")
                    show()
                    return
                end
            end
        end
        if id == "menu" and (not name or name == "") and openerMode == "Nenhum" then
            UI.setOpener("Bolha")
            UI.notify("Aviso", "Bolha restaurada para você reabrir o painel.")
        end
        if capturing and capturing.owner == b then capturing = nil end
        b.key = nil
        if name and name ~= "" then
            local ok, kc = pcall(function() return Enum.KeyCode[name] end)
            if ok then b.key = kc end
            shown = true
        elseif not alwaysShown then
            shown = false
        end
        show()
    end
    local function startCapture()
        if capturing then local previous = capturing; capturing = nil; previous.show() end
        chip.Text = "..."
        capturing = { owner = b, set = setKey, show = show }
    end

    if plus then
        plus.Activated:Connect(function()
            if shown then
                if capturing and capturing.owner == b then capturing = nil end
                b.key = nil
                shown = false
                show()
            else
                shown = true
                show()
                startCapture()
            end
        end)
    end
    chip.Activated:Connect(startCapture)

    if defaultKey and defaultKey ~= "" then setKey(defaultKey) else show() end
    UI.controls[id .. "#key"] = {
        get = function() return b.key and b.key.Name or "" end,
        set = setKey,
    }
end

function UI.findKeyConflict(name)
    for id,binding in pairs(binds) do
        if binding.key and binding.key.Name==name then return bindTitles[id] or id end
    end
    return nil
end
STATE.connect(UIS.InputBegan, function(input, processed)
    if UIS:GetFocusedTextBox() then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if capturing then
        local cap = capturing
        capturing = nil
        if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
            cap.set(nil)
        else
            cap.set(input.KeyCode.Name)
        end
        return
    end
    if processed or UIS:GetFocusedTextBox() then return end
    for _, b in pairs(binds) do
        if b.key and input.KeyCode == b.key then UI.call(b.fn) end
    end
end)

UI.floatButtons, UI.floatButtonsVisible = {}, true
function UI.setFloatButtonsVisible(visible)
    UI.floatButtonsVisible = visible == true
    for _, entry in ipairs(UI.floatButtons) do if entry.button.Parent then entry.button.Visible = entry.wanted and UI.floatButtonsVisible end end
end
function UI.floatButton(text, index, onTap)
    local b = new("TextButton", {
        Text = text, Font = FONT.bold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
        Size = UDim2.new(0, 48, 0, 48), Position = UDim2.new(0.22, index * 56, 0.78, -24),
        BackgroundColor3 = THEME.accent, BackgroundTransparency = 0.15, AutoButtonColor = false,
        Visible = false,
    }, gui)
    round(b, 24)
    makeDraggable(b, b, function() UI.call(onTap) end)
    local entry = {button = b, wanted = false}; table.insert(UI.floatButtons, entry)
    return { Show = function(_, v) entry.wanted = v == true; b.Visible = entry.wanted and UI.floatButtonsVisible end }
end

function UI.createStatusPanels()
    local function panel(title, pos)
        local f = new("Frame", {Name = "Daishyn" .. title, Size = UDim2.fromOffset(208, 120), Position = pos,
            BackgroundColor3 = Color3.fromRGB(18, 18, 21), BackgroundTransparency = 0.3, Visible = false, Active = true}, gui)
        round(f, 9)
        local border = outline(f, Color3.fromRGB(112, 115, 122), 1); border.Transparency = 0.6
        local bar = new("TextButton", {Text = title, Font = FONT.bold, TextSize = 13,
            TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.fromRGB(36, 36, 40), BackgroundTransparency = 0.55, TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 0, 26), AutoButtonColor = false}, f)
        round(bar, 9)
        pad(bar, 10, 0, 8, 0)
        makeDraggable(f, bar)
        local body = new("ScrollingFrame", {Position = UDim2.fromOffset(8, 30), Size = UDim2.new(1, -16, 1, -36),
            BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, f)
        local text = new("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, -4, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, Text = "—", TextColor3 = Color3.fromRGB(230, 235, 242),
            Font = FONT.reg, TextSize = 13, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top}, body)
        return f, text
    end
    local active, activeText = panel("Opções ativas", UDim2.new(0, 12, 0.25, 0))
    local keys, keysText = panel("Keybinds", UDim2.new(0, 12, 0.25, 128))
    task.spawn(function()
        while mine() and gui.Parent do
            if active.Visible then
                local entries = {}
                for _, item in ipairs(statusToggles) do
                    local ok, on = pcall(item.get)
                    if ok and on then table.insert(entries, tr(item.title)) end
                end
                table.sort(entries)
                activeText.Text = #entries > 0 and table.concat(entries, "\n") or "Nenhuma opção ativa"
            end
            if keys.Visible then
                local entries = {}
                for id, bind in pairs(binds) do
                    if bind.key then table.insert(entries, (bindTitles[id] or id) .. ": " .. (KEYNAMES[bind.key.Name] or bind.key.Name)) end
                end
                table.sort(entries)
                keysText.Text = #entries > 0 and table.concat(entries, "\n") or "Nenhuma tecla configurada"
            end
            task.wait(0.5)
        end
    end)
    return {active = active, keys = keys}
end

local tabs = {}
local tabCount = 0
local currentTab = nil
local rowsReg = {}
UI._v2Bridge = {tabs=tabs, rows=rowsReg, window=win, legacyGui=gui, close=closeDropdowns, palette=THEME, font=FONT, getScale=function() return requestedScale end, getTransparency=function() return opacityGroup and opacityGroup.BackgroundTransparency or 0 end, getAppearance=function() return isSoft,gradMode,radiusExtra+8 end, getAnimations=function() return animLevel>0 end}
local searching = false

local searchPage = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.accent,
    CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
}, pages)
local searchHolder = new("Frame", {
    Position = UDim2.new(0, 10, 0, 4), Size = UDim2.new(1, -22, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
}, searchPage)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, searchHolder)
pad(searchHolder, 0, 0, 0, 12)
local emptyLabel = label({
    TextSize = 12, TextColor3 = THEME.sub, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = -1, Visible = false,
}, searchHolder)
reg(emptyLabel, "Nenhuma opção encontrada.")

local function setTitle(key)
    titleKey = key
    titleLabel.Text = tr(key)
end

function UI.select(name)
    closeDropdowns()
    if not tabs[name] then
        name = "Main"
        if not tabs[name] then
            for n in pairs(tabs) do name = n break end
        end
    end
    currentTab = name
    if not searching then
        searchPage.Visible = false
        for _, row in ipairs(rowsReg) do
            if row.row.Parent and row.page.Parent and row.row.Parent ~= row.page then
                row.row.Parent = row.page
            end
        end
    end
    for n, t in pairs(tabs) do
      local ok, failure = pcall(function()
        local on = (n == name)
        local show = on and not searching
        if show and not t.page.Visible and animLevel >= 1 then
            t.page.Position = UDim2.new(0, 0, 0, 12)
            TweenService:Create(t.page, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Position = UDim2.new(0, 0, 0, 0) }):Play()
        elseif show then
            t.page.Position = UDim2.new(0, 0, 0, 0)
        end
        t.page.Visible = show
        t.btn.BackgroundTransparency = on and 0 or 1
        t.btn.TextColor3 = on and THEME.text or THEME.sub
        if t.caption then t.caption.TextColor3 = on and THEME.text or THEME.sub end
        if t.iconParts then for _, part in ipairs(t.iconParts) do
            if part:IsA("UIStroke") then part.Color = on and rgb(247,247,250) or rgb(205,205,213)
            else part.BackgroundColor3 = on and rgb(247,247,250) or rgb(205,205,213) end
        end end
        if t.border then t.border.Transparency = 1 end
        if t.glow then t.glow.Visible = false end
        if t.activeGradient then t.activeGradient.Enabled = false end
        t.btn.BackgroundColor3 = on and rgb(49,43,69) or THEME.side
        t.bar.BackgroundColor3 = rgb(156,135,230)
        t.bar.Visible = on
      end)
      if not ok then warn("[Daishyn UI] Falha ao atualizar aba " .. tostring(n) .. ": " .. tostring(failure)) end
    end
    if not searching then setTitle(name) end
end
function UI.refreshNav()
    if currentTab then UI.select(currentTab) end
end

local function normalizeSearch(value)
    value = string.lower(tostring(value or ""))
    for accented, plain in pairs({["á"]="a",["à"]="a",["â"]="a",["ã"]="a",["é"]="e",["ê"]="e",["í"]="i",["ó"]="o",["ô"]="o",["õ"]="o",["ú"]="u",["ç"]="c",["Á"]="a",["É"]="e",["Ç"]="c"}) do
        value = value:gsub(accented, plain)
    end
    return value
end
local function applySearch()
    local q = normalizeSearch((searchBox.Text:gsub("^%s+", ""):gsub("%s+$", "")))
    if q == "" then
        if searching then
            searching = false
            for _, r in ipairs(rowsReg) do r.row.Parent = r.page end
            searchPage.Visible = false
            emptyLabel.Visible = false
            if currentTab then UI.select(currentTab) end
        end
        return
    end
    searching = true
    for _, t in pairs(tabs) do t.page.Visible = false end
    searchPage.Visible = true
    setTitle("Resultados")
    local count = 0
    for _, r in ipairs(rowsReg) do
        if string.find(normalizeSearch(r.text), q, 1, true) then
            r.row.Parent = searchHolder
            count += 1
        else
            r.row.Parent = r.page
        end
    end
    emptyLabel.Visible = (count == 0)
end
searchBox:GetPropertyChangedSignal("Text"):Connect(applySearch)

function UI.setLang(lang)
    UI.lang = (lang == "English") and "English" or "Português"
    for _, e in ipairs(langLabels) do
        if e.inst.Parent then e.inst.Text = tr(e.key) end
    end
    searchBox.PlaceholderText = tr("Pesquisar opções...")
    titleLabel.Text = tr(titleKey)
    for _, h in ipairs(langHooks) do pcall(h) end
end

local Tab = {}
Tab.__index = Tab
local G = {}
G.__index = G

function UI.tab(name, category, color)
    tabCount += 1
    local page = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, pages)
    local holder = new("Frame", {
        Position = UDim2.new(0, 10, 0, 4), Size = UDim2.new(1, -22, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
    }, page)
    -- Dois painéis independentes para telas largas; em telas menores os grupos
    -- voltam para uma única coluna sem duplicar controles ou callbacks.
    local columns = {}
    for i = 1, 2 do
        local column = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
        }, holder)
        new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, column)
        pad(column, 0, 0, 0, 12)
        columns[i] = column
    end
    local tabData = {page = page, holder = holder, columns = columns, groups = {}, idx = tabCount, gcount = 0}
    function tabData:reflow()
        local wide = self.holder.AbsoluteSize.X >= 800
        if self.wide == wide and not self.needsReflow then return end
        self.wide, self.needsReflow = wide, false
        self.columns[1].Size = wide and UDim2.new(0.5, -4, 0, 0) or UDim2.new(1, 0, 0, 0)
        self.columns[2].Size = wide and UDim2.new(0.5, -4, 0, 0) or UDim2.new(0, 0, 0, 0)
        self.columns[2].Position = wide and UDim2.new(0.5, 4, 0, 0) or UDim2.new(0, 0, 0, 0)
        for i, group in ipairs(self.groups) do
            group.Parent = self.columns[wide and (i % 2 == 0 and 2 or 1) or 1]
        end
    end
    STATE.connect(holder:GetPropertyChangedSignal("AbsoluteSize"), function() tabData:reflow() end)

    -- As categorias mantêm as abas relacionadas juntas na barra lateral.
    local order = {Main=11, Character=12, Visuals=21, Ball=22, Skin=23, Misc=31, Protect=32,
        Keybinds=33, Config=41, ["Créditos"]=42}
    local heading = {Main={"JOGABILIDADE",10}, Visuals={"VISUAIS",20}, Misc={"FERRAMENTAS",30}, Config={"INTERFACE",40}}
    local section = heading[name]
    if section then
        local groupHeader = tlabel({TextSize=10, Font=FONT.bold, TextColor3=THEME.sub,
            Size=UDim2.new(1,0,0,23), LayoutOrder=section[2],
            Position=UDim2.new(), TextXAlignment=Enum.TextXAlignment.Left}, nav, section[1])
        pad(groupHeader, 5, 0, 0, 0)
        local divider = new("Frame", {BackgroundColor3=THEME.line, BackgroundTransparency=.45, BorderSizePixel=0,
            Position=UDim2.new(.68,0,.5,0), Size=UDim2.new(.32,-5,0,1)}, groupHeader)
        skin(divider, "line")
    end
    local btn = new("TextButton", {
        Text = "", Font = FONT.reg, TextSize = 13, TextColor3 = THEME.sub,
        TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = THEME.btn, BackgroundTransparency = 1, AutoButtonColor = false,
        LayoutOrder = order[name] or (50 + tabCount),
    }, nav)
    -- Ícones desenhados com formas simples: não dependem de caracteres de fonte.
    local icon = new("Frame", {BackgroundTransparency = 1, Position = UDim2.new(0, 13, 0.5, -11), Size = UDim2.fromOffset(22, 22)}, btn)
    local iconParts = {}
    local function segment(x1, y1, x2, y2)
        local dx, dy = x2-x1, y2-y1
        local line = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((x1+x2)/2, (y1+y2)/2),
            Size = UDim2.fromOffset(math.sqrt(dx*dx+dy*dy), 1.7), Rotation = math.deg(math.atan2(dy, dx)),
            BackgroundColor3 = THEME.sub, BorderSizePixel = 0}, icon)
        round(line, 1); table.insert(iconParts, line)
    end
    local function path(points)
        for i = 1, #points - 1 do segment(points[i][1], points[i][2], points[i+1][1], points[i+1][2]) end
    end
    local function ring(x, y, w, h)
        local frame = new("Frame", {Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(w,h), BackgroundTransparency=1}, icon)
        round(frame, math.min(w,h)/2)
        local stroke = outline(frame, THEME.sub, 1.7); table.insert(iconParts, stroke)
    end
    if name == "Skin" then
        path({{3,6},{7,3},{9,4},{13,4},{15,3},{19,6},{17,10},{15,9},{15,19},{7,19},{7,9},{5,10},{3,6}})
        path({{9,4},{10,6},{12,6},{13,4}})
    elseif name == "Main" then
        path({{2,10},{11,3},{20,10}}); path({{5,9},{5,19},{17,19},{17,9}}); path({{9,19},{9,13},{13,13},{13,19}})
    elseif name == "Character" then
        ring(8,2,6,6); path({{4,19},{4,17},{6,13},{9,12},{13,12},{16,13},{18,17},{18,19},{4,19}})
    elseif name == "Visuals" then
        path({{3,16},{5,12},{15,3},{19,5},{10,14},{6,16},{3,16}}); path({{13,5},{17,9}}); path({{3,16},{2,20},{6,19},{7,16}})
    elseif name == "Ball" then
        ring(2,2,18,18); path({{4,8},{11,11},{17,4}}); path({{11,11},{10,19}}); path({{11,11},{19,14}})
    elseif name == "Misc" then
        for _, xy in ipairs({{3,3},{12,3},{3,12},{12,12}}) do
            path({{xy[1],xy[2]},{xy[1]+6,xy[2]},{xy[1]+6,xy[2]+6},{xy[1],xy[2]+6},{xy[1],xy[2]}})
        end
    elseif name == "Protect" then
        path({{11,2},{19,5},{18,13},{15,17},{11,20},{7,17},{4,13},{3,5},{11,2}}); path({{7,11},{10,14},{15,8}})
    elseif name == "Keybinds" then
        path({{2,5},{20,5},{20,17},{2,17},{2,5}})
        for x=5,17,4 do segment(x,8,x+1,8); segment(x,11,x+1,11) end; segment(7,14,15,14)
    elseif name == "Config" then
        ring(7,7,8,8); ring(3,3,16,16)
        for _, l in ipairs({{11,1,11,4},{11,18,11,21},{1,11,4,11},{18,11,21,11},{4,4,6,6},{16,16,18,18},{16,6,18,4},{4,18,6,16}}) do segment(l[1],l[2],l[3],l[4]) end
    else
        path({{11,2},{13,8},{20,8},{15,12},{17,19},{11,15},{5,19},{7,12},{2,8},{9,8},{11,2}})
    end
    local caption = tlabel({Font = FONT.bold, TextSize = 15, TextColor3 = THEME.text,
        Position = UDim2.fromOffset(48, 0), Size = UDim2.new(1, -56, 1, 0)}, btn, name)
    round(btn, 8)
    surface(btn, "btn")
    local tabBorder = lineStroke(btn)
    tabBorder.Transparency = 1
    btn.MouseEnter:Connect(function()
        if currentTab ~= name then tween(btn, {BackgroundTransparency=0.45}, 0.12) end
    end)
    btn.MouseLeave:Connect(function()
        if currentTab ~= name then tween(btn, {BackgroundTransparency=1}, 0.12) end
    end)
    local activeGlow = new("Frame", {Name = "SelectedGlow", BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0), ZIndex = btn.ZIndex, Visible = false}, btn)
    round(activeGlow, 8)
    local glowStroke = outline(activeGlow, THEME.accent, 5)
    glowStroke.Transparency = 0.7
    local activeGradient = new("UIGradient", {Rotation = 90, Enabled = false,
        Color = ColorSequence.new(rgb(210, 210, 216), rgb(130, 130, 136))}, btn)
    local bar = new("Frame", {
        Size = UDim2.new(0, 3, 0, 16), Position = UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = color or THEME.accent, BorderSizePixel = 0, Visible = false,
    }, btn)
    round(bar, 2)
    btn.Activated:Connect(function()
        if searching then searchBox.Text = "" end
        UI.select(name)
    end)

    tabs[name] = { page = page, btn = btn, bar = bar, border = tabBorder, caption = caption, iconParts = iconParts, glow = activeGlow, activeGradient = activeGradient }
    setmetatable(tabData, Tab)
    tabData:reflow()
    return tabData
end

function Tab:group(title)
    self.gcount += 1
    local base = self.idx * 100000 + self.gcount * 1000

    -- cada grupo vira um quadro próprio com borda: "| Título" no topo e as opções dentro
    local box = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = THEME.card, BorderSizePixel = 0, LayoutOrder = base,
    }, self.columns[1])
    box:SetAttribute("GroupTitle", title)
    self.groups[#self.groups + 1] = box
    self.needsReflow = true
    self:reflow()
    round(box, 8)
    cornerStyle(box, 8, 10)
    lineStroke(box)
    skin(box, "card")
    pad(box, 12, 10, 12, 12)
    new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, box)

    local head = new("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = 0 }, box)
    local bar = new("Frame", {
        Size = UDim2.new(0, 3, 0, 14), Position = UDim2.new(0, 0, 0.5, -7),
        BackgroundColor3 = THEME.accent, BorderSizePixel = 0,
    }, head)
    round(bar, 2)
    track(bar)
    onStyle(function() bar.BackgroundColor3 = custom.accent or THEME.accent end)
    tlabel({
        Font = FONT.bold, TextSize = 16, TextColor3 = THEME.text,
        Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -10, 1, 0),
    }, head, title)

    return setmetatable({ card = box, n = 1, base = base }, G)
end

local function both(s)
    return string.lower(tostring(s or "") .. " " .. tostring(UI.EN[s] or ""))
end

function G:_row(height, title, desc)
    self.n += 1
    -- linha simples dentro do quadro do grupo: sem borda/gradiente próprios (evita caixa-dentro-de-caixa)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = THEME.field, BorderSizePixel = 0,
        ClipsDescendants = true, LayoutOrder = self.base + self.n,
    }, self.card)
    round(row, 8)
    skin(row, "field")
    pad(row, 10, 5, 10, 5)
    row.MouseEnter:Connect(function()
        if animLevel >= 1 and not row:GetAttribute('ConfirmPending') then tween(row, { BackgroundColor3 = THEME.field:Lerp(rgb(255, 255, 255), 0.08) }, 0.12) end
    end)
    row.MouseLeave:Connect(function()
        if animLevel >= 1 and not row:GetAttribute('ConfirmPending') then tween(row, { BackgroundColor3 = row:GetAttribute("SuccessTone") and Color3.fromRGB(27, 63, 43) or THEME.field }, 0.12) end
    end)
    table.insert(rowsReg, { row = row, page = self.card, title=title, group=self.card:GetAttribute('GroupTitle'), text = both(title) .. " " .. both(desc) })
    return row
end

local function register(o, get, set, group)
    if o.NoConfig then return end
    local id = o.Id or (group and o.Title and ("option:" .. tostring(group.base) .. ":" .. o.Title))
    if id then UI.controls[id] = { get = get, set = set } end
end

UI.descriptionRows = {}
UI.descriptionsVisible = true
function UI.setDescriptionsVisible(value)
    UI.descriptionsVisible = value == true
    for _, item in ipairs(UI.descriptionRows) do
        if item.row.Parent then
            item.description.Visible = UI.descriptionsVisible
            item.row.Size = UDim2.new(item.width.Scale, item.width.Offset, 0, UI.descriptionsVisible and item.height or math.max(item.height - (item.compactBy or 16), 38))
            if item.reposition then item.reposition(UI.descriptionsVisible) end
        end
    end
end

local function rowText(row, title, desc, rightPad)
    local t, d
    if desc then
        t = tlabel({
            Font = FONT.bold, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 0, 0, 1), Size = UDim2.new(1, -rightPad, 0, 16),
        }, row, title)
        d = tlabel({
            TextSize = 12, TextColor3 = THEME.sub, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 0, 0, 17), Size = UDim2.new(1, -rightPad, 0, 24),
        }, row, desc)
        table.insert(UI.descriptionRows, {row=row, description=d, height=row.Size.Y.Offset, width=row.Size.X})
        if not UI.descriptionsVisible then d.Visible=false; row.Size=UDim2.new(row.Size.X.Scale, row.Size.X.Offset, 0, math.max(row.Size.Y.Offset-16, 38)) end
    else
        t = tlabel({
            TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, -rightPad, 1, 0),
        }, row, title)
    end
    return t, d
end

local function clickArea(row)
    return new("TextButton", {
        Text = "", Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
    }, row)
end

function G:note(text, height, warning)
    self.n += 1
    local l = label({
        Font = warning and Enum.Font.BuilderSansBold or FONT.reg,
        TextSize = warning and 13 or 11, TextColor3 = warning and Color3.fromRGB(255, 105, 105) or THEME.sub, TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, 0, 0, height or 30),
        LayoutOrder = self.base + self.n,
    }, self.card)
    if warning then l.AutomaticSize = Enum.AutomaticSize.Y;l.Size = UDim2.new(1, 0, 0, 0) end
    local obj = {}
    reg(l, text)
    function obj:SetText(t)
        l.Text = t
        for _, e in ipairs(langLabels) do
            if e.inst == l then e.key = t end
        end
    end
    return obj
end

function G:notice(date, version, text)
    self.n += 1
    local red = Color3.fromRGB(255, 84, 84)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.card,
        BorderSizePixel = 0, LayoutOrder = self.base + self.n,
    }, self.card)
    round(row, 8)
    cornerStyle(row, 8, 10)
    outline(row, red, 1)
    skin(row, "card")
    gradient(row, rgb(255, 255, 255), "card", 90)
    pad(row, 12, 8, 12, 8)
    new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, row)
    label({
        Text = "Daishyn Zoom  •  " .. date .. "  •  v" .. version, Font = FONT.bold, TextSize = 12, TextColor3 = red,
        Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1,
    }, row)
    label({
        Text = text, TextSize = 12, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
        AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2,
    }, row)
    table.insert(rowsReg, { row = row, page = self.card, text = string.lower(text .. " " .. date) })
end

function G:text(text)
    self.n += 1
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.card,
        BorderSizePixel = 0, LayoutOrder = self.base + self.n,
    }, self.card)
    round(row, 8)
    cornerStyle(row, 8, 10)
    lineStroke(row)
    skin(row, "card")
    gradient(row, rgb(255, 255, 255), "card", 90)
    pad(row, 12, 8, 12, 8)
    local l = label({
        Text = text, TextSize = 12, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
        AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
    }, row)
    table.insert(rowsReg, { row = row, page = self.card, text = string.lower(text) })
    return l
end

function G:toggle(o)
    local row = self:_row(o.Desc and 54 or 38, o.Title, o.Desc)
    local bindId = o.Id or (o.Title and ("toggle:" .. tostring(self.base) .. ":" .. o.Title))
    local hasHotkey = bindId ~= nil and o.Hotkey == true
    local baseRight = 42 + (hasHotkey and 26 or 0)
    local tlab, dlab = rowText(row, o.Title, o.Desc, baseRight)
    local click = clickArea(row)

    local track_ = new("Frame", {
        Size = UDim2.new(0, 34, 0, 18), Position = UDim2.new(1, -34, 0.5, -9),
        BackgroundColor3 = THEME.off, BorderSizePixel = 0,
    }, row)
    round(track_, 9)
    track(track_)
    local knob = new("Frame", {
        Size = UDim2.new(0, 12, 0, 12), Position = UDim2.new(0, 3, 0.5, -6),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, track_)
    round(knob, 6)

    local state = o.Value and true or false
    local function paint(animate)
        local g1 = { BackgroundColor3 = state and THEME.accent or THEME.off }
        local g2 = { Position = state and UDim2.new(0, 19, 0.5, -6) or UDim2.new(0, 3, 0.5, -6) }
        if animate then
            tween(track_, g1)
            tween(knob, g2)
        else
            for k, v in pairs(g1) do track_[k] = v end
            for k, v in pairs(g2) do knob[k] = v end
        end
    end
    paint(false)

    local obj = {}
    function obj:Set(v, silent)
        state = v and true or false
        paint(true)
        if not silent and o.Callback then UI.call(o.Callback, state) end
    end
    function obj:Get() return state end
    table.insert(statusToggles, {title = o.Title or o.Id or "Opção", get = function() return state end})
    if o.Id then bindTitles[o.Id] = o.Title or o.Id end
    click.Activated:Connect(function() obj:Set(not state) end)
    STATE.onBeforeCleanup(function()
        if state then
            state = false
            if o.Callback and not o.KeepOnUnload then o.Callback(false) end
        end
    end)

    if hasHotkey then
        bindTitles[bindId] = o.Title or bindId
        makeHotkey(row, bindId, o.Key, function()
            obj:Set(not state)
            UI.notify(o.Title or o.Id, state and "Ativado" or "Desativado", state)
        end, 40, false, function(shown)
            local p = baseRight + (shown and 58 or 0)
            tlab.Size = UDim2.new(1, -p, tlab.Size.Y.Scale, tlab.Size.Y.Offset)
            if dlab then dlab.Size = UDim2.new(1, -p, 0, 24) end
        end)
    end
    register(o, function() return state end, function(v) obj:Set(v) end, self)
    return obj
end

function G:button(o)
    local row = self:_row(o.Desc and 54 or 38, o.Title, o.Desc)
    if o.Tone == "success" then row:SetAttribute("SuccessTone", true);row.BackgroundColor3 = Color3.fromRGB(27, 63, 43) end
    local tlab, dlab = rowText(row, o.Title, o.Desc, 56)
    if o.Emphasize then tlab.TextSize=17;tlab.Font=FONT.bold;tlab.Size=UDim2.new(1,-56,0,19) end
    label({
        Text = ">", TextSize = 16, TextColor3 = THEME.accent, TextXAlignment = Enum.TextXAlignment.Center,
        Position = UDim2.new(1, -18, 0, 0), Size = UDim2.new(0, 18, 1, 0),
    }, row)
    local click = clickArea(row)
    local function activate()
        if o.Confirm then
            UI.confirm(o.Title or "Confirmar", o.ConfirmMessage or o.Desc or "Deseja executar?", function()
                if o.Callback then o.Callback() end
            end, o.Destructive)
            return
        end
        tween(row, { BackgroundColor3 = THEME.btn }, 0.08)
        task.delay(0.14, function()
            if row.Parent then tween(row, { BackgroundColor3 = row:GetAttribute("SuccessTone") and Color3.fromRGB(27,63,43) or THEME.field }, 0.14) end
        end)
        if o.Callback then if o.PassRow then UI.call(o.Callback,row) else UI.call(o.Callback) end end
    end
    click.Activated:Connect(activate)
    if o.Callback and o.Title and o.Hotkey == true then
        local id = "action:" .. tostring(self.base) .. ":" .. o.Title
        bindTitles[id] = o.Title
        makeHotkey(row, id, o.Key, function() activate(); UI.notify(o.Title, "Acionado") end, 22, false, function(shown)
            local padding = 56 + (shown and 58 or 0)
            tlab.Size = UDim2.new(1, -padding, tlab.Size.Y.Scale, tlab.Size.Y.Offset)
            if dlab then dlab.Size = UDim2.new(1, -padding, 0, 24) end
        end)
    end
    return {Row=row}
end

function G:keybind(o)
    if o.Id then bindTitles[o.Id] = o.Title or o.Id end
    local row = self:_row(o.Desc and 54 or 38, o.Title, o.Desc)
    rowText(row, o.Title, o.Desc, 66)
    makeHotkey(row, o.Id, o.Key, function()
        if o.Callback then o.Callback() end
    end, 0, true, nil)
end

function G:input(o)
    local row = self:_row(o.Desc and 54 or 38, o.Title, o.Desc)
    rowText(row, o.Title, o.Desc, 160)
    local box = new("TextBox", {
        Text = tostring(o.Value or ""), PlaceholderText = o.Placeholder or "", PlaceholderColor3 = THEME.sub,
        TextColor3 = THEME.text, Font = FONT.reg, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
        Size = UDim2.new(0, 150, 0, 26), Position = UDim2.new(1, -150, 0.5, -13),
        BackgroundColor3 = THEME.field,
    }, row)
    round(box, 6)
    skin(box, "field")
    lineStroke(box)
    pad(box, 10, 0, 10, 0)
    if o.Placeholder then
        box.PlaceholderText = tr(o.Placeholder)
        table.insert(langHooks, function() if box.Parent then box.PlaceholderText = tr(o.Placeholder) end end)
    end
    box.FocusLost:Connect(function()
        if o.Callback then UI.call(o.Callback, box.Text) end
    end)
    local obj = {}
    function obj:Get() return box.Text end
    function obj:Set(v) box.Text = tostring(v or "") end
    register(o, function() return box.Text end, function(v)
        box.Text = tostring(v or "")
        if o.Callback then UI.call(o.Callback, box.Text) end
    end, self)
    return obj
end

function G:slider(o)
    local innerH = o.Desc and 58 or 44
    local showLimits = o.Id == "hb_size"
    local row = self:_row(innerH + 10 + (showLimits and 16 or 0), o.Title, o.Desc)
    tlabel({
        TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -62, 0, 18),
    }, row, o.Title)
    local sliderDescription
    if o.Desc then
        sliderDescription = tlabel({
            TextSize = 10, TextColor3 = THEME.sub, TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.new(0, 0, 0, 18), Size = UDim2.new(1, 0, 0, 14),
        }, row, o.Desc)
    end

    local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
    local typeStep = o.TypeStep or step
    local decimals = (step < 1 or typeStep < 1) and 2 or 0
    local value = min

    local valueBox = new("TextBox", {
        Text = "", Font = FONT.reg, TextSize = 11, TextColor3 = THEME.accent,
        Size = UDim2.new(0, 54, 0, 18), Position = UDim2.new(1, -54, 0, 0),
        BackgroundColor3 = THEME.field, ClearTextOnFocus = false,
    }, row)
    round(valueBox, 4)
    skin(valueBox, "field")
    lineStroke(valueBox)

    local track_ = new("Frame", {
        Position = UDim2.new(0, 0, 0, innerH - 10), Size = UDim2.new(1, 0, 0, 6),
        BackgroundColor3 = THEME.off, BorderSizePixel = 0,
    }, row)
    round(track_, 3)
    track(track_)
    local lowerLimit, upperLimit
    if showLimits then
        lowerLimit = label({Text=tostring(o.Min or 0), TextSize=10, TextColor3=THEME.sub,
            Position=UDim2.new(0,0,0,innerH), Size=UDim2.fromOffset(40,14)}, row)
        upperLimit = label({Text=tostring(o.Max or 100), TextSize=10, TextColor3=THEME.sub, TextXAlignment=Enum.TextXAlignment.Right,
            Position=UDim2.new(1,-40,0,innerH), Size=UDim2.fromOffset(40,14)}, row)
    end
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = THEME.accent, BorderSizePixel = 0,
    }, track_)
    round(fill, 3)
    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 12, 0, 12), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
    }, fill)
    round(knob, 6)

    local function fmt(v)
        if o.Format then return o.Format(v) end
        if decimals > 0 then
            local s = string.format("%." .. decimals .. "f", v)
            s = s:gsub("0+$", ""):gsub("%.$", "")
            return s
        end
        return tostring(v)
    end
    local function setValue(v, fire, stepOverride)
        local st = stepOverride or step
        v = math.clamp(math.floor(v / st + 0.5) * st, min, max)
        v = tonumber(string.format("%.4f", v))
        value = v
        fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
        valueBox.Text = fmt(v)
        if fire and o.Callback then UI.call(o.Callback, v) end
    end
    setValue(o.Value or min, false)

    valueBox.FocusLost:Connect(function()
        local n = tonumber((valueBox.Text:gsub(",", ".")))
        if n then
            setValue(n, true, typeStep)
        else
            valueBox.Text = fmt(value)
        end
    end)

    local hit = new("TextButton", {
        Text = "", Position = UDim2.new(0, 0, 0, innerH - 26), Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
    }, row)
    if sliderDescription then
        local item = {row=row, description=sliderDescription, height=row.Size.Y.Offset, width=row.Size.X, compactBy=14}
        item.reposition = function(visible)
            local shift = visible and 0 or 14
            track_.Position = UDim2.new(0,0,0,innerH-10-shift)
            hit.Position = UDim2.new(0,0,0,innerH-26-shift)
            if lowerLimit then lowerLimit.Position=UDim2.new(0,0,0,innerH-shift) end
            if upperLimit then upperLimit.Position=UDim2.new(1,-40,0,innerH-shift) end
        end
        UI.descriptionRows[#UI.descriptionRows+1]=item
        if not UI.descriptionsVisible then
            sliderDescription.Visible=false; row.Size=UDim2.new(row.Size.X.Scale,row.Size.X.Offset,0,item.height-14); item.reposition(false)
        end
    end
    local dragging = false
    local function scroller()
        local p = row.Parent
        while p and not p:IsA("ScrollingFrame") do p = p.Parent end
        return p
    end
    local function fromInput(pos)
        local a = math.clamp((pos.X - track_.AbsolutePosition.X) / math.max(track_.AbsoluteSize.X, 1), 0, 1)
        setValue(min + a * (max - min), true)
    end
    hit.InputBegan:Connect(function(input)
        if isPress(input) then
            dragging = true
            local sp = scroller()
            if sp then sp.ScrollingEnabled = false end
            fromInput(input.Position)
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if sp then sp.ScrollingEnabled = true end
                end
            end)
        end
    end)
    STATE.connect(UIS.InputChanged, function(input)
        if dragging and isMove(input) then fromInput(input.Position) end
    end)

    local obj = {Row=row}
    function obj:Set(v) setValue(v, true) end
    register(o, function() return value end, function(v) setValue(tonumber(v) or min, true, typeStep) end, self)
    return obj
end

function G:dropdown(o)
    local options = o.Options or {}
    local value = o.Value
    local fav = {}
    local HEAD = o.Desc and 44 or 28

    local row = self:_row(HEAD, o.Title, o.Desc)
    rowText(row, o.Title, o.Desc, 160)

    local head = new("TextButton", {
        Text = "", Size = UDim2.new(0, 150, 0, 26), Position = UDim2.new(1, -150, 0, (HEAD - 26) / 2),
        BackgroundColor3 = THEME.field, AutoButtonColor = false,
    }, row)
    round(head, 6)
    skin(head, "field")
    lineStroke(head)
    local cur = label({
        Text = tr(tostring(value or "-")), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -30, 1, 0),
    }, head)
    local arrow = label({
        Text = "v", TextSize = 11, TextColor3 = THEME.accent, TextXAlignment = Enum.TextXAlignment.Center,
        Position = UDim2.new(1, -22, 0, 0), Size = UDim2.new(0, 16, 1, 0),
    }, head)

    -- painel do dropdown: fica numa camada única acima de toda a GUI, nunca dentro de outro card
    local panel = new("Frame", {
        Size = UDim2.new(0, 220, 0, 202), BackgroundColor3 = THEME.card, BorderSizePixel = 0,
        Visible = false, ZIndex = 50,
    }, overlayLayer)
    round(panel, 8)
    lineStroke(panel)
    skin(panel, "card")

    local search = new("TextBox", {
        Text = "", PlaceholderColor3 = THEME.sub, TextColor3 = THEME.text,
        Font = FONT.reg, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false, Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(1, -16, 0, 26),
        BackgroundColor3 = THEME.field, ZIndex = 51,
    }, panel)
    search.PlaceholderText = tr("Pesquisar...")
    round(search, 6)
    skin(search, "field")
    lineStroke(search)
    pad(search, 10, 0, 10, 0)

    local list = new("ScrollingFrame", {
        Position = UDim2.new(0, 8, 0, 42), Size = UDim2.new(1, -16, 1, -50),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
        ScrollBarImageColor3 = THEME.accent, CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 51,
    }, panel)
    new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, list)

    local items = {}
    local obj = {}
    local dirty = true
    local rebuild

    local function paintOptions()
        for name, it in pairs(items) do
            local sel = (name == value)
            it.name.TextColor3 = sel and THEME.accent or THEME.text
            it.frame.BackgroundColor3 = sel and THEME.btn or THEME.field
            if it.star then
                it.star.Text = fav[name] and "★" or "☆"
                it.star.TextColor3 = fav[name] and Color3.fromRGB(255, 205, 80) or THEME.sub
            end
        end
    end
    local function reorder()
        for i, name in ipairs(options) do
            local it = items[name]
            if it then it.frame.LayoutOrder = (fav[name] and 0 or 100000) + i end
        end
    end
    local function filter()
        local q = string.lower(search.Text)
        for _, name in ipairs(options) do
            local it = items[name]
            if it then
                local hay = string.lower(name .. " " .. tr(name))
                it.frame.Visible = (q == "") or (string.find(hay, q, 1, true) ~= nil)
            end
        end
    end

    local open = false
    local function place()
        local pos = head.AbsolutePosition
        local size = head.AbsoluteSize
        local screen = overlayLayer.AbsoluteSize
        local x = math.clamp(pos.X, 4, math.max(screen.X - panel.Size.X.Offset - 4, 4))
        local below = pos.Y + size.Y + 4
        local fitsBelow = (below + panel.Size.Y.Offset) <= screen.Y - 4
        local y = fitsBelow and below or math.max(pos.Y - panel.Size.Y.Offset - 4, 4)
        panel.Position = UDim2.fromOffset(x, y)
    end
    local function setOpen(v)
        if v == open then return end
        open = v
        arrow.Text = v and "^" or "v"
        overlayNotifyOpen(v)
        if v then
            local ok, err = pcall(function()
                for _, p in ipairs(openDropdowns) do if p ~= setOpen then p(false) end end
                if o.Refresh then
                    local refreshed, values = pcall(o.Refresh)
                    if refreshed and type(values) == "table" then obj:SetOptions(values) end
                end
                if dirty then rebuild() end
                dropdownPlacers[place] = true
                place()
                panel.Visible = true
                search.Text = ""
                filter()
            end)
            if not ok then
                warn("[Daishyn] Falha ao abrir menu: " .. tostring(err))
                setOpen(false)
                return
            end
        else
            dropdownPlacers[place] = nil
            search:ReleaseFocus()
            panel.Visible = false
        end
    end
    table.insert(openDropdowns, setOpen)

    local function pick(name, fire)
        value = name
        cur.Text = tr(tostring(name))
        paintOptions()
        if fire and o.Callback then UI.call(o.Callback, name) end
    end
    rebuild = function()
        dirty = false
        for _, it in pairs(items) do it.frame:Destroy() end
        items = {}
        for i, name in ipairs(options) do
            local frame = new("Frame", {
                Size = UDim2.new(1, -6, 0, 26), BackgroundColor3 = THEME.field, BorderSizePixel = 0,
                LayoutOrder = i, ZIndex = 51,
            }, list)
            round(frame, 5)
            local nameBtn = new("TextButton", {
                Text = tr(name), Font = FONT.reg, TextSize = 12, TextColor3 = THEME.text,
                TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                Size = UDim2.new(1, o.Favorites and -26 or 0, 1, 0), BackgroundTransparency = 1,
                AutoButtonColor = false, ZIndex = 52,
            }, frame)
            pad(nameBtn, 8, 0, 4, 0)
            nameBtn.Activated:Connect(function()
                pick(name, true)
                setOpen(false)
            end)
            local star
            if o.Favorites then
                star = new("TextButton", {
                    Text = "☆", Font = FONT.bold, TextSize = 15, TextColor3 = THEME.sub,
                    Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(1, -24, 0, 0),
                    BackgroundTransparency = 1, AutoButtonColor = false, ZIndex = 52,
                }, frame)
                star.Activated:Connect(function()
                    fav[name] = (not fav[name]) or nil
                    paintOptions()
                    reorder()
                    if o.Id and UI.favStore then UI.favStore.set(o.Id, obj:GetFavorites()) end
                end)
            end
            items[name] = { frame = frame, name = nameBtn, star = star }
        end
        paintOptions()
        reorder()
        filter()
    end

    head.Activated:Connect(function() setOpen(not open) end)
    search:GetPropertyChangedSignal("Text"):Connect(filter)
    onStyle(function() paintOptions() end)

    table.insert(langHooks, function()
        cur.Text = tr(tostring(value or "-"))
        search.PlaceholderText = tr("Pesquisar...")
        for name, it in pairs(items) do it.name.Text = tr(name) end
    end)

    function obj:Set(v)
        value = v
        cur.Text = tr(tostring(v))
        paintOptions()
    end
    function obj:Get() return value end
    function obj:SetOptions(list2)
        if type(list2) ~= "table" then return end
        local same = #options == #list2
        if same then for i, name in ipairs(list2) do if options[i] ~= name then same = false; break end end end
        if same then return end
        options = table.clone(list2)
        dirty = true
        if open then rebuild() end
    end
    function obj:GetFavorites()
        local out = {}
        for name in pairs(fav) do table.insert(out, name) end
        table.sort(out)
        return out
    end
    function obj:SetFavorites(list2)
        fav = {}
        if type(list2) ~= "table" then list2 = {} end
        for _, n in ipairs(list2) do fav[n] = true end
        paintOptions()
        reorder()
    end
    register(o, function() return value end, function(v)
        if v ~= nil then pick(v, true) end
    end, self)
    if o.Id and o.Favorites then
        UI.controls[o.Id .. "#fav"] = {
            get = function() return obj:GetFavorites() end,
            set = function(v) obj:SetFavorites(v) end,
        }
        if UI.favStore then obj:SetFavorites(UI.favStore.get(o.Id)) end
    end
    return obj
end

function G:weights(o)
    local entries = {}
    local function r1(x) return math.floor(x * 10 + 0.5) / 10 end

    self.n += 1
    local listFrame = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.card,
        BorderSizePixel = 0, LayoutOrder = self.base + self.n,
    }, self.card)
    round(listFrame, 8)
    cornerStyle(listFrame, 8, 10)
    lineStroke(listFrame)
    skin(listFrame, "card")
    new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, listFrame)
    pad(listFrame, 12, 8, 12, 8)

    local totalLabel = label({
        TextSize = 11, TextColor3 = THEME.sub, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 100000,
    }, listFrame)
    local emptyNote = label({
        TextSize = 11, TextColor3 = THEME.sub, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1,
    }, listFrame)
    reg(emptyNote, "Lista vazia: sorteia entre todos.")

    local obj = {}
    local frames = {}

    local function changed()
        if o.Callback then
            local copy = {}
            for _, e in ipairs(entries) do table.insert(copy, { name = e.name, pct = e.pct }) end
            UI.call(o.Callback, copy)
        end
    end
    local function equalize()
        local n = #entries
        if n == 0 then return end
        local base = math.floor(1000 / n) / 10
        for _, e in ipairs(entries) do e.pct = base end
        entries[n].pct = r1(entries[n].pct + (100 - base * n))
    end
    local function normalize()
        local sum = 0
        for _, e in ipairs(entries) do sum += e.pct end
        if #entries == 0 then return end
        if sum <= 0 then equalize() return end
        local acc = 0
        for i, e in ipairs(entries) do
            if i < #entries then
                e.pct = r1(e.pct * 100 / sum)
                acc += e.pct
            else
                e.pct = r1(100 - acc)
            end
        end
    end
    local function openPalette(name, getColor, setColor)
        if UI.closeWeightPalette then UI.closeWeightPalette() end
        UI.paletteEffectName = name
        for _, close in ipairs(openDropdowns) do close(false) end
        local current = (getColor and getColor()) or (o.GetColor and o.GetColor(name)) or Color3.fromRGB(180, 100, 255)
        local hue, saturation, brightness = current:ToHSV()
        local conns = {}
        local backdrop = new("TextButton", {Name="PaletteBackdrop",Text="",AutoButtonColor=false,
            BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.38,
            Position=UDim2.fromOffset(v2Shell.root.AbsolutePosition.X,v2Shell.root.AbsolutePosition.Y),
            Size=UDim2.fromOffset(v2Shell.root.AbsoluteSize.X,v2Shell.root.AbsoluteSize.Y),ZIndex=100},overlayLayer)
        local available=v2Shell.root.AbsoluteSize
        local wheelSize=math.max(90,math.min(180,available.X-80,available.Y-185))
        local modalHeight=wheelSize+180
        local modal=new("Frame",{Name="EffectColorDialog",AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromScale(.5,.5),Size=UDim2.new(1,-20,0,modalHeight),
            BackgroundColor3=THEME.card,BorderSizePixel=0,ZIndex=101},backdrop)
        new("UISizeConstraint",{MaxSize=Vector2.new(350,430)},modal);round(modal,10);outline(modal,THEME.line,1)
        label({Text=tr("PALETA DE CORES"),Font=FONT.bold,TextSize=15,
            Position=UDim2.fromOffset(16,10),Size=UDim2.new(1,-54,0,20),ZIndex=102},modal)
        label({Text=name,TextSize=11,TextColor3=THEME.sub,TextTruncate=Enum.TextTruncate.AtEnd,
            Position=UDim2.fromOffset(16,30),Size=UDim2.new(1,-54,0,18),ZIndex=102},modal)
        local closeBtn=new("TextButton",{Text="×",Font=FONT.bold,TextSize=20,TextColor3=THEME.text,
            BackgroundColor3=THEME.btn,AutoButtonColor=false,Position=UDim2.new(1,-38,0,10),Size=UDim2.fromOffset(27,27),ZIndex=102},modal);round(closeBtn,6)
        local wheel=new("ImageButton",{Name="ColorWheel",BackgroundTransparency=1,AutoButtonColor=false,
            Image="rbxassetid://117857197662540",ScaleType=Enum.ScaleType.Fit,AnchorPoint=Vector2.new(.5,0),
            Position=UDim2.new(.5,0,0,50),Size=UDim2.fromOffset(wheelSize,wheelSize),ZIndex=102},modal)
        local marker=new("Frame",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(12,12),
            BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=104},wheel);round(marker,6);outline(marker,Color3.new(0,0,0),2)
        local y=wheelSize+58
        local preview=new("Frame",{Position=UDim2.fromOffset(16,y),Size=UDim2.fromOffset(25,25),BackgroundColor3=current,BorderSizePixel=0,ZIndex=102},modal);round(preview,12)
        local function colorName(c)
            local h,s,v=c:ToHSV();if v<.12 then return "Preto" end
            if s<.10 then return v>.9 and "Branco" or "Cinza" end
            local names={"Vermelho","Laranja","Amarelo","Verde","Ciano","Azul","Roxo","Rosa","Vermelho"}
            return names[math.clamp(math.floor(h*8+.5)+1,1,9)]
        end
        local colorLabel=label({Text="",TextSize=13,TextColor3=THEME.text,Position=UDim2.fromOffset(50,y),Size=UDim2.new(1,-66,0,25),ZIndex=102},modal)
        local brightnessLabel=label({Text="Brilho",TextSize=12,TextColor3=THEME.sub,Position=UDim2.fromOffset(16,y+30),Size=UDim2.new(1,-32,0,18),ZIndex=102},modal)
        local bar=new("TextButton",{Text="",AutoButtonColor=false,Position=UDim2.fromOffset(16,y+53),Size=UDim2.new(1,-32,0,16),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=102},modal);round(bar,8)
        local barGradient=new("UIGradient",{},bar)
        local thumb=new("Frame",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(9,22),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=104},bar);round(thumb,4);outline(thumb,Color3.new(0,0,0),1)
        local function redraw()
            local angle=(.5-hue)*2*math.pi
            marker.Position=UDim2.fromScale(.5+math.cos(angle)*saturation*.5,.5+math.sin(angle)*saturation*.5)
            local color=Color3.fromHSV(hue,saturation,brightness);preview.BackgroundColor3=color;colorLabel.Text=colorName(color)
            barGradient.Color=ColorSequence.new(Color3.new(0,0,0),Color3.fromHSV(hue,saturation,1));thumb.Position=UDim2.fromScale(brightness,.5)
            brightnessLabel.Text="Brilho: "..tostring(math.floor(brightness*100+.5)).."%"
        end
        local activeDrag
        local function wheelMove(input)
            local size=wheel.AbsoluteSize;local center=wheel.AbsolutePosition+size/2;local radius=math.max(1,math.min(size.X,size.Y)/2)
            local dx=(input.Position.X-center.X)/radius;local dy=(input.Position.Y-center.Y)/radius
            saturation=math.clamp(math.sqrt(dx*dx+dy*dy),0,1)
            if saturation>.001 then hue=(.5-math.atan2(dy,dx)/(2*math.pi))%1 end
            redraw()
        end
        local function brightnessMove(input) brightness=math.clamp((input.Position.X-bar.AbsolutePosition.X)/math.max(1,bar.AbsoluteSize.X),0,1);redraw() end
        wheel.InputBegan:Connect(function(input) if isPress(input) then activeDrag={input=input,move=wheelMove};wheelMove(input) end end)
        bar.InputBegan:Connect(function(input) if isPress(input) then activeDrag={input=input,move=brightnessMove};brightnessMove(input) end end)
        conns[#conns+1]=UIS.InputChanged:Connect(function(input)
            if activeDrag and (input==activeDrag.input or (activeDrag.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then activeDrag.move(input) end
        end)
        conns[#conns+1]=UIS.InputEnded:Connect(function(input) if activeDrag and input==activeDrag.input then activeDrag=nil end end)
        local function action(text,x)
            local btn=new("TextButton",{Text=text,Font=FONT.reg,TextSize=12,TextColor3=THEME.text,BackgroundColor3=THEME.btn,
                AutoButtonColor=false,Position=UDim2.new(x,8,1,-38),Size=UDim2.new(1/3,-12,0,30),ZIndex=102},modal);round(btn,6);return btn
        end
        local originalBtn=action(tr("Original"),0);local cancelBtn=action("Cancelar",1/3);local applyBtn=action(tr("Aplicar"),2/3)
        local closed=false
        local function close()
            if closed then return end;closed=true;activeDrag=nil
            for _,connection in ipairs(conns) do connection:Disconnect() end
            if UI.closeWeightPalette==close then UI.closeWeightPalette=nil;UI.paletteEffectName=nil end
            backdrop:Destroy()
        end
        UI.closeWeightPalette=close
        local function placeBackdrop() if backdrop.Parent then backdrop.Position=UDim2.fromOffset(v2Shell.root.AbsolutePosition.X,v2Shell.root.AbsolutePosition.Y);backdrop.Size=UDim2.fromOffset(v2Shell.root.AbsoluteSize.X,v2Shell.root.AbsoluteSize.Y) end end
        conns[#conns+1]=v2Shell.root:GetPropertyChangedSignal("Visible"):Connect(function() if not v2Shell.root.Visible then close() end end)
        conns[#conns+1]=v2Shell.root:GetPropertyChangedSignal("AbsolutePosition"):Connect(placeBackdrop)
        conns[#conns+1]=v2Shell.root:GetPropertyChangedSignal("AbsoluteSize"):Connect(placeBackdrop)
        conns[#conns+1]=UIS.InputBegan:Connect(function(input) if input.KeyCode==Enum.KeyCode.Escape then close() end end)
        closeBtn.Activated:Connect(close);cancelBtn.Activated:Connect(close);backdrop.Activated:Connect(close)
        originalBtn.Activated:Connect(function() if setColor then UI.call(setColor,nil) else UI.call(o.OnSetColor,name,nil) end;close() end)
        applyBtn.Activated:Connect(function() local selected=Color3.fromHSV(hue,saturation,brightness);if setColor then UI.call(setColor,selected) else UI.call(o.OnSetColor,name,selected) end;close() end)
        redraw()
    end
    if o.OnSetColor then UI.openEffectPalette = openPalette; UI.openCustomPalette = openPalette end
    local function render()
        for _, f in ipairs(frames) do f:Destroy() end
        frames = {}
        emptyNote.Visible = (#entries == 0)
        local sum = 0
        for i, e in ipairs(entries) do
            sum += e.pct
            local f = new("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = 10 + i }, listFrame)
            label({
                Text = tr(e.name), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
                Size = UDim2.new(1, o.OnSetColor and -148 or -96, 0, 24),
            }, f)
            if o.OnSetColor then
                local paletteBtn = new("TextButton", {Text = "Cor", Font = FONT.bold, TextSize = 11,
                    TextColor3 = THEME.accent, BackgroundColor3 = THEME.btn, AutoButtonColor = false,
                    Position = UDim2.new(1, -144, 0, 2), Size = UDim2.fromOffset(47, 20)}, f)
                round(paletteBtn, 5)
                paletteBtn.Activated:Connect(function() openPalette(e.name) end)
            end
            local box = new("TextBox", {
                Text = tostring(e.pct), Font = FONT.reg, TextSize = 11, TextColor3 = THEME.accent,
                Size = UDim2.new(0, 46, 0, 20), Position = UDim2.new(1, -88, 0, 2),
                BackgroundColor3 = THEME.field, ClearTextOnFocus = false,
            }, f)
            round(box, 4)
            skin(box, "field")
            lineStroke(box)
            label({
                Text = "%", TextSize = 11, TextColor3 = THEME.sub,
                Position = UDim2.new(1, -40, 0, 0), Size = UDim2.new(0, 12, 0, 24),
            }, f)
            local rm = new("TextButton", {
                Text = "-", Font = FONT.bold, TextSize = 14, TextColor3 = THEME.warn,
                Size = UDim2.new(0, 22, 0, 20), Position = UDim2.new(1, -22, 0, 2),
                BackgroundColor3 = THEME.btn, AutoButtonColor = false,
            }, f)
            round(rm, 4)
            skin(rm, "btn")
            box.FocusLost:Connect(function()
                local n = tonumber((box.Text:gsub(",", ".")))
                if n then e.pct = r1(math.clamp(n, 0, 100)) end
                render()
                changed()
            end)
            rm.Activated:Connect(function()
                for k, x in ipairs(entries) do
                    if x == e then table.remove(entries, k) break end
                end
                normalize()
                render()
                changed()
            end)
            table.insert(frames, f)
        end
        local ok = math.abs(sum - 100) < 0.05 or #entries == 0
        totalLabel.Text = string.format("%s: %s%%", tr("Total"), tostring(r1(sum)))
        totalLabel.TextColor3 = ok and THEME.sub or THEME.warn
    end
    table.insert(langHooks, render)

    function obj:Add(name)
        for _, e in ipairs(entries) do
            if e.name == name then return false end
        end
        table.insert(entries, { name = name, pct = 0 })
        equalize()
        render()
        changed()
        return true
    end
    function obj:Normalize()
        normalize()
        render()
        changed()
    end
    function obj:Clear()
        entries = {}
        render()
        changed()
    end
    function obj:Get()
        local copy = {}
        for _, e in ipairs(entries) do table.insert(copy, { name = e.name, pct = e.pct }) end
        return copy
    end
    function obj:Set(list)
        entries = {}
        if type(list) ~= "table" then list = {} end
        for _, e in ipairs(list) do
            if type(e) == "table" and e.name then
                table.insert(entries, { name = tostring(e.name), pct = tonumber(e.pct) or 0 })
            end
        end
        render()
        changed()
    end

    render()
    register(o, function() return obj:Get() end, function(v) obj:Set(v) end, self)
    return obj
end

-- Prévia 3D independente para a aba de aparência.
function G:avatarPreview()
    self.n += 1
    local viewport = new("ViewportFrame", {Name = "SkinPreview", Size = UDim2.new(1, 0, 0, 220),
        BackgroundColor3 = THEME.field, BorderSizePixel = 0, Ambient = Color3.fromRGB(200, 200, 210),
        LightColor = Color3.new(1, 1, 1), LightDirection = Vector3.new(-1, -1, -1),
        Active = true, LayoutOrder = self.base + self.n}, self.card)
    round(viewport, 8)
    local previewStatus = label({Text="Selecione uma conta para visualizar o avatar.", TextWrapped=true,
        TextColor3=THEME.sub, TextSize=13, TextXAlignment=Enum.TextXAlignment.Center,
        Position=UDim2.fromOffset(12, 0), Size=UDim2.new(1,-24,1,0), ZIndex=2}, viewport)
    local world = new("WorldModel", {}, viewport)
    local camera = new("Camera", {FieldOfView = 35}, viewport)
    viewport.CurrentCamera = camera
    local model, yaw, center, distance = nil, 0, Vector3.new(), 10
    local dragging, lastX = false, 0
    local function updateCamera()
        local offset = Vector3.new(math.sin(yaw) * distance, distance * 0.12, math.cos(yaw) * distance)
        camera.CFrame = CFrame.lookAt(center + offset, center)
    end
    viewport.InputBegan:Connect(function(input)
        if isPress(input) then dragging = true; lastX = input.Position.X end
    end)
    STATE.connect(UIS.InputChanged, function(input)
        if dragging and isMove(input) and viewport.Parent then
            yaw += (input.Position.X - lastX) * 0.012; lastX = input.Position.X; updateCamera()
        end
    end)
    STATE.connect(UIS.InputEnded, function(input) if isPress(input) then dragging = false end end)
    local obj = {}
    function obj:SetStatus(message)
        previewStatus.Text = message or ""
        previewStatus.Visible = message ~= nil and message ~= ""
    end
    function obj:Show(newModel)
        if model then model:Destroy() end
        model = newModel
        if not model then self:SetStatus("Avatar indisponível."); return end
        self:SetStatus(nil)
        model.Parent = world
        local cf, size = model:GetBoundingBox()
        center = cf.Position
        distance = math.max(size.X, size.Y, size.Z, 4) * 2.2
        yaw = 0; updateCamera()
    end
    return obj
end

function UI.setHint(text) hint.Text = text end
UI.win = win

end

_G.DaishynUI = UI
_G.__DaishynUI = UI
print("[Daishyn] UI base criada")

-- ============================================================
-- 03 | Recursos e configuracao em memoria
-- ============================================================
local RS = game:GetService("ReplicatedStorage")

local function path(root, ...)
    local cur = root
    for _, n in ipairs({ ... }) do
        if not cur then return nil end
        cur = cur:FindFirstChild(n)
    end
    return cur
end

local Services    = path(RS, "Packages", "_Index", "sleitnick_knit@1.7.0", "knit", "Services")
local HitGround   = path(Services, "BallService", "RE", "HitGround")
local OnFlashCard = path(Services, "PlayerCardService", "RE", "OnFlashCard")
local Assets      = RS:FindFirstChild("Assets")

local Cfg = {
    Effect = "SupernovaScoreEffect", EffectOn = false, EffectRandom = false,
    Ball   = "ClassicBall",          BallOn   = false, BallRandom   = false,
    Jersey = "DragonTuxedoJersey",   JerseyOn = false,
    Card   = "UltimateChampionPlayerCard", CardOn = false, CardRandom = false,
    Name   = "Daishyn",                ProtectOn = false,
}

local function pick(list)
    if #list > 0 then return list[math.random(1, #list)] end
    return nil
end
local function plainFind(s, sub)
    return string.find(string.upper(s), string.upper(sub), 1, true) ~= nil
end
local function esc(s) return (s:gsub("%p", "%%%0")) end
local function escRepl(s) return (s:gsub("%%", "%%%%")) end
local function notify(title, content)
    if UI and UI.notify then pcall(UI.notify, title, UI.tr(content or "")) end
end

-- ============================================================
-- 04 | Catalogo dinamico
-- ============================================================
local Catalog = { lists = {}, last = {}, ui = {}, dirty = {}, generation = 0, connections = {} }
function Catalog.scan(kind)
    local out, seen = {}, {}
    local function add(name)
        if type(name) == "string" and name ~= "" and not seen[name] then
            seen[name] = true; out[#out+1] = name
        end
    end
    Assets = RS:FindFirstChild("Assets")
    local folder = path(Assets, kind)
    if folder then
        for _, v in ipairs(folder:GetChildren()) do
            if kind == "Ball" then
                if v:IsA("Model") or v:IsA("BasePart") then add(v.Name) end
            elseif kind == "ScoreEffect" then
                if v:IsA("ModuleScript") or ((v:IsA("Folder") or v:IsA("Model")) and v.Name:match("ScoreEffect$")) then add(v.Name) end
            elseif v:IsA("Folder") or v:IsA("Model") or v:IsA("ModuleScript") or v:IsA("GuiObject") then
                add(v.Name)
            end
        end
    end
    -- Existing content names supplement the card catalogue; folder assets take priority.
    if kind == "PlayerCard" then
        local ent = path(RS, "Content", "Item", "Entities")
        if ent then for _, v in ipairs(ent:GetChildren()) do
            if v:IsA("ModuleScript") and v.Name:match("Card") then add(v.Name) end
        end end
    elseif kind == "Jersey" then
        -- Preserve os identificadores do catalogo nativo quando forem acessiveis.
        local ent = path(RS, "Content", "Item", "Entities")
        if ent then
            pcall(function()
                local item = require(path(RS, "Content", "Item"))
                if not item or not item.Type then return end
                for _, v in ipairs(ent:GetChildren()) do
                    if v:IsA("ModuleScript") and v.Name:lower():find("jersey", 1, true) then
                        local ok, meta = pcall(require, v)
                        if ok and type(meta) == "table" and meta.Type == item.Type.Jersey then add(tostring(meta.Id or v.Name)) end
                    end
                end
            end)
        end
    elseif kind == "ScoreEffect" then
        local fx = path(Assets, "Effects")
        for _, n in ipairs({"GroundHit1", "GroundHit2", "SupernovaScoreEffect"}) do if fx and fx:FindFirstChild(n) then add(n) end end
    end
    table.sort(out, function(a,b) return a:lower() < b:lower() end)
    return out
end
function Catalog.get(kind)
    local now = os.clock()
    if Catalog.dirty[kind] or not Catalog.lists[kind] or now - (Catalog.last[kind] or 0) >= 30 then
        local scanned = Catalog.scan(kind)
        if #scanned > 0 or not Catalog.lists[kind] then Catalog.lists[kind] = scanned end
        Catalog.last[kind] = now
        Catalog.dirty[kind] = nil
    end
    return Catalog.lists[kind]
end
local function listEffects() return Catalog.get("ScoreEffect") end
local function listBalls() return Catalog.get("Ball") end
local function listCards() return Catalog.get("PlayerCard") end
local function listJerseys() return Catalog.get("Jersey") end

local effects, balls, cards, jerseys = listEffects(), listBalls(), listCards(), listJerseys()
local function firstOr(list, want) return table.find(list, want) and want or list[1] or want end
Cfg.Effect = firstOr(effects, Cfg.Effect)
Cfg.Ball   = firstOr(balls, Cfg.Ball)
Cfg.Card   = firstOr(cards, Cfg.Card)
Cfg.Jersey = firstOr(jerseys, Cfg.Jersey)
function Catalog.refresh(kind)
    local list = Catalog.get(kind)
    if kind == "ScoreEffect" then effects = list elseif kind == "Ball" then balls = list
    elseif kind == "PlayerCard" then cards = list elseif kind == "Jersey" then jerseys = list end
    return list
end
function Catalog.bind()
    for _, c in ipairs(Catalog.connections) do c:Disconnect() end
    Catalog.connections = {}
    local function watch(root, kind)
        if not root then return end
        local function changed()
            if not mine() then return end
            Catalog.dirty[kind] = true
            if Catalog.ui[kind] then
                Catalog.generation += 1
                local generation = Catalog.generation
                task.delay(0.35, function()
                    if not mine() or generation ~= Catalog.generation then return end
                    for k, controls in pairs(Catalog.ui) do
                        local list = Catalog.refresh(k)
                        for _, control in ipairs(controls) do control:SetOptions(list) end
                    end
                end)
            end
        end
        for _, signal in ipairs({root.ChildAdded,root.ChildRemoved}) do Catalog.connections[#Catalog.connections+1] = signal:Connect(changed) end
    end
    Assets = RS:FindFirstChild("Assets")
    for _, kind in ipairs({"ScoreEffect","Ball","Jersey","PlayerCard"}) do
        Catalog.dirty[kind] = true; watch(path(Assets,kind), kind)
    end
    watch(path(RS,"Content","Item","Entities"),"PlayerCard")
    watch(path(RS,"Content","Item","Entities"),"Jersey")
    if Assets then
        local function changed(child)
            if child.Name == "ScoreEffect" or child.Name == "Ball" or child.Name == "Jersey" or child.Name == "PlayerCard" then Catalog.bind() end
        end
        Catalog.connections[#Catalog.connections+1] = Assets.ChildAdded:Connect(changed)
        Catalog.connections[#Catalog.connections+1] = Assets.ChildRemoved:Connect(changed)
    end
end
STATE.connect(RS.ChildAdded,function(child) if child.Name == "Assets" or child.Name == "Content" then Catalog.bind() end end)
STATE.connect(RS.ChildRemoved,function(child) if child.Name == "Assets" or child.Name == "Content" then Catalog.bind() end end)
Catalog.bind()
STATE.onCleanup(function() for _, c in ipairs(Catalog.connections) do c:Disconnect() end; Catalog.connections = {} end)

Cfg.EffectWeights = {}
local function pickEffect()
    local list = Cfg.EffectWeights
    if type(list) == "table" and #list > 0 then
        local total = 0
        for _, e in ipairs(list) do total += math.max(tonumber(e.pct) or 0, 0) end
        if total > 0 then
            local r, acc = math.random() * total, 0
            for _, e in ipairs(list) do
                acc += math.max(tonumber(e.pct) or 0, 0)
                if r <= acc then return e.name end
            end
            return list[#list].name
        end
    end
    return pick(Catalog.refresh("ScoreEffect"))
end

local function hitIsMine(args)
    local c = args[6]
    if typeof(c) == "Instance" then
        local p = Players:GetPlayerFromCharacter(c)
        if p then return p == LP end
    end
    for i = 1, args.n do
        if tostring(args[i]) == LP.Name then return true end
    end
    return false
end

-- Cores temporárias dos recursos usados apenas ao disparar o efeito escolhido.
-- ============================================================
-- 05 | ScoreFX e paletas
-- ============================================================
local FXPalette = {
    options = {"Branco", "Vermelho", "Laranja", "Amarelo", "Verde", "Ciano", "Azul", "Roxo", "Rosa", "Personalizada"},
    colors = { Branco = Color3.fromRGB(255,255,255), Vermelho = Color3.fromRGB(255,55,55),
        Laranja = Color3.fromRGB(255,145,35), Amarelo = Color3.fromRGB(255,220,50),
        Verde = Color3.fromRGB(65,230,110), Ciano = Color3.fromRGB(45,220,235),
        Azul = Color3.fromRGB(65,120,255), Roxo = Color3.fromRGB(180,100,255), Rosa = Color3.fromRGB(255,100,190) },
    settings = {
        SupernovaScoreEffect = {enabled = false, choice = "Roxo", custom = Color3.fromRGB(180,100,255)},
        BlackHoleScoreEffect = {enabled = false, choice = "Roxo", custom = Color3.fromRGB(180,100,255)},
    },
    saved = {}, sharedColor = nil, rgbEnabled = false, rgbSpeed = 1,
    gradientEnabled = false, gradientSpeed = 1,
    gradientA = Color3.fromRGB(255,100,190), gradientB = Color3.fromRGB(65,120,255),
}
-- Um único relógio de cores, ativo somente enquanto houver efeitos para animar.
local ColorAnimator = {jobs={}, connection=nil, elapsed=0}
function ColorAnimator.add(job)
    ColorAnimator.jobs[job]=true
    if not ColorAnimator.connection then
        ColorAnimator.connection=RunService.Heartbeat:Connect(function(dt)
            ColorAnimator.elapsed+=dt
            if ColorAnimator.elapsed<0.1 then return end
            ColorAnimator.elapsed=0
            local now=os.clock()
            for fn in pairs(ColorAnimator.jobs) do
                local ok,err=pcall(fn,now)
                if not ok then ColorAnimator.jobs[fn]=nil;warn("[Daishyn] Animação de cor: "..tostring(err)) end
            end
            if not next(ColorAnimator.jobs) and ColorAnimator.connection then ColorAnimator.connection:Disconnect();ColorAnimator.connection=nil end
        end)
    end
end
function ColorAnimator.remove(job)
    ColorAnimator.jobs[job]=nil
    if not next(ColorAnimator.jobs) and ColorAnimator.connection then ColorAnimator.connection:Disconnect();ColorAnimator.connection=nil end
end
STATE.onCleanup(function() table.clear(ColorAnimator.jobs);if ColorAnimator.connection then ColorAnimator.connection:Disconnect();ColorAnimator.connection=nil end end)
function FXPalette.dynamicColor(now)
    if FXPalette.gradientEnabled then
        local t=(1-math.cos(now*FXPalette.gradientSpeed*2*math.pi))/2
        return FXPalette.gradientA:Lerp(FXPalette.gradientB,t)
    end
    return Color3.fromHSV((now*FXPalette.rgbSpeed)%1,1,1)
end
function FXPalette.restore()
    FXPalette.revision = (FXPalette.revision or 0) + 1
    for instance, old in pairs(FXPalette.saved) do
        pcall(function() if instance.Parent then instance.Color = old end end)
        FXPalette.saved[instance] = nil
    end
end
function FXPalette.apply(name)
    FXPalette.restore()
    if type(name) ~= "string" or name == "" then return end
    local settings = FXPalette.settings[name]
    local color = (name == Cfg.Effect and FXPalette.sharedColor) or (settings and settings.enabled and (settings.choice == "Personalizada" and settings.custom or FXPalette.colors[settings.choice]))
    color = color or FXPalette.sharedColor
    local root = path(RS:FindFirstChild("Assets"), "ScoreEffect", name)
    if not root or (not color and not FXPalette.rgbEnabled and not FXPalette.gradientEnabled) then return end
    if FXPalette.rgbEnabled or FXPalette.gradientEnabled then color=FXPalette.dynamicColor(os.clock()) end
    for _, instance in ipairs(root:GetDescendants()) do
        local sequence = instance:IsA("ParticleEmitter") or instance:IsA("Beam") or instance:IsA("Trail")
        local light = instance:IsA("PointLight") or instance:IsA("SpotLight") or instance:IsA("SurfaceLight")
        if sequence or light then
            local ok, old = pcall(function() return instance.Color end)
            if ok then
                FXPalette.saved[instance] = old
                local replacement = color
                if sequence then
                    local points = {}
                    for _, keypoint in ipairs(old.Keypoints) do
                        local previous = keypoint.Value
                        local brightness = math.max(previous.R, previous.G, previous.B)
                        points[#points + 1] = ColorSequenceKeypoint.new(keypoint.Time, Color3.new(
                            color.R * brightness, color.G * brightness, color.B * brightness))
                    end
                    if FXPalette.rgbEnabled then
                        points={}
                        local phase=(os.clock()*FXPalette.rgbSpeed)%1
                        for i=0,12 do
                            local t=i/12
                            points[#points+1]=ColorSequenceKeypoint.new(t,Color3.fromHSV((phase+t*FXPalette.rgbSpeed)%1,1,1))
                        end
                    end
                    replacement = ColorSequence.new(points)
                end
                pcall(function() instance.Color = replacement end)
            end
        end
    end
end
function FXPalette.setHex(name, text)
    local hex = tostring(text or ""):gsub("^#", "")
    if not hex:match("^%x%x%x%x%x%x$") then return false end
    FXPalette.settings[name].custom = Color3.fromRGB(tonumber(hex:sub(1,2),16), tonumber(hex:sub(3,4),16), tonumber(hex:sub(5,6),16))
    return true
end
STATE.onCleanup(FXPalette.restore)
-- Anima somente componentes recém-criados que correspondem ao asset e estão próximos do ponto.
FXPalette.flows = {}
function FXPalette.startFlow(name, position)
    if not (FXPalette.rgbEnabled or FXPalette.gradientEnabled) or type(name) ~= "string" or typeof(position) ~= "Vector3" then return end
    local asset = path(RS:FindFirstChild("Assets"), "ScoreEffect", name)
    if not asset then return end
    local signatures={}
    for _,node in ipairs(asset:GetDescendants()) do
        if node:IsA("ParticleEmitter") or node:IsA("Beam") or node:IsA("Trail") or node:IsA("PointLight") or node:IsA("SpotLight") or node:IsA("SurfaceLight") then
            local key=node.ClassName .. "|" .. node.Name .. "|" .. (node.Parent and node.Parent.Name or "")
            if signatures[key]==nil then signatures[key]=node.Color else signatures[key]=false end
        end
    end
    if not next(signatures) then return end
    local previousFlows={};for existing in pairs(FXPalette.flows) do previousFlows[#previousFlows+1]=existing end
    for _,existing in ipairs(previousFlows) do existing.close() end
    local flow={items={},connections={},closed=false};FXPalette.flows[flow]=true
    local function close()
        if flow.closed then return end;flow.closed=true
        for _,conn in ipairs(flow.connections) do conn:Disconnect() end
        if flow.job then ColorAnimator.remove(flow.job) end
        for object,entry in pairs(flow.items) do
            pcall(function() if object.Parent and object.Color==entry.last then object.Color=entry.original end end)
        end
        table.clear(flow.items);FXPalette.flows[flow]=nil
    end
    flow.close=close
    local function near(node)
        local parent=node.Parent
        while parent and parent~=workspace do
            if parent:IsA("Attachment") then return (parent.WorldPosition-position).Magnitude<=25 end
            if parent:IsA("BasePart") then return (parent.Position-position).Magnitude<=25 end
            parent=parent.Parent
        end
        return false
    end
    local function inspect(node)
        if flow.closed or not node.Parent then return end
        local signature=node.ClassName .. "|" .. node.Name .. "|" .. node.Parent.Name
        if not signatures[signature] then return end
        task.defer(function()
            if flow.closed or not node.Parent or not near(node) then return end
            local ok,original=pcall(function() return node.Color end)
            if ok then flow.items[node]={original=signatures[signature] or original,last=original,sequence=node:IsA("ParticleEmitter") or node:IsA("Beam") or node:IsA("Trail")} end
        end)
    end
    flow.connections[#flow.connections+1]=workspace.DescendantAdded:Connect(inspect)
    flow.job=function(now)
        if not mine() or not (FXPalette.rgbEnabled or FXPalette.gradientEnabled) then close();return end
        local phase=(now*FXPalette.rgbSpeed)%1
        local color=FXPalette.dynamicColor(now)
        local sequence
        if FXPalette.gradientEnabled then sequence=ColorSequence.new(color)
        else
            local points={}
            for i=0,12 do local t=i/12;points[#points+1]=ColorSequenceKeypoint.new(t,Color3.fromHSV((phase+t)%1,1,1)) end
            sequence=ColorSequence.new(points)
        end
        for object,entry in pairs(flow.items) do
            if not object.Parent then flow.items[object]=nil else
                local value=entry.sequence and sequence or color
                local ok=pcall(function() object.Color=value end)
                if ok then entry.last=value else flow.items[object]=nil end
            end
        end
    end
    ColorAnimator.add(flow.job)
    task.delay(8,close)
end
STATE.onCleanup(function() for flow in pairs(FXPalette.flows) do flow.close() end end)


local SyncJersey
local FX = { hit = false, hitAt = 0, busy = false, selfFiring = false, greenMaids = {}, noInteraction = false }
local FXPreview = { enabled = false, clear = function() end }
-- IDs observados no diagnóstico do usuário; outros efeitos continuam nativos.
FX.observedAudio = {
    GreenEnergyScoreEffect = "rbxassetid://83243865191634",
    DivineStrikeScoreEffect = "rbxassetid://75428780662373",
    SupernovaScoreEffect = "rbxassetid://139989415767587",
    BlackHoleScoreEffect = "rbxassetid://77608124993902",
    TimeStopperScoreEffect = "rbxassetid://125570939297881",
}
function FX.playObservedAudio(effect, position, force)
    local soundId = FX.observedAudio[effect]
    if not soundId or not (force or FXPreview.enabled or FX.noInteraction) then return end
    local detected, fallback, creating = false, nil, false
    local conns = {}
    local function closeEnough(instance)
        local parent = instance.Parent
        while parent and parent ~= workspace do
            if parent:IsA("Attachment") then
                return (parent.WorldPosition - position).Magnitude <= 100
            elseif parent:IsA("BasePart") then
                return (parent.Position - position).Magnitude <= 100
            end
            parent = parent.Parent
        end
        return true
    end
    local function matches(instance)
        return instance.SoundId == soundId and instance.Playing and closeEnough(instance)
    end
    local function inspect(instance)
        if not instance:IsA("Sound") then return end
        local function check()
            if creating or instance == fallback or not matches(instance) then return end
            if fallback then
                -- O som original chegou depois da cópia já iniciada.
                pcall(function() instance:Stop() end)
            else
                detected = true
            end
        end
        check()
        conns[#conns + 1] = instance:GetPropertyChangedSignal("Playing"):Connect(check)
        conns[#conns + 1] = instance:GetPropertyChangedSignal("SoundId"):Connect(check)
    end
    for _, root in ipairs({workspace, game:GetService("SoundService")}) do
        for _, instance in ipairs(root:GetDescendants()) do
            if instance:IsA("Sound") and matches(instance) and instance.TimePosition <= 0.8 then detected = true end
        end
        conns[#conns + 1] = root.DescendantAdded:Connect(inspect)
    end
    if not detected then
        local module = path(RS, "Tools", "Sound")
        local okModule, sound = pcall(function() return require(module) end)
        if okModule and type(sound) == "table" and type(sound.new) == "function" then
            creating = true
            local ok, result = pcall(sound.new, {Id = soundId, Origin = CFrame.new(position), Volume = 4, Sound = effect})
            creating = false
            if ok and typeof(result) == "Instance" and result:IsA("Sound") then fallback = result
            else warn("[Daishyn] Áudio de " .. effect .. ": " .. tostring(result)) end
        else
            warn("[Daishyn] Módulo de áudio indisponível para " .. effect)
        end
    end
    task.delay(0.8, function()
        for _, conn in ipairs(conns) do conn:Disconnect() end
    end)
end

-- O som do efeito equipado pode vir por um evento separado do visual.
-- Só filtra IDs identificados e próximos ao ponto, preservando sons não reconhecidos.
function FX.suppressInventoryAudio(originalEffect, selectedEffect, position)
    if type(originalEffect) ~= "string" or originalEffect == "" or originalEffect == selectedEffect
        or typeof(position) ~= "Vector3" then return end
    local blocked = {}
    local selectedId = FX.observedAudio[selectedEffect]
    local originalId = FX.observedAudio[originalEffect]
    if originalId and originalId ~= selectedId then blocked[originalId] = true end
    -- Alguns assets carregam sons próprios dentro do módulo/modelo.
    local asset = path(RS, "Assets", "ScoreEffect", originalEffect)
    if asset then
        for _, node in ipairs(asset:GetDescendants()) do
            if node:IsA("Sound") and node.SoundId ~= "" and node.SoundId ~= selectedId then
                blocked[node.SoundId] = true
            end
        end
    end
    if not next(blocked) then return end
    local connections = {}
    local watched = setmetatable({}, {__mode = "k"})
    local function nearPoint(sound)
        local parent = sound.Parent
        while parent and parent ~= workspace do
            if parent:IsA("Attachment") then return (parent.WorldPosition - position).Magnitude <= 20 end
            if parent:IsA("BasePart") then return (parent.Position - position).Magnitude <= 20 end
            parent = parent.Parent
        end
        local service=game:GetService("SoundService")
        return sound:IsDescendantOf(service) and string.find(string.lower(sound.Name),string.lower(originalEffect),1,true)~=nil
    end
    local function inspect(sound)
        if not sound:IsA("Sound") or watched[sound] then return end
        watched[sound] = true
        local function check()
            if mine() and sound.Parent and blocked[sound.SoundId] and sound.Playing
                and sound.TimePosition < 3 and nearPoint(sound) then
                pcall(function() sound:Stop() end)
            end
        end
        check()
        connections[#connections + 1] = sound:GetPropertyChangedSignal("Playing"):Connect(check)
        connections[#connections + 1] = sound:GetPropertyChangedSignal("SoundId"):Connect(check)
        connections[#connections + 1] = sound.AncestryChanged:Connect(check)
    end
    local effects = workspace:FindFirstChild("Effects")
    local soundService=game:GetService("SoundService")
    if effects then for _,item in ipairs(effects:GetDescendants()) do if item:IsA("Sound") then inspect(item) end end end
    for _,item in ipairs(soundService:GetDescendants()) do if item:IsA("Sound") and blocked[item.SoundId] then inspect(item) end end
    connections[#connections + 1] = workspace.DescendantAdded:Connect(inspect)
    connections[#connections + 1] = soundService.DescendantAdded:Connect(inspect)
    task.delay(4, function() for _, connection in ipairs(connections) do connection:Disconnect() end end)
end

STATE.onCleanup(function()
    for maid in pairs(FX.greenMaids) do
        pcall(function() maid:Destroy() end)
        FX.greenMaids[maid] = nil
    end
end)

-- Reprodução nativa: não desenha aproximações dos efeitos.
-- Cópia local da Supernova fornecida, com a única chamada a Pull removida.
local supernovaWithoutPull = [=[-- [[ luacid.dev ]] v0.2.16 decompiled (ReplicatedStorage.Assets.ScoreEffect.SupernovaScoreEffect) at 2026-11-30T02:24:27Z
-- Luau bytecode version: 14 | Luau type version: 3
--!optimize 1
local random = Random.new()
local Debris = game:GetService("Debris")
local LocalPlayer = game:GetService("Players").LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local Lighting = game:GetService("Lighting")

local TweenService = game:GetService("TweenService")
local _RunService = game:GetService("RunService")

local State = require(game.ReplicatedStorage.Common.State)
local ScreenShakeModule = require(game.ReplicatedStorage.Assets.Misc.SpecialEffects.Modules.ScreenShakeModule)

local function Toggle(arg1, descendantEnabled: boolean)
	for _, descendant in arg1:GetDescendants() do
		if descendant:IsA("ParticleEmitter") or descendant:IsA("Trail") or descendant:IsA("Beam") then
			descendant.Enabled = descendantEnabled
		end
	end
end

local function Emit(startUpFx)
	for _, descendant in startUpFx:GetDescendants() do
		if descendant:IsA("ParticleEmitter") then
			task.delay(descendant:GetAttribute("EmitDelay"), function()
				descendant:Emit(descendant:GetAttribute("EmitCount"))
			end)
		end
	end
end

local function Scaler(arg1, parent: Instance?, _: string, num1: number, num2: number, num3: number, str1: string)
	local model = Instance.new("Model", parent)
	local startTime = os.clock()

	local function QuadEaseIn(num4: number): number -- Luacid: Inlined by compiler; 2 call sites recovered
		return num4 ^ 2
	end

	local function QuadEaseOut(num4: number): number -- Luacid: Inlined by compiler; 2 call sites recovered
		return 1 - (1 - num4) ^ 2
	end

	local function QuadEaseInOut(num4: number): number -- Luacid: Inlined by compiler; 2 call sites recovered
		return num4 < 0.5 and 2 * num4 ^ 2 or 1 - (-2 * num4 + 2) ^ 2 / 2
	end

	local function GetEasedValue(num4: number) -- Luacid: Inlined by compiler; 1 call site recovered
		if str1 == "EaseIn" then
			return QuadEaseIn(num4)
		elseif str1 == "EaseOut" then
			return QuadEaseOut(num4)
		elseif str1 == "EaseInOut" then
			return (QuadEaseInOut(num4))
		end

		return num4
	end

	arg1.Parent = model

	repeat
		local num4 = os.clock() - startTime
		local easedValue = GetEasedValue(math.clamp(num4 / num3, 0, 1))

		model:ScaleTo(num1 + (num2 - num1) * easedValue)

		task.wait(0.01)
	until num3 <= num4

	arg1.Parent = parent
	model:Destroy()
end

local function Pull(alignPositionPosition: vector)
	if not State.get(LocalPlayer, State.Id.Gameplay, "InGame") then
		return
	end

	local character = LocalPlayer.Character

	if not character then
		return
	end

	local primaryPart = character.PrimaryPart
	if not primaryPart then
		return
	end

	local attachment = Instance.new("Attachment", primaryPart)
	Debris:AddItem(attachment, 5)
	local alignPosition = Instance.new("AlignPosition", attachment)
	alignPosition.ApplyAtCenterOfMass = true
	alignPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
	alignPosition.Position = alignPositionPosition
	alignPosition.MaxForce = 9000
	alignPosition.MaxVelocity = 20
	alignPosition.Attachment0 = attachment
end

return function(position: vector)
	local screenShakeModule = ScreenShakeModule.new(Enum.RenderPriority.Camera.Value, function(arg1)
		CurrentCamera.CFrame = workspace.CurrentCamera.CFrame * arg1
	end)

	screenShakeModule:Start()
	task.delay(10, function()
		if screenShakeModule and screenShakeModule.Stop then
			screenShakeModule:Stop()
		end
	end)

	local totalAbyssClone = script.TotalAbyss:Clone()
	Debris:AddItem(totalAbyssClone, 10)

	local startUpFx = totalAbyssClone.StartUpFX
	local blackhole = totalAbyssClone.Blackhole

	totalAbyssClone.Parent = workspace.Effects

	startUpFx.CFrame = CFrame.new(position + Vector3.new(0, 3, 0))
	Emit(startUpFx)
	-- Puxão omitido na cópia local para o modo sem interação.

	screenShakeModule:Shake(ScreenShakeModule.Presets.SmallExplosion)

	task.wait(0.25)

	blackhole.CFrame = startUpFx.CFrame

	Toggle(blackhole, true)
	TweenService:Create(blackhole, TweenInfo.new(0.25, Enum.EasingStyle.Linear), { Transparency = 0 }):Play()
	TweenService:Create(
		blackhole,
		TweenInfo.new(1.8, Enum.EasingStyle.Sine),
		{
			CFrame = blackhole.CFrame * CFrame.new(0, 8, 0)
		}
	):Play()

	for _, descendant in blackhole:GetDescendants() do
		if descendant:IsA("Beam") then
			TweenService:Create(descendant, TweenInfo.new(0.75, Enum.EasingStyle.Linear), { Width0 = 7.5, Width1 = 0 }):Play()
		end
	end

	TweenService:Create(Lighting, TweenInfo.new(2, Enum.EasingStyle.Linear), { ExposureCompensation = -0.5 }):Play()

	task.spawn(function()
		local num1 = os.clock() + 2.25 + 3

		repeat
			screenShakeModule:Shake(ScreenShakeModule.Presets.SoftVibration)
			task.wait(0.5)
		until num1 <= os.clock()
	end)

	task.spawn(function()
		local num1 = os.clock() + 2.25 + 2
		local time = random:NextNumber(0.1, 0.2)

		repeat
			TweenService:Create(Lighting, TweenInfo.new(time, Enum.EasingStyle.Linear), { ExposureCompensation = -1 }):Play()
			task.wait(time)
			TweenService:Create(Lighting, TweenInfo.new(time, Enum.EasingStyle.Linear), { ExposureCompensation = -0.5 }):Play()
			task.wait(time)
		until num1 <= os.clock()
	end)

	task.wait(1.5)

	local pullFx = totalAbyssClone.PullFX
	pullFx.CFrame = blackhole.CFrame

	task.spawn(function()
		Scaler(blackhole, totalAbyssClone, "Add", 1, 1.75, 1.75, "EaseInOut")
	end)

	task.spawn(function()
		Scaler(pullFx, totalAbyssClone, "Add", 1, 1.75, 1.75, "EaseInOut")
	end)

	pullFx.Anchored = false
	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Parent = pullFx
	weldConstraint.Part0 = blackhole
	weldConstraint.Part1 = pullFx
	weldConstraint.Enabled = true

	Toggle(pullFx, true)

	task.delay(2.25, function()
		task.spawn(function()
			Scaler(blackhole, totalAbyssClone, "Minus", 1, 0.001, 2, "EaseIn")
		end)

		task.spawn(function()
			Scaler(pullFx, totalAbyssClone, "Minus", 1, 0.75, 2, "EaseIn")
		end)

		for _, descendant in blackhole:GetDescendants() do
			if descendant:IsA("Beam") then
				TweenService:Create(descendant, TweenInfo.new(0.75, Enum.EasingStyle.Linear), { Width0 = 0, Width1 = 0 }):Play()
			end
		end

		Toggle(blackhole, false)

		task.wait(0.5)

		task.delay(0.35, function()
			Toggle(pullFx, false)
		end)

		task.wait(1)

		TweenService:Create(blackhole, TweenInfo.new(1, Enum.EasingStyle.Linear), { Transparency = 1 }):Play()

		task.wait(1.5)

		TweenService:Create(Lighting, TweenInfo.new(1, Enum.EasingStyle.Linear), { ExposureCompensation = 0 }):Play()
		totalAbyssClone:Destroy()
		screenShakeModule:Stop()
	end)
end]=]
local function loadSafeSupernova(module)
    if type(loadstring) ~= "function" or type(setfenv) ~= "function" or type(getfenv) ~= "function" then return nil end
    local ok, chunk = pcall(loadstring, supernovaWithoutPull, "DaishynSupernovaLocal")
    if not ok or type(chunk) ~= "function" then return nil end
    local env = setmetatable({script = module}, {__index = getfenv()})
    local configured = pcall(setfenv, chunk, env)
    if not configured then return nil end
    local loaded, play = pcall(chunk)
    return loaded and type(play) == "function" and play or nil
end

-- Usa o mesmo teste de linhas empregado pelo marcador de queda.
local function fxOutsideCourt(position)
    if typeof(position) ~= "Vector3" then return false end
    local ok, outside = pcall(function()
        local physics = require(RS.Common.Physics)
        if type(physics._getCourtlines) ~= "function" or type(physics.isPositionInCourt) ~= "function"
            or not physics._getCourtlines() then return false end
        -- Usa o raio da bola quando disponível, como no marcador de queda.
        local nearest, distance
        for _, model in ipairs(workspace:GetChildren()) do
            if model:IsA("Model") and model.Name:match("^CLIENT_BALL_%d+$") then
                local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
                if part then
                    local delta = (part.Position - position).Magnitude
                    if not distance or delta < distance then nearest, distance = part, delta end
                end
            end
        end
        local radius = nearest and distance < 30 and math.clamp(nearest.Size.X * 0.5, 0, 5) or 0
        local inside = physics.isPositionInCourt(position, nil, radius, nil)
        return inside == false
    end)
    return ok and outside == true
end

local function fxFire(position)
    if not mine() then return end
    if fxOutsideCourt(position) then FX.hit = false; return end
    if not FX.hit or os.clock() - FX.hitAt > 4 then return end
    if FX.busy then
        local pendingAt = FX.hitAt
        if FX.queuedAt ~= pendingAt then
            FX.queuedAt = pendingAt
            task.delay(0.55, function()
                if mine() and FX.hit and FX.hitAt == pendingAt then fxFire(position) end
                if FX.queuedAt == pendingAt then FX.queuedAt = nil end
            end)
        end
        return
    end
    if FX.lastOwnReplay and os.clock() - FX.lastOwnReplay < 0.45 and FX.lastReplayPosition
        and (position - FX.lastReplayPosition).Magnitude < 8 then FX.hit = false; return end
    if not (Cfg.EffectOn or Cfg.EffectRandom or FXPreview.enabled) or not HitGround then return end
    FX.busy = true
    local currentHitAt = FX.hitAt
    local function finishHit()
        if FX.hitAt == currentHitAt then FX.hit = false end
        FX.busy = false
    end
    FX.lastOwnReplay = os.clock()
    FX.lastReplayPosition = position

    local effect = Cfg.Effect
    if Cfg.EffectRandom then effect = pickEffect() or effect end
    FX.lastChosenEffect = effect
    FXPalette.startFlow(effect, position)
    FX.suppressInventoryAudio(FX.originalEffect, effect, position)
    if SyncJersey and SyncJersey.enabled and SyncJersey.sendScore then
        SyncJersey.sendScore(effect, position)
    end
    -- Divine Strike original: função(position, _, maid), conforme módulo do jogo.
    if FXPreview.enabled and effect == "DivineStrikeScoreEffect" then
        local module = path(RS:FindFirstChild("Assets"), "ScoreEffect", effect)
        local maidModule = path(RS, "Packages", "Maid")
        if not module or not maidModule then
            finishHit()
            notify("ScoreFX", "Divine Strike ou Maid indisponível.")
            return
        end
        local okModule, play = pcall(require, module)
        local okMaid, maidClass = pcall(require, maidModule)
        if not okModule or type(play) ~= "function" or not okMaid
            or type(maidClass) ~= "table" or type(maidClass.new) ~= "function" then
            finishHit()
            notify("ScoreFX", "Não foi possível carregar Divine Strike.")
            return
        end
        local created, maid = pcall(maidClass.new)
        if not created or not maid then
            finishHit()
            notify("ScoreFX", "Não foi possível iniciar a limpeza do efeito.")
            return
        end
        FX.greenMaids[maid] = true
        FXPalette.apply(effect)
        FX.playObservedAudio(effect, position)
        task.spawn(function()
            local ok, err = pcall(play, position, nil, maid)
            if not ok then
                warn("[Daishyn Zoom] Divine Strike: " .. tostring(err))
                if FX.greenMaids[maid] then
                    FX.greenMaids[maid] = nil
                    pcall(function() maid:Destroy() end)
                end
            else
                task.delay(3, function()
                    if FX.greenMaids[maid] then
                        FX.greenMaids[maid] = nil
                        pcall(function() maid:Destroy() end)
                    end
                end)
            end
        end)
        task.wait(0.15)
        FXPalette.restore()
        finishHit()
        return
    end
    -- A biblioteca do BlackHole ignora Pull/Fling quando IsPreview é verdadeiro,
    -- mas mantém a animação e o camera shake do próprio módulo.
    if (FXPreview.enabled or FX.noInteraction) and effect == "BlackHoleScoreEffect" then
        local module = path(RS:FindFirstChild("Assets"), "ScoreEffect", effect, "Lib")
        local maidModule = path(RS, "Packages", "Maid")
        if not module or not maidModule then
            finishHit()
            notify("ScoreFX", "Biblioteca BlackHole ou Maid indisponível.")
            return
        end
        local okLib, lib = pcall(require, module)
        local okMaid, maidClass = pcall(require, maidModule)
        if not okLib or type(lib) ~= "table" or type(lib.PlayEffect) ~= "function"
            or not okMaid or type(maidClass) ~= "table" or type(maidClass.new) ~= "function" then
            finishHit()
            notify("ScoreFX", "Não foi possível carregar BlackHole.")
            return
        end
        local created, maid = pcall(maidClass.new)
        if not created or not maid then
            finishHit()
            notify("ScoreFX", "Não foi possível iniciar a limpeza do efeito.")
            return
        end
        FX.greenMaids[maid] = true
        FXPalette.apply(effect)
        local played, err = pcall(lib.PlayEffect, maid, {Position = position, ShakeCamera = true, IsPreview = FX.noInteraction})
        if played then FX.playObservedAudio(effect, position) end
        FXPalette.restore()
        if not played then
            FX.greenMaids[maid] = nil
            pcall(function() maid:Destroy() end)
            warn("[Daishyn Zoom] BlackHole: " .. tostring(err))
        else
            -- O próprio módulo encerra seu visual; esta limpeza serve de retaguarda.
            task.delay(30, function()
                if FX.greenMaids[maid] then
                    FX.greenMaids[maid] = nil
                    pcall(function() maid:Destroy() end)
                end
            end)
        end
        finishHit()
        return
    end
    -- A biblioteca original separa PlayEffect de Pull. Reproduz o visual sem chamar Pull.
    if FX.noInteraction and effect == "GreenEnergyScoreEffect" then
        local module = path(RS:FindFirstChild("Assets"), "ScoreEffect", effect, "Lib")
        local maidModule = path(RS, "Packages", "Maid")
        if not module or not maidModule then
            finishHit()
            notify("ScoreFX", "Biblioteca Green Energy ou Maid indisponível.")
            return
        end
        local okLib, lib = pcall(require, module)
        local okMaid, maidClass = pcall(require, maidModule)
        if not okLib or type(lib) ~= "table" or type(lib.PlayEffect) ~= "function"
            or not okMaid or type(maidClass) ~= "table" or type(maidClass.new) ~= "function" then
            finishHit()
            notify("ScoreFX", "Não foi possível carregar Green Energy.")
            return
        end
        local created, maid = pcall(maidClass.new)
        if not created or not maid then
            finishHit()
            notify("ScoreFX", "Não foi possível iniciar a limpeza do efeito.")
            return
        end
        FX.greenMaids[maid] = true
        FXPalette.apply(effect)
        local played, err = pcall(lib.PlayEffect, maid, {Position = position, CanCameraShake = true})
        if played then FX.playObservedAudio(effect, position) end
        FXPalette.restore()
        if not played then
            FX.greenMaids[maid] = nil
            pcall(function() maid:Destroy() end)
            warn("[Daishyn Zoom] Green Energy: " .. tostring(err))
        else
            -- O visual clona o efeito e termina após aproximadamente 12 segundos.
            task.delay(13, function()
                if FX.greenMaids[maid] then
                    FX.greenMaids[maid] = nil
                    pcall(function() maid:Destroy() end)
                end
            end)
        end
        finishHit()
        return
    end
    -- Ambos os módulos TimeStop fornecem IsPreview para omitir Slowdown.
    if (FXPreview.enabled or FX.noInteraction) and (effect == "TimeStopperScoreEffect" or effect == "TimeStopperEasterScoreEffect") then
        local module = path(RS:FindFirstChild("Assets"), "ScoreEffect", effect)
        local maidModule = path(RS, "Packages", "Maid")
        local okModule, effectModule = pcall(function() return require(module) end)
        local okMaid, maidClass = pcall(function() return require(maidModule) end)
        if not okModule or type(effectModule) ~= "table" or type(effectModule.Execute) ~= "function"
            or not okMaid or type(maidClass) ~= "table" or type(maidClass.new) ~= "function" then
            finishHit()
            notify("ScoreFX", "Módulo TimeStop indisponível.")
            return
        end
        local made, maid = pcall(maidClass.new)
        if not made or not maid then finishHit(); notify("ScoreFX", "Falha ao iniciar o efeito."); return end
        FX.greenMaids[maid] = true
        FXPalette.apply(effect)
        FX.playObservedAudio(effect, position)
        local played, err = pcall(effectModule.Execute, {Context = {Maid = maid, Origin = position, IsPreview = FX.noInteraction}})
        FXPalette.restore()
        if not played then
            FX.greenMaids[maid] = nil; pcall(function() maid:Destroy() end)
            warn("[Daishyn Zoom] TimeStop: " .. tostring(err))
        else
            task.delay(20, function()
                if FX.greenMaids[maid] then FX.greenMaids[maid] = nil; pcall(function() maid:Destroy() end) end
            end)
        end
        finishHit()
        return
    end
    -- Interface confirmada pelo módulo original: Supernova(position).
    -- A execução original cuida dos próprios efeitos e tempos.
    if (FXPreview.enabled or FX.noInteraction) and effect == "SupernovaScoreEffect" then
        local assets = RS:FindFirstChild("Assets")
        local module = path(assets, "ScoreEffect", effect)
        if not module or not module:IsA("ModuleScript") then
            finishHit()
            notify("ScoreFX", "Módulo da Supernova indisponível.")
            return
        end
        local loaded, play
        if FX.noInteraction then
            play = loadSafeSupernova(module)
            loaded = play ~= nil
        else
            loaded, play = pcall(require, module)
        end
        if not loaded or type(play) ~= "function" then
            finishHit()
            notify("ScoreFX", "Não foi possível carregar o módulo da Supernova.")
            return
        end
        FXPalette.apply(effect)
        FX.playObservedAudio(effect, position)
        task.spawn(function()
            local ok, err = pcall(play, position)
            if not ok then warn("[Daishyn Zoom] Supernova: " .. tostring(err)) end
        end)
        task.wait(0.15)
        FXPalette.restore()
        finishHit()
        return
    end
    if not firesignal then
        finishHit()
        notify("ScoreFX", "Seu executor não oferece reprodução do evento local.")
        return
    end

    local strong = true
    if effect == "GroundHit1" or effect == "GroundHit2" then
        strong = (effect == "GroundHit2")
        effect = nil
    end

    local char = workspace:FindFirstChild(LP.Name) or LP.Character
    FXPalette.apply(effect)
    if FXPreview.enabled or FX.noInteraction then
        FX.playObservedAudio(effect, position)
    elseif FX.observedAudio[effect] then
        -- Reproduz o selecionado se o jogo tiver enviado apenas o áudio do inventário.
        FX.playObservedAudio(effect, position, true)
    end
    if SyncJersey and effect then
        SyncJersey.expectedEffects = SyncJersey.expectedEffects or {}
        SyncJersey.expectedEffects[LP.UserId] = {effect = effect, untilTime = os.clock() + 1}
    end
    FX.selfFiring = true
    local fired, fireError = pcall(firesignal, HitGround.OnClientEvent, position, strong, false, 5, effect, char,
        Vector3.new(-0.0000020885916001134, 1, -0.000004710930170404))
    FX.selfFiring = false
    if not fired then
        if SyncJersey and SyncJersey.expectedEffects then SyncJersey.expectedEffects[LP.UserId] = nil end
        warn("[Daishyn] Não foi possível reproduzir o score effect: " .. tostring(fireError))
        notify("ScoreFX", "Falha ao reproduzir o efeito; verifique o console.")
    end

    task.wait(0.5)
    FXPalette.restore()
    finishHit()
end

local fxConns = {}
local fxIndicators = {}
local function fxTryIndicator(indicator)
    if not FX.hit or not indicator.Parent or indicator.Color ~= Color3.fromRGB(0, 255, 0) then return end
    local position = FX.hitPosition or indicator.Position
    if FX.hitPosition and (FX.hitPosition - indicator.Position).Magnitude > 15 then return end
    task.spawn(fxFire, position)
end
local function fxWatchIndicator(indicator)
    if indicator.Name ~= "HitIndicator" or not indicator:IsA("BasePart") or fxIndicators[indicator] then return end
    local entry = {created = os.clock(), connections = {}}
    fxIndicators[indicator] = entry
    local function check() if mine() and fxIndicators[indicator] == entry then fxTryIndicator(indicator) end end
    entry.connections[#entry.connections+1] = indicator:GetPropertyChangedSignal("Color"):Connect(check)
    entry.connections[#entry.connections+1] = indicator:GetPropertyChangedSignal("Position"):Connect(check)
    task.defer(check)
end
local function fxClearIndicators()
    for indicator, entry in pairs(fxIndicators) do
        for _, connection in ipairs(entry.connections) do connection:Disconnect() end
        fxIndicators[indicator] = nil
    end
end
local function fxUpdate()
    local want = (Cfg.EffectOn or Cfg.EffectRandom or FXPreview.enabled) and HitGround ~= nil
    if want and #fxConns == 0 then
        fxConns[1] = HitGround.OnClientEvent:Connect(function(...)
            if FX.selfFiring then return end
            local args = table.pack(...)
            if not hitIsMine(args) then return end
            FX.hit = true
            if type(args[5]) == "string" and args[5] ~= "" then
                FX.originalEffect = args[5]
                FX.originalEffectAt = os.clock()
            elseif not FX.originalEffectAt or os.clock() - FX.originalEffectAt > 5 then
                FX.originalEffect = nil
            end
            FX.hitPosition = FX.hit and typeof(args[1]) == "Vector3" and args[1] or nil
            FX.hitAt = os.clock()
            -- O indicador pode ser criado antes ou depois do evento da bola.
            if FX.hit then
                for indicator, entry in pairs(fxIndicators) do
                    if os.clock() - entry.created <= 4 then fxTryIndicator(indicator) end
                end
            end
        end)
        fxConns[2] = workspace.DescendantAdded:Connect(fxWatchIndicator)
        fxConns[3] = workspace.DescendantRemoving:Connect(function(d)
            local entry = fxIndicators[d]
            if entry then
                for _, connection in ipairs(entry.connections) do connection:Disconnect() end
                fxIndicators[d] = nil
            end
        end)
        for _, node in ipairs(workspace:GetDescendants()) do
            if node.Name == "HitIndicator" and node:IsA("BasePart") then fxWatchIndicator(node) end
        end
    elseif not want and #fxConns > 0 then
        for _, c in ipairs(fxConns) do c:Disconnect() end
        fxConns = {}
        fxClearIndicators()
        FX.hit, FX.busy = false, false
        FXPreview.clear()
    end
end
-- Alguns serviços só aparecem depois que a interface já carregou a config.
task.spawn(function()
    for _ = 1, 120 do
        if not mine() then return end
        Services = path(RS, "Packages", "_Index", "sleitnick_knit@1.7.0", "knit", "Services")
        local hit = path(Services, "BallService", "RE", "HitGround")
        local card = path(Services, "PlayerCardService", "RE", "OnFlashCard")
        if hit and hit ~= HitGround then
            for _, conn in ipairs(fxConns) do conn:Disconnect() end
            fxConns = {}
            fxClearIndicators()
            HitGround = hit
            fxUpdate()
        end
        if card then OnFlashCard = card end
        if HitGround and OnFlashCard then return end
        task.wait(0.5)
    end
end)
STATE.onCleanup(function()
    for _, c in ipairs(fxConns) do c:Disconnect() end
    fxConns = {}
    fxClearIndicators()
end)

-- Proteção apenas de apresentação: mantém os textos recebidos do jogo para restauração.
-- ============================================================
-- 06 | Identidade e apresentacao
-- ============================================================
local Prot = { conns = {}, labels = {}, applying = false, customStyle = false, style = "",
    customLevel = false, level = "1", ogDesired = nil, ogRecords = {}, ogChildRecords = {}, styleDecor = {}, styleColor = nil, styleGradient = nil, gradientRecords = {}, masteryOn = false, masteryLevel = "1", masteryColor = Color3.fromRGB(255,191,0), masteryRecords = {}, masteryClones = {} }
local function protDisconnect()
    for c in pairs(Prot.conns) do c:Disconnect() end
    table.clear(Prot.conns)
end
local function protWatch(signal, fn)
    local c = signal:Connect(fn)
    Prot.conns[c] = true
end
local function protNameText(text)
    if not Cfg.ProtectOn then return text end
    local value = text
    for _, name in ipairs({LP.Name, LP.DisplayName}) do
        if name and name ~= "" then value = value:gsub(esc(name), escRepl(Cfg.Name)) end
    end
    return value
end
-- Identifica um card somente por nome de usuário exato; DisplayName só quando único.
local function cardBelongsToLocalPlayer(text)
    local plain = tostring(text or ""):gsub("<[^>]->", ""):gsub("^%s+", ""):gsub("%s+$", "")
    plain = plain:gsub("^@", ""):lower()
    if plain == LP.Name:lower() then return true end
    if LP.DisplayName == "" or plain ~= LP.DisplayName:lower() then return false end
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= LP and (other.Name:lower() == plain or other.DisplayName:lower() == plain) then return false end
    end
    return true
end
local function protStyleGradient(label)
    local active = Prot.customStyle and Prot.style ~= "" and Prot.styleGradient ~= nil
    local record = Prot.gradientRecords[label]
    if active and not record then
        record = {color = label.TextColor3, disabled = {}, writing = false}
        Prot.gradientRecords[label] = record
        record.colorConn = label:GetPropertyChangedSignal("TextColor3"):Connect(function()
            if record.writing or Prot.gradientRecords[label] ~= record then return end
            record.color = label.TextColor3
            if Prot.customStyle and Prot.styleGradient then
                record.writing = true; label.TextColor3 = Color3.new(1, 1, 1); record.writing = false
            end
        end)
        local gradient = Instance.new("UIGradient")
        gradient.Name = "DaishynStyleGradient"; gradient.Parent = label; record.gradient = gradient
    end
    if record and active then
        for _, node in ipairs(label:GetChildren()) do
            if node:IsA("UIGradient") and node ~= record.gradient and record.disabled[node] == nil then
                record.disabled[node] = node.Enabled; node.Enabled = false
            end
        end
        local data = Prot.styleGradient
        record.gradient.Color = data.Color
        record.gradient.Rotation = data.Rotation or 0
        record.gradient.Offset = data.Offset or Vector2.new(0, 0)
        if label.TextColor3 ~= Color3.new(1, 1, 1) then
            record.writing = true; label.TextColor3 = Color3.new(1, 1, 1); record.writing = false
        end
    elseif record then
        if record.colorConn then record.colorConn:Disconnect() end
        if record.gradient then record.gradient:Destroy() end
        for node, enabled in pairs(record.disabled) do if node.Parent then node.Enabled = enabled end end
        label.TextColor3 = record.color
        Prot.gradientRecords[label] = nil
    end
end
local function protRender(label, entry)
    if not label.Parent then return end
    if entry.kind == "style" then protStyleGradient(label) end
    local value = entry.original
    if entry.kind == "name" and Cfg.ProtectOn then
        value = Cfg.Name
    elseif entry.kind == "card_username" and Cfg.ProtectOn then
        value = Cfg.Name
    elseif entry.kind == "card" and Cfg.ProtectOn then
        value = protNameText(value)
    elseif entry.kind == "style" and Prot.customStyle and Prot.style ~= "" then
        local safeStyle = Prot.style:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
        -- Substitui o texto completo para evitar fragmentos de tags e sobreposição.
        if Prot.styleGradient then
            value = safeStyle
        elseif typeof(Prot.styleColor) == "Color3" then
            value = string.format('<font color="#%02X%02X%02X">%s</font>',
                math.floor(Prot.styleColor.R*255+0.5), math.floor(Prot.styleColor.G*255+0.5), math.floor(Prot.styleColor.B*255+0.5), safeStyle)
        else
            local hex = entry.original:match("color%s*=%s*['\"](#[%x]+)['\"]")
            value = hex and ('<font color="' .. hex .. '">' .. safeStyle .. '</font>') or safeStyle
        end
    elseif entry.kind == "level" and Prot.customLevel then
        value = value:gsub("%d+", Prot.level, 1)
    end
    if label.Text ~= value then
        entry.lastApplied = value
        Prot.applying = true
        label.Text = value
        Prot.applying = false
    end
end
local function protAttach(label, kind)
    if not label or not label:IsA("TextLabel") or Prot.labels[label] then return end
    local entry = { original = label.Text, kind = kind }
    Prot.labels[label] = entry
    local textConn = label:GetPropertyChangedSignal("Text"):Connect(function()
        if Prot.applying or label.Text == entry.lastApplied then return end
        entry.lastApplied = nil
        entry.original = label.Text
        protRender(label, entry)
    end)
    local destroyConn
    destroyConn = label.Destroying:Connect(function()
        Prot.labels[label] = nil
        textConn:Disconnect()
        destroyConn:Disconnect()
        Prot.conns[textConn], Prot.conns[destroyConn] = nil, nil
    end)
    Prot.conns[textConn] = true
    Prot.conns[destroyConn] = true
    protRender(label, entry)
end
local function protRefresh()
    for label, entry in pairs(Prot.labels) do
        if label.Parent then
            if entry.kind == "style" then
                for _, name in ipairs({"EvoStyleName", "UltraStyleName"}) do
                    local child = label:FindFirstChild(name)
                    if child and child:IsA("GuiObject") then
                        local record = Prot.styleDecor[child]
                        if not record then
                            record = {original = child.Visible, writing = false}; Prot.styleDecor[child] = record
                            local conn = child:GetPropertyChangedSignal("Visible"):Connect(function()
                                if record.writing then return end
                                record.original = child.Visible
                                if Prot.customStyle and Prot.style ~= "" and child.Visible then
                                    record.writing = true; child.Visible = false; record.writing = false
                                end
                            end)
                            Prot.conns[conn] = true
                        end
                        local wanted = Prot.customStyle and Prot.style ~= "" and false or record.original
                        if Prot.customStyle and Prot.style ~= "" then wanted = false end
                        if child.Visible ~= wanted then record.writing = true; child.Visible = wanted; record.writing = false end
                    end
                end
            end
            protRender(label, entry)
        end
    end
end
local function protBadge(icon)
    if not icon or not icon:IsA("GuiObject") or Prot.ogDesired == nil then return end
    local entry = Prot.ogRecords[icon]
    if not entry then
        entry = { original = icon.Visible, applying = false }
        Prot.ogRecords[icon] = entry
        local changeConn = icon:GetPropertyChangedSignal("Visible"):Connect(function()
            if entry.applying or icon.Visible == entry.lastApplied then return end
            entry.lastApplied = nil
            entry.original = icon.Visible
            if Prot.ogDesired ~= nil and icon.Visible ~= Prot.ogDesired then
                entry.lastApplied = Prot.ogDesired
                entry.applying = true
                icon.Visible = Prot.ogDesired
                entry.applying = false
            end
        end)
        local destroyConn
        destroyConn = icon.Destroying:Connect(function()
            Prot.ogRecords[icon] = nil
            changeConn:Disconnect()
            destroyConn:Disconnect()
            Prot.conns[changeConn], Prot.conns[destroyConn] = nil, nil
        end)
        Prot.conns[changeConn] = true
        Prot.conns[destroyConn] = true
    end
    if icon.Visible ~= Prot.ogDesired then
        entry.lastApplied = Prot.ogDesired
        entry.applying = true
        icon.Visible = Prot.ogDesired
        entry.applying = false
    end
end
local function protOGChild(child, wanted)
    if not child or not child:IsA("GuiObject") then return end
    local entry = Prot.ogChildRecords[child]
    if not entry and Prot.ogDesired == true then
        entry = {original = child.Visible, wanted = wanted, applying = false}
        Prot.ogChildRecords[child] = entry
        local changeConn = child:GetPropertyChangedSignal("Visible"):Connect(function()
            if entry.applying then return end
            entry.original = child.Visible
            if Prot.ogDesired == true and child.Visible ~= entry.wanted then
                entry.applying = true; child.Visible = entry.wanted; entry.applying = false
            end
        end)
        local destroyConn
        destroyConn = child.Destroying:Connect(function()
            Prot.ogChildRecords[child] = nil
            changeConn:Disconnect(); destroyConn:Disconnect()
            Prot.conns[changeConn], Prot.conns[destroyConn] = nil, nil
        end)
        Prot.conns[changeConn], Prot.conns[destroyConn] = true, true
    end
    if not entry then return end
    entry.wanted = wanted
    if Prot.ogDesired == true then
        if child.Visible ~= wanted then entry.applying = true; child.Visible = wanted; entry.applying = false end
    elseif child.Visible == entry.wanted then
        entry.applying = true; child.Visible = entry.original; entry.applying = false
    end
end
local function protMasteryProperty(instance, field, desired)
    if not instance then return end
    local fields = Prot.masteryRecords[instance]
    if not fields then fields = {}; Prot.masteryRecords[instance] = fields end
    local record = fields[field]
    if not record and Prot.masteryOn then
        local ok, original = pcall(function() return instance[field] end)
        if not ok then return end
        record = {original = original, writing = false, desired = desired}
        fields[field] = record
        local conn = instance:GetPropertyChangedSignal(field):Connect(function()
            if record.writing or instance[field] == record.applied then return end
            record.original = instance[field]
            if Prot.masteryOn and instance[field] ~= record.desired then
                record.applied = record.desired
                record.writing = true; instance[field] = record.desired; record.writing = false
            end
        end)
        Prot.conns[conn] = true
    end
    if not record then return end
    record.desired = desired
    local target = if Prot.masteryOn then desired else record.original
    if instance[field] ~= target then
        record.applied = target
        record.writing = true; instance[field] = target; record.writing = false
    end
end
-- Usa a estrela do jogo quando disponível; fornece uma alternativa quando o
-- estilo não cria LevelIcon ou a referência original não está carregada.
local function makeMasteryIcon(styleName, original, name)
    local source = original or path(RS, "Assets", "Misc", "Nametag", "Container", "StyleName", "LevelIcon")
    local copy
    if source and source:IsA("GuiObject") then
        local ok, result = pcall(function() return source:Clone() end)
        if ok then copy = result end
    end
    if not copy then
        copy = Instance.new("TextLabel")
        copy.BackgroundTransparency = 1
        copy.Text = "★"
        copy.Font = Enum.Font.GothamBold
        copy.TextScaled = true
        copy.TextStrokeTransparency = 0
        copy.Size = UDim2.fromOffset(24, 24)
        copy.Position = UDim2.new(1, 2, 0.5, -12)
        local title = Instance.new("TextLabel")
        title.Name = "Title"; title.BackgroundTransparency = 1
        title.Size = UDim2.fromScale(1, 1); title.TextScaled = true
        title.Font = Enum.Font.GothamBold; title.TextColor3 = Color3.new(1, 1, 1)
        title.TextStrokeColor3 = Color3.new(0, 0, 0); title.TextStrokeTransparency = 0
        title.Parent = copy
    end
    copy.Name = name
    copy.Visible = true
    copy.ZIndex = math.max(copy.ZIndex, styleName.ZIndex + 1)
    -- A estrela é irmã do texto: alguns estilos escondem ou recortam seus filhos.
    copy.Parent = styleName.Parent
    local title = copy:FindFirstChild("Title")
    if title and title:IsA("GuiObject") then title.ZIndex = math.max(title.ZIndex, copy.ZIndex + 1) end
    return copy
end
local function placeMasteryIcon(icon, styleName)
    local parent = styleName and styleName.Parent
    if not parent or not parent:IsA("GuiObject") then return end
    local area, box = parent.AbsoluteSize, styleName.AbsoluteSize
    if area.X <= 0 or area.Y <= 0 or box.Y <= 0 then return end
    local textWidth = styleName:IsA("TextLabel") and math.min(styleName.TextBounds.X, box.X) or box.X
    if textWidth <= 0 then textWidth = box.X end
    local left = styleName.AbsolutePosition.X - parent.AbsolutePosition.X
    if styleName:IsA("TextLabel") then
        if styleName.TextXAlignment == Enum.TextXAlignment.Center then left += (box.X-textWidth)*0.5
        elseif styleName.TextXAlignment == Enum.TextXAlignment.Right then left += box.X-textWidth end
    end
    local size = math.max(12, math.min(box.Y * 0.9, area.Y * 0.65))
    local top = styleName.AbsolutePosition.Y - parent.AbsolutePosition.Y + box.Y * 0.55
    icon.AnchorPoint = Vector2.new(0, 0.5)
    icon.Position = UDim2.fromScale((left + textWidth + 2) / area.X, top / area.Y)
    icon.Size = UDim2.fromScale(size / area.X, size / area.Y)
end

local function colorMasteryIcon(icon, color)
    if icon:IsA("ImageLabel") or icon:IsA("ImageButton") then
        icon.ImageColor3 = color; icon.ImageTransparency = 0
    elseif icon:IsA("TextLabel") or icon:IsA("TextButton") then
        icon.TextColor3 = color; icon.TextTransparency = 0
    end
end

local function protMastery(icon, styleName)
    if not styleName then return end
    if icon and icon:IsA("GuiObject") then protMasteryProperty(icon, "Visible", false) end
    local copy = Prot.masteryClones[styleName]
    if not Prot.masteryOn then
        if copy then copy:Destroy(); Prot.masteryClones[styleName] = nil end
        return
    end
    if not copy or not copy.Parent then
        local source = icon or path(RS, "Assets", "Misc", "Nametag", "Container", "StyleName", "LevelIcon")
        if not source or not source:IsA("GuiObject") then return end
        local ok, result = pcall(function() return source:Clone() end)
        if not ok or not result then return end
        copy = result
        copy.Name = "DaishynMasteryIcon"
        copy.Parent = styleName
        Prot.masteryClones[styleName] = copy
    end
    copy.Visible = true
    if copy:IsA("ImageLabel") or copy:IsA("ImageButton") then copy.ImageColor3 = Prot.masteryColor end
    local title = copy:FindFirstChild("Title")
    if title and (title:IsA("TextLabel") or title:IsA("TextButton")) then title.Text = tostring(Prot.masteryLevel); title.Visible = true end
end
local function protNametag()
    if not mine() then return end
    local char = LP.Character
    local tag = char and char:FindFirstChild("Nametag", true)
    local container = tag and tag:FindFirstChild("Container")
    protAttach(tag and tag:FindFirstChild("PlayerName"), "name")
    local styleName = container and container:FindFirstChild("StyleName")
    protAttach(styleName, "style")
    protMastery(styleName and styleName:FindFirstChild("LevelIcon"), styleName)
    protAttach(container and container:FindFirstChild("PlayerLvl"), "level")
    local icon = container and container:FindFirstChild("NametagIcon")
    protBadge(icon)
    protOGChild(icon and icon:FindFirstChild("Text"), true)
    protOGChild(icon and icon:FindFirstChild("Image"), false)
    protRefresh()
end
local function protCandidate(node)
    if not node:IsA("TextLabel") then return end
    local ancestor = node.Parent
    while ancestor and ancestor ~= LP do
        if ancestor.Name == "FlashPlayerCardFrame" and node.Name == "Username" then
            if cardBelongsToLocalPlayer(node.Text) then
                protAttach(node, "card_username")
            end
            return
        end
        -- Só altera a linha da tabela quando o contêiner identifica esta conta.
        local parent = ancestor.Parent
        if parent and (parent.Name == "Scoreboard" or parent.Name == "Leaderboard" or parent.Name == "PlayerList")
            and (ancestor.Name == LP.Name or ancestor.Name == tostring(LP.UserId))
            and (node.Name == "Username" or node.Name == "PlayerName") then
            protAttach(node, "card")
            return
        end
        if ancestor.Name == "Notifications" then
            local text = node.Text or ""
            if plainFind(text, LP.Name) then protAttach(node, "card") end
            return
        end
        ancestor = parent
    end
end
local function protCard()
    local persistent = path(LP:FindFirstChild("PlayerGui"), "Interface", "Persistent")
    if persistent then
        for _, frame in ipairs(persistent:GetChildren()) do
            if frame.Name == "FlashPlayerCardFrame" then
                local u = frame:FindFirstChild("Username", true)
                if u then protCandidate(u) end
            end
        end
    end
end
local function protStart()
    protDisconnect()
    local gui = LP:FindFirstChild("PlayerGui")
    if gui then
        for _, node in ipairs(gui:GetDescendants()) do protCandidate(node) end
        protWatch(gui.DescendantAdded, function(node)
            if node:IsA("TextLabel") then
                protCandidate(node)
                -- Em muitos cards o texto é definido depois da criação do label.
                if node.Name == "Username" and not Prot.labels[node] then
                    local c; c = node:GetPropertyChangedSignal("Text"):Connect(function()
                        if Prot.labels[node] or not node.Parent then c:Disconnect(); Prot.conns[c] = nil; return end
                        protCandidate(node)
                        if Prot.labels[node] then c:Disconnect(); Prot.conns[c] = nil end
                    end)
                    Prot.conns[c] = true
                end
            end
        end)
    end
    local charConn
    local function attachCharacter(char)
        if charConn then charConn:Disconnect() end
        protNametag()
        charConn = char.DescendantAdded:Connect(function(node)
            if node.Name == "Nametag" or node.Name == "PlayerName" or node.Name == "StyleName" or node.Name == "PlayerLvl" or node.Name == "NametagIcon" or node.Name == "EvoStyleName" or node.Name == "UltraStyleName" or node.Name == "LevelIcon" or (node.Name == "Title" and node.Parent and node.Parent.Name == "LevelIcon") or ((node.Name == "Text" or node.Name == "Image") and node.Parent and node.Parent.Name == "NametagIcon") then
                task.defer(protNametag)
            end
        end)
    end
    STATE.onCleanup(function() if charConn then charConn:Disconnect(); charConn = nil end end)
    if LP.Character then attachCharacter(LP.Character) end
    protWatch(LP.CharacterAdded, attachCharacter)
end
local function setProtect(on)
    Cfg.ProtectOn = on and true or false
    if not Cfg.ProtectOn then
        -- Recupera também a nametag que uma sessão anterior já deixou modificada.
        local tag = LP.Character and LP.Character:FindFirstChild("Nametag")
        local label = tag and tag:FindFirstChild("PlayerName")
        local entry = label and Prot.labels[label]
        if entry and entry.original == Cfg.Name then entry.original = LP.Name end
    end
    protRefresh()
    if Cfg.ProtectOn then protCard() end
    if Prot.tabRefresh then Prot.tabRefresh() end
end
protStart()
-- O jogo pode atualizar a nametag após a troca de estilo ou recriação do personagem.
task.spawn(function()
    while mine() do
        if Prot.masteryOn then
            local character = LP.Character
            local tag = character and character:FindFirstChild("Nametag", true)
            local container = tag and tag:FindFirstChild("Container")
            local styleName = container and container:FindFirstChild("StyleName")
            if styleName then protMastery(styleName:FindFirstChild("LevelIcon"), styleName) end
        end
        task.wait(0.25)
    end
end)
STATE.onCleanup(function()
    protDisconnect()
    for label, entry in pairs(Prot.labels) do
        if label.Parent then pcall(function() label.Text = entry.original end) end
    end
    for icon, entry in pairs(Prot.ogRecords) do
        if icon.Parent then pcall(function() icon.Visible = entry.original end) end
    end
    table.clear(Prot.labels)
    table.clear(Prot.ogRecords)
    for instance, fields in pairs(Prot.masteryRecords) do
        if instance.Parent then for field, record in pairs(fields) do pcall(function() instance[field] = record.original end) end end
    end
    table.clear(Prot.masteryRecords)
    for _, copy in pairs(Prot.masteryClones) do pcall(function() copy:Destroy() end) end
    table.clear(Prot.masteryClones)
    for child, entry in pairs(Prot.ogChildRecords) do
        if child.Parent and child.Visible == entry.wanted then pcall(function() child.Visible = entry.original end) end
    end
    table.clear(Prot.ogChildRecords)
    for child, entry in pairs(Prot.styleDecor) do
        if child.Parent then pcall(function() child.Visible = entry.original end) end
    end
    table.clear(Prot.styleDecor)
    Prot.customStyle = false
    for label in pairs(Prot.gradientRecords) do if label.Parent then protStyleGradient(label) end end
    table.clear(Prot.gradientRecords)
end)

-- ============================================================
-- 07 | Aparencia da bola e jerseys
-- ============================================================
local Ball = { clones = {}, saved = {}, follow = {}, conn = nil, folder = nil,
    touchConn = nil, touchConnecting = false, touchGeneration = 0 }

-- O RGB da bola observa somente modelos de bola e suas cópias locais.
local BallRGB = {enabled=false, speed=1, items={}, connection=nil}
function BallRGB.belongs(node)
    local parent=node
    while parent and parent~=workspace do
        if parent.Name=="DaishynLocalBalls" or (parent:IsA("Model") and parent.Name:match("^CLIENT_BALL_")) then return true end
        parent=parent.Parent
    end
    return false
end
function BallRGB.inspect(node)
    if not BallRGB.enabled or BallRGB.items[node] or not BallRGB.belongs(node) then return end
    local sequence=node:IsA("ParticleEmitter") or node:IsA("Beam") or node:IsA("Trail")
    local plain=node:IsA("BasePart") or node:IsA("PointLight") or node:IsA("SpotLight") or node:IsA("SurfaceLight")
    if not (sequence or plain) then return end
    local ok,color=pcall(function() return node.Color end)
    if ok then BallRGB.items[node]={original=color,last=color,sequence=sequence};ColorAnimator.add(BallRGB.tick) end
end
function BallRGB.tick(now)
    if not BallRGB.enabled or not mine() then ColorAnimator.remove(BallRGB.tick);return end
    local color=Color3.fromHSV((now*BallRGB.speed)%1,1,1)
    local sequence=ColorSequence.new(color)
    for node,entry in pairs(BallRGB.items) do
        if not node.Parent or not BallRGB.belongs(node) then BallRGB.items[node]=nil
        else
            local value=entry.sequence and sequence or color
            local ok=pcall(function() node.Color=value end)
            if ok then entry.last=value else BallRGB.items[node]=nil end
        end
    end
    if not next(BallRGB.items) then ColorAnimator.remove(BallRGB.tick) end
end
function BallRGB.set(enabled)
    enabled=enabled==true
    if BallRGB.enabled==enabled then return end
    BallRGB.enabled=enabled
    if enabled then
        BallRGB.connection=workspace.DescendantAdded:Connect(function(node) BallRGB.inspect(node) end)
        for _,root in ipairs(workspace:GetChildren()) do
            if root.Name=="DaishynLocalBalls" or (root:IsA("Model") and root.Name:match("^CLIENT_BALL_")) then
                BallRGB.inspect(root)
                for _,node in ipairs(root:GetDescendants()) do BallRGB.inspect(node) end
            end
        end
    else
        if BallRGB.connection then BallRGB.connection:Disconnect();BallRGB.connection=nil end
        ColorAnimator.remove(BallRGB.tick)
        for node,entry in pairs(BallRGB.items) do
            pcall(function() if node.Parent and node.Color==entry.last then node.Color=entry.original end end)
            BallRGB.items[node]=nil
        end
    end
end
STATE.onCleanup(function() BallRGB.set(false) end)

local function ballStopTouch()
    Ball.touchGeneration += 1
    Ball.touchConnecting = false
    if Ball.touchConn then pcall(function() Ball.touchConn:Disconnect() end); Ball.touchConn = nil end
end
local function ballEnsureTouch()
    if Ball.touchConn or Ball.touchConnecting then return end
    Ball.touchConnecting = true
    local generation = Ball.touchGeneration
    task.spawn(function()
        for _ = 1, 60 do
            if not mine() or generation ~= Ball.touchGeneration or not next(Ball.follow) then
                if generation == Ball.touchGeneration then Ball.touchConnecting = false end
                return
            end
            local connected, conn = pcall(function()
                local knit = require(RS.Packages.Knit)
                local service = knit.GetService("BallService")
                return service.BallTouched:Connect(function(_, ballId, hitType)
                    if not mine() or ballId == nil then return end
                    for model, record in pairs(Ball.follow) do
                        local id = model:GetAttribute("ServerId")
                        if id ~= nil and tostring(id) == tostring(ballId) and record.item and record.maid and record.clone.Parent then
                            local ok, err = pcall(record.lib.playerHit,
                                {Item = record.item, Ball = record.clone, Maid = record.maid}, hitType)
                            if not ok then warn("[Daishyn] Efeito de toque da bola: " .. tostring(err)) end
                        end
                    end
                end)
            end)
            if connected and conn then
                if generation ~= Ball.touchGeneration or not mine() then conn:Disconnect(); return end
                Ball.touchConn = conn; Ball.touchConnecting = false; return
            end
            task.wait(0.5)
        end
        if generation == Ball.touchGeneration then Ball.touchConnecting = false end
        warn("[Daishyn] Evento de toque da bola indisponível.")
    end)
end
local function ballRestoreOne(model)
    local record = Ball.follow[model]
    Ball.follow[model] = nil
    if record and record.addedConnection then record.addedConnection:Disconnect() end
    if record and record.maid then pcall(function() record.maid:Destroy() end) end
    local c = Ball.clones[model]
    if c then c:Destroy(); Ball.clones[model] = nil end
    local saved = Ball.saved[model]
    if saved then
        for inst, d in pairs(saved) do
            if inst.Parent then pcall(function() if inst[d.field] == d.applied then inst[d.field] = d.value end end) end
        end
        Ball.saved[model] = nil
    end
    if not next(Ball.follow) then
        if Ball.conn then Ball.conn:Disconnect(); Ball.conn=nil end
        ballStopTouch()
    end
end

local function ballRestoreAll()
    if Ball.conn then Ball.conn:Disconnect(); Ball.conn=nil end
    local models={}
    for m in pairs(Ball.saved) do models[m]=true end
    for m in pairs(Ball.clones) do models[m]=true end
    for m in pairs(models) do ballRestoreOne(m) end
    if Ball.folder then Ball.folder:Destroy(); Ball.folder=nil end
end

local function ballApply(model)
    if not mine() or not model or not model.Parent then return end
    local folder = path(RS:FindFirstChild("Assets"), "Ball")
    local template = folder and folder:FindFirstChild(Cfg.Ball)
    local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
    if not template or not part or not (template:IsA("Model") or template:IsA("BasePart")) then return end
    ballRestoreOne(model)
    local clone
    local ok,err=pcall(function()
        clone=template:Clone()
        assert(clone,"Asset não clonável")
        clone.Name="DaishynBall"
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("LuaSourceContainer") or d:IsA("Constraint") or d:IsA("JointInstance") then d:Destroy() end
        end
        local parts={}
        if clone:IsA("BasePart") then parts[#parts+1]=clone end
        for _,d in ipairs(clone:GetDescendants()) do if d:IsA("BasePart") then parts[#parts+1]=d end end
        assert(#parts>0,"Asset sem geometria")
        local main=clone:IsA("Model") and clone.PrimaryPart or (clone:IsA("BasePart") and clone or nil)
        if not main then
            local best
            for _,p in ipairs(parts) do
                local sz=p.Size; local score=sz.X*sz.Y*sz.Z
                if p:IsA("Part") and p.Shape==Enum.PartType.Ball then score=score*6 end
                if not best or score>best then main,best=p,score end
            end
        end
        local offset=clone:GetPivot():ToObjectSpace(main.CFrame):Inverse()
        for _,p in ipairs(parts) do
            p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.Massless=true; p.CastShadow=false
        end
        clone:PivotTo(part.CFrame*offset)
        if not Ball.folder or not Ball.folder.Parent then
            Ball.folder=Instance.new("Folder"); Ball.folder.Name="DaishynLocalBalls"; Ball.folder.Parent=workspace
        end
        clone.Parent=Ball.folder
        Ball.clones[model]=clone
        Ball.saved[model]={}
        local function hide(inst,field,value)
            Ball.saved[model][inst]={field=field,value=inst[field],applied=value}
            inst[field]=value
        end
        local function hideOriginal(d)
            if not Ball.saved[model] or Ball.saved[model][d] then return end
            if d:IsA("BasePart") then hide(d,"LocalTransparencyModifier",1)
            elseif d:IsA("Decal") or d:IsA("Texture") then hide(d,"Transparency",1)
            elseif d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then hide(d,"Enabled",false) end
        end
        for _, d in ipairs(model:GetDescendants()) do hideOriginal(d) end
        -- A bola original fica invisível; espelha seu Highlight na skin local.
        local touchHighlight = Instance.new("Highlight")
        touchHighlight.Name = "DaishynBallTouchHighlight"
        touchHighlight.Enabled = false
        touchHighlight.Adornee = clone
        touchHighlight.Parent = clone
        local record = {clone=clone,part=part,offset=offset,highlight=touchHighlight, highlightAt=0}
        Ball.follow[model] = record
        record.addedConnection=model.DescendantAdded:Connect(function(d) if Ball.saved[model] then pcall(hideOriginal,d) end end)
        -- PlayerHit do item selecionado é executado na cópia visível, com limpeza própria.
        local found, lib, item, maid = pcall(function()
            local itemModule = require(RS.Content.Item)
            local ballLib = require(RS.Common.BallLib)
            local maidClass = require(RS.Packages.Maid)
            return ballLib, itemModule:Get(template.Name), maidClass.new()
        end)
        if found then
            if type(lib) == "table" and type(lib.playerHit) == "function" and item and maid then
                record.lib, record.item, record.maid = lib, item, maid
            elseif maid then pcall(function() maid:Destroy() end) end
        else
            warn("[Daishyn] Não foi possível preparar o efeito de toque da skin: " .. tostring(lib))
        end
    end)
    if not ok then
        if clone and Ball.clones[model]~=clone then clone:Destroy() end
        ballRestoreOne(model); warn("[Daishyn] Ball visual: "..tostring(err)); return
    end
    ballEnsureTouch()
    if not Ball.conn then
        Ball.conn=RunService.RenderStepped:Connect(function()
            if not mine() then return end
            local expired={}
            for m, record in pairs(Ball.follow) do
                if m.Parent and record.part.Parent and record.clone.Parent then
                    record.clone:PivotTo(record.part.CFrame*record.offset)
                    local now = os.clock()
                    if now >= record.highlightAt then
                        record.highlightAt = now + 0.1
                        local source, bestScore
                        for _, node in ipairs(m:GetDescendants()) do
                            if node:IsA("Highlight") and node.Enabled then
                                local score = (1 - node.FillTransparency) * 3 + (1 - node.OutlineTransparency)
                                if node.FillColor.R > node.FillColor.G * 1.3 and node.FillColor.R > node.FillColor.B * 1.3 then score += 2 end
                                if not bestScore or score > bestScore then source, bestScore = node, score end
                            end
                        end
                        local target = record.highlight
                        if source then
                            target.FillColor = source.FillColor
                            target.FillTransparency = source.FillTransparency
                            target.OutlineColor = source.OutlineColor
                            target.OutlineTransparency = source.OutlineTransparency
                            target.DepthMode = source.DepthMode
                            target.Enabled = true
                        else target.Enabled = false end
                    end
                else expired[#expired+1]=m end
            end
            for _,m in ipairs(expired) do ballRestoreOne(m) end
        end)
    end
end

local function ballApplyAll()
    ballRestoreAll()
    if not (Cfg.BallOn or Cfg.BallRandom) or not mine() then return end
    for _, m in ipairs(workspace:GetChildren()) do
        if m:IsA("Model") and m.Name:match("^CLIENT_BALL_") then pcall(ballApply,m) end
    end
end
STATE.onCleanup(ballRestoreAll)

local Jersey = { saved = setmetatable({}, { __mode = "k" }), skin = setmetatable({}, { __mode = "k" }), team = nil, teamOverride = nil }
local function jerseyTeams(name)
    local result = {"Automática"}
    local assets = path(RS:FindFirstChild("Assets"), "Jersey", name)
    if assets then
        local variants = {}
        for _, item in ipairs(assets:GetChildren()) do
            if (item:IsA("Folder") or item:IsA("Model")) and item.Name:match(" Team$")
                and (item:FindFirstChildWhichIsA("Shirt") or item:FindFirstChildWhichIsA("Pants")) then
                variants[#variants + 1] = item.Name
            end
        end
        table.sort(variants)
        for _, name in ipairs(variants) do result[#result + 1] = name end
    end
    return result
end

local function jerseyClear(char)
    for _, v in ipairs(char:GetChildren()) do
        if v.Name == "JerseyFront" or v.Name == "JerseyBack" or v.Name == "_jerseyInstances"
            or v:IsA("Clothing") or v:IsA("ShirtGraphic") then
            v:Destroy()
        end
    end
end

local function jerseyRestoreSkin(char)
    local saved = char and Jersey.skin[char]
    if not saved then return end
    for instance, properties in pairs(saved) do
        if instance.Parent then
            for field, data in pairs(properties) do
                pcall(function() if instance[field] == data.applied then instance[field] = data.original end end)
            end
        end
    end
    Jersey.skin[char] = nil
end
local function jerseyMatchSkin(char)
    local saved = Jersey.skin[char]
    if not saved then saved = {}; Jersey.skin[char] = saved end
    local body = char:FindFirstChildOfClass("BodyColors")
    local leftArm = char:FindFirstChild("LeftUpperArm") or char:FindFirstChild("Left Arm")
    local rightArm = char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm")
    local function assign(instance, field, color)
        if not instance or not color then return end
        saved[instance] = saved[instance] or {}
        local entry = saved[instance][field]
        if not entry then entry = {original = instance[field]}; saved[instance][field] = entry end
        entry.applied = color
        instance[field] = color
    end
    local leftColor = leftArm and leftArm:IsA("BasePart") and leftArm.Color or (body and body.LeftArmColor3)
    local rightColor = rightArm and rightArm:IsA("BasePart") and rightArm.Color or (body and body.RightArmColor3)
    for _, name in ipairs({"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "Left Leg"}) do
        local part = char:FindFirstChild(name); if part and part:IsA("BasePart") then assign(part, "Color", leftColor) end
    end
    for _, name in ipairs({"RightUpperLeg", "RightLowerLeg", "RightFoot", "Right Leg"}) do
        local part = char:FindFirstChild(name); if part and part:IsA("BasePart") then assign(part, "Color", rightColor) end
    end
    if body then assign(body, "LeftLegColor3", leftColor); assign(body, "RightLegColor3", rightColor) end
end
local function jerseyRestore()
    local char = LP.Character
    jerseyRestoreSkin(char)
    local saved = char and Jersey.saved[char]
    Jersey.team = nil
    if not saved then return end
    jerseyClear(char)
    for _, item in ipairs(saved) do
        local c = item:Clone()
        if c:IsA("SurfaceGui") then c.Adornee = char:FindFirstChild("UpperTorso") end
        c.Parent = char
    end
    Jersey.saved[char] = nil
end

-- Resolve o estilo real pelo estado/atributos do jogo, sem usar o texto falsificado da nametag.
local function jerseyCurrentStyle()
    local folder = path(RS, "Content", "Style")
    if not folder then return nil end
    local candidate
    for _, name in ipairs({"Gamplay_Style", "Gameplay_Style"}) do
        local value = LP:GetAttribute(name)
        if type(value) == "string" and value ~= "" then candidate = value; break end
    end
    if not candidate then
        local module = path(RS, "Common", "State")
        local ok, state = pcall(function() return require(module) end)
        if ok and type(state) == "table" and type(state.get) == "function" and state.Id and state.Id.Game then
            local found, value = pcall(state.get, LP, state.Id.Game, "Style", nil)
            if found and type(value) == "string" and value ~= "" then candidate = value end
        end
    end
    if not candidate then return nil end
    candidate = candidate:match("%(([^()]*)%)%s*$") or candidate
    local base = candidate:gsub("%d+$", "")
    local candidates = {candidate}
    if base ~= candidate and base ~= "" then candidates[#candidates + 1] = base end
    local function valid(value)
        return type(value) == "table" and type(value.DisplayName) == "string" and value.Number ~= nil
    end
    for _, id in ipairs(candidates) do
        local item = folder:FindFirstChild(id)
        if item and item:IsA("ModuleScript") then
            local ok, data = pcall(require, item)
            if ok and valid(data) then return data end
        end
    end
    local ok, catalog = pcall(require, folder)
    if ok and type(catalog) == "table" and type(catalog.Get) == "function" then
        for _, id in ipairs(candidates) do
            local found, data = pcall(function() return catalog:Get(id) end)
            if found and valid(data) then return data end
        end
    end
    return nil
end
local function jerseyRefreshStyle()
    if not Cfg.JerseyOn or not mine() then return end
    local data, character = jerseyCurrentStyle(), LP.Character
    if not data or not character then return end
    for _, name in ipairs({"JerseyFront", "JerseyBack"}) do
        local root = character:FindFirstChild(name)
        if root then
            local style = root:FindFirstChild("StyleName", true)
            local number = root:FindFirstChild("PlayerNumber", true)
            if style and style:IsA("TextLabel") then style.Text = data.DisplayName:upper() end
            if number and number:IsA("TextLabel") then number.Text = tostring(data.Number) end
        end
    end
end
for _, attribute in ipairs({"Gamplay_Style", "Gameplay_Style"}) do
    STATE.connect(LP:GetAttributeChangedSignal(attribute), function()
        task.defer(jerseyRefreshStyle)
    end)
end

local function jerseyApply()
    local char = LP.Character
    if not char or not char:FindFirstChild("UpperTorso") then return false end
    local jerseyAssets = path(Assets, "Jersey")
    if not jerseyAssets then return false end

    if not Jersey.saved[char] then
        local keep = {}
        for _, v in ipairs(char:GetChildren()) do
            if v.Name == "JerseyFront" or v.Name == "JerseyBack" or v:IsA("Clothing") or v:IsA("ShirtGraphic") then
                table.insert(keep, v:Clone())
            end
        end
        Jersey.saved[char] = keep
    end

    local function findTeam()
        local shirt = char:FindFirstChildOfClass("Shirt")
        if not shirt then return nil end
        for _, group in ipairs(jerseyAssets:GetChildren()) do
            for _, team in ipairs(group:GetChildren()) do
                local s = team:FindFirstChild("Shirt")
                if s and s:IsA("Shirt") and s.ShirtTemplate == shirt.ShirtTemplate then
                    return team.Name
                end
            end
        end
        return nil
    end

    local okReq, tool = pcall(require, path(RS, "Tools", "Jersey"))
    if not okReq or type(tool) ~= "table" or not tool.set then return false end

    local team = Jersey.teamOverride or Jersey.team or findTeam()
    if Jersey.teamOverride then
        local asset = jerseyAssets:FindFirstChild(Cfg.Jersey)
        if not asset or not asset:FindFirstChild(Jersey.teamOverride) then
            warn("[Daishyn Zoom] Cor indisponível para a camisa selecionada.")
            return false
        end
    end
    Jersey.team = team
    local style = jerseyCurrentStyle()
    local args = {Player = LP, Character = char, Id = Cfg.Jersey, TeamName = team}
    if style then args.Name = style.DisplayName:upper(); args.Number = tostring(style.Number) end
    local ok, err = pcall(tool.set, args)
    if not ok then
        warn("[Daishyn] jersey apply failed: " .. tostring(err))
        return false
    end
    Jersey.team = Jersey.team or findTeam()
    -- O módulo do jogo nem sempre aplica a calça da variação escolhida.
    -- Copia a calça existente do mesmo asset, preservando a restauração salva.
    local group = jerseyAssets:FindFirstChild(Cfg.Jersey)
    local variant = group and team and group:FindFirstChild(team)
    local sourcePants = variant and variant:FindFirstChildWhichIsA("Pants")
    local pantsId = sourcePants and sourcePants.PantsTemplate or ""
    if Cfg.Jersey == "PajamasJersey" and team == "White Team" then
        pantsId = "rbxassetid://118575272229757"
    end
    if LP.Character == char and Cfg.JerseyOn and mine() then
        if pantsId ~= "" then
            local pants = char:FindFirstChildOfClass("Pants")
            if pants then
                pants.PantsTemplate = pantsId
            elseif sourcePants then
                local copy = sourcePants:Clone()
                copy.PantsTemplate = pantsId
                copy.Parent = char
            else
                local copy = Instance.new("Pants")
                copy.PantsTemplate = pantsId
                copy.Parent = char
            end
        end
        -- Algumas variantes, como Pajamas White, não incluem os SurfaceGuis
        -- com nome e número. Reaproveita os da mesma camisa sem alterar a roupa.
        if Cfg.Jersey == "PajamasJersey" and team == "White Team" and style and group then
            for _, surfaceName in ipairs({"JerseyFront", "JerseyBack"}) do
                if not char:FindFirstChild(surfaceName) then
                    local template
                    local preferred = group:FindFirstChild("Black Team")
                    if preferred then template = preferred:FindFirstChild(surfaceName) end
                    if not (template and template:IsA("SurfaceGui")) then
                        template = nil
                        for _, other in ipairs(group:GetChildren()) do
                            local candidate = other:FindFirstChild(surfaceName)
                            if candidate and candidate:IsA("SurfaceGui") then template = candidate; break end
                        end
                    end
                    if template then
                        local copy = template:Clone()
                        copy.Adornee = char:FindFirstChild("UpperTorso")
                        local styleLabel = copy:FindFirstChild("StyleName", true)
                        local numberLabel = copy:FindFirstChild("PlayerNumber", true)
                        if styleLabel and styleLabel:IsA("TextLabel") then styleLabel.Text = style.DisplayName:upper() end
                        if numberLabel and numberLabel:IsA("TextLabel") then numberLabel.Text = tostring(style.Number) end
                        copy.Parent = char
                    else
                        warn("[Daishyn] Não achei " .. surfaceName .. " em outra variante da Pajamas.")
                    end
                end
            end
        end
        jerseyMatchSkin(char)
        jerseyRefreshStyle()
    end
    return true
end

STATE.connect(LP.CharacterAdded, function(char)
    Jersey.team = nil
    if char:WaitForChild("UpperTorso", 10) and Cfg.JerseyOn and mine() then
        task.wait(1)
        if Cfg.JerseyOn and mine() then jerseyApply() end
    end
end)
STATE.onCleanup(function() pcall(jerseyRestore) end)

-- Sincronização experimental de jerseys: só afeta a apresentação no cliente.
SyncJersey = {enabled = true, socket = nil, socketConns = {}, peers = {}, saved = {}, revision = 0, last = "", status = "Aguardando conexão"}
do
    local function clean(character)
        for _, child in ipairs(character:GetChildren()) do
            if child.Name == "JerseyFront" or child.Name == "JerseyBack" or child.Name == "_jerseyInstances"
                or child:IsA("Clothing") or child:IsA("ShirtGraphic") then child:Destroy() end
        end
    end
    function SyncJersey.restore(id)
        local record = SyncJersey.saved[id]
        SyncJersey.saved[id] = nil
        if not record then return end
        if record.character and record.character.Parent then
            clean(record.character)
            for _, copy in ipairs(record.items) do
                if copy:IsA("SurfaceGui") then copy.Adornee = record.character:FindFirstChild("UpperTorso") end
                copy.Parent = record.character
            end
        else
            for _, copy in ipairs(record.items) do copy:Destroy() end
        end
    end
    function SyncJersey.restoreAll()
        local ids = {}; for id in pairs(SyncJersey.saved) do ids[#ids + 1] = id end
        for _, id in ipairs(ids) do SyncJersey.restore(id) end
    end
    function SyncJersey.apply(id)
        local data = SyncJersey.peers[id]
        if not data or not data.enabled then SyncJersey.restore(id); return end
        local player = Players:GetPlayerByUserId(id)
        if not player or player == LP then return end
        local character = player.Character
        if not character or not character:FindFirstChild("UpperTorso") then return end
        local group = path(RS, "Assets", "Jersey", data.jersey)
        if not group or not group:FindFirstChild(data.team) then return end
        local record = SyncJersey.saved[id]
        if record and record.character ~= character then SyncJersey.restore(id); record = nil end
        if record and record.key == data.jersey .. "|" .. data.team then return end
        if not record then
            record = {character = character, items = {}}
            for _, child in ipairs(character:GetChildren()) do
                if child.Name == "JerseyFront" or child.Name == "JerseyBack" or child.Name == "_jerseyInstances"
                    or child:IsA("Clothing") or child:IsA("ShirtGraphic") then
                    local ok, copy = pcall(function() return child:Clone() end)
                    if ok and copy then record.items[#record.items + 1] = copy end
                end
            end
            SyncJersey.saved[id] = record
        end
        local module = path(RS, "Tools", "Jersey")
        local ok, tool = pcall(function() return require(module) end)
        if not ok or type(tool) ~= "table" or type(tool.set) ~= "function" then return end
        local applied, err = pcall(tool.set, {Player = player, Character = character, Id = data.jersey, TeamName = data.team})
        if applied then record.key = data.jersey .. "|" .. data.team
        else warn("[Daishyn Sync] Camisa: " .. tostring(err)); SyncJersey.restore(id) end
    end
    function SyncJersey.disconnect()
        SyncJersey.revision += 1
        for _, conn in ipairs(SyncJersey.socketConns) do pcall(function() conn:Disconnect() end) end
        table.clear(SyncJersey.socketConns)
        local socket = SyncJersey.socket; SyncJersey.socket = nil
        if socket then pcall(function() socket:Close() end) end
        SyncJersey.last = ""; SyncJersey.lastIdentity = ""; SyncJersey.lastCard = ""; SyncJersey.lastSkin = nil; if SyncJersey.clearSkins then SyncJersey.clearSkins() end; table.clear(SyncJersey.peers); SyncJersey.restoreAll()
        if SyncJersey.cardPeers then table.clear(SyncJersey.cardPeers) end
        if SyncJersey.restoreAllIdentity then SyncJersey.restoreAllIdentity() end
        if SyncJersey.identities then table.clear(SyncJersey.identities) end
        if Prot.tabRefresh then Prot.tabRefresh() end
    end
    function SyncJersey.send(data)
        local socket = SyncJersey.socket
        if not socket then return false end
        local ok, json = pcall(HttpService.JSONEncode, HttpService, data)
        if not ok then return false end
        return pcall(function() socket:Send(json) end)
    end
    function SyncJersey.sendScore(effect, position)
        if not SyncJersey.enabled or type(effect) ~= "string" or #effect > 80
            or typeof(position) ~= "Vector3" or not effect:match("^[%w_ %-]+$") then return end
        local t = os.clock()
        if SyncJersey.lastScore and t - SyncJersey.lastScore < 0.75 then return end
        local settings = FXPalette.settings[effect]
        local color = settings and settings.enabled and (settings.choice == "Personalizada" and settings.custom or FXPalette.colors[settings.choice])
        local rgb
        if typeof(color) == "Color3" then
            rgb = {math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5)}
        end
        if SyncJersey.send({type = "score", effect = effect, position = {position.X, position.Y, position.Z}, noInteraction = FX.noInteraction == true, color = rgb}) then
            SyncJersey.lastScore = t
        end
    end
    function SyncJersey.playScore(id, msg)
        if not SyncJersey.enabled or type(msg.effect) ~= "string"
            or #msg.effect > 80 or not msg.effect:match("^[%w_ %-]+$") or type(msg.position) ~= "table" then return end
        local player = Players:GetPlayerByUserId(id)
        local character = player and player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local x, y, z = msg.position[1], msg.position[2], msg.position[3]
        if not root or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number"
            or x ~= x or y ~= y or z ~= z or math.abs(x) > 100000 or math.abs(y) > 100000 or math.abs(z) > 100000 then return end
        local position = Vector3.new(x, y, z)
        if (root.Position - position).Magnitude > 500 then return end
        local module = path(RS, "Assets", "ScoreEffect", msg.effect)
        if not module then return end
        -- Aplica a cor recebida apenas durante a criação local do efeito.
        local rgb = msg.color
        if type(rgb) == "table" and #rgb == 3 and not FX.busy then
            local valid = true
            for i = 1, 3 do
                local n = rgb[i]
                if type(n) ~= "number" or n ~= n or n < 0 or n > 255 or n % 1 ~= 0 then valid = false; break end
            end
            if valid then
                local previousSetting = FXPalette.settings[msg.effect]
                FXPalette.settings[msg.effect] = {enabled = true, choice = "Personalizada", custom = Color3.fromRGB(rgb[1], rgb[2], rgb[3])}
                local painted, paintError = pcall(FXPalette.apply, msg.effect)
                FXPalette.settings[msg.effect] = previousSetting
                if painted then
                    local revision = FXPalette.revision
                    task.delay(0.5, function()
                        if FXPalette.revision == revision then FXPalette.restore() end
                    end)
                else
                    FXPalette.restore()
                    warn("[Daishyn Sync] Cor: " .. tostring(paintError))
                end
            end
        end
        SyncJersey.lastScoreReceived = SyncJersey.lastScoreReceived or {}
        SyncJersey.lastScoreReceived[id] = os.clock()
        local noInteraction = msg.noInteraction == true or FX.noInteraction
        if noInteraction and msg.effect == "SupernovaScoreEffect" then
            local play = loadSafeSupernova(module)
            if not play then warn("[Daishyn Sync] Supernova sem interação indisponível."); return end
            FX.playObservedAudio(msg.effect, position, true)
            task.spawn(function() local ok, err = pcall(play, position); if not ok then warn("[Daishyn Sync] Supernova: " .. tostring(err)) end end)
            return
        end
        if noInteraction and (msg.effect == "GreenEnergyScoreEffect" or msg.effect == "BlackHoleScoreEffect"
            or msg.effect == "TimeStopperScoreEffect" or msg.effect == "TimeStopperEasterScoreEffect") then
            local maidModule = path(RS, "Packages", "Maid")
            local okMaid, maidClass = pcall(function() return require(maidModule) end)
            if not okMaid or type(maidClass) ~= "table" or type(maidClass.new) ~= "function" then return end
            local made, maid = pcall(maidClass.new)
            if not made or not maid then return end
            FX.greenMaids[maid] = true
            local ok, err
            if msg.effect == "GreenEnergyScoreEffect" or msg.effect == "BlackHoleScoreEffect" then
                local okLib, lib = pcall(function() return require(module:FindFirstChild("Lib")) end)
                if okLib and type(lib) == "table" and type(lib.PlayEffect) == "function" then
                    ok, err = pcall(lib.PlayEffect, maid, {Position = position, CanCameraShake = true, ShakeCamera = true, IsPreview = true})
                else ok, err = false, "Biblioteca do efeito indisponível" end
            else
                local okModule, effect = pcall(require, module)
                if okModule and type(effect) == "table" and type(effect.Execute) == "function" then
                    ok, err = pcall(effect.Execute, {Context = {Maid = maid, Origin = position, IsPreview = true}})
                else ok, err = false, "Módulo de efeito indisponível" end
            end
            if ok then
                FX.playObservedAudio(msg.effect, position, true)
                task.delay(30, function() if FX.greenMaids[maid] then FX.greenMaids[maid] = nil; pcall(function() maid:Destroy() end) end end)
            else
                FX.greenMaids[maid] = nil; pcall(function() maid:Destroy() end)
                warn("[Daishyn Sync] Efeito sem interação: " .. tostring(err))
            end
            return
        end
        if not firesignal or not HitGround then return end
        SyncJersey.expectedEffects = SyncJersey.expectedEffects or {}
        SyncJersey.expectedEffects[id] = {effect = msg.effect, untilTime = os.clock() + 1}
        local previous = FX.selfFiring
        FX.selfFiring = true
        local ok, err = pcall(firesignal, HitGround.OnClientEvent, position, true, false, 5, msg.effect, character,
            Vector3.new(-0.0000020885916001134, 1, -0.000004710930170404))
        FX.selfFiring = previous
        if not ok then warn("[Daishyn Sync] Efeito: " .. tostring(err)) end
    end
    function SyncJersey.snapshot()
        if not Cfg.JerseyOn then return {type = "jersey", enabled = false} end
        local team = Jersey.teamOverride or Jersey.team
        local group = path(RS, "Assets", "Jersey", Cfg.Jersey)
        if group and (not team or not group:FindFirstChild(team)) then
            for _, child in ipairs(group:GetChildren()) do
                if child.Name:match(" Team$") then team = child.Name; break end
            end
        end
        if not group or not team or not group:FindFirstChild(team) then return nil end
        return {type = "jersey", enabled = true, jersey = Cfg.Jersey, team = team}
    end
    function SyncJersey.connect()
        if not SyncJersey.enabled or SyncJersey.socket or game.JobId == "" then return end
        local api = WebSocket or websocket or (syn and syn.websocket)
        if type(api) ~= "table" or type(api.connect) ~= "function" then SyncJersey.status = "Executor sem WebSocket"; return end
        SyncJersey.status = "Conectando"
        local ok, socket = pcall(api.connect, "wss://daishyn-sync.onrender.com")
        if not ok or not socket or not mine() or not SyncJersey.enabled then
            if ok and socket then pcall(function() socket:Close() end) end
            SyncJersey.status = "Conexão indisponível"; return
        end
        SyncJersey.revision += 1
        local revision = SyncJersey.revision
        SyncJersey.socket = socket; SyncJersey.last = ""
        local connected, err = pcall(function()
            SyncJersey.socketConns[#SyncJersey.socketConns + 1] = socket.OnMessage:Connect(function(raw)
                if revision ~= SyncJersey.revision or type(raw) ~= "string" or #raw > 2048 then return end
                local decoded, msg = pcall(HttpService.JSONDecode, HttpService, raw)
                if not decoded or type(msg) ~= "table" then return end
                if msg.type == "ready" then SyncJersey.status = "Conectado"; SyncJersey.last = ""; SyncJersey.lastIdentity = ""; SyncJersey.lastCard = ""; return end
                local id = msg.userId
                if type(id) ~= "number" or id ~= math.floor(id) or id <= 0 or id == LP.UserId then return end
                if msg.type == "leave" then
                    SyncJersey.peers[id] = nil; SyncJersey.restore(id)
                    if SyncJersey.cardPeers then SyncJersey.cardPeers[id] = nil end
                    if SyncJersey.identities then SyncJersey.identities[id] = nil end
                    if SyncJersey.restoreIdentity then SyncJersey.restoreIdentity(id) end
                    if SyncJersey.removeSkin then SyncJersey.removeSkin(id) end
                    if Prot.tabRefresh then Prot.tabRefresh() end
                    return
                end
                if msg.type == "skin" then
                    if type(msg.avatarId) ~= "number" or msg.avatarId ~= math.floor(msg.avatarId) or msg.avatarId < 0 or msg.avatarId > 9007199254740991 then return end
                    if SyncJersey.receiveSkin then SyncJersey.receiveSkin(id, msg.avatarId) end
                    return
                end
                if msg.type == "score" then SyncJersey.playScore(id, msg); return end
                if msg.type == "card" and SyncJersey.cardPeers then
                    if type(msg.enabled) ~= "boolean" or type(msg.card) ~= "string" or #msg.card > 80
                        or (msg.card ~= "" and not msg.card:match("^[%w_ %-]+$")) or type(msg.ranked) ~= "boolean"
                        or type(msg.wins) ~= "number" or msg.wins ~= math.floor(msg.wins) or msg.wins < 0 or msg.wins > 999999999
                        or type(msg.losses) ~= "number" or msg.losses ~= math.floor(msg.losses) or msg.losses < 0 or msg.losses > 999999999
                        or type(msg.rank) ~= "number" or msg.rank ~= math.floor(msg.rank) or msg.rank < -1 or msg.rank > 17 then return end
                    SyncJersey.cardPeers[id] = {enabled=msg.enabled, card=msg.card, ranked=msg.ranked, wins=msg.wins, losses=msg.losses, rank=msg.rank}
                    return
                end
                if msg.type == "identity" and SyncJersey.identities then
                    if (msg.og ~= -1 and msg.og ~= 0 and msg.og ~= 1) or type(msg.name) ~= "string" or #msg.name > 80
                        or type(msg.style) ~= "string" or #msg.style > 80 or type(msg.level) ~= "string" or #msg.level > 6
                        or (msg.level ~= "" and not msg.level:match("^%d+$")) or type(msg.rank) ~= "string" or #msg.rank > 40
                        or type(msg.streak) ~= "number" or msg.streak ~= math.floor(msg.streak) or msg.streak < -1 or msg.streak > 999999999 then return end
                    local mastery = msg.mastery
                    if mastery ~= nil then
                        if type(mastery) ~= "table" or type(mastery.enabled) ~= "boolean" or type(mastery.level) ~= "string"
                            or #mastery.level > 18 or not mastery.level:match("^%d+$") or type(mastery.color) ~= "table" or #mastery.color ~= 3 then return end
                        for _, n in ipairs(mastery.color) do
                            if type(n) ~= "number" or n ~= math.floor(n) or n < 0 or n > 255 then return end
                        end
                    end
                    SyncJersey.restoreIdentity(id)
                    SyncJersey.identities[id] = {mastery=mastery, og=msg.og, name=msg.name, style=msg.style, level=msg.level, rank=msg.rank, streak=msg.streak,
                        replaceEffect = msg.replaceEffect == true, noInteraction = msg.noInteraction == true}
                    SyncJersey.applyIdentity(id)
                    if Prot.tabRefresh then Prot.tabRefresh() end
                    return
                end
                if msg.type ~= "jersey" or type(msg.enabled) ~= "boolean" then return end
                if msg.enabled and (type(msg.jersey) ~= "string" or #msg.jersey > 80 or not msg.jersey:match("^[%w_ %-]+$")
                    or type(msg.team) ~= "string" or #msg.team > 80 or not msg.team:match("^[%w_ %-]+$")) then return end
                SyncJersey.peers[id] = {enabled = msg.enabled, jersey = msg.jersey, team = msg.team}
                SyncJersey.apply(id)
            end)
            SyncJersey.socketConns[#SyncJersey.socketConns + 1] = socket.OnClose:Connect(function()
                if revision ~= SyncJersey.revision then return end
                SyncJersey.status = "Desconectado; tentando novamente"
                SyncJersey.disconnect()
            end)
        end)
        if not connected then warn("[Daishyn Sync] WebSocket: " .. tostring(err)); SyncJersey.disconnect(); return end
        if not SyncJersey.send({type = "hello", jobId = game.JobId, userId = LP.UserId}) then SyncJersey.disconnect() end
    end
    function SyncJersey.setEnabled(value)
        SyncJersey.enabled = value == true
        if not SyncJersey.enabled then SyncJersey.status = "Desligado"; SyncJersey.disconnect() end
    end
    STATE.connect(Players.PlayerRemoving, function(player)
        SyncJersey.peers[player.UserId] = nil; SyncJersey.restore(player.UserId)
        if SyncJersey.cardPeers then SyncJersey.cardPeers[player.UserId] = nil end
        if SyncJersey.identities then SyncJersey.identities[player.UserId] = nil end
        if SyncJersey.restoreIdentity then SyncJersey.restoreIdentity(player.UserId) end
        if SyncJersey.removeSkin then SyncJersey.removeSkin(player.UserId) end
    end)
    task.spawn(function()
        local retries = 0
        while mine() do
            if SyncJersey.enabled then
                if not SyncJersey.socket then
                    retries += 1
                    if retries >= 5 then retries = 0; SyncJersey.connect() end
                else
                    local snapshot = SyncJersey.snapshot()
                    if snapshot then
                        local ok, json = pcall(HttpService.JSONEncode, HttpService, snapshot)
                        if ok and json ~= SyncJersey.last then
                            if SyncJersey.send(snapshot) then SyncJersey.last = json end
                        end
                    end
                    if SyncJersey.skinSnapshot then
                        local skin = SyncJersey.skinSnapshot()
                        if skin.avatarId ~= SyncJersey.lastSkin and SyncJersey.send(skin) then SyncJersey.lastSkin = skin.avatarId end
                    end
                    if SyncJersey.refreshSkins then SyncJersey.refreshSkins() end
                    if SyncJersey.identitySnapshot then
                        local identity = SyncJersey.identitySnapshot()
                        local ok, json = pcall(HttpService.JSONEncode, HttpService, identity)
                        if ok and json ~= SyncJersey.lastIdentity and SyncJersey.send(identity) then SyncJersey.lastIdentity = json end
                    end
                    if SyncJersey.cardSnapshot then
                        local card = SyncJersey.cardSnapshot()
                        local ok, json = pcall(HttpService.JSONEncode, HttpService, card)
                        if ok and json ~= SyncJersey.lastCard and SyncJersey.send(card) then SyncJersey.lastCard = json end
                    end
                    for id in pairs(SyncJersey.peers) do pcall(SyncJersey.apply, id) end
                    if SyncJersey.identities and SyncJersey.applyIdentity then
                        for id in pairs(SyncJersey.identities) do pcall(SyncJersey.applyIdentity, id) end
                    end
                end
            end
            task.wait(0.25)
        end
    end)
    STATE.onCleanup(function() SyncJersey.enabled = false; SyncJersey.disconnect() end)
end

-- Troca visual local: intercepta o efeito nativo somente quando o autor usa
-- substituição no Daishyn; libera uma reprodução identificada do próprio script.
do
    local module, original, wrapper
    local function install()
        local controllers = game:GetService("ReplicatedFirst"):FindFirstChild("Controllers")
        local effectController = controllers and controllers:FindFirstChild("EffectController")
        local scriptModule = effectController and effectController:FindFirstChild("ScoreEffect")
        if not scriptModule then return false end
        local ok, result = pcall(require, scriptModule)
        if not ok or type(result) ~= "table" or type(result.play) ~= "function" then return false end
        module, original = result, result.play
        wrapper = function(data, ...)
            if type(data) ~= "table" or data.IsPreview or typeof(data.Character) ~= "Instance" then return original(data, ...) end
            local player = Players:GetPlayerFromCharacter(data.Character)
            if not player then return original(data, ...) end
            local peer = SyncJersey.identities and SyncJersey.identities[player.UserId]
            local replacing = player == LP and (Cfg.EffectOn or Cfg.EffectRandom or FXPreview.enabled)
                or player ~= LP and SyncJersey.enabled and peer and peer.replaceEffect
            if not replacing then return original(data, ...) end
            local item = data.Item
            local asset = type(item) == "table" and item.Asset
            local assetName = typeof(asset) == "Instance" and asset.Name or ""
            local itemId = type(item) == "table" and tostring(item.Id or "") or ""
            local expected = SyncJersey.expectedEffects and SyncJersey.expectedEffects[player.UserId]
            if expected and os.clock() <= expected.untilTime and (assetName == expected.effect or itemId == expected.effect) then
                SyncJersey.expectedEffects[player.UserId] = nil
                SyncJersey.allowedEffects = SyncJersey.allowedEffects or {}
                SyncJersey.allowedEffects[player.UserId] = expected
                return original(data, ...)
            end
            -- A chamada do controlador confirma um efeito de ponto do próprio jogador.
            if player == LP and typeof(data.Origin) == "Vector3" then
                local position = data.Origin
                task.defer(function()
                    if not mine() or not (Cfg.EffectOn or Cfg.EffectRandom or FXPreview.enabled) then return end
                    FX.hit = true; FX.hitAt = os.clock(); FX.hitPosition = position
                    fxFire(position)
                end)
            end
            -- Registra o item nativo antes de ele ser substituído.
            if player == LP then
                local nativeName = assetName ~= "" and assetName or itemId
                if nativeName ~= "" then
                    FX.originalEffect, FX.originalEffectAt = nativeName, os.clock()
                    if not Cfg.EffectRandom and typeof(data.Origin) == "Vector3" then
                        FX.suppressInventoryAudio(nativeName, Cfg.Effect, data.Origin)
                    end
                end
            end
            -- Não reproduz o efeito equipado quando o Daishyn está substituindo.
            return nil
        end
        result.play = wrapper
        return true
    end
    task.spawn(function()
        for _ = 1, 120 do
            if not mine() then return end
            if install() then return end
            task.wait(0.5)
        end
        warn("[Daishyn] Controlador de efeitos indisponível; o efeito original pode aparecer junto.")
    end)
    STATE.onCleanup(function() if module and module.play == wrapper then module.play = original end end)
end

-- Também cobre efeitos implementados por handlers de itens. A lista vem do
-- catálogo do jogo e é atualizada quando um novo módulo de efeito aparece.
do
    local installed = {}
    local listening = false
    local function addHandler(handler, effectId, assetName)
        if type(handler) ~= "table" or type(handler.Execute) ~= "function" then return false end
        local entry = installed[handler]
        if entry then
            entry.names[effectId] = true
            if assetName and assetName ~= "" then entry.names[assetName] = true; entry.aliases[effectId] = assetName end
            return true
        end
        entry = {original = handler.Execute, names = {[effectId] = true}, aliases = {}}
        if assetName and assetName ~= "" then entry.names[assetName] = true; entry.aliases[effectId] = assetName end
        local function wrapper(self, action, ...)
            local context = type(action) == "table" and action.Context
            if type(context) ~= "table" or context.IsPreview then return entry.original(self, action, ...) end
            local character = context.Character
            local player = typeof(character) == "Instance" and Players:GetPlayerFromCharacter(character) or nil
            if not player and context.IsOwner == true then player = LP end
            if not player then return entry.original(self, action, ...) end
            local peer = SyncJersey.identities and SyncJersey.identities[player.UserId]
            local replacing = player == LP and (Cfg.EffectOn or Cfg.EffectRandom or FXPreview.enabled)
                or player ~= LP and SyncJersey.enabled and peer and peer.replaceEffect
            if not replacing then return entry.original(self, action, ...) end
            local asset = context.Asset
            local name = typeof(asset) == "Instance" and asset.Name or nil
            if not name or not entry.names[name] then
                local sole
                for candidate in pairs(entry.names) do
                    if sole and sole ~= candidate then return entry.original(self, action, ...) end
                    sole = candidate
                end
                name = sole
            end
            local expected = SyncJersey.expectedEffects and SyncJersey.expectedEffects[player.UserId]
            local allowed = SyncJersey.allowedEffects and SyncJersey.allowedEffects[player.UserId]
            local function sameEffect(a, b)
                return a == b or entry.aliases[a] == b or entry.aliases[b] == a
            end
            local function matches(record)
                return record and os.clock() <= record.untilTime and sameEffect(record.effect, name)
            end
            if matches(expected) or matches(allowed) then return entry.original(self, action, ...) end
            -- Um handler chamado diretamente ainda pode ser o efeito selecionado.
            if player == LP and not Cfg.EffectRandom and not FX.noInteraction and sameEffect(Cfg.Effect, name) then
                return entry.original(self, action, ...)
            end
            return nil
        end
        entry.wrapper = wrapper
        local ok = pcall(function() handler.Execute = wrapper end)
        if not ok then return false end
        installed[handler] = entry
        return true
    end
    local function scanItem(module, items)
        if not module:IsA("ModuleScript") or not module.Name:lower():find("scoreeffect", 1, true) then return end
        local item
        if items and type(items.Get) == "function" then
            local ok, value = pcall(items.Get, items, module.Name)
            if ok and type(value) == "table" then item = value end
        end
        local asset = item and item.Asset
        local assetName = typeof(asset) == "Instance" and asset.Name or nil
        local handler = item and item.Metadata and item.Metadata.Handler
        addHandler(handler, module.Name, assetName)
        local child = module:FindFirstChild("Handler")
        if child and child:IsA("ModuleScript") then
            local ok, value = pcall(require, child)
            if ok then addHandler(value, module.Name, assetName) end
        end
    end
    task.spawn(function()
        for attempt = 1, 3 do
            if not mine() then return end
            local entities = path(RS, "Content", "Item", "Entities")
            local itemModule = path(RS, "Content", "Item")
            local ok, items = pcall(function() return require(itemModule) end)
            if entities and ok and type(items) == "table" then
                for index, item in ipairs(entities:GetChildren()) do
                    if not mine() then return end
                    scanItem(item, items)
                    if index % 25 == 0 then task.wait() end
                end
                if not listening then
                    listening = true
                    STATE.connect(entities.ChildAdded, function(item) task.defer(scanItem, item, items) end)
                end
            end
            if attempt < 3 then task.wait(2) end
        end
    end)
    STATE.onCleanup(function()
        for handler, entry in pairs(installed) do
            pcall(function() if handler.Execute == entry.wrapper then handler.Execute = entry.original end end)
        end
        table.clear(installed)
    end)
end

-- Copiador de aparência local inspirado em Source Avatar Copier (GPL-3.0-or-later).
-- https://github.com/lyraEz/Source-Avatar-Copier
local SkinCopy = {previewId = nil, previewName = "", currentId = nil, history = {}, stash = nil, added = {}, busy = false, generation = 0}
do
    local function description(id)
        local ok, value = pcall(function() return Players:GetHumanoidDescriptionFromUserIdAsync(id) end)
        if not ok then ok, value = pcall(function() return Players:GetHumanoidDescriptionFromUserId(id) end) end
        if not ok then return nil, tostring(value) end
        return value
    end
    local function build(desc, rig)
        local ok, model = pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(desc, rig) end)
        if not ok then ok, model = pcall(function() return Players:CreateHumanoidModelFromDescription(desc, rig) end) end
        if not ok then return nil, tostring(model) end
        return model
    end
    function SkinCopy.resolve(text)
        text = tostring(text or ""):match("^%s*(.-)%s*$"):gsub("^@", "")
        if text == "" then return nil, "Digite um nome ou ID." end
        local id = tonumber(text)
        if id then
            if id < 1 or id ~= math.floor(id) or id > 9007199254740991 then return nil, "ID inválido." end
            return id, text
        end
        if #text < 3 or #text > 20 or not text:match("^[%w_]+$") then return nil, "Nome de usuário inválido." end
        for _, player in ipairs(Players:GetPlayers()) do if player.Name:lower() == text:lower() then return player.UserId, player.Name end end
        local ok, result = pcall(function() return Players:GetUserIdFromNameAsync(text) end)
        if not ok or type(result) ~= "number" then return nil, "Usuário não encontrado ou serviço indisponível." end
        return result, text
    end
    local function clearApplied()
        for _, instance in ipairs(SkinCopy.added) do pcall(function() instance:Destroy() end) end
        table.clear(SkinCopy.added)
    end
    local function restoreMesh(target, source)
        if not target or not target.Parent or not source then return false end
        local fields = {"Size", "CFrame", "Anchored", "CanCollide", "CanTouch", "CanQuery", "Massless", "Color", "Material", "Transparency"}
        local saved = {}
        for _, field in ipairs(fields) do pcall(function() saved[field] = target[field] end) end
        local ok = pcall(function() target:ApplyMesh(source) end)
        for field, value in pairs(saved) do pcall(function() target[field] = value end) end
        return ok
    end
    local function resetMeshes(stash)
        if not stash or not stash.meshes then return end
        for target, original in pairs(stash.meshes) do
            if target.Parent then restoreMesh(target, original); pcall(function() target.Color = original.Color end) end
        end
    end
    local function restoreStash()
        if SkinCopy.repairConn then SkinCopy.repairConn:Disconnect(); SkinCopy.repairConn = nil end
        SkinCopy.repairPending = false
        clearApplied()
        local stash = SkinCopy.stash
        resetMeshes(stash)
        SkinCopy.stash = nil
        if not stash then return end
        for _, item in ipairs(stash.items) do
            pcall(function()
                if stash.character == LP.Character and item.parent and item.parent.Parent then item.object.Parent = item.parent
                else item.object:Destroy() end
            end)
        end
        if stash.meshes then for _, original in pairs(stash.meshes) do original:Destroy() end end
        stash.folder:Destroy()
    end
    function SkinCopy.restore()
        SkinCopy.generation += 1
        restoreStash()
        SkinCopy.currentId = nil
        table.clear(SkinCopy.history)
    end
    local function capture(character)
        if SkinCopy.stash and SkinCopy.stash.character == character then return end
        restoreStash()
        local stash = {character = character, folder = Instance.new("Folder"), items = {}, meshes = {}}
        SkinCopy.stash = stash
        local function keep(item)
            stash.items[#stash.items + 1] = {object = item, parent = item.Parent}
            item.Parent = stash.folder
        end
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Accessory") or child:IsA("Clothing") or child:IsA("ShirtGraphic") or child:IsA("BodyColors") then keep(child) end
        end
        local head = character:FindFirstChild("Head")
        local face = head and head:FindFirstChild("face")
        if face and face:IsA("Decal") then keep(face) end
    end
    function SkinCopy.preview(text, view, done)
        if SkinCopy.busy then done(false, "Aguarde a operação atual."); return end
        SkinCopy.busy = true; SkinCopy.generation += 1
        local generation = SkinCopy.generation
        local id, name = SkinCopy.resolve(text)
        if not id then SkinCopy.busy = false; done(false, name); return end
        local desc, err = description(id)
        if not desc then SkinCopy.busy = false; done(false, "Não consegui carregar o avatar: " .. tostring(err)); return end
        local model, buildErr = build(desc, Enum.HumanoidRigType.R15)
        desc:Destroy()
        if not mine() or generation ~= SkinCopy.generation then if model then model:Destroy() end; SkinCopy.busy = false; return end
        if not model then SkinCopy.busy = false; done(false, "Não consegui montar a prévia: " .. tostring(buildErr)); return end
        SkinCopy.previewId, SkinCopy.previewName = id, name
        view:Show(model)
        SkinCopy.busy = false; done(true, "Prévia: " .. name .. " — arraste para girar.")
    end
    function SkinCopy.apply(id, keepHistory, done)
        if SkinCopy.busy then done(false, "Aguarde a operação atual."); return end
        if not id then done(false, "Busque um avatar primeiro."); return end
        local character = LP.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid then done(false, "Personagem ainda não carregou."); return end
        SkinCopy.busy = true; SkinCopy.generation += 1
        local generation = SkinCopy.generation
        local desc, err = description(id)
        if not desc then SkinCopy.busy = false; done(false, "Avatar indisponível: " .. tostring(err)); return end
        local model, buildErr = build(desc, humanoid.RigType)
        desc:Destroy()
        if not mine() or generation ~= SkinCopy.generation or LP.Character ~= character then if model then model:Destroy() end; SkinCopy.busy = false; return end
        if not model then SkinCopy.busy = false; done(false, "Não consegui preparar o avatar: " .. tostring(buildErr)); return end
        local previousId = SkinCopy.currentId or 0
        capture(character); clearApplied(); resetMeshes(SkinCopy.stash)
        local skipped, skippedBody = 0, 0
        for _, source in ipairs(model:GetChildren()) do
            local target = character:FindFirstChild(source.Name)
            if source.Name ~= "HumanoidRootPart" and source:IsA("MeshPart") and target and target:IsA("MeshPart") then
                if not SkinCopy.stash.meshes[target] then
                    local cloned, saved = pcall(function() return target:Clone() end)
                    if cloned and saved then SkinCopy.stash.meshes[target] = saved end
                end
                if SkinCopy.stash.meshes[target] then
                    if restoreMesh(target, source) then pcall(function() target.Color = source.Color end)
                    else skippedBody += 1 end
                else skippedBody += 1 end
            end
        end
        for _, child in ipairs(model:GetChildren()) do
            if child:IsA("Accessory") or child:IsA("Clothing") or child:IsA("ShirtGraphic") or child:IsA("BodyColors") then
                local ok, copy = pcall(function() return child:Clone() end)
                if ok and copy then
                    local applied
                    if copy:IsA("Accessory") then
                        local handle = copy:FindFirstChild("Handle")
                        if handle and handle:IsA("BasePart") then
                            for _, part in ipairs(copy:GetDescendants()) do
                                if part:IsA("BasePart") then part.Anchored = false; part.CanCollide = false; part.Massless = true end
                                if part:IsA("JointInstance") and part.Name == "AccessoryWeld" then part:Destroy() end
                            end
                        end
                        applied = pcall(function() humanoid:AddAccessory(copy) end)
                        -- AddAccessory pode retornar sucesso no cliente sem soldar o acessório.
                        local connected = false
                        if handle then
                            for _, joint in ipairs(handle:GetChildren()) do
                                if joint:IsA("JointInstance") and ((joint.Part0 and joint.Part0:IsDescendantOf(character) and not joint.Part0:IsDescendantOf(copy))
                                    or (joint.Part1 and joint.Part1:IsDescendantOf(character) and not joint.Part1:IsDescendantOf(copy))) then connected = true; break end
                            end
                        end
                        if not connected and handle and handle:IsA("BasePart") then
                            local ownAttachment, targetAttachment
                            for _, attachment in ipairs(handle:GetChildren()) do
                                if attachment:IsA("Attachment") then
                                    for _, part in ipairs(character:GetChildren()) do
                                        if part:IsA("BasePart") then
                                            local target = part:FindFirstChild(attachment.Name)
                                            if target and target:IsA("Attachment") then ownAttachment = attachment; targetAttachment = target; break end
                                        end
                                    end
                                end
                                if targetAttachment then break end
                            end
                            if not ownAttachment then
                                local head = character:FindFirstChild("Head")
                                if head and head:IsA("BasePart") then
                                    connected = pcall(function()
                                        copy.Parent = character
                                        local weld = Instance.new("Weld")
                                        weld.Name = "DaishynAvatarWeld"; weld.Part0 = head; weld.Part1 = handle
                                        weld.C0 = CFrame.new(0, head.Size.Y * 0.5, 0); weld.C1 = copy.AttachmentPoint
                                        handle.CFrame = head.CFrame * weld.C0 * weld.C1:Inverse()
                                        weld.Parent = handle
                                    end)
                                end
                            end
                            if ownAttachment and targetAttachment then
                                connected = pcall(function()
                                    copy.Parent = character
                                    handle.CFrame = targetAttachment.WorldCFrame * ownAttachment.CFrame:Inverse()
                                    local weld = Instance.new("Weld")
                                    weld.Name = "DaishynAvatarWeld"
                                    weld.Part0 = targetAttachment.Parent; weld.Part1 = handle
                                    weld.C0 = targetAttachment.CFrame; weld.C1 = ownAttachment.CFrame
                                    weld.Parent = handle
                                end)
                            end
                        end
                        applied = connected and copy.Parent == character
                    else applied = pcall(function() copy.Parent = character end) end
                    if applied then SkinCopy.added[#SkinCopy.added + 1] = copy else copy:Destroy(); skipped += 1 end
                else skipped += 1 end
            end
        end
        local sourceHead, head = model:FindFirstChild("Head"), character:FindFirstChild("Head")
        local face = sourceHead and sourceHead:FindFirstChild("face")
        if face and head and face:IsA("Decal") then
            local copy = face:Clone(); copy.Parent = head; SkinCopy.added[#SkinCopy.added + 1] = copy
        end
        model:Destroy()
        if keepHistory then
            SkinCopy.history[#SkinCopy.history + 1] = previousId
            if #SkinCopy.history > 10 then table.remove(SkinCopy.history, 1) end
        end
        SkinCopy.currentId = id; SkinCopy.busy = false
        if keepHistory then SkinCopy.repairCount = 0 end
        if SkinCopy.repairConn then SkinCopy.repairConn:Disconnect() end
        SkinCopy.repairConn = character.ChildRemoved:Connect(function(removed)
            if SkinCopy.busy or SkinCopy.repairPending or not removed:IsA("Accessory") then return end
            local ours = false
            for _, item in ipairs(SkinCopy.added) do if item == removed then ours = true; break end end
            if not ours or (SkinCopy.repairCount or 0) >= 2 then return end
            local expected = SkinCopy.currentId
            SkinCopy.repairPending = true
            task.delay(0.8, function()
                SkinCopy.repairPending = false
                if not mine() or SkinCopy.busy or SkinCopy.currentId ~= expected or LP.Character ~= character then return end
                SkinCopy.repairCount = (SkinCopy.repairCount or 0) + 1
                SkinCopy.apply(expected, false, function(ok, message) if not ok then notify("Skin", message) end end)
            end)
        end)
        local missing = skipped + skippedBody
        done(true, missing > 0 and ("Avatar aplicado; " .. missing .. " parte(s)/item(ns) não puderam ser copiados.") or "Aparência local aplicada.")
    end
    function SkinCopy.undo(done)
        if SkinCopy.busy then done(false, "Aguarde a operação atual."); return end
        local id = table.remove(SkinCopy.history)
        if id == nil then done(false, "Nenhuma aparência anterior."); return end
        if id == 0 then restoreStash(); SkinCopy.currentId = nil; done(true, "Aparência original restaurada."); return end
        SkinCopy.apply(id, false, done)
    end
    STATE.connect(LP.CharacterAdded, function(character)
        local id = SkinCopy.currentId
        restoreStash()
        if not id then return end
        task.spawn(function()
            if not character:WaitForChild("Humanoid", 10) then return end
            task.wait(1)
            if mine() and LP.Character == character and SkinCopy.currentId == id then
                SkinCopy.apply(id, false, function(ok, message) if not ok then notify("Skin", message) end end)
            end
        end)
    end)
    STATE.onCleanup(function() SkinCopy.generation += 1; restoreStash() end)
end

-- Aparência local compartilhada entre os cards de temporada.
-- Aparência compartilhada apenas entre clientes conectados ao mesmo servidor.
do
    local peers, records, generations = {}, {}, {}
    local function restore(id)
        local rec = records[id]; records[id] = nil
        if not rec then return end
        for _, obj in ipairs(rec.added) do pcall(function() obj:Destroy() end) end
        for _, item in ipairs(rec.saved) do
            pcall(function() if item.parent and item.parent.Parent then item.object.Parent = item.parent else item.object:Destroy() end end)
        end
        for part, color in pairs(rec.colors) do if part.Parent then pcall(function() part.Color = color end) end end
        rec.folder:Destroy()
    end
    function SyncJersey.removeSkin(id)
        peers[id] = nil; generations[id] = (generations[id] or 0) + 1; restore(id)
    end
    function SyncJersey.clearSkins()
        local ids = {}; for id in pairs(peers) do ids[#ids+1] = id end
        for _, id in ipairs(ids) do SyncJersey.removeSkin(id) end
        SyncJersey.lastSkin = nil
    end
    function SyncJersey.skinSnapshot() return {type = "skin", avatarId = SkinCopy.currentId or 0} end
    function SyncJersey.getSkinAvatarId(id)
        local peer = peers[id]
        return peer and peer.avatarId or nil
    end
    function SyncJersey.receiveSkin(id, avatarId)
        generations[id] = (generations[id] or 0) + 1
        restore(id)
        if avatarId == 0 then peers[id] = nil; return end
        peers[id] = {avatarId = avatarId}
    end
    local function loadPeer(id, peer, character)
        local generation = generations[id]
        peer.loading = true
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid then peer.loading = false; return end
        local ok, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserIdAsync(peer.avatarId) end)
        if not ok or not desc then peer.loading = false; peer.retry = os.clock() + 10; return end
        local built, model = pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(desc, humanoid.RigType) end)
        desc:Destroy()
        if not built or not model then peer.loading = false; peer.retry = os.clock() + 10; return end
        if not mine() or not SyncJersey.enabled or peers[id] ~= peer or generations[id] ~= generation or not character.Parent then model:Destroy(); peer.loading = false; return end
        local rec = {character = character, avatarId = peer.avatarId, added = {}, saved = {}, colors = {}, folder = Instance.new("Folder")}
        records[id] = rec
        local jerseyActive = SyncJersey.peers[id] and SyncJersey.peers[id].enabled
        local function keep(obj)
            rec.saved[#rec.saved+1] = {object=obj, parent=obj.Parent}; obj.Parent = rec.folder
        end
        for _, obj in ipairs(character:GetChildren()) do
            if obj:IsA("Accessory") or (not jerseyActive and (obj:IsA("Clothing") or obj:IsA("ShirtGraphic"))) then keep(obj) end
        end
        local head = character:FindFirstChild("Head")
        local face = head and head:FindFirstChild("face")
        if face and face:IsA("Decal") then keep(face) end
        for _, obj in ipairs(model:GetChildren()) do
            local target = character:FindFirstChild(obj.Name)
            if obj:IsA("BasePart") and target and target:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
                rec.colors[target] = target.Color; target.Color = obj.Color
            elseif obj:IsA("Accessory") or (not jerseyActive and (obj:IsA("Clothing") or obj:IsA("ShirtGraphic"))) then
                local copy = obj:Clone()
                if copy:IsA("Accessory") then
                    local handle = copy:FindFirstChild("Handle")
                    local matched
                    if handle and handle:IsA("BasePart") then
                        for _, joint in ipairs(handle:GetChildren()) do
                            if joint:IsA("JointInstance") and joint.Name == "AccessoryWeld" then joint:Destroy() end
                        end
                        for _, att in ipairs(handle:GetChildren()) do
                            if att:IsA("Attachment") then
                                for _, part in ipairs(character:GetChildren()) do
                                    local dest = part:IsA("BasePart") and part:FindFirstChild(att.Name)
                                    if dest and dest:IsA("Attachment") then
                                        copy.Parent = character; handle.Anchored = false; handle.CanCollide = false; handle.Massless = true
                                        handle.CFrame = dest.WorldCFrame * att.CFrame:Inverse()
                                        local weld = Instance.new("Weld"); weld.Part0 = part; weld.Part1 = handle; weld.C0 = dest.CFrame; weld.C1 = att.CFrame; weld.Parent = handle
                                        matched = true; break
                                    end
                                end
                            end
                            if matched then break end
                        end
                    end
                    if not matched then copy:Destroy() else rec.added[#rec.added+1] = copy end
                else copy.Parent = character; rec.added[#rec.added+1] = copy end
            end
        end
        local sourceHead = model:FindFirstChild("Head")
        local sourceFace = sourceHead and sourceHead:FindFirstChild("face")
        if sourceFace and sourceFace:IsA("Decal") and head then local copy = sourceFace:Clone(); copy.Parent = head; rec.added[#rec.added+1] = copy end
        model:Destroy(); peer.loading = false
    end
    function SyncJersey.refreshSkins()
        for id, peer in pairs(peers) do
            local player = Players:GetPlayerByUserId(id); local char = player and player.Character
            local rec = records[id]
            if rec and rec.character ~= char then restore(id); rec = nil end
            if char and not rec and not peer.loading and os.clock() >= (peer.retry or 0) then task.spawn(loadPeer, id, peer, char) end
        end
    end
    STATE.onCleanup(function() SyncJersey.clearSkins() end)
end

-- A foto acompanha a skin copiada, sem trocar a identidade real do card.
local CardAvatar = {records = {}, connections = {}}
function CardAvatar.owner(holder)
    local frame = holder:FindFirstAncestor("FlashPlayerCardFrame")
    local known = frame and frame:GetAttribute("DaishynCardOwner")
    if type(known) == "number" then return Players:GetPlayerByUserId(known) end
    local avatar = holder:FindFirstChild("Avatar", true)
    local id = avatar and (avatar:IsA("ImageLabel") or avatar:IsA("ImageButton")) and avatar.Image:match("[?&]id=(%d+)")
    if id then
        local player = Players:GetPlayerByUserId(tonumber(id))
        if player then return player end
    end
    local name = holder:FindFirstChild("Username", true)
    if not name or not name:IsA("TextLabel") then return nil end
    local saved = Prot.labels[name]
    local text = tostring(saved and saved.original or name.Text):gsub("<[^>]->", ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
    local match, count = nil, 0
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Name:lower() == text then return player end
        if player.DisplayName:lower() == text then match, count = player, count + 1 end
    end
    return count == 1 and match or nil
end
function CardAvatar.apply(record)
    if not record.node.Parent then return end
    local avatarId
    if record.ownerId == LP.UserId then avatarId = SkinCopy.currentId
    elseif SyncJersey.enabled and SyncJersey.getSkinAvatarId then avatarId = SyncJersey.getSkinAvatarId(record.ownerId) end
    local wanted = avatarId and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(avatarId) .. "&w=150&h=150") or record.original
    if record.node.Image ~= wanted then
        record.applied = wanted; record.writing = true
        record.node.Image = wanted
        record.writing = false
    end
end
function CardAvatar.observe(frame)
    task.spawn(function()
        for _ = 1, 30 do
            if not mine() or not frame.Parent then return end
            local holder = frame:FindFirstChild("CardHolder", true)
            local avatar = holder and holder:FindFirstChild("Avatar", true)
            local owner = holder and CardAvatar.owner(holder)
            if owner and avatar and (avatar:IsA("ImageLabel") or avatar:IsA("ImageButton")) then
                frame:SetAttribute("DaishynCardOwner", owner.UserId)
                if CardAvatar.records[avatar] then return end
                local record = {node=avatar, frame=frame, ownerId=owner.UserId, original=avatar.Image}
                CardAvatar.records[avatar] = record
                local changed = avatar:GetPropertyChangedSignal("Image"):Connect(function()
                    if record.writing or avatar.Image == record.applied then return end
                    record.original = avatar.Image
                    CardAvatar.apply(record)
                end)
                local destroyed
                destroyed = avatar.Destroying:Connect(function()
                    changed:Disconnect(); destroyed:Disconnect(); CardAvatar.records[avatar] = nil
                end)
                CardAvatar.connections[#CardAvatar.connections+1] = changed
                CardAvatar.connections[#CardAvatar.connections+1] = destroyed
                CardAvatar.apply(record)
                return
            end
            task.wait(0.1)
        end
    end)
end
do
    local gui = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui")
    for _, node in ipairs(gui:GetDescendants()) do if node.Name == "FlashPlayerCardFrame" then CardAvatar.observe(node) end end
    STATE.connect(gui.DescendantAdded, function(node) if node.Name == "FlashPlayerCardFrame" then CardAvatar.observe(node) end end)
    task.spawn(function()
        while mine() do
            for node, record in pairs(CardAvatar.records) do
                if node.Parent then pcall(CardAvatar.apply, record) else CardAvatar.records[node] = nil end
            end
            task.wait(0.25)
        end
    end)
    STATE.onCleanup(function()
        for _, connection in ipairs(CardAvatar.connections) do connection:Disconnect() end
        for node, record in pairs(CardAvatar.records) do
            if node.Parent and node.Image == record.applied then pcall(function() node.Image = record.original end) end
            if record.frame and record.frame.Parent and record.frame:GetAttribute("DaishynCardOwner") == record.ownerId then
                pcall(function() record.frame:SetAttribute("DaishynCardOwner", nil) end)
            end
        end
        table.clear(CardAvatar.records)
    end)
end

local RankedCard = {
    enabled = false, wins = 0, losses = 0, rank = "Bronze I", records = {}, conns = {},
    ranks = {
        {"Bronze I", "130669320410389"}, {"Bronze II", "73405992598016"}, {"Bronze III", "79761745721511"},
        {"Silver I", "112572076448761"}, {"Silver II", "76902057539735"}, {"Silver III", "77322857154488"},
        {"Gold I", "118586205542281"}, {"Gold II", "92605391652769"}, {"Gold III", "89673506263381"},
        {"Diamond I", "91608173345600"}, {"Diamond II", "70829728586205"}, {"Diamond III", "118848539595196"},
        {"Pro", "101534876440932"}, {"Legend", "82044360967107"}, {"Master", "82999388208712"},
        {"Champion", "135860027534210"}, {"Grand Champion", "96352688473487"},
        {"Ultimate Champion", "114774272779136"},
    },
}
function RankedCard.icon()
    for _, data in ipairs(RankedCard.ranks) do if data[1] == RankedCard.rank then return "rbxassetid://" .. data[2] end end
end
function RankedCard.color()
    local module = path(RS, "Configuration", "Ranks")
    local ok, ranks = pcall(require, module)
    if not ok or type(ranks) ~= "table" or type(ranks.Data) ~= "table" then return nil end
    for index, item in ipairs(RankedCard.ranks) do
        if item[1] == RankedCard.rank then
            local data = ranks.Data[index - 1]
            if data and typeof(data.Color) == "Color3" then return data.Color end
        end
    end
    return nil
end
function RankedCard.localHolder(holder)
    local frame = holder:FindFirstAncestor("FlashPlayerCardFrame")
    local ownerId = frame and frame:GetAttribute("DaishynCardOwner")
    if type(ownerId) == "number" then return ownerId == LP.UserId end
    local avatar = holder:FindFirstChild("Avatar", true)
    if avatar and (avatar:IsA("ImageLabel") or avatar:IsA("ImageButton")) then
        local id = avatar.Image:match("[?&]id=(%d+)")
        if id then return id == tostring(LP.UserId) end
    end
    local username = holder:FindFirstChild("Username", true)
    if username and username:IsA("TextLabel") then
        local saved = Prot.labels[username]
        return cardBelongsToLocalPlayer(saved and saved.original or username.Text)
    end
    return false
end
function RankedCard.apply(record)
    local node, holder = record.node, record.holder
    if not node.Parent or not holder.Parent then return end
    local value = record.original
    if RankedCard.enabled and RankedCard.localHolder(holder) then
        if record.kind == "wins" then
            value = string.format('<font color="#00FF00">W :</font> %d    <font color="#FF2A2A">L :</font> %d', RankedCard.wins, RankedCard.losses)
        elseif record.kind == "rank" then
            value = RankedCard.icon() or value
        elseif record.kind == "color" and holder:FindFirstChild("RankIcon") then
            value = RankedCard.color() or value
        end
    end
    if node[record.field] ~= value then
        record.lastApplied = value
        record.applying = true
        node[record.field] = value
        record.applying = false
    end
end
function RankedCard.refresh()
    for _, record in pairs(RankedCard.records) do pcall(RankedCard.apply, record) end
end
function RankedCard.observe(node)
    if not node or RankedCard.records[node] then return end
    local kind, field
    if node.Name == "WinsLosses" and node:IsA("TextLabel") then kind, field = "wins", "Text"
    elseif node.Name == "RankIcon" and (node:IsA("ImageLabel") or node:IsA("ImageButton")) then kind, field = "rank", "Image"
    elseif node.Name == "CardHolder" and (node:IsA("ImageLabel") or node:IsA("ImageButton")) then kind, field = "color", "ImageColor3"
    else return end
    local holder = kind == "color" and node or node:FindFirstAncestor("CardHolder")
    local frame = holder and holder:FindFirstAncestor("FlashPlayerCardFrame")
    if not frame then return end
    local record = {node=node, holder=holder, kind=kind, field=field, original=node[field]}
    RankedCard.records[node] = record
    local c = node:GetPropertyChangedSignal(field):Connect(function()
        if record.applying or node[field] == record.lastApplied then return end
        record.original = node[field]
        record.lastApplied = nil
        RankedCard.apply(record)
    end)
    RankedCard.conns[#RankedCard.conns + 1] = c
    local destroyConn
    destroyConn = node.Destroying:Connect(function()
        c:Disconnect(); destroyConn:Disconnect(); RankedCard.records[node] = nil
    end)
    RankedCard.conns[#RankedCard.conns + 1] = destroyConn
    task.defer(function() if mine() and node.Parent then RankedCard.apply(record) end end)
end
function RankedCard.watchGui(gui)
    if not gui then return end
    local identityWatch = setmetatable({}, {__mode = "k"})
    local function observeNode(node)
        RankedCard.observe(node)
        if node.Name == "RankIcon" then
            local holder = node:FindFirstAncestor("CardHolder")
            if holder then RankedCard.observe(holder); task.defer(RankedCard.refresh) end
        end
        if identityWatch[node] or not node:FindFirstAncestor("FlashPlayerCardFrame") then return end
        local field
        if node.Name == "Avatar" and (node:IsA("ImageLabel") or node:IsA("ImageButton")) then field = "Image"
        elseif node.Name == "Username" and node:IsA("TextLabel") then field = "Text" end
        if field then
            identityWatch[node] = true
            RankedCard.conns[#RankedCard.conns + 1] = node:GetPropertyChangedSignal(field):Connect(function()
                task.defer(function() if mine() then RankedCard.refresh() end end)
            end)
            task.defer(function() if mine() then RankedCard.refresh() end end)
        end
    end
    for _, node in ipairs(gui:GetDescendants()) do observeNode(node) end
    STATE.connect(gui.DescendantAdded, observeNode)
end
RankedCard.watchGui(LP:FindFirstChild("PlayerGui"))
STATE.onCleanup(function()
    for _, c in ipairs(RankedCard.conns) do c:Disconnect() end
    RankedCard.enabled = false
    RankedCard.refresh()
    table.clear(RankedCard.records)
end)

-- Personalização local da nametag; acompanha atualizações do jogo e restaura no Unload.
local NameStats = {streakEnabled = false, streak = 0, rankEnabled = false, rank = "Bronze I", records = {}, conns = {}, charConn = nil}
function NameStats.desired(record)
    if record.kind == "streakText" and NameStats.streakEnabled then return tostring(NameStats.streak) end
    if record.kind == "streakVisible" and NameStats.streakEnabled then return NameStats.streak > 1 end
    if record.kind == "rankVisible" and NameStats.rankEnabled then return true end
    if record.kind == "rankImage" and NameStats.rankEnabled then
        for _, item in ipairs(RankedCard.ranks) do if item[1] == NameStats.rank then return "rbxassetid://" .. item[2] end end
    end
    return record.original
end
function NameStats.apply(record)
    if not record.object.Parent then return end
    local wanted = NameStats.desired(record)
    if record.object[record.field] ~= wanted then
        record.lastApplied = wanted; record.applying = true
        record.object[record.field] = wanted
        record.applying = false
    end
end
function NameStats.refresh()
    for _, record in pairs(NameStats.records) do pcall(NameStats.apply, record) end
    if NameStats.refreshTab then NameStats.refreshTab() end
end
function NameStats.attach(object, field, kind)
    if not object then return end
    local key = kind
    if NameStats.records[key] and NameStats.records[key].object == object then return end
    local previous = NameStats.records[key]
    if previous then
        pcall(function() if previous.object.Parent then previous.object[previous.field] = previous.original end end)
        if previous.changeConn then previous.changeConn:Disconnect() end
        if previous.destroyConn then previous.destroyConn:Disconnect() end
    end
    local record = {object=object, field=field, kind=kind, original=object[field]}
    NameStats.records[key] = record
    record.changeConn = object:GetPropertyChangedSignal(field):Connect(function()
        if record.applying or object[field] == record.lastApplied then return end
        record.original = object[field]
        record.lastApplied = nil
        NameStats.apply(record)
    end)
    record.destroyConn = object.Destroying:Connect(function()
        record.changeConn:Disconnect(); record.destroyConn:Disconnect()
        if NameStats.records[key] == record then NameStats.records[key] = nil end
    end)
    NameStats.apply(record)
end
function NameStats.bindCurrent()
    if not mine() then return end
    local char = LP.Character
    local tag = char and char:FindFirstChild("Nametag", true)
    local container = tag and tag:FindFirstChild("Container")
    local streak = container and container:FindFirstChild("Streak")
    local number = streak and streak:FindFirstChild("LvlStyle")
    local rank = container and container:FindFirstChild("Rank")
    if streak and streak:IsA("GuiObject") then NameStats.attach(streak, "Visible", "streakVisible") end
    if number and number:IsA("TextLabel") then NameStats.attach(number, "Text", "streakText") end
    if rank and (rank:IsA("ImageLabel") or rank:IsA("ImageButton")) then
        NameStats.attach(rank, "Visible", "rankVisible")
        NameStats.attach(rank, "Image", "rankImage")
    end
    NameStats.refresh()
end
function NameStats.bindCharacter(char)
    if NameStats.charConn then NameStats.charConn:Disconnect() end
    NameStats.charConn = char.DescendantAdded:Connect(function(node)
        if node.Name == "Nametag" or node.Name == "Container" or node.Name == "Streak" or node.Name == "LvlStyle" or node.Name == "Rank" then
            task.defer(NameStats.bindCurrent)
        end
    end)
    NameStats.bindCurrent()
end
if LP.Character then NameStats.bindCharacter(LP.Character) end
STATE.connect(LP.CharacterAdded, NameStats.bindCharacter)
STATE.onCleanup(function()
    if NameStats.charConn then NameStats.charConn:Disconnect(); NameStats.charConn = nil end
    for _, record in pairs(NameStats.records) do
        if record.changeConn then record.changeConn:Disconnect() end
        if record.destroyConn then record.destroyConn:Disconnect() end
        pcall(function() if record.object.Parent then record.object[record.field] = record.original end end)
    end
    table.clear(NameStats.records)
end)

-- Personalização da linha no placar do Tab para o jogador local e usuários sincronizados.
do
    local records = {}
    local pending = false
    local function schedule()
        if pending then return end
        pending = true
        task.defer(function() pending = false; if mine() then NameStats.refreshTab() end end)
    end
    local function playerForText(text)
        local plain = tostring(text or ""):gsub("<[^>]->", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("^@", ""):lower()
        local displayMatch, displayCount = nil, 0
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Name:lower() == plain then return player end
            if player.DisplayName:lower() == plain then displayMatch = player; displayCount += 1 end
        end
        return displayCount == 1 and displayMatch or nil
    end
    local function playerForRow(row, original)
        -- Prefere identificadores de jogador informados pela própria interface.
        for _, field in ipairs({"UserId", "PlayerUserId", "PlayerId"}) do
            local ok, value = pcall(row.GetAttribute, row, field)
            local id = ok and tonumber(value) or nil
            if id and id > 0 then local player=Players:GetPlayerByUserId(id); if player then return player end end
        end
        for _, child in ipairs(row:GetChildren()) do
            if child:IsA("ObjectValue") and child.Value and child.Value:IsA("Player") then return child.Value end
            if (child.Name == "UserId" or child.Name == "PlayerUserId") and (child:IsA("IntValue") or child:IsA("StringValue")) then
                local id=tonumber(child.Value); if id then local player=Players:GetPlayerByUserId(id); if player then return player end end
            end
        end
        local match = playerForText(original)
        if match then return match end
        -- A linha pode já conter o nome visual enviado pelo próprio Daishyn.
        -- Só aceita uma correspondência única para não aplicar rank ao jogador errado.
        local text = tostring(original or ""):gsub("<[^>]->", ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
        local found, count = nil, 0
        if Cfg.ProtectOn and Cfg.Name:lower() == text then found = LP; count = 1 end
        if SyncJersey.enabled and SyncJersey.identities then
            for id, identity in pairs(SyncJersey.identities) do
                if type(identity.name) == "string" and identity.name ~= "" and identity.name:lower() == text then
                    local player = Players:GetPlayerByUserId(id)
                    if player then found = player; count += 1 end
                end
            end
        end
        return count == 1 and found or nil
    end
    local rankImages = {["89698552363553"] = true}
    for _, rank in ipairs(RankedCard.ranks) do rankImages[tostring(rank[2])] = true end
    local function restoreNative(record)
        local native = record.native
        record.native = nil
        if not native then return end
        for _, connection in ipairs(native.connections) do connection:Disconnect() end
        pcall(function()
            if not native.object.Parent then return end
            for field, entry in pairs(native.values) do
                if native.object[field] == entry.applied then native.object[field] = entry.original end
            end
        end)
    end
    local function findNative(row, record)
        local explicit = row:FindFirstChild("Rank")
        if explicit and (explicit:IsA("ImageLabel") or explicit:IsA("ImageButton")) then return explicit end
        local nearby, closest
        for _, node in ipairs(row:GetDescendants()) do
            if node ~= record.icon and (node:IsA("ImageLabel") or node:IsA("ImageButton")) and node.Image ~= "" then
                local lower = node.Name:lower()
                local asset = node.Image:match("(%d+)")
                if lower:find("rank", 1, true) or (asset and rankImages[asset]) then return node end
                -- Algumas versões usam outro nome/asset: o ícone de rank fica à
                -- esquerda do username e tem aproximadamente a altura da linha.
                local width, height = node.AbsoluteSize.X, node.AbsoluteSize.Y
                local rowWidth, rowHeight = row.AbsoluteSize.X, row.AbsoluteSize.Y
                local x = node.AbsolutePosition.X - row.AbsolutePosition.X
                local ux = record.user.AbsolutePosition.X - row.AbsolutePosition.X
                if node.Visible and rowWidth > 0 and rowHeight > 0 and width > 0 and height > 0
                    and width <= rowHeight * 1.5 and height <= rowHeight * 1.5
                    and x >= -2 and x < rowWidth * 0.22 and x + width <= ux + 8 then
                    if not closest or x < closest then nearby, closest = node, x end
                end
            end
        end
        return nearby
    end
    local function setNative(record, object, image)
        if record.native and record.native.object ~= object then restoreNative(record) end
        if not record.native then
            local native = {object=object, values={}, writing=false, connections={}}
            record.native = native
            for _, field in ipairs({"Image", "Visible", "ImageColor3", "ImageTransparency"}) do
                native.values[field] = {original=object[field]}
                native.connections[#native.connections+1] = object:GetPropertyChangedSignal(field):Connect(function()
                    local entry=native.values[field]
                    if not native.writing and object[field] ~= entry.applied then entry.original=object[field]; schedule() end
                end)
            end
        end
        local native = record.native
        local wanted = {Image=image, Visible=true, ImageColor3=Color3.new(1,1,1), ImageTransparency=0}
        native.writing = true
        for field, value in pairs(wanted) do
            native.values[field].applied = value
            if object[field] ~= value then object[field] = value end
        end
        native.writing = false
    end
    local function dispose(row)
        local record = records[row]
        if not record then return end
        records[row] = nil
        if record.connection then record.connection:Disconnect() end
        restoreNative(record)
        if record.icon then record.icon:Destroy() end
        pcall(function()
            if record.user.Parent and record.user.Text == record.applied then record.user.Text = record.original end
        end)
    end
    -- ScoreboardController mantém RankIcon em uma fonte reativa Vide por jogador.
    -- Só alteramos a apresentação local; não alteramos CurrentRank nem o servidor.
    local sourceRecords = {}
    local function restoreSource(source, record)
        local ok, current = pcall(source)
        if ok and current == record.applied and record.original ~= nil then pcall(source, record.original) end
        sourceRecords[source] = nil
    end
    local function updateScoreboardSources()
        local okKnit, knit = pcall(function() return require(RS.Packages.Knit) end)
        if not okKnit or type(knit) ~= "table" then return end
        local got, controller = pcall(knit.GetController, "ScoreboardController")
        if not got or type(controller) ~= "table" or type(controller._Records) ~= "table" then return end
        local seen = {}
        for owner, entryRecord in pairs(controller._Records) do
            local entry = type(entryRecord) == "table" and entryRecord.Entry
            local source = type(entry) == "table" and entry.RankIcon
            if type(source) == "function" then
                seen[source] = true
                local player
                if typeof(owner) == "Instance" and owner:IsA("Player") then player = owner end
                if not player and type(entry.Name) == "string" then player = Players:FindFirstChild(entry.Name) end
                local peer = player and player ~= LP and SyncJersey.enabled and SyncJersey.identities and SyncJersey.identities[player.UserId]
                local rankName = player == LP and NameStats.rankEnabled and NameStats.rank or (peer and peer.rank or "")
                local image
                if rankName ~= "" then
                    for _, rank in ipairs(RankedCard.ranks) do
                        if rank[1] == rankName then image = "rbxassetid://" .. tostring(rank[2]); break end
                    end
                end
                local record = sourceRecords[source]
                if not image then
                    if record then restoreSource(source, record) end
                else
                    local read, current = pcall(source)
                    if read and type(current) == "string" then
                        if not record then record = {original=current}; sourceRecords[source] = record
                        elseif current ~= record.applied then record.original = current end
                        record.applied = image
                        if current ~= image then
                            local applied, err = pcall(source, image)
                            if not applied then warn("[Daishyn Tab] Fonte de rank: " .. tostring(err)) end
                        end
                    end
                end
            end
        end
        for source, record in pairs(sourceRecords) do if not seen[source] then restoreSource(source, record) end end
    end
    local nextScoreboardRefresh = 0
    STATE.connect(RunService.Heartbeat, function()
        if os.clock() < nextScoreboardRefresh then return end
        nextScoreboardRefresh = os.clock() + 0.5
        if NameStats.rankEnabled or (SyncJersey.enabled and next(SyncJersey.identities or {})) or next(sourceRecords) then
            local ok, err = pcall(updateScoreboardSources)
            if not ok then warn("[Daishyn Tab] Atualização reativa: " .. tostring(err)) end
        end
    end)
    STATE.onCleanup(function()
        for source, record in pairs(sourceRecords) do restoreSource(source, record) end
    end)
    function NameStats.refreshTab()
        updateScoreboardSources()
        local pg = LP:FindFirstChild("PlayerGui")
        local interface = pg and pg:FindFirstChild("Interface")
        local gameGui = interface and interface:FindFirstChild("Game")
        local board = gameGui and gameGui:FindFirstChild("Leaderboard")
        local seen = {}
        if board then
            for _, row in ipairs(board:GetDescendants()) do
                if row.Name == "Row" and row:IsA("GuiObject") then
                    local user = row:FindFirstChild("Username")
                    if user and user:IsA("TextLabel") then
                        seen[row] = true
                        local record = records[row]
                        if record and record.user ~= user then dispose(row); record = nil end
                        if not record then
                            record = {user = user, original = user.Text, applied = nil, writing = false}
                            records[row] = record
                            record.connection = user:GetPropertyChangedSignal("Text"):Connect(function()
                                if not record.writing and user.Text ~= record.applied then
                                    record.original = user.Text; record.applied = nil
                                end
                                schedule()
                            end)
                        end
                        local protected = Prot.labels[user]
                        local original = protected and protected.original or record.original
                        local player = playerForRow(row, original)
                        local isLocal = player == LP
                        local peer = player and player ~= LP and SyncJersey.enabled and SyncJersey.identities and SyncJersey.identities[player.UserId]
                        local desiredName = original
                        if isLocal and Cfg.ProtectOn then desiredName = Cfg.Name
                        elseif peer and peer.name ~= "" then desiredName = peer.name end
                        if user.RichText and desiredName ~= original then
                            desiredName = desiredName:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
                        end
                        if user.Text ~= desiredName then
                            record.applied = desiredName; record.writing = true
                            user.Text = desiredName
                            record.writing = false
                        end
                        local rankName = isLocal and NameStats.rankEnabled and NameStats.rank or (peer and peer.rank or "")
                        local image
                        if rankName ~= "" then
                            for _, rank in ipairs(RankedCard.ranks) do
                                if rank[1] == rankName then image = "rbxassetid://" .. rank[2]; break end
                            end
                        end
                        local native = image and findNative(row, record) or nil
                        if native then
                            if record.icon then record.icon:Destroy(); record.icon = nil end
                            setNative(record, native, image)
                        elseif image then
                            restoreNative(record)
                            if not record.icon or not record.icon.Parent then
                                local icon = Instance.new("ImageLabel")
                                icon.Name = "DaishynTabRank"
                                icon.BackgroundTransparency = 1
                                icon.AnchorPoint = Vector2.new(0, 0.5)
                                icon.Position = UDim2.new(0, 8, 0.5, 0)
                                icon.Size = UDim2.new(0, 30, 1, -4)
                                icon.ScaleType = Enum.ScaleType.Fit
                                icon.ZIndex = math.max(row.ZIndex, user.ZIndex) + 1
                                icon.Parent = row
                                record.icon = icon
                            end
                            record.icon.Image = image
                        else
                            restoreNative(record)
                            if record.icon then record.icon:Destroy(); record.icon = nil end
                        end
                    end
                end
            end
        end
        local stale = {}
        for row in pairs(records) do if not seen[row] then stale[#stale + 1] = row end end
        for _, row in ipairs(stale) do dispose(row) end
    end
    Prot.tabRefresh = schedule
    local pg = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui")
    STATE.connect(pg.DescendantAdded, function(node)
        if node.Name == "Leaderboard" or node.Name == "Row" or node.Name == "Username"
            or ((node:IsA("ImageLabel") or node:IsA("ImageButton")) and node:FindFirstAncestor("Row") and node.Name ~= "DaishynTabRank") then schedule() end
    end)
    STATE.connect(pg.DescendantRemoving, function(node)
        if records[node] then dispose(node) end
    end)
    STATE.onCleanup(function()
        Prot.tabRefresh = nil
        local rows = {}; for row in pairs(records) do rows[#rows + 1] = row end
        for _, row in ipairs(rows) do dispose(row) end
    end)
    schedule()
end

-- Identidade visual de outros usuários sincronizados; não altera dados reais.
do
    local records, characters, masteryClones = {}, {}, {}
    SyncJersey.identities = {}
    function SyncJersey.restoreIdentity(id)
        local clone = masteryClones[id]
        if clone then clone:Destroy(); masteryClones[id] = nil end
        local items = records[id]
        records[id] = nil
        characters[id] = nil
        if not items then return end
        for instance, properties in pairs(items) do
            for field, item in pairs(properties) do
                pcall(function() if instance.Parent and instance[field] == item.applied then instance[field] = item.original end end)
            end
        end
    end
    function SyncJersey.restoreAllIdentity()
        local ids = {}; for id in pairs(records) do ids[#ids+1] = id end
        for _, id in ipairs(ids) do SyncJersey.restoreIdentity(id) end
    end
    local function change(id, instance, field, value)
        if not instance or value == nil then return end
        local ok, old = pcall(function() return instance[field] end)
        if not ok then return end
        local items = records[id] or {}; records[id] = items
        local properties = items[instance] or {}; items[instance] = properties
        local item = properties[field]
        if not item then item = {original = old}; properties[field] = item
        elseif old ~= item.applied then item.original = old end
        item.applied = value
        if old ~= value then pcall(function() instance[field] = value end) end
    end
    function SyncJersey.applyIdentity(id)
        local data = SyncJersey.identities[id]
        local player = Players:GetPlayerByUserId(id)
        local char = player and player.Character
        local tag = char and char:FindFirstChild("Nametag", true)
        local box = tag and tag:FindFirstChild("Container")
        if not data or not box then return end
        if characters[id] and characters[id] ~= char then SyncJersey.restoreIdentity(id) end
        characters[id] = char
        -- Reverte os valores ao desativar opções individuais.
        local icon = box:FindFirstChild("NametagIcon")
        if icon and icon:IsA("GuiObject") and data.og ~= -1 then
            change(id, icon, "Visible", data.og == 1)
            if data.og == 1 then
                local text, image = icon:FindFirstChild("Text"), icon:FindFirstChild("Image")
                if text and text:IsA("GuiObject") then change(id, text, "Visible", true) end
                if image and image:IsA("GuiObject") then change(id, image, "Visible", false) end
            end
        end
        local playerName = tag:FindFirstChild("PlayerName") or box:FindFirstChild("PlayerName")
        if data.name ~= "" and playerName and playerName:IsA("TextLabel") then change(id, playerName, "Text", data.name) end
        local style = box:FindFirstChild("StyleName")
        if data.style ~= "" and style and style:IsA("TextLabel") then
            local safe = data.style:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
            local text, count = style.Text:gsub(">(.-)<", function(value) if value ~= "" then return ">" .. safe .. "<" end return "><" end, 1)
            change(id, style, "Text", count > 0 and text or safe)
        end
        if data.mastery and data.mastery.enabled and style and style:IsA("GuiObject") then
            local original = style:FindFirstChild("LevelIcon")
            if original and original:IsA("GuiObject") then change(id, original, "Visible", false) end
            local clone = masteryClones[id]
            if not clone or clone.Parent ~= style.Parent then
                if clone then clone:Destroy() end
                clone = makeMasteryIcon(style, original, "DaishynSyncMastery")
                masteryClones[id] = clone
            end
            if clone then
                if style.Parent and style.Parent:IsA("GuiObject") then change(id, style.Parent, "ClipsDescendants", false) end
                placeMasteryIcon(clone, style)
                clone.Visible = true
                colorMasteryIcon(clone, Color3.fromRGB(unpack(data.mastery.color)))
                local title = clone:FindFirstChild("Title")
                if title and (title:IsA("TextLabel") or title:IsA("TextButton")) then title.Text = data.mastery.level; title.Visible = true end
            end
        end
        local level = box:FindFirstChild("PlayerLvl")
        if data.level ~= "" and level and level:IsA("TextLabel") then
            local text = level.Text:gsub("%d+", data.level, 1); change(id, level, "Text", text)
        end
        local streak = box:FindFirstChild("Streak")
        if data.streak >= 0 and streak and streak:IsA("GuiObject") then
            change(id, streak, "Visible", data.streak > 1)
            local label = streak:FindFirstChild("LvlStyle")
            if label and label:IsA("TextLabel") then change(id, label, "Text", tostring(data.streak)) end
        end
        local rank = box:FindFirstChild("Rank")
        if data.rank ~= "" and rank and (rank:IsA("ImageLabel") or rank:IsA("ImageButton")) then
            for _, item in ipairs(RankedCard.ranks) do
                if item[1] == data.rank then change(id, rank, "Image", "rbxassetid://" .. item[2]); change(id, rank, "Visible", true); break end
            end
        end
    end
    function SyncJersey.identitySnapshot()
        return {type = "identity", og = Prot.ogDesired == nil and -1 or (Prot.ogDesired and 1 or 0),
            name = Cfg.ProtectOn and Cfg.Name or "", style = Prot.customStyle and Prot.style or "",
            level = Prot.customLevel and Prot.level or "", rank = NameStats.rankEnabled and NameStats.rank or "",
            streak = NameStats.streakEnabled and NameStats.streak or -1,
            mastery = {enabled = Prot.masteryOn == true, level = tostring(Prot.masteryLevel),
                color = {math.floor(Prot.masteryColor.R * 255 + 0.5), math.floor(Prot.masteryColor.G * 255 + 0.5), math.floor(Prot.masteryColor.B * 255 + 0.5)}},
            replaceEffect = Cfg.EffectOn or Cfg.EffectRandom or FXPreview.enabled, noInteraction = FX.noInteraction == true}
    end
end

-- Card compartilhado: estado visual, sem alterar dados reais da temporada.
SyncJersey.cardPeers = {}
function SyncJersey.cardSnapshot()
    local rank = -1
    for index, item in ipairs(RankedCard.ranks) do if item[1] == RankedCard.rank then rank = index - 1; break end end
    return {type = "card", enabled = Cfg.CardOn or Cfg.CardRandom, card = tostring(Cfg.Card or ""),
        ranked = RankedCard.enabled, wins = math.clamp(math.floor(RankedCard.wins), 0, 999999999),
        losses = math.clamp(math.floor(RankedCard.losses), 0, 999999999), rank = rank}
end

local Card = { conn = nil, firedFor = nil, busy = false }

local function cardFire(player, selectedCard, custom, originalFrame)
    if Card.busy then return false end
    player, selectedCard, custom = player or LP, selectedCard or Cfg.Card, custom or {}
    local services = path(RS, "Packages", "_Index", "sleitnick_knit@1.7.0", "knit", "Services")
    local current = path(services, "PlayerCardService", "RE", "OnFlashCard")
    if current then OnFlashCard = current end
    local gui = LP:FindFirstChild("PlayerGui")
    if not gui then notify("Player Card", "Interface do jogador indisponível."); return false end
    Card.busy = true
    local created = false
    local watch
    watch = gui.DescendantAdded:Connect(function(node)
        if node.Name ~= "FlashPlayerCardFrame" or node == originalFrame then return end
        created = true
        if originalFrame then
            task.defer(function()
                if not originalFrame.Parent or not node.Parent then return end
                local holder = node:FindFirstChild("CardHolder", true)
                local avatar = holder and holder:FindFirstChild("Avatar", true)
                local id = avatar and (avatar:IsA("ImageLabel") or avatar:IsA("ImageButton")) and avatar.Image:match("[?&]id=(%d+)")
                local owner = node:GetAttribute("DaishynCardOwner")
                if owner == player.UserId or (id and tonumber(id) == player.UserId) then originalFrame:Destroy() end
            end)
        end
    end)
    local payload = {PlayerCardItemId = selectedCard,
        Context = {Custom = custom, PlacementId = "ScoredPoint"}, Player = player}
    -- O controlador pode ignorar o evento em locais de iniciante. Sua função
    -- DisplayFlashCard monta o card diretamente, inclusive fora de partidas.
    local ok, err = false, "Controlador de card indisponível"
    local knitModule = path(RS, "Packages", "Knit")
    local gotKnit, knit = pcall(function() return require(knitModule) end)
    if gotKnit and type(knit) == "table" and type(knit.GetController) == "function" then
        local gotController, controller = pcall(knit.GetController, "PlayerCardController")
        if gotController and type(controller) == "table" and type(controller.DisplayFlashCard) == "function" then
            ok, err = pcall(controller.DisplayFlashCard, controller, payload)
        end
    end
    if not ok and OnFlashCard and firesignal then
        local sent, sendError = pcall(firesignal, OnFlashCard.OnClientEvent, payload)
        if sent then ok = true else err = sendError end
    end
    if not ok then
        watch:Disconnect(); Card.busy = false
        warn("[Daishyn] Falha ao reproduzir card: " .. tostring(err))
        notify("Player Card", "Não foi possível acionar o card; original mantido.")
        return false
    end
    task.delay(0.85, function()
        watch:Disconnect()
        Card.busy = false
        if not created and mine() then notify("Player Card", "O evento foi enviado, mas o jogo não mostrou um card.") end
    end)
    return true
end

local function cardHandle(frame)
    task.wait(0.1)
    if Card.busy or not frame.Parent or not (Cfg.CardOn or Cfg.CardRandom) then return end
    local u = frame:FindFirstChild("Username", true)
    if not (u and u:IsA("TextLabel")) then return end
    local saved = Prot.labels[u]
    local originalName = saved and saved.original or u.Text
    if not cardBelongsToLocalPlayer(originalName) or Card.firedFor == frame then return end

    if Cfg.CardRandom then
        local c = pick(Catalog.refresh("PlayerCard"))
        if c then
            Cfg.Card = c
            if SyncJersey.enabled and SyncJersey.cardSnapshot then SyncJersey.send(SyncJersey.cardSnapshot()) end
            notify("Player Card", UI.trf("Aleatório: %s", c))
        end
    end
    Card.firedFor = frame
    -- Mantém o original até confirmar que o substituto foi criado.
    cardFire(LP, Cfg.Card, {}, frame)
end

local function cardRefresh()
    if Card.conn then Card.conn:Disconnect() Card.conn = nil end
    Card.firedFor = nil
    if not (Cfg.CardOn or Cfg.CardRandom) then return end
    task.spawn(function()
        local gui = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui")
        local iface = gui:WaitForChild("Interface", 10)
        local persistent = iface and iface:WaitForChild("Persistent", 10)
        if not persistent or not (Cfg.CardOn or Cfg.CardRandom) or not mine() then return end
        if Card.conn then Card.conn:Disconnect() end
        Card.conn = persistent.DescendantAdded:Connect(function(ch)
            if ch.Name == "FlashPlayerCardFrame" then task.spawn(cardHandle, ch) end
        end)
    end)
end
STATE.onCleanup(function()
    if Card.conn then Card.conn:Disconnect() Card.conn = nil end
end)

-- Observa os cards recebidos do jogo e troca apenas os que pertencem a um
-- jogador presente com card compartilhado. A reprodução é somente local.
do
    local seen = setmetatable({}, {__mode = "k"})
    local function findOwner(holder)
        local frame = holder:FindFirstAncestor("FlashPlayerCardFrame")
        local ownerId = frame and frame:GetAttribute("DaishynCardOwner")
        if type(ownerId) == "number" then return Players:GetPlayerByUserId(ownerId) end
        local avatar = holder:FindFirstChild("Avatar", true)
        local id = avatar and (avatar:IsA("ImageLabel") or avatar:IsA("ImageButton")) and avatar.Image:match("[?&]id=(%d+)")
        if id then return Players:GetPlayerByUserId(tonumber(id)) end
        local username = holder:FindFirstChild("Username", true)
        if not username or not username:IsA("TextLabel") then return nil end
        local label = Prot.labels[username]
        local text = tostring(label and label.original or username.Text):gsub("<[^>]->", ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
        local match, count = nil, 0
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Name:lower() == text then return player end
            if player.DisplayName:lower() == text then match = player; count += 1 end
        end
        return count == 1 and match or nil
    end
    local function observe(frame)
        if seen[frame] then return end
        seen[frame] = true
        task.wait(0.25)
        if not mine() or not frame.Parent or not SyncJersey.enabled then return end
        local holder = frame:FindFirstChild("CardHolder", true)
        if not holder then return end
        local player = findOwner(holder)
        if not player or player == LP then return end
        local identity = SyncJersey.identities and SyncJersey.identities[player.UserId]
        if identity and identity.name ~= "" then
            local label = holder:FindFirstChild("Username", true)
            if label and label:IsA("TextLabel") then
                local name = identity.name
                if label.RichText then name = name:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;") end
                label.Text = name
            end
        end
        if Card.busy then return end
        local shared = SyncJersey.cardPeers[player.UserId]
        if not shared or not shared.enabled or shared.card == "" then return end
        if not table.find(Catalog.get("PlayerCard"), shared.card) then return end
        local custom = {}
        if shared.ranked and shared.rank >= 0 then
            custom.SeasonRank = shared.rank; custom.Wins = shared.wins; custom.Losses = shared.losses
        end
        -- Reutiliza a mesma reprodução protegida do card local.
        cardFire(player, shared.card, custom, frame)
    end
    local gui = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui")
    STATE.connect(gui.DescendantAdded, function(node)
        if node.Name == "FlashPlayerCardFrame" then task.spawn(observe, node) end
    end)
end

local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedFirst = game:GetService("ReplicatedFirst")

local function rnd()
    return string.char(math.random(97, 122), math.random(97, 122), math.random(97, 122))
        .. tostring(math.random(100000, 999999))
end

Cfg.MaxCharge, Cfg.MaxServe, Cfg.LeadFeet, Cfg.ESP, Cfg.AntiLag = false, false, false, false, false

local Interact = path(Services, "BallService", "RF", "Interact")
local Serve = path(Services, "GameService", "RF", "Serve")
local Hook = { installed = false }
STATE.onCleanup(function()
    Cfg.MaxCharge = false; Cfg.MaxServe = false
    if not Hook.installed or not Hook.metatable then return end
    local mt, previous, wrapper = Hook.metatable, Hook.previous, Hook.wrapper
    local ok, err = pcall(function()
        -- Não sobrescrever hooks que outro script tenha instalado depois deste.
        if mt.__namecall ~= wrapper then
            warn("[Daishyn] Hook posterior detectado; não foi possível remover a camada anterior com segurança.")
            return
        end
        setreadonly(mt, false)
        local wrote, writeError = pcall(function() mt.__namecall = previous end)
        local locked, lockError = pcall(setreadonly, mt, true)
        if not wrote then error(writeError) end
        if not locked then warn("[Daishyn] Não foi possível restaurar a proteção da metatable: " .. tostring(lockError)) end
    end)
    if not ok then warn("[Daishyn] Falha ao remover o hook: " .. tostring(err)) end
    Hook.installed = false
    Hook.metatable, Hook.previous, Hook.wrapper = nil, nil, nil
end)

local function installHook()
    if Hook.installed then return true end
    if not (getrawmetatable and setreadonly and getnamecallmethod) then
        notify("Aviso", "Seu executor não suporta hooks.")
        return false
    end
    local ok, err = pcall(function()
        local mt = getrawmetatable(game)
        local old = mt.__namecall
        local wrap = newcclosure or function(f) return f end
        local replacement = wrap(function(self, ...)
            if not mine() then return old(self, ...) end
            local method = getnamecallmethod()
            if method == "InvokeServer" then
                if Cfg.MaxCharge and self == Interact then
                    local a = ...
                    if type(a) == "table" and a.Move == "Spike" then
                        -- Mantém a força escolhida na barra.
                        a.SpecialCharge = 1
                    end
                elseif Cfg.MaxServe and self == Serve then
                    local args = { ... }
                    args[2] = 5
                    return old(self, unpack(args))
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, false)
        local wrote, writeError = pcall(function() mt.__namecall = replacement end)
        local locked, lockError = pcall(setreadonly, mt, true)
        if not wrote then error(writeError) end
        Hook.metatable, Hook.previous, Hook.wrapper = mt, old, replacement
        Hook.installed = true
        if not locked then warn("[Daishyn] Não foi possível restaurar a proteção da metatable: " .. tostring(lockError)) end
    end)
    if not ok then
        warn("[Daishyn] hook falhou: " .. tostring(err))
        return false
    end
    return true
end

local HB = { on = false, size = 5, color = Color3.fromRGB(255, 165, 0), transp = 0.3, name = rnd() }
local HB_COLORS = {
    ["Invisível"] = { Color3.fromRGB(255, 255, 255), 1 },
    ["Branco"]    = { Color3.fromRGB(255, 255, 255), 0.3 },
    ["Verde"]     = { Color3.fromRGB(0, 255, 0), 0.3 },
    ["Azul"]      = { Color3.fromRGB(0, 0, 255), 0.3 },
    ["Vermelho"]  = { Color3.fromRGB(255, 0, 0), 0.3 },
    ["Amarelo"]   = { Color3.fromRGB(255, 255, 0), 0.3 },
    ["Roxo"]      = { Color3.fromRGB(150, 90, 255), 0.3 },
    ["Laranja"]   = { Color3.fromRGB(255, 165, 0), 0.3 },
    ["Rosa"]      = { Color3.fromRGB(255, 105, 180), 0.3 },
}
local HB_COLOR_NAMES = { "Invisível", "Branco", "Verde", "Azul", "Vermelho", "Amarelo", "Roxo", "Laranja", "Rosa" }

local function isBallModel(m)
    return m:IsA("Model") and m.Name:match("^CLIENT_BALL_%d+$") ~= nil
end
local function firstBallPart(model, skipName)
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("BasePart") and d.Name ~= skipName then return d end
    end
    return nil
end

local function hbApply()
    if not HB.on then return end
    for _, m in ipairs(workspace:GetChildren()) do
        if isBallModel(m) then
            local p = m:FindFirstChild(HB.name)
            if not p then
                local base = firstBallPart(m, HB.name)
                if base then
                    p = Instance.new("Part")
                    p.Name = HB.name
                    p.Shape = Enum.PartType.Ball
                    p.CFrame = base.CFrame
                    p.Anchored = true
                    p.CanCollide = false
                    p.Material = Enum.Material.ForceField
                    p.Parent = m
                end
            end
            if p then
                local s = math.max(HB.size, 0.1) * 2
                p.Size = Vector3.new(s, s, s)
                p.Color = HB.color
                p.Transparency = HB.transp
            end
        end
    end
end
local function hbRemove()
    for _, m in ipairs(workspace:GetChildren()) do
        if isBallModel(m) then
            local p = m:FindFirstChild(HB.name)
            if p then p:Destroy() end
        end
    end
end
local childUpdate
local hbConn
local function hbSet(on)
    HB.on = on
    childUpdate()
    if hbConn then hbConn:Disconnect() hbConn = nil end
    if on then
        local cache, last = {}, 0
        hbConn = RunService.RenderStepped:Connect(function()
            local now = os.clock()
            if now - last > 0.2 then
                last = now
                cache = {}
                for _, m in ipairs(workspace:GetChildren()) do
                    if isBallModel(m) then cache[#cache + 1] = m end
                end
            end
            for _, m in ipairs(cache) do
                local p = m.Parent and m:FindFirstChild(HB.name)
                local base = p and firstBallPart(m, HB.name)
                if p and base then p.CFrame = base.CFrame end
            end
        end)
        hbApply()
    else
        hbRemove()
    end
end
STATE.onCleanup(function() hbSet(false) end)

local childConn
childUpdate = function()
    local want = HB.on or Cfg.BallOn or Cfg.BallRandom
    if want and not childConn then
        childConn = workspace.ChildAdded:Connect(function(child)
            if not child:IsA("Model") or not child.Name:match("^CLIENT_BALL_") then return end
            if HB.on then task.delay(0.1, hbApply) end
            if Cfg.BallOn or Cfg.BallRandom then
                task.spawn(function()
                    local n = 0
                    while n < 40 and not (child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")) do
                        n += 1
                        task.wait(0.05)
                    end
                    if child.Parent and (Cfg.BallOn or Cfg.BallRandom) then
                        if Cfg.BallRandom then
                            local b = pick(Catalog.refresh("Ball"))
                            if b then
                                Cfg.Ball = b
                                notify("Ball", UI.trf("Aleatória: %s", b))
                            end
                        end
                        pcall(ballApply, child)
                    end
                end)
            end
        end)
    elseif not want and childConn then
        childConn:Disconnect()
        childConn = nil
    end
end
STATE.onCleanup(function()
    if childConn then childConn:Disconnect() childConn = nil end
end)

local AL = {
    saved = {}, conn = nil, hb = nil, queue = {}, qi = 1, ql = nil, sql = nil, token = 0,
    opts = { scene = true, chars = true, ball = true, court = true, fx = true, light = true, quality = true },
}
-- As duas opções compartilham sombras; preserva o valor anterior até ambas desligarem.
local shadowState = {original = nil, antiLag = false, scene = false}
local function setShadowOwner(owner, active)
    if active and not shadowState.antiLag and not shadowState.scene then
        shadowState.original = Lighting.GlobalShadows
    end
    shadowState[owner] = active
    if shadowState.antiLag or shadowState.scene then
        Lighting.GlobalShadows = false
    elseif shadowState.original ~= nil then
        Lighting.GlobalShadows = shadowState.original
        shadowState.original = nil
    end
end
local PARTICLE = {
    ParticleEmitter = true, Trail = true, Beam = true, Smoke = true, Fire = true, Sparkles = true,
    PointLight = true, SpotLight = true, SurfaceLight = true,
}

local function alSet(inst, prop, val)
    if not inst then return end
    local ok, cur = pcall(function() return inst[prop] end)
    if not ok or cur == nil then return end
    local saved = AL.saved[inst]
    if not saved then
        saved = {}
        AL.saved[inst] = saved
    end
    if saved[prop] == nil then saved[prop] = {original=cur,applied=val} end
    local changed=pcall(function() inst[prop] = val end)
    if changed then saved[prop].applied=val end
end

local function alCharacterOf(inst)
    local p = inst.Parent
    while p and p ~= workspace do
        if p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") then return p end
        p = p.Parent
    end
    return nil
end
local function alIsBall(inst)
    local p = inst
    while p and p ~= workspace do
        if string.sub(p.Name, 1, 12) == "CLIENT_BALL_" then return true end
        p = p.Parent
    end
    return false
end
local function alCategory(inst)
    if PARTICLE[inst.ClassName] then return "fx" end
    local char = alCharacterOf(inst)
    if char then return (char ~= LP.Character) and "chars" or nil end
    if alIsBall(inst) then return "ball" end
    return "court"
end

local function alInst(i)
    local particle = PARTICLE[i.ClassName]
    if not (particle or i:IsA("BasePart") or i:IsA("Decal") or i:IsA("Texture") or i:IsA("SpecialMesh")
        or i:IsA("SurfaceAppearance") or i:IsA("Clothing") or i:IsA("ShirtGraphic")) then
        return
    end
    local cat = alCategory(i)
    if not cat or not AL.opts[cat] then return end
    local sceneRecord = getgenv().__DaishynSceneRecovery
    if type(sceneRecord)=="table" and sceneRecord[i] then return end
    if particle then
        alSet(i, "Enabled", false)
        return
    end
    if cat == "chars" then
        if i:IsA("Shirt") then
            alSet(i, "ShirtTemplate", "")
        elseif i:IsA("Pants") then
            alSet(i, "PantsTemplate", "")
        elseif i:IsA("ShirtGraphic") then
            alSet(i, "Graphic", "")
        elseif i:IsA("Decal") or i:IsA("Texture") then
            alSet(i, "Transparency", 1)
        elseif i:IsA("BasePart") then
            if i.Parent and i.Parent:IsA("Accessory") then alSet(i, "Transparency", 1) end
            alSet(i, "Material", Enum.Material.SmoothPlastic)
            if i:IsA("MeshPart") then alSet(i, "TextureID", "") end
        elseif i:IsA("SpecialMesh") then
            alSet(i, "TextureId", "")
        end
        return
    end
    if i:IsA("BasePart") then
        alSet(i, "Material", Enum.Material.SmoothPlastic)
        alSet(i, "Reflectance", 0)
        alSet(i, "CastShadow", false)
        if i:IsA("MeshPart") then
            alSet(i, "RenderFidelity", Enum.RenderFidelity.Performance)
            alSet(i, "TextureID", "")
        end
    elseif i:IsA("Decal") or i:IsA("Texture") then
        alSet(i, "Transparency", 1)
    elseif i:IsA("SpecialMesh") then
        alSet(i, "TextureId", "")
    elseif i:IsA("SurfaceAppearance") then
        alSet(i, "ColorMap", "")
        alSet(i, "MetalnessMap", "")
        alSet(i, "NormalMap", "")
        alSet(i, "RoughnessMap", "")
    end
end

local function alProcess(budget)
    local queue = AL.queue
    local n = 0
    while AL.qi <= #queue and n < budget do
        local inst = queue[AL.qi]
        queue[AL.qi] = false
        AL.qi += 1
        if inst and inst.Parent then alInst(inst) end
        n += 1
    end
    if AL.qi > #queue then AL.queue, AL.qi = {}, 1 end
end

local function alQuality()
    pcall(function()
        local r = settings().Rendering
        if AL.ql == nil then AL.ql = r.QualityLevel end
        r.QualityLevel = Enum.QualityLevel.Level01
    end)
    pcall(function()
        local ugs = UserSettings():GetService("UserGameSettings")
        if AL.sql == nil then AL.sql = ugs.SavedQualityLevel end
        ugs.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
    end)
end

local function alLighting()
    alSet(Lighting, "Technology", Enum.Technology.Compatibility)
    setShadowOwner("antiLag", true)
    alSet(Lighting, "FogEnd", 1000000000)
    alSet(Lighting, "ShadowSoftness", 0)
    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") then
            alSet(v, "Enabled", false)
        elseif v:IsA("Atmosphere") then
            alSet(v, "Density", 0)
            alSet(v, "Haze", 0)
            alSet(v, "Glare", 0)
        elseif v:IsA("Sky") then
            alSet(v, "CelestialBodiesShown", false)
            alSet(v, "StarCount", 0)
        end
    end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        alSet(terrain, "Decoration", false)
        alSet(terrain, "WaterWaveSize", 0)
        alSet(terrain, "WaterWaveSpeed", 0)
        alSet(terrain, "WaterReflectance", 0)
        alSet(terrain, "WaterTransparency", 1)
    end
end

local function alRestore(sync)
    AL.token += 1
    if AL.conn then AL.conn:Disconnect() AL.conn = nil end
    if AL.hb then AL.hb:Disconnect() AL.hb = nil end
    AL.queue, AL.qi = {}, 1
    setShadowOwner("antiLag", false)
    local saved, ql, sql = AL.saved, AL.ql, AL.sql
    AL.saved, AL.ql, AL.sql = {}, nil, nil

    pcall(function()
        if ql ~= nil then settings().Rendering.QualityLevel = ql end
    end)
    pcall(function()
        if sql ~= nil then UserSettings():GetService("UserGameSettings").SavedQualityLevel = sql end
    end)

    local function run()
        local n = 0
        for inst, props in pairs(saved) do
            for prop, record in pairs(props) do
                pcall(function() if inst[prop]==record.applied then inst[prop]=record.original end end)
            end
            n += 1
        end
    end
    -- Não deixa uma restauração antiga disputar com uma nova ativação.
    run()
end

local function alEnable()
    AL.token += 1
    if AL.opts.quality then alQuality() end
    if AL.opts.light then alLighting() end
    local queue = AL.queue
    for _, d in ipairs(workspace:GetDescendants()) do queue[#queue + 1] = d end
    AL.conn = workspace.DescendantAdded:Connect(function(d) AL.queue[#AL.queue + 1] = d end)
    AL.hb = RunService.Heartbeat:Connect(function() alProcess(120) end)
end

local alBusy, alDirty = false, false
local function alRefresh()
    if not Cfg.AntiLag then return end
    if alBusy then
        alDirty = true
        return
    end
    alBusy = true
    pcall(function()
        repeat
            alDirty = false
            alRestore(true)
            if Cfg.AntiLag then alEnable() end
        until not alDirty
    end)
    alBusy = false
end
STATE.onCleanup(function() alRestore() end)

local LF = { conn = nil }
local function leadFeet()
    if not Cfg.LeadFeet then return end
    local char = LP.Character
    local root = char and char.PrimaryPart
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health <= 0 then return end

    local meta = { Acceleration = -10000, TerminalVelocity = -300, Duration = 2 }
    local gc
    pcall(function()
        local mod = require(RS.Content.Ability.LeadFeet)
        if type(mod) == "table" and type(mod.Metadata) == "table" then meta = mod.Metadata end
        gc = require(RS.Packages.Knit).GetController("GameController")
        if gc then gc.IsBusy:set(false) end
        require(RS.Content.Effect):Play("LeadFeetFX")({ Player = LP })
        require(ReplicatedFirst.Controllers.GameController.Actions.Move.Jump).stop()
        if gc then gc.IsBusy:set(true) end
    end)

    if LF.conn then LF.conn:Disconnect() LF.conn = nil end
    local untilT = os.clock() + (meta.Duration or 2)
    LF.conn = RunService.Heartbeat:Connect(function(dt)
        if not root.Parent or hum.FloorMaterial ~= Enum.Material.Air or os.clock() >= untilT then
            if gc then pcall(function() gc.IsBusy:set(false) end) end
            if LF.conn then LF.conn:Disconnect() LF.conn = nil end
            return
        end
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(
            v.X, math.max(v.Y + (meta.Acceleration or -10000) * dt, meta.TerminalVelocity or -300), v.Z)
    end)
end
STATE.onCleanup(function()
    if LF.conn then LF.conn:Disconnect() LF.conn = nil end
end)

local ESP = {
    hl = {}, acc = 0, name = rnd(), color = HB_COLORS["Vermelho"][1], outlineOnly = false,
}
local function espClear(p)
    local h = ESP.hl[p]
    if h then h:Destroy() ESP.hl[p] = nil end
end
local function espClearAll()
    for p in pairs(ESP.hl) do espClear(p) end
end
local function espStep(dt)
    ESP.acc += dt
    if ESP.acc < 0.1 then return end
    ESP.acc = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local enemy = p.Team and LP.Team and p.Team ~= LP.Team
            local char = p.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local jumping = false
            if hum then
                local st = hum:GetState()
                jumping = (st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Freefall)
            end
            if enemy and char and jumping then
                local h = ESP.hl[p]
                if not h or h.Parent ~= char then
                    espClear(p)
                    h = Instance.new("Highlight")
                    h.Name = ESP.name
                    h.Adornee = char
                    h.OutlineTransparency = 0
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    h.Parent = char
                    ESP.hl[p] = h
                end
                h.FillColor = ESP.color
                h.OutlineColor = ESP.color
                h.FillTransparency = ESP.outlineOnly and 1 or 0.72
            else
                espClear(p)
            end
        end
    end
end
local espConn
local function espSet(on)
    Cfg.ESP = on
    if espConn then espConn:Disconnect() espConn = nil end
    if on then
        espConn = RunService.Heartbeat:Connect(espStep)
    else
        espClearAll()
    end
end
STATE.onCleanup(function() espSet(false) end)

local LN = {
    conn = nil, parts = {}, color = HB_COLORS["Vermelho"][1], width = 0.15, dist = 50,
    who = "Inimigos", face = false, move = false, moveWho = "Inimigos",
    moveColor = HB_COLORS["Azul"][1], moveWidth = 0.1, moveDist = 50, name = rnd(),
}
local function lnDraw(p, key, from, to, color, width)
    local entry = LN.parts[p]
    if not entry then
        entry = {}
        LN.parts[p] = entry
    end
    local part = entry[key]
    if not part or not part.Parent then
        part = Instance.new("Part")
        part.Name = LN.name
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Material = Enum.Material.Neon
        part.Transparency = 0.25
        part.Parent = workspace.CurrentCamera
        entry[key] = part
    end
    local length = (to - from).Magnitude
    part.Size = Vector3.new(width, width, math.max(length, 0.1))
    part.CFrame = CFrame.lookAt((from + to) / 2, to)
    part.Color = color
end
local function lnHide(p, key)
    local entry = LN.parts[p]
    if not entry then return end
    if key then
        if entry[key] then entry[key]:Destroy() entry[key] = nil end
    else
        for _, part in pairs(entry) do part:Destroy() end
        LN.parts[p] = nil
    end
end
local function lnClearAll()
    for p in pairs(LN.parts) do lnHide(p) end
end
local function lnStep()
    for p in pairs(LN.parts) do
        if not p.Parent then lnHide(p) end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            local sameTeam = p.Team ~= nil and p.Team == LP.Team
            local show = LN.face and (LN.who == "Todos" or (LN.who == "Time" and sameTeam) or (LN.who == "Inimigos" and not sameTeam))
            local showMove = LN.move and (LN.moveWho == "Todos" or (LN.moveWho == "Time" and sameTeam) or (LN.moveWho == "Inimigos" and not sameTeam))
            local char = p.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if (show or showMove) and root and hum and hum.Health > 0 then
                local origin = root.Position
                local look = root.CFrame.LookVector
                local flat = Vector3.new(look.X, 0, look.Z)
                if show and flat.Magnitude > 0.01 then
                    lnDraw(p, "face", origin, origin + flat.Unit * LN.dist, LN.color, LN.width)
                else lnHide(p, "face") end
                local vel = root.AssemblyLinearVelocity
                local move = Vector3.new(vel.X, 0, vel.Z)
                if showMove and move.Magnitude > 2 then
                    local reach = math.min(LN.moveDist, move.Magnitude * 2.5 + 6)
                    lnDraw(p, "move", origin, origin + move.Unit * reach, LN.moveColor, LN.moveWidth)
                else
                    lnHide(p, "move")
                end
            else
                lnHide(p)
            end
        end
    end
end
local function lnSet()
    if LN.conn then LN.conn:Disconnect() LN.conn = nil end
    if LN.face or LN.move then LN.conn = RunService.RenderStepped:Connect(lnStep)
    else lnClearAll() end
end
STATE.onCleanup(function() LN.face = false; LN.move = false; lnSet() end)

-- Prévia local: o atributo é usado quando disponível; câmera e movimento são aproximações.
local Tilt = {on=false, showSelf=false, conn=nil, records={}, elapsed=0}
local function tiltClear(player)
    local record=Tilt.records[player]
    if record then if record.part then record.part:Destroy() end;Tilt.records[player]=nil end
end
local function tiltSet(on)
    Tilt.on=on==true
    if Tilt.conn then Tilt.conn:Disconnect();Tilt.conn=nil end
    if not Tilt.on then
        for player in pairs(Tilt.records) do tiltClear(player) end
        return
    end
    Tilt.conn=RunService.Heartbeat:Connect(function(dt)
        Tilt.elapsed+=dt;if Tilt.elapsed<0.1 then return end;Tilt.elapsed=0
        for player in pairs(Tilt.records) do if not player.Parent or (player==LP and not Tilt.showSelf) then tiltClear(player) end end
        for _,player in ipairs(Players:GetPlayers()) do
            if player~=LP or Tilt.showSelf then
                local character=player.Character
                local root=character and character:FindFirstChild("HumanoidRootPart")
                local hum=character and character:FindFirstChildOfClass("Humanoid")
                local camera=workspace.CurrentCamera
                if root and hum and hum.Health>0 and camera then
                    local record=Tilt.records[player]
                    if not record or record.root~=root or not record.part.Parent or record.part.Parent~=camera then
                        tiltClear(player)
                        local part=Instance.new("Part");part.Name="DaishynTiltLine";part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false;part.Material=Enum.Material.Neon;part.Transparency=.15;part.Parent=camera
                        record={root=root,part=part,last=nil,unchangedAt=os.clock()};Tilt.records[player]=record
                    end
                    local value=player:GetAttribute("Gameplay_TiltDirection")
                    local valid=typeof(value)=="Vector3" and value.Magnitude>.001
                    if valid and (not record.last or (value-record.last).Magnitude>.001) then record.last=value;record.unchangedAt=os.clock() end
                    -- (0,1,0) é o único valor fixo observado até agora; não presume que
                    -- outros vetores estáticos sejam inválidos.
                    local defaultValue=valid and (value-Vector3.new(0,1,0)).Magnitude<.001
                    local direction=valid and not defaultValue and value or nil
                    local direct=direction~=nil
                    if not direction and player==LP then direction=camera.CFrame.LookVector end
                    if not direction and player~=LP then
                        local velocity=root.AssemblyLinearVelocity
                        if Vector3.new(velocity.X,0,velocity.Z).Magnitude>1.5 then direction=Vector3.new(velocity.X,0,velocity.Z) end
                    end
                    if direction and direction.Magnitude>.001 then
                        local origin=root.Position+Vector3.new(0,1,0)
                        local target=origin+direction.Unit*9
                        record.part.Size=Vector3.new(.12,.12,(target-origin).Magnitude)
                        record.part.CFrame=CFrame.lookAt((origin+target)/2,target)
                        record.part.Color=direct and Color3.fromRGB(90,180,255) or Color3.fromRGB(234,181,79)
                        record.part.Transparency=.15
                    else record.part.Transparency=1 end
                else tiltClear(player) end
            end
        end
    end)
end
STATE.onCleanup(function() tiltSet(false) end)

local SL = { on = false, conn = nil, orig = nil, delayMs = 30, generation = 0 }
SL.indicators={}
local function slIndicatorClear()
    for button,record in pairs(SL.indicators) do
        if record.connection then record.connection:Disconnect() end
        pcall(function()
            if button.Parent and button.ImageColor3==record.applied then
                button.ImageColor3=record.original
            end
        end)
        SL.indicators[button]=nil
    end
    if SL.guiConnection then SL.guiConnection:Disconnect();SL.guiConnection=nil end
end
local function slIndicatorTrack(button)
    if not SL.on or SL.indicators[button] or not button:IsA("ImageButton") then return end
    local current=button.ImageColor3
    local record={original=current,applied=Color3.fromRGB(0,166,255),writing=false}
    SL.indicators[button]=record
    record.connection=button:GetPropertyChangedSignal("ImageColor3"):Connect(function()
        if record.writing or not SL.on or button.ImageColor3==record.applied then return end
        record.original=button.ImageColor3
        record.writing=true;button.ImageColor3=record.applied;record.writing=false
    end)
    record.writing=true;button.ImageColor3=record.applied;record.writing=false
end
local function slIndicatorStart()
    local playerGui=LP:FindFirstChildOfClass("PlayerGui")
    if not playerGui then return end
    local function check(obj)
        if obj.Name~="MouseLock" and obj.Name~="MouseLockComputer" then return end
        local gameFrame=obj.Parent
        if gameFrame and gameFrame.Name=="Game" and gameFrame.Parent and gameFrame.Parent.Name=="Interface" and gameFrame.Parent.Parent==playerGui then slIndicatorTrack(obj) end
    end
    for _,node in ipairs(playerGui:GetDescendants()) do check(node) end
    SL.guiConnection=playerGui.DescendantAdded:Connect(function(node) task.defer(function() if SL.on and node.Parent then check(node) end end) end)
end
local function slHumanoid()
    local char = LP.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end
local function slSet(on)
    SL.on = on
    SL.generation += 1
    slIndicatorClear()
    local hum = slHumanoid()
    if on then
        if hum and SL.orig == nil then SL.orig = hum.AutoRotate end
    else
        if hum and SL.orig ~= nil then hum.AutoRotate = SL.orig end
        SL.orig = nil
    end
end
local function slBind(char)
    local hum = char:WaitForChild("Humanoid", 10)
    local root = char:WaitForChild("HumanoidRootPart", 10)
    if not hum or not root then return end
    if SL.conn then SL.conn:Disconnect() SL.conn = nil end
    if SL.stateConn then SL.stateConn:Disconnect();SL.stateConn=nil end
    SL.stateConn=hum.StateChanged:Connect(function(_,state)
        if state==Enum.HumanoidStateType.Landed or state==Enum.HumanoidStateType.Running or state==Enum.HumanoidStateType.Dead or state==Enum.HumanoidStateType.Swimming or state==Enum.HumanoidStateType.Climbing then slIndicatorClear() end
    end)
    SL.conn = hum:GetPropertyChangedSignal("Jump"):Connect(function()
        if not SL.on then return end
        if hum.Jump then
            local generation = SL.generation
            task.delay(SL.delayMs / 1000, function()
                if not mine() or not SL.on or generation ~= SL.generation or LP.Character ~= char or not hum.Parent then return end
                local cam = workspace.CurrentCamera
                if not cam or not root.Parent then return end
                local facing = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                if facing.Magnitude > 0 then
                    root.CFrame = CFrame.lookAt(root.Position, root.Position + facing.Unit)
                    hum.AutoRotate = false
                    local state=hum:GetState()
                    if state==Enum.HumanoidStateType.Jumping or state==Enum.HumanoidStateType.Freefall then slIndicatorClear();slIndicatorStart() else slIndicatorClear() end
                end
            end)
        else
            hum.AutoRotate = false
        end
    end)
end
STATE.connect(LP.CharacterAdded, function(char)
    SL.generation += 1
    SL.orig = nil
    slBind(char)
end)
if LP.Character then task.spawn(slBind, LP.Character) end
STATE.onCleanup(function()
    if SL.conn then SL.conn:Disconnect() SL.conn = nil end
    if SL.stateConn then SL.stateConn:Disconnect();SL.stateConn=nil end
    slSet(false)
end)

local PR = { on = false, mode = "Completo", size = 6, marker = nil, label = nil, tracked = nil, last = nil, stamp = 0,
    drift = Vector3.zero, name = rnd(), trajectory = false, markerColor = nil, trajectoryColor = nil, pathParts = {}, pathFolder = nil, pathUpdatedAt = 0,
    streamed = {}, streamConn = nil, streamGeneration = 0 }

function PR.clearPath()
    if PR.pathFolder then PR.pathFolder:Destroy(); PR.pathFolder = nil end
    table.clear(PR.pathParts)
    PR.pathUpdatedAt = 0
end
function PR.hidePath()
    for _, segment in ipairs(PR.pathParts) do segment.Transparency = 1 end
end
function PR.drawPath(origin, velocity, acceleration, jerk, duration, color)
    if not PR.trajectory then PR.clearPath(); return end
    local camera = workspace.CurrentCamera
    if not camera then PR.clearPath(); return end
    if PR.pathFolder and PR.pathFolder.Parent ~= camera then PR.clearPath() end
    if not PR.pathFolder then
        local folder = Instance.new("Folder")
        folder.Name = "DaishynTrajectory"; folder.Parent = camera; PR.pathFolder = folder
        for i = 1, 24 do
            local segment = Instance.new("Part")
            segment.Name = "Segment" .. i; segment.Anchored = true
            segment.CanCollide = false; segment.CanTouch = false; segment.CanQuery = false
            segment.CastShadow = false; segment.Material = Enum.Material.Neon
            segment.Transparency = 1; segment.Parent = folder
            PR.pathParts[i] = segment
        end
    end
    local previous = origin
    for i, segment in ipairs(PR.pathParts) do
        local t = duration * i / #PR.pathParts
        local point = origin + velocity * t + acceleration * (0.5 * t * t) + jerk * (t * t * t / 3)
        local length = (point - previous).Magnitude
        if length > 0.001 and length < 1000 then
            segment.Size = Vector3.new(0.12, 0.12, length)
            segment.CFrame = CFrame.lookAt((previous + point) * 0.5, point)
            segment.Color = color; segment.Transparency = 0.15
        else segment.Transparency = 1 end
        previous = point
    end
end
function PR.clear()
    PR.clearPath()
    if PR.marker then PR.marker:Destroy() PR.marker = nil PR.label = nil end
    PR.tracked, PR.last, PR.drift = nil, nil, Vector3.zero
    PR.samplePart, PR.sampleVelocity, PR.sampleAt, PR.acceleration, PR.accSamples = nil, nil, nil, nil, 0
end

function PR.build()
    local part = Instance.new("Part")
    part.Name = PR.name
    part.Shape = Enum.PartType.Cylinder
    part.Size = Vector3.new(0.2, 7, 7)
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.Material = Enum.Material.Neon
    part.Transparency = 0.35
    part.CastShadow = false
    part.Parent = workspace.CurrentCamera

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 90, 0, 30)
    bb.StudsOffset = Vector3.new(0, 4, 0)
    bb.AlwaysOnTop = true
    bb.Parent = part

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromScale(1, 1)
    lbl.BackgroundTransparency = 1
    lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold
    lbl.TextStrokeTransparency = 0
    lbl.Parent = bb

    PR.marker, PR.label = part, lbl
end

function PR.gravity()
    local ok, g = pcall(function()
        local cfg = require(RS.Configuration.Game)
        local state = require(RS.Common.State)
        return state.get(RS, state.Id.Modifier, "BallGravity", cfg.Physics.Gravity)
    end)
    if ok and type(g) == "number" and g > 0 then return g end
    return 17
end

function PR.velocity(part)
    local ok, knit = pcall(require, RS.Packages.Knit)
    if ok then
        local ok2, ctrl = pcall(knit.GetController, "BallController")
        if ok2 and type(ctrl) == "table" and type(ctrl.ActiveBalls) == "table" then
            for _, v in pairs(ctrl.ActiveBalls) do
                local b = v.Ball
                if typeof(b) == "Instance" and b.Parent and b:IsAncestorOf(part) then
                    local id = b:GetAttribute("ServerId")
                    local sample = id ~= nil and PR.streamed[id]
                    if sample and os.clock() - sample.time <= 0.5 then
                        return sample.velocity, sample.time, "stream", v
                    end
                    if typeof(v.Velocity) == "Vector3" then return v.Velocity, nil, "controller", v end
                end
            end
        end
    end
    return PR.drift, nil, "drift"
end

-- Estima a aceleração observada em voo. Após um novo toque volta para a
-- gravidade global até acumular amostras estáveis do novo movimento.
function PR.sampleAcceleration(part, velocity, gravity, now)
    local fallback = Vector3.new(0, -gravity, 0)
    if PR.samplePart ~= part then
        PR.samplePart, PR.sampleVelocity, PR.sampleAt = part, velocity, now
        PR.acceleration, PR.accSamples = nil, 0
        return fallback
    end
    local elapsed = now - (PR.sampleAt or now)
    if elapsed >= 0.06 then
        if elapsed > 0.3 or not PR.sampleVelocity then
            PR.acceleration, PR.accSamples = nil, 0
        else
            local delta = velocity - PR.sampleVelocity
            local measured = delta / elapsed
            if delta.Magnitude > 12 or measured.Magnitude > 250 or measured.Y > 20 then
                PR.acceleration, PR.accSamples = nil, 0
            else
                PR.acceleration = PR.acceleration and PR.acceleration:Lerp(measured, 0.35) or measured
                PR.accSamples = math.min((PR.accSamples or 0) + 1, 10)
            end
        end
        PR.sampleVelocity, PR.sampleAt = velocity, now
    end
    if (PR.accSamples or 0) >= 2 and PR.acceleration then
        return Vector3.new(PR.acceleration.X, math.clamp(PR.acceleration.Y, -250, -0.1), PR.acceleration.Z)
    end
    return fallback
end

function PR.solve(pos, vel, g, floorY)
    local h = pos.Y - floorY
    if h < 0 then return nil end
    local disc = vel.Y * vel.Y + 2 * g * h
    if disc < 0 then return nil end
    local t = (vel.Y + math.sqrt(disc)) / g
    if t ~= t or t <= 0 or t > 15 then return nil end
    return t
end

-- A fórmula cúbica reproduz calculateProjectilePosition do módulo Physics.
function PR.solveCurve(pos, vel, acceleration, jerk, floorY)
    local function height(t)
        return pos.Y + vel.Y*t + 0.5*acceleration.Y*t*t + jerk.Y*t*t*t/3 - floorY
    end
    local previousT, previousY = 0, height(0)
    for i = 1, 150 do
        local t = i * 0.1
        local y = height(t)
        if previousY >= 0 and y <= 0 and (previousY > 0 or y < 0) then
            local low, high = previousT, t
            for _ = 1, 12 do
                local mid = (low + high) * 0.5
                if height(mid) > 0 then low = mid else high = mid end
            end
            return (low + high) * 0.5
        end
        previousT, previousY = t, y
    end
    return nil
end

function PR.netHit(pos, vel, acceleration, jerk, duration)
    local map = workspace:FindFirstChild("Map")
    local coll = map and map:FindFirstChild("BallCollideOnly")
    local net = coll and coll:FindFirstChild("Net")
    if not net or not net:IsA("BasePart") then return false end
    local function positionAt(t) return pos + vel*t + acceleration*(0.5*t*t) + jerk*(t*t*t/3) end
    local previous = positionAt(0)
    for i = 1, 24 do
        local current = positionAt(duration * i / 24)
        local a, b = previous.Z - net.Position.Z, current.Z - net.Position.Z
        if a * b <= 0 and math.abs(a-b) > 0.0001 then
            local fraction = math.clamp(a / (a-b), 0, 1)
            local cross = previous:Lerp(current, fraction)
            if math.abs(cross.X - net.Position.X) <= net.Size.X * 0.5
                and math.abs(cross.Y - net.Position.Y) <= net.Size.Y * 0.5 then return true end
        end
        previous = current
    end
    return false
end

function PR.predict(part)
    local ok, Physics = pcall(require, RS.Common.Physics)
    if not ok then return nil end
    local g = PR.gravity()
    local pos = part.Position
    local vel, sampleTime, source, activeBall = PR.velocity(part)
    if typeof(vel) ~= "Vector3" then return nil end
    if PR.sampleSource ~= source then
        PR.samplePart, PR.sampleVelocity, PR.sampleAt = nil, nil, nil
        PR.acceleration, PR.accSamples, PR.sampleSource = nil, 0, source
    end
    -- Não conta o mesmo pacote de rede como novas amostras a cada frame.
    local acceleration = PR.sampleAcceleration(part, vel, g, sampleTime or os.clock())
    local jerk = Vector3.zero
    -- Se a instância ativa expuser parâmetros explícitos, usa-os como Physics.
    if type(activeBall) == "table" and (type(activeBall.GravityMultiplier) == "number"
        or typeof(activeBall.Acceleration) == "Vector3" or typeof(activeBall.Jerk) == "Vector3") then
        local multiplier = type(activeBall.GravityMultiplier) == "number" and activeBall.GravityMultiplier or 1
        local extra = typeof(activeBall.Acceleration) == "Vector3" and activeBall.Acceleration or Vector3.zero
        acceleration = extra - Vector3.new(0, g * multiplier, 0)
        jerk = typeof(activeBall.Jerk) == "Vector3" and activeBall.Jerk or Vector3.zero
    end

    local floorY = Physics.LastFloorHeight
    if not floorY then
        local ok2, h = pcall(Physics.calculateFloorHeight, pos, true)
        floorY = ok2 and h or nil
    end
    if not floorY then return nil end

    local t = PR.solveCurve(pos, vel, acceleration, jerk, floorY)
    if not t then return nil end
    local predicted = pos + vel*t + acceleration*(0.5*t*t) + jerk*(t*t*t/3)
    local land = Vector3.new(predicted.X, floorY, predicted.Z)

    local ok3, h2 = pcall(Physics.calculateFloorHeight, Vector3.new(land.X, pos.Y, land.Z), true)
    if ok3 and type(h2) == "number" and math.abs(h2 - floorY) > 0.05 then
        local t2 = PR.solveCurve(pos, vel, acceleration, jerk, h2)
        if t2 then
            t = t2
            predicted = pos + vel*t + acceleration*(0.5*t*t) + jerk*(t*t*t/3)
            land = Vector3.new(predicted.X, h2, predicted.Z)
        end
    end
    return land, Physics, t, PR.netHit(pos, vel, acceleration, jerk, t), vel, acceleration, jerk
end

local ballCache, ballCacheAt = {}, 0
local function nearestBallPart()
    local char = LP.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local now = os.clock()
    if now - ballCacheAt > 0.25 then
        ballCacheAt = now
        ballCache = {}
        for _, m in ipairs(workspace:GetChildren()) do
            if isBallModel(m) then
                for _, d in ipairs(m:GetDescendants()) do
                    if d:IsA("BasePart") then
                        table.insert(ballCache, d)
                        break
                    end
                end
            end
        end
    end
    local best, bestDist = nil, math.huge
    for _, p in ipairs(ballCache) do
        if p.Parent then
            local dist = (p.Position - root.Position).Magnitude
            if dist < bestDist then best, bestDist = p, dist end
        end
    end
    return best
end

local function prStep()
    if not PR.on and not PR.trajectory then
        if PR.marker or PR.pathFolder then PR.clear() end
        return
    end
    local part = nearestBallPart()
    if not part then
        if PR.marker then PR.marker.Transparency = 1; if PR.label then PR.label.Visible = false end end
        PR.hidePath()
        PR.last = nil
        return
    end
    local now = os.clock()
    if PR.tracked == part and PR.last and now > PR.stamp then
        PR.drift = (part.Position - PR.last) / (now - PR.stamp)
    end
    PR.tracked, PR.last, PR.stamp = part, part.Position, now

    local land, Physics, t, netHit, velocity, acceleration, jerk = PR.predict(part)
    if not land then
        if PR.marker then PR.marker.Transparency = 1; if PR.label then PR.label.Visible = false end end
        PR.hidePath()
        return
    end
    if PR.marker and PR.marker.Parent ~= workspace.CurrentCamera then PR.clear() end
    if PR.on and not PR.marker then PR.build() end

    local inCourt = true
    if Physics._getCourtlines and Physics.isPositionInCourt and Physics._getCourtlines() then
        local ok, res = pcall(Physics.isPositionInCourt, land, nil, part.Size.X * 0.5, nil)
        inCourt = (not ok) or res
    end

    local color, text = Color3.fromRGB(255, 150, 40), ""
    if PR.mode == "Completo" then
        if netHit then
            color, text = Color3.fromRGB(250, 180, 40), "REDE"
        elseif inCourt then
            color, text = Color3.fromRGB(60, 220, 90), "DENTRO"
        else
            color, text = Color3.fromRGB(235, 60, 60), "FORA"
        end
    end

    local k = math.clamp(1 - t / 2, 0, 1)
    local size = PR.size * (1 + k * 0.5)
    if PR.marker and PR.on then
        local markerColor = PR.markerColor or color
        PR.marker.Size = Vector3.new(0.2, size, size)
        PR.marker.Transparency = 0.35 - k * 0.15
        PR.marker.Color = markerColor
        PR.marker.CFrame = CFrame.new(land + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.rad(90))
        PR.label.Visible = PR.mode ~= "Marcação"
        PR.label.Text = (text ~= "" and (text .. "  ") or "") .. string.format("%.1fs", t)
        PR.label.TextColor3 = markerColor
    elseif PR.marker then PR.marker.Transparency = 1; PR.label.Visible = false end
    if PR.trajectory and now - PR.pathUpdatedAt >= 1/30 then
        PR.pathUpdatedAt = now
        PR.drawPath(part.Position, velocity, acceleration, jerk, t, PR.trajectoryColor or color)
    elseif not PR.trajectory and PR.pathFolder then PR.clearPath() end
end
local prConn
local function prSet(on)
    PR.on = on
    PR.streamGeneration += 1
    local generation = PR.streamGeneration
    if prConn then prConn:Disconnect() prConn = nil end
    if PR.streamConn then PR.streamConn:Disconnect(); PR.streamConn = nil end
    table.clear(PR.streamed)
    if PR.on or PR.trajectory then
        prConn = RunService.RenderStepped:Connect(prStep)
        task.spawn(function()
            for _ = 1, 60 do
                if not mine() or not (PR.on or PR.trajectory) or generation ~= PR.streamGeneration then return end
                local ok, knit = pcall(require, RS.Packages.Knit)
                local got, controller = false, nil
                if ok and type(knit) == "table" then got, controller = pcall(knit.GetController, "BallController") end
                if got and type(controller) == "table" and controller.Streamed then
                    local connected, conn = pcall(function()
                        return controller.Streamed:Connect(function(data)
                            if type(data) == "table" and data.ID ~= nil and typeof(data.velocity) == "Vector3" then
                                PR.streamed[data.ID] = {velocity = data.velocity, time = os.clock()}
                            end
                        end)
                    end)
                    if connected and conn then PR.streamConn = conn; return end
                end
                task.wait(0.5)
            end
        end)
    else
        PR.clear()
    end
end
STATE.onCleanup(function() PR.trajectory = false; prSet(false) end)

local function claimLevel()
    local rf = path(Services, "LevelService", "RF", "ClaimLevelRewards")
    if not rf then notify("Recompensas", "Não achei o remote de nível.") return end
    local ok = pcall(function() rf:InvokeServer() end)
    notify("Recompensas", ok and "Recompensas de nível solicitadas." or "Falha ao coletar.")
end

local function claimQuests()
    local rf = path(Services, "QuestService", "RF", "ClaimAll")
    if not rf then notify("Recompensas", "Não achei o remote de missões.") return end
    local ok = pcall(function() rf:InvokeServer(true) end)
    notify("Recompensas", ok and "Recompensas de missões solicitadas." or "Falha ao coletar.")
end

local function redeemAll()
    local rf = path(Services, "CodeService", "RF", "Redeem")
    if not rf then notify("Códigos", "Não achei o remote de códigos.") return end
    local ok, html = pcall(function() return game:HttpGet("https://keyforge.win/v1/relay/_oULfgYGKtyHgm84bovZp_8RegCWuKdm1TMNFz1KMG8") end)
    if not ok or not html then notify("Códigos", "Não consegui buscar a lista de códigos.") return end
    local codes, seen = {}, {}
    for line in string.gmatch(html, "[^\n]+") do
        if string.find(line, "(NEW)") then
            local c = string.match(line, "(%u+[%u%d_]+)")
            if c and not seen[c] then
                seen[c] = true
                table.insert(codes, c)
            end
        end
        if #codes >= 3 then break end
    end
    if #codes == 0 then notify("Códigos", "Nenhum código novo encontrado.") return end
    for _, c in ipairs(codes) do
        pcall(function() rf:InvokeServer(c) end)
        task.wait(0.01)
    end
    notify("Códigos", UI.trf("%d código(s) enviado(s).", #codes))
end

local CS = { on = false, found = nil, patched = {}, bind = "DaishynNoShake" }

local function makeDummy()
    local d = {}
    setmetatable(d, {
        __index = function() return d end,
        __call = function() return d end,
    })
    return d
end

local function csScan()
    if CS.found then return end
    CS.found = {}
    local roots = { RS, ReplicatedFirst, LP:FindFirstChild("PlayerScripts") }
    for _, root in ipairs(roots) do
        if root then
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("ModuleScript") and string.find(string.lower(d.Name), "shake", 1, true) then
                    table.insert(CS.found, d)
                end
            end
        end
    end
    local names = {}
    for _, m in ipairs(CS.found) do table.insert(names, m:GetFullName()) end
    print("[Daishyn] módulos de shake encontrados: " .. (#names > 0 and table.concat(names, ", ") or "nenhum"))
end

local function csPatch()
    csScan()
    for _, ms in ipairs(CS.found) do
        local ok, mod = pcall(require, ms)
        if ok and type(mod) == "table" then
            pcall(function() if setreadonly then setreadonly(mod, false) end end)
            for k, v in pairs(mod) do
                if type(k) == "string" and type(v) == "function"
                    and string.find(string.lower(k), "shake", 1, true) then
                    CS.patched[mod] = CS.patched[mod] or {}
                    if CS.patched[mod][k] == nil then CS.patched[mod][k] = v end
                    pcall(function() mod[k] = function() return makeDummy() end end)
                end
            end
        end
    end
end

local function csRestore()
    for mod, fns in pairs(CS.patched) do
        for k, v in pairs(fns) do
            pcall(function() mod[k] = v end)
        end
    end
    CS.patched = {}
end

local UserInputService = game:GetService("UserInputService")
local function shiftLockOffset()
    local locked = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
    if not locked then
        pcall(function()
            locked = UserSettings():GetService("UserGameSettings").RotationType == Enum.RotationType.CameraRelative
        end)
    end
    return locked and Vector3.new(1.75, 0, 0) or Vector3.zero
end

local function csSet(on)
    CS.on = on
    pcall(function() RunService:UnbindFromRenderStep(CS.bind) end)
    if on then
        task.spawn(csPatch)
        RunService:BindToRenderStep(CS.bind, Enum.RenderPriority.Camera.Value - 1, function()
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not hum then return end
            local target = shiftLockOffset()
            if hum.CameraOffset ~= target then hum.CameraOffset = target end
        end)
    else
        csRestore()
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.CameraOffset = shiftLockOffset() end
    end
end
STATE.onCleanup(function() csSet(false) end)

-- ============================================================
-- 08 | Persistencia e perfis
-- ============================================================
local FOLDER = "Daishyn"
local function fsReady()
    if not (writefile and readfile and isfolder and makefolder) then return false end
    pcall(function()
        if not isfolder(FOLDER) then makefolder(FOLDER) end
        if not isfolder(FOLDER .. "/configs") then makefolder(FOLDER .. "/configs") end
    end)
    return true
end
local function migrateOld()
    if not (isfolder and listfiles and readfile and writefile) then return end
    pcall(function()
        if isfolder("ScyFeVisuals/configs") and fsReady() and #listfiles(FOLDER .. "/configs") == 0 then
            for _, f in ipairs(listfiles("ScyFeVisuals/configs")) do
                local name = tostring(f):match("([^/\\]+%.json)$")
                if name then writefile(FOLDER .. "/configs/" .. name, readfile(f)) end
            end
            if isfile("ScyFeVisuals/autoload.txt") then
                writefile(FOLDER .. "/autoload.txt", readfile("ScyFeVisuals/autoload.txt"))
            end
        end
    end)
end
migrateOld()

local FAV_FILE = FOLDER .. "/favorites.json"
local favData = {}
local function loadFavorites()
    if not (isfile and readfile) then return end
    local ok, raw = pcall(function()
        if isfile(FAV_FILE) then return readfile(FAV_FILE) end
        return nil
    end)
    if ok and raw then
        local ok2, data = pcall(HttpService.JSONDecode, HttpService, raw)
        if ok2 and type(data) == "table" then favData = data end
    end
end
local function saveFavorites()
    if not fsReady() then return end
    local ok, json = pcall(HttpService.JSONEncode, HttpService, favData)
    if ok then pcall(writefile, FAV_FILE, json) end
end
loadFavorites()
UI.favStore = {
    get = function(id) return favData[id] end,
    set = function(id, list)
        favData[id] = list
        saveFavorites()
    end,
}

local function cfgPath(name) return FOLDER .. "/configs/" .. name .. ".json" end
local function cleanName(name)
    return (tostring(name or ""):gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", ""))
end
local function cfgExists(name)
    return isfile and isfile(cfgPath(name)) or false
end
local function listConfigs()
    local out = {}
    if not fsReady() or not listfiles then return out end
    local ok, files = pcall(listfiles, FOLDER .. "/configs")
    if ok and type(files) == "table" then
        for _, f in ipairs(files) do
            local n = tostring(f):match("([^/\\]+)%.json$")
            if n then table.insert(out, n) end
        end
    end
    table.sort(out)
    return out
end
local refreshFxColorSummary
local function collect()
    local data = {}
    for id, c in pairs(UI.controls) do
        if not string.find(id, "#fav", 1, true) then
            local ok, v = pcall(c.get)
            if ok and v ~= nil then data[id] = v end
        end
    end
    data.__effect_colors = {}
    for name, item in pairs(FXPalette.settings) do
        local color = item.custom
        data.__effect_colors[name] = {enabled = item.enabled == true, choice = item.choice,
            r = color and color.R or nil, g = color and color.G or nil, b = color and color.B or nil}
    end
    if FXPalette.sharedColor then
        local c = FXPalette.sharedColor
        data.__effect_shared = {r = c.R, g = c.G, b = c.B}
    end
    local a,b=FXPalette.gradientA,FXPalette.gradientB
    data.__gradient_colors={{r=a.R,g=a.G,b=a.B},{r=b.R,g=b.G,b=b.B}}
    data.__skin_avatar_id = SkinCopy.currentId or 0
    return data
end
local function saveConfig(name)
    if not fsReady() then notify("Config", "Seu executor não suporta salvar arquivos.") return false end
    local ok, json = pcall(HttpService.JSONEncode, HttpService, collect())
    if not ok then notify("Config", "Falha ao montar a configuração.") return false end
    local ok2 = pcall(writefile, cfgPath(name), json)
    if not ok2 then notify("Config", "Falha ao gravar o arquivo.") return false end
    return true
end
local function loadConfig(name, silent)
    if not fsReady() or not cfgExists(name) then
        if not silent then notify("Config", "Config não encontrada.") end
        return false
    end
    local ok, raw = pcall(readfile, cfgPath(name))
    if not ok then return false end
    local ok2, data = pcall(HttpService.JSONDecode, HttpService, raw)
    if not ok2 or type(data) ~= "table" then
        if not silent then notify("Config", "Arquivo de config inválido.") end
        return false
    end
    -- Migra a antiga opção duplicada de cenário para o controle único.
    if data.antilag == nil and data.hide_volleyball_lobby ~= nil then data.antilag = data.hide_volleyball_lobby == true end
    -- Preserva atalhos de versões anteriores quando uma aba muda de posição.
    local migrated = {}
    for oldId, value in pairs(data) do
        if type(oldId) == "string" and not UI.controls[oldId] then
            local kind, title = oldId:match("^(%a+):%d+:(.-)#key$")
            if (kind == "action" or kind == "toggle") and title then
                local matchId, ambiguous
                for currentId in pairs(UI.controls) do
                    local currentKind, currentTitle = currentId:match("^(%a+):%d+:(.-)#key$")
                    if currentKind == kind and currentTitle == title then
                        if matchId then ambiguous = true; break end
                        matchId = currentId
                    end
                end
                if matchId and not ambiguous and data[matchId] == nil then migrated[matchId] = value end
            end
        end
    end
    for id, value in pairs(migrated) do data[id] = value end
    -- Desativa primeiro, carrega números/textos/seleções e só então ativa.
    -- Os callbacks dos componentes usam task.spawn; a espera permite que os
    -- valores de identidade sejam aplicados antes dos toggles dependentes.
    if silent then data.antilag=false end
    local groups = {{}, {}, {}}
    for id, value in pairs(data) do
        if type(id) == "string" and UI.controls[id] and not string.find(id, "#fav", 1, true) then
            local phase = type(value) == "boolean" and (value and 3 or 1) or 2
            table.insert(groups[phase], id)
        end
    end
    if type(data.__effect_colors) == "table" then
        FXPalette.restore()
        table.clear(FXPalette.settings)
        for effect, item in pairs(data.__effect_colors) do
            if type(effect) == "string" and type(item) == "table" then
                local r, g, b = tonumber(item.r), tonumber(item.g), tonumber(item.b)
                local color = r and g and b and Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1)) or nil
                FXPalette.settings[effect] = {enabled = item.enabled == true, choice = item.choice, custom = color}
            end
        end
    end
    if type(data.__effect_shared) == "table" then
        local c=data.__effect_shared
        local r,g,b=tonumber(c.r),tonumber(c.g),tonumber(c.b)
        FXPalette.sharedColor = r and g and b and Color3.new(math.clamp(r,0,1),math.clamp(g,0,1),math.clamp(b,0,1)) or nil
    else
        FXPalette.sharedColor = nil
    end
    if type(data.__gradient_colors)=="table" then
        local function readGradient(c, fallback)
            if type(c)~="table" then return fallback end
            local r,g,b=tonumber(c.r),tonumber(c.g),tonumber(c.b)
            if not (r and g and b) then return fallback end
            return Color3.new(math.clamp(r,0,1),math.clamp(g,0,1),math.clamp(b,0,1))
        end
        FXPalette.gradientA=readGradient(data.__gradient_colors[1],FXPalette.gradientA)
        FXPalette.gradientB=readGradient(data.__gradient_colors[2],FXPalette.gradientB)
    end
    if FXPalette.persist then FXPalette.persist() end
    if refreshFxColorSummary then refreshFxColorSummary() end
    SkinCopy.configToken = (SkinCopy.configToken or 0) + 1
    local configToken = SkinCopy.configToken
    UI.restoring = true
    for _, ids in ipairs(groups) do
        table.sort(ids)
        for _, id in ipairs(ids) do
            local control = UI.controls[id]
            local applied, err = pcall(control.set, data[id])
            if not applied then warn("[Daishyn] Falha ao carregar " .. id .. ": " .. tostring(err)) end
        end
        task.wait()
        if not mine() then UI.restoring = false; return false end
    end
    UI.restoring = false
    local avatarId = tonumber(data.__skin_avatar_id)
    if avatarId and avatarId >= 0 and avatarId % 1 == 0 then
        if avatarId == 0 then
            SkinCopy.restore()
        else
            task.spawn(function()
                local deadline = os.clock() + 30
                while mine() and SkinCopy.configToken == configToken and os.clock() < deadline do
                    local character = LP.Character
                    if not SkinCopy.busy and character and character:FindFirstChildOfClass("Humanoid") then
                        SkinCopy.apply(avatarId, false, function(applied, message)
                            if not applied and SkinCopy.configToken == configToken then notify("Skin", message) end
                        end)
                        return
                    end
                    task.wait(0.2)
                end
                if mine() and SkinCopy.configToken == configToken then notify("Skin", "Não foi possível carregar o avatar salvo.") end
            end)
        end
    end
    -- A nametag pode ter sido montada enquanto a config era carregada.
    protNametag()
    NameStats.bindCurrent()
    notify("Config", UI.trf("Carregada: %s", name))
    return true
end
local function readAutoload()
    if not (isfile and readfile) then return nil end
    local ok, v = pcall(function()
        if isfile(FOLDER .. "/autoload.txt") then return readfile(FOLDER .. "/autoload.txt") end
        return nil
    end)
    if ok and v and v ~= "" then return v end
    return nil
end
local function writeAutoload(name)
    if not fsReady() then return false end
    return (pcall(writefile, FOLDER .. "/autoload.txt", name or ""))
end

-- ============================================================
-- 09 | Registro das abas
-- ============================================================
local function buildMenu()
UI.EN = {
    ["Jogo"] = "Game", ["Personagem"] = "Character", ["Visuais"] = "Visuals", ["Misc"] = "Misc",
    ["Proteção"] = "Protection", ["Config"] = "Settings",
    ["Hitbox"] = "Hitbox", ["Especiais e Saque"] = "Specials & Serve", ["Movimento"] = "Movement",
    ["Desempenho"] = "Performance", ["Câmera"] = "Camera", ["Efeito de Ponto"] = "Score Effect",
    ["Lista de Efeitos (sorteio)"] = "Effect List (random)", ["Previsão da Bola"] = "Ball Prediction",
    ["Bola"] = "Ball", ["Camisa"] = "Jersey", ["Card do Jogador"] = "Player Card",
    ["Recompensas"] = "Rewards", ["Idioma"] = "Language", ["Menu"] = "Menu",
    ["Configurações Salvas"] = "Saved Configs",
    ["→ Exportar"] = "→ Export", ["Importar"] = "Import", ["JSON para importar"] = "JSON to import",
    ["Copia o JSON da config escolhida."] = "Copies the selected config as JSON.",
    ["Cria e carrega uma config usando o JSON abaixo e o nome acima."] = "Creates and loads a config from the JSON below and the name above.",
    ["Cole aqui o conteúdo copiado do arquivo .json."] = "Paste the copied .json content here.", ["Cole o JSON aqui"] = "Paste JSON here",
    ["Pesquisar opções..."] = "Search options...", ["Pesquisar..."] = "Search...",
    ["Resultados"] = "Results", ["Nenhuma opção encontrada."] = "No options found.",
    ["Lista vazia: sorteia entre todos."] = "Empty list: picks among all.", ["Total"] = "Total",
    ["Pílula ou tecla do painel"] = "Pill or panel key",
    ["Hitbox da Bola"] = "Ball Hitbox", ["Cria uma esfera de alcance em volta da bola."] = "Creates a reach sphere around the ball.",
    ["Tamanho do Hitbox"] = "Hitbox Size", ["Alcance em studs (máx. 20). Toque no número pra digitar."] = "Reach in studs (max 20). Tap the number to type.",
    ["Cor do Hitbox"] = "Hitbox Color", ["Cor da esfera."] = "Sphere color.",
    ["Remover Hitboxes"] = "Remove Hitboxes", ["Apaga as esferas da bola."] = "Deletes the spheres on the ball.",
    ["Invisível"] = "Invisible", ["Branco"] = "White", ["Verde"] = "Green", ["Azul"] = "Blue", ["Vermelho"] = "Red",
    ["Amarelo"] = "Yellow", ["Roxo"] = "Purple", ["Laranja"] = "Orange", ["Rosa"] = "Pink",
    ["Carga Máxima do Especial"] = "Max Special Charge", ["Seu especial sai sempre com carga cheia."] = "Your special always comes out fully charged.",
    ["Saque Máximo"] = "Max Serve", ["Saque com a potência máxima."] = "Serve with maximum power.",
    ["Pés de Chumbo"] = "Lead Feet", ["Mostra um botão LF pra cair rápido no ar."] = "Shows an LF button to drop fast in the air.",
    ["Tecla dos Pés de Chumbo"] = "Lead Feet Key", ["Tecla que ativa a queda (com o recurso ligado)."] = "Key that triggers the drop (feature on).",
    ["ESP de Pulo"] = "Jump ESP", ["Destaca inimigos enquanto pulam."] = "Highlights enemies while they jump.",
    ["Anti-Lag"] = "Anti-Lag", ["Reduz os gráficos pra rodar mais leve."] = "Lowers graphics to run lighter.",
    ["Shift Lock Automático"] = "Auto Shift Lock", ["Vira o personagem pra câmera ao pular."] = "Turns the character toward the camera on jump.",
    ["Desativar Tremor de Câmera"] = "Disable Camera Shake", ["Remove o tremor de câmera do jogo."] = "Removes the game's camera shake.",
    ["Efeito escolhido"] = "Score effect", ["Pesquise ou favorite com a estrela."] = "Search or favorite with the star.",
    ["Trocar Efeito de Ponto"] = "Change Score Effect", ["Troca o efeito do seu ponto (só pra você)."] = "Changes your point effect (client-side).",
    ["Efeito Aleatório"] = "Random Effect", ["Sorteia um efeito a cada ponto (usa a lista)."] = "Picks an effect each point (uses the list).",
    ["Adicionar à lista"] = "Add to list", ["Escolha um efeito pra entrar no sorteio."] = "Pick an effect to join the draw.",
    ["Adicionar efeito..."] = "Add effect...",
    ["Normalizar %"] = "Normalize %", ["Ajusta tudo pra somar 100%."] = "Rescales everything to total 100%.",
    ["Limpar lista"] = "Clear list", ["Remove todos os efeitos da lista."] = "Removes all effects from the list.",
    ["Marcador de Queda"] = "Landing Marker", ["Mostra onde a bola cai: dentro, fora ou rede."] = "Shows where the ball lands: in, out or net.",
    ["Skin da bola"] = "Ball skin", ["Trocar Skin da Bola"] = "Change Ball Skin", ["Aplica em toda bola nova."] = "Applies to every new ball.",
    ["Skin Aleatória"] = "Random Skin", ["Sorteia uma skin a cada bola."] = "Picks a skin each ball.",
    ["Trocar Camisa"] = "Change Jersey", ["Mantém a camisa (reaplica ao renascer)."] = "Keeps the jersey (reapplies on respawn).",
    ["Card"] = "Card", ["Trocar Card"] = "Change Card", ["Troca o card do seu ponto."] = "Changes your point card.",
    ["Card Aleatório"] = "Random Card", ["Sorteia um card a cada ponto."] = "Picks a card each point.",
    ["Testar Card"] = "Test Card", ["Mostra o card agora."] = "Shows the card now.",
    ["Coletar Missões"] = "Claim Quests", ["Resgata as recompensas de missões prontas."] = "Claims ready quest rewards.",
    ["Coletar Recompensas de Nível"] = "Claim Level Rewards", ["Resgata as recompensas de nível disponíveis."] = "Claims available level rewards.",
    ["Resgatar Todos os Códigos"] = "Redeem All Codes", ["Busca códigos novos e resgata (até 3)."] = "Fetches new codes and redeems (up to 3).",
    ["Português"] = "Português", ["English"] = "English", ["Escolha o idioma da interface."] = "Choose the interface language.",
    ["Custom Protect"] = "Custom Protect", ["Nome"] = "Name", ["Aparece no lugar do seu nome real."] = "Shown instead of your real name.",
    ["Troca seu nome na nametag, avisos e card."] = "Swaps your name on nametag, alerts and card.",
    ["Lado das notificações"] = "Notification side", ["Onde os avisos aparecem."] = "Where alerts appear.",
    ["Esquerda"] = "Left", ["Centro"] = "Center", ["Direita"] = "Right",
    ["Tamanho da GUI"] = "GUI size", ["Escala do painel em %."] = "Panel scale in %.",
    ["Transparência da GUI"] = "GUI transparency", ["Menor % = mais opaca."] = "Lower % = more opaque.",
    ["Habilidades"] = "Abilities", ["Efeitos"] = "Effects", ["Previsão"] = "Prediction", ["Cosméticos"] = "Cosmetics",
    ["Configs Salvas"] = "Saved Configs", ["Gráficos"] = "Graphics",
    ["Cor do ESP"] = "ESP Color", ["Cor do contorno dos inimigos que pulam."] = "Outline color of jumping enemies.",
    ["Só contorno"] = "Outline only", ["Esconde o preenchimento do corpo."] = "Hides the body fill.",
    ["Modo do marcador"] = "Marker mode",
    ["Marcação, Marcação + tempo ou Completo (dentro/fora/rede)."] = "Marker, Marker + time or Full (in/out/net).",
    ["Marcação"] = "Marker", ["Marcação + tempo"] = "Marker + time", ["Completo"] = "Full",
    ["Tamanho da marcação"] = "Marker size", ["Tamanho do círculo no chão."] = "Size of the ground circle.",
    ["Tremor de Câmera"] = "Camera Shake",
    ["Aparência"] = "Appearance", ["Sobre"] = "About", ["Log de alterações"] = "Changelog",
    ["Mostrar descrições"] = "Show descriptions", ["Exibe explicações das opções."] = "Show explanations for options.",
    ["Cores"] = "Colors", ["Estilo e fundo"] = "Style & background", ["Comunidade"] = "Community",
    ["Cor de destaque"] = "Accent color", ["Cor principal dos botões e detalhes."] = "Main color of buttons and details.",
    ["Destaque personalizado (hex)"] = "Custom accent (hex)", ["Ex.: #A878FF. Vazio usa a cor acima."] = "E.g. #A878FF. Empty uses the color above.",
    ["Cor de fundo"] = "Background color", ["Cor base do painel."] = "Base color of the panel.",
    ["Fundo personalizado (hex)"] = "Custom background (hex)",
    ["Cor das bordas"] = "Border color", ["Contorno da janela e dos cards."] = "Outline of the window and cards.",
    ["Bordas personalizadas (hex)"] = "Custom borders (hex)",
    ["Fundo"] = "Background", ["Sólido, gradiente ou automático (segue o estilo)."] = "Solid, gradient or automatic (follows the style).",
    ["Automático"] = "Automatic", ["Sólido"] = "Solid", ["Gradiente"] = "Gradient",
    ["Arredondamento"] = "Roundness", ["Raio dos cantos dos cards."] = "Corner radius of the cards.",
    ["Fonte"] = "Font", ["Fonte usada em toda a GUI."] = "Font used across the GUI.",
    ["Animações"] = "Animations", ["Desligadas, Suaves ou Completas (com brilho e hover)."] = "Off, Smooth or Full (with glow and hover).",
    ["Desligadas"] = "Off", ["Suaves"] = "Smooth", ["Completas"] = "Full",
    ["Botão de abrir"] = "Open button", ["Como abrir o painel: pílula ou bolha."] = "How to open the panel: pill or bubble.",
    ["Pílula"] = "Pill", ["Bolha"] = "Bubble",
    ["Padrão"] = "Default", ["Grafite"] = "Graphite", ["Roxo escuro"] = "Dark purple", ["Azul escuro"] = "Dark blue",
    ["Verde escuro"] = "Dark green", ["Vinho"] = "Wine", ["Preto puro"] = "Pure black", ["Cinza"] = "Gray",
    ["Preto"] = "Black", ["Ciano"] = "Cyan",
    ["Entrar no Discord"] = "Join Discord", ["Copia o convite e tenta abrir o Discord."] = "Copies the invite and tries to open Discord.",
    ["Convite copiado: %s"] = "Invite copied: %s", ["Não consegui copiar. Convite: %s"] = "Couldn't copy. Invite: %s",
    ["Adicionado"] = "Added", ["Alterado"] = "Changed", ["Modificado"] = "Modified", ["Excluído"] = "Removed", ["Corrigido"] = "Fixed",
    ["Versão 1.0"] = "Version 1.0",
    ["Avisos"] = "Notices", ["Últimos avisos"] = "Latest notices", ["Linhas"] = "Lines",
    ["Linhas nos inimigos"] = "Enemy lines", ["O que o Anti-Lag afeta"] = "What Anti-Lag affects",
    ["Linhas nos Inimigos"] = "Enemy Lines", ["Mostra pra onde cada jogador está olhando e se movendo."] = "Shows where each player is facing and moving.",
    ["Mostrar"] = "Show", ["Quem recebe a linha."] = "Who gets a line.", ["Inimigos"] = "Enemies", ["Time"] = "Team", ["Todos"] = "All",
    ["Cor da linha"] = "Line color", ["Cor das linhas."] = "Color of the lines.",
    ["Espessura da linha"] = "Line thickness", ["Grossura em studs."] = "Thickness in studs.",
    ["Distância da linha"] = "Line distance", ["Comprimento em studs."] = "Length in studs.",
    ["Linha de movimento"] = "Movement line", ["Mostra também pra onde o jogador está andando."] = "Also shows where the player is moving.",
    ["Personagens"] = "Characters", ["Skins e roupas dos outros jogadores (avatar do Roblox)."] = "Skins and clothes of other players (Roblox avatars).",
    ["Texturas e materiais da bola."] = "Ball textures and materials.",
    ["Quadra"] = "Court", ["Cenário, materiais e texturas da quadra."] = "Scenery, materials and textures of the court.",
    ["Partículas, rastros e luzes (score effects e outros)."] = "Particles, trails and lights (score effects and more).",
    ["Iluminação e sombras"] = "Lighting and shadows", ["Sombras, névoa e pós-processamento."] = "Shadows, fog and post-processing.",
    ["Qualidade gráfica"] = "Graphics quality", ["Nível de qualidade do Roblox."] = "Roblox quality level.",
    ["Tema"] = "Theme", ["Automático usa Halloween de 20/10 a 02/11."] = "Automatic uses Halloween from Oct 20 to Nov 2.",
    ["Halloween"] = "Halloween", ["Nenhum"] = "None",
    ["Pílula, bolha ou nenhum (só pela tecla do painel)."] = "Pill, bubble or none (panel key only).",
    ["Transparência da pílula"] = "Pill transparency", ["Só o botão pílula."] = "Pill button only.",
    ["Transparência da bolha"] = "Bubble transparency", ["Só o botão bolha."] = "Bubble button only.",
    ["Defina a tecla do painel antes de usar Nenhum."] = "Set the panel key before using None.",
    ["Nome pra criar ou renomear uma config."] = "Name to create or rename a config.",
    ["Pesquise ou escolha uma. [Auto] carrega ao iniciar."] = "Search or pick one. [Auto] loads on start.",
    ["Renomear"] = "Rename", ["Renomeia a escolhida pro nome digitado."] = "Renames the chosen one to the typed name.",
    ["Renomeada: %s"] = "Renamed: %s", ["Não consegui renomear."] = "Couldn't rename.",
    ["Estilo da GUI"] = "GUI style", ["Clean: simples. Soft: brilho e degradê."] = "Clean: simple. Soft: glow and gradient.",
    ["Tecla do painel"] = "Panel key", ["Toque na caixa e aperte a tecla."] = "Tap the box and press a key.",
    ["Descarregar Script"] = "Unload Script", ["Desfaz tudo e fecha o menu."] = "Undoes everything and closes the menu.",
    ["Nome da config"] = "Config name", ["Nome pra criar uma config."] = "Name to create a config.",
    ["Config escolhida"] = "Saved configs", ["Pesquise ou escolha uma."] = "Search or pick one.",
    ["Criar"] = "Create", ["Salva as opções atuais com o nome digitado."] = "Saves current options under the typed name.",
    ["Carregar"] = "Load", ["Aplica a config escolhida."] = "Applies the chosen config.",
    ["Sobrescrever"] = "Overwrite", ["Atualiza a escolhida com as opções atuais."] = "Updates the chosen one with current options.",
    ["Apagar"] = "Delete", ["Remove a config escolhida."] = "Removes the chosen config.",
    ["Definir como Auto Load"] = "Set as Auto Load", ["Carrega sozinha ao iniciar o script."] = "Loads automatically on script start.",
    ["Limpar Auto Load"] = "Clear Auto Load", ["Para de carregar automaticamente."] = "Stops loading automatically.",
    ["Aviso"] = "Warning", ["Seu executor não suporta hooks."] = "Your executor doesn't support hooks.",
    ["Recompensas"] = "Rewards", ["Não achei o remote de nível."] = "Couldn't find the level remote.",
    ["Recompensas de nível solicitadas."] = "Level rewards requested.", ["Falha ao coletar."] = "Failed to claim.",
    ["Não achei o remote de missões."] = "Couldn't find the quest remote.", ["Recompensas de missões solicitadas."] = "Quest rewards requested.",
    ["Códigos"] = "Codes", ["Não achei o remote de códigos."] = "Couldn't find the codes remote.",
    ["Não consegui buscar a lista de códigos."] = "Couldn't fetch the code list.", ["Nenhum código novo encontrado."] = "No new codes found.",
    ["%d código(s) enviado(s)."] = "%d code(s) sent.",
    ["Seu executor não suporta salvar arquivos."] = "Your executor can't save files.",
    ["Falha ao montar a configuração."] = "Failed to build the config.", ["Falha ao gravar o arquivo."] = "Failed to write the file.",
    ["Config não encontrada."] = "Config not found.", ["Arquivo de config inválido."] = "Invalid config file.",
    ["Carregada: %s"] = "Loaded: %s", ["Escolha uma config na lista."] = "Pick a config from the list.",
    ["Digite um nome primeiro."] = "Type a name first.", ["Já existe. Use Sobrescrever."] = "Already exists. Use Overwrite.",
    ["Criada: %s"] = "Created: %s", ["Atualizada: %s"] = "Updated: %s", ["Apagada: %s"] = "Deleted: %s",
    ["Não consegui apagar."] = "Couldn't delete.", ["Auto load: %s"] = "Auto load: %s", ["Auto load removido."] = "Auto load cleared.",
    ["nenhum"] = "none", ["Já está na lista."] = "Already in the list.",
    ["Carregado. Toque na pílula pra abrir/fechar."] = "Loaded. Tap the pill to open/close.",
    ["Aleatória: %s"] = "Random: %s", ["Aleatório: %s"] = "Random: %s", ["Nome: %s"] = "Name: %s",
    ["Tremor de câmera: %d módulo(s) tratado(s)."] = "Camera Shake: %d module(s) handled.",
}

local extraTranslations = {
    ["Trajetória da bola"] = "Ball trajectory", ["Mostra a curva prevista até o local da queda."] = "Shows the predicted arc to the landing point.",
    ["Detector de tilt"] = "Tilt detector", ["Detector de tilt (estimado)"] = "Tilt detector (estimated)",
    ["Estima a direção pelo movimento dos outros jogadores em relação ao corpo."] = "Estimates other players' movement relative to their facing.",
    ["Cor do marcador"] = "Marker color", ["Cor da trajetória"] = "Trajectory color", ["Automática"] = "Automatic",
    ["Marcador: cor personalizada"] = "Marker: custom color", ["Trajetória: cor personalizada"] = "Trajectory: custom color",
    ["Movimento: jogadores"] = "Movement: players", ["Movimento: cor"] = "Movement: color", ["Movimento: espessura"] = "Movement: thickness", ["Movimento: distância máxima"] = "Movement: maximum distance",
    ["Otimização e desempenho"] = "Optimization and performance", ["Mostrar botões de ação"] = "Show action buttons",
    ["JOGABILIDADE"] = "GAMEPLAY", ["VISUAIS"] = "VISUALS", ["FERRAMENTAS"] = "TOOLS", ["INTERFACE"] = "INTERFACE", ["Acionado"] = "Triggered",
    ["Créditos"] = "Credits", ["Gráficos"] = "Graphics", ["Performance nativa"] = "Native performance",
    ["Ajustes antigos (inativos)"] = "Old settings (inactive)", ["Paleta do efeito selecionado"] = "Selected effect palette",
    ["Bater desync pode fazer a bola ir para outro lugar onde você não está olhando."] = "Hitting while desynced may send the ball somewhere other than where you are looking.",
    ["Na visão de outros, você pode ficar atrasado."] = "Other players may see you lag behind.",
    ["Clique novamente para confirmar."] = "Click again to confirm.",
    ["Efeito RGB"] = "RGB effect", ["Alterna as cores dos efeitos durante a emissão."] = "Cycles effect colors during emission.",
    ["HUD de sessão"] = "Session HUD", ["Tamanho dos indicadores"] = "Indicator size", ["Transparência do HUD"] = "HUD transparency",
    ["Posição do HUD"] = "HUD position", ["Esquerda"] = "Left", ["Centro"] = "Center", ["Direita"] = "Right", ["Exibir ícones no HUD"] = "Show HUD icons",
    ["Gradiente"] = "Gradient", ["Transição contínua entre duas cores."] = "Continuous transition between two colors.",
    ["Velocidade do gradiente"] = "Gradient speed", ["Cor 1 do gradiente"] = "Gradient color 1", ["Cor 2 do gradiente"] = "Gradient color 2",
    ["Escolher cor"] = "Choose color", ["RGB da Bola / VFX"] = "Ball / VFX RGB", ["Anima as cores da bola e efeitos compatíveis."] = "Animates the ball and compatible effects.",
    ["Velocidade RGB"] = "RGB speed", ["Velocidade de variação das cores."] = "Color cycle speed.",
    ["Delay do Auto Shift (ms)"] = "Auto Shift delay (ms)",
    ["Atraso antes de virar após o pulo. Zero desativa o atraso."] = "Delay before turning after jumping. Zero disables the delay.",
    ["Deseja descarregar o Daishyn Zoom?"] = "Unload Daishyn Zoom?", ["Descarregar"] = "Unload",
    ["Deseja entrar novamente no servidor?"] = "Do you want to rejoin this server?", ["Deseja tentar o rollback e reentrar?"] = "Attempt rollback and rejoin?",
    ["Excluir configuração"] = "Delete configuration", ["Sobrescrever"] = "Overwrite", ["Importar"] = "Import",
    ["Notificações"] = "Notifications", ["Ativar notificações"] = "Enable notifications",
    ["Mostra avisos de ações e atalhos; confirmações continuam disponíveis."] = "Shows action and shortcut notices; confirmations remain available.",
    ["Sessão"] = "Session", ["Reentrar no servidor"] = "Rejoin", ["Abre uma confirmação antes de reentrar no servidor."] = "Opens a confirmation before rejoining the server.",
    ["Rollback e reentrar"] = "Rollback and rejoin", ["Tenta reverter ações recentes e entrar novamente."] = "Attempts to roll back recent actions and rejoin.",
    ["Opções"] = "Options", ["Catálogo"] = "Catalog", ["Rollback manual"] = "Manual rollback", ["Controles do jogo"] = "Game controls",
    ["Presets de teclas"] = "Key presets", ["Winstreak e rank local"] = "Local winstreak and rank",
    ["Copiar avatar"] = "Copy avatar", ["Janelas flutuantes"] = "Floating windows", ["Abrir o painel"] = "Open panel",
    ["Estilo"] = "Style", ["PERSONALIZAÇÃO  /  FERRAMENTAS"] = "CUSTOMIZATION  /  TOOLS",
    ["Oculta o cenário e as sombras, preservando a quadra e os efeitos."] = "Hides scenery and shadows while keeping the court and effects.",
    ["Anti-lag: cenário e sombras"] = "Anti-lag: scenery and shadows",
    ["Oculta cenário local e sombras, preservando áreas identificadas da quadra."] = "Hides local scenery and shadows while keeping identified court areas.",
    ["Configuração original do jogo."] = "Original game setting.", ["Configuração original; pode ocultar efeitos."] = "Original setting; may hide effects.",
    ["Aplicar preferências salvas"] = "Apply saved preferences", ["Efeito sem interação no jogador"] = "Effect without player interaction",
    ["Supernova, BlackHole, Green Energy e TimeStop selecionados."] = "Selected Supernova, Black Hole, Green Energy and Time Stop effects.",
    ["Efeito nativo com Ultra Fast"] = "Native effect with Ultra Fast", ["Tenta acionar o efeito escolhido; o jogo pode ocultá-lo."] = "Attempts to play the selected effect; the game may hide it.",
    ["Cor do efeito selecionado"] = "Selected effect color", ["Abre a paleta de cores do efeito escolhido."] = "Opens the selected effect's color palette.",
    ["Cor / time da camisa"] = "Jersey color / team", ["Usa as variantes disponíveis para a camisa escolhida."] = "Uses the available variants for the selected jersey.",
    ["Sincronizar visuais (teste)"] = "Sync visuals (test)", ["Compartilha jerseys, identidade e efeitos no mesmo servidor."] = "Shares jerseys, identity and effects in the same server.",
    ["Card de temporada: visual local"] = "Season card: local visual", ["Vitórias"] = "Wins", ["Derrotas"] = "Losses", ["Rank visual"] = "Visual rank",
    ["Personalizar card de temporada"] = "Customize season card", ["Usa os mesmos valores em todas as temporadas, apenas na sua tela."] = "Uses the same values for every season, only on your screen.",
    ["Atualizar catálogo"] = "Refresh catalog", ["Recarrega efeitos, bolas, camisas e cards disponíveis neste cliente."] = "Reloads effects, balls, jerseys and cards available on this client.",
    ["Rollback e reentrar"] = "Rollback and rejoin", ["Tenta reverter ações recentes e entrar novamente."] = "Attempts to revert recent actions and rejoin.",
    ["Mostrar OG na nametag"] = "Show OG on nametag", ["Altera a visibilidade do ícone localmente."] = "Changes icon visibility locally.", ["Prévia OG"] = "OG preview",
    ["Estilo visual"] = "Visual style", ["Nome do estilo"] = "Style name", ["Personalizar estilo"] = "Customize style",
    ["Personalizar maestria"] = "Customize mastery", ["Altera localmente a estrela ao lado do estilo."] = "Changes the star beside the style locally.",
    ["Número da maestria"] = "Mastery number", ["Digite o número que deve aparecer na estrela."] = "Enter the number to show on the star.", ["Número"] = "Number",
    ["Cor da maestria"] = "Mastery color", ["Digite uma cor hexadecimal, por exemplo #FF00FF."] = "Enter a hexadecimal color, e.g. #FF00FF.",
    ["Nível visual"] = "Visual level", ["Personalizar nível"] = "Customize level",
    ["Aplicar"] = "Apply", ["Original"] = "Original", ["PALETA DE CORES"] = "COLOR PALETTE", ["COR SELECIONADA"] = "SELECTED COLOR",
    ["Ativado"] = "On", ["Desativado"] = "Off", ["Limpar campos"] = "Clear fields", ["Não altera controles do jogo."] = "Does not change game controls.",
    ["Teclas de referência"] = "Reference keys", ["Envia somente as teclas preenchidas."] = "Sends only the filled-in keys.",
    ["Preenche E, R e mouse; não representa a leitura real do jogo."] = "Fills in E, R and mouse; does not read the actual game settings.",
    ["Nome do preset"] = "Preset name", ["Selecionar preset"] = "Select preset", ["Novo nome"] = "New name", ["Criar / salvar"] = "Create / save", ["Excluir"] = "Delete",
    ["Preenche os campos; use Aplicar para enviar."] = "Fills in the fields; use Apply to send.",
    ["Personalizar winstreak"] = "Customize winstreak", ["Rank da nametag"] = "Nametag rank", ["Personalizar rank da nametag"] = "Customize nametag rank",
    ["Usuário ou ID"] = "Username or ID", ["@usuario ou ID"] = "@username or ID", ["Jogadores no servidor"] = "Players in server", ["Buscar avatar"] = "Find avatar",
    ["Carrega a prévia 3D; arraste para girar."] = "Loads the 3D preview; drag to rotate.", ["Aplicar avatar"] = "Apply avatar", ["Troca roupas, acessórios, rosto e cores localmente."] = "Changes clothes, accessories, face and colors locally.",
    ["Desfazer"] = "Undo", ["Volta à aparência anterior."] = "Returns to the previous appearance.", ["Restaurar"] = "Restore", ["Devolve sua aparência anterior ao teste."] = "Restores your appearance from before the test.",
    ["Mostrar opções ativas"] = "Show active options", ["Mostrar keybinds"] = "Show keybinds",
    ["Bolha, pílula ou nenhum (só pela tecla do painel)."] = "Bubble, pill or none (panel key only).",
    ["Ex.: #101018. Vazio usa a cor acima."] = "E.g. #101018. Empty uses the color above.", ["Ex.: #FFFFFF. Vazio usa a cor acima."] = "E.g. #FFFFFF. Empty uses the color above.",
    ["Discord do Darei"] = "Darei's Discord", ["discord.gg/upNPTf2SP — clique para copiar o convite."] = "discord.gg/upNPTf2SP — click to copy the invite.",
}
for key, value in pairs(extraTranslations) do UI.EN[key] = value end

local effectWeights = nil
local function autoText()
    return UI.trf("Auto load: %s", readAutoload() or UI.tr("nenhum"))
end

local JogoPage = UI.tab("Main")
local Jogo = { Hitbox = JogoPage, Habilidades = JogoPage, Linhas = JogoPage, Desempenho = JogoPage }

local gSpec = Jogo.Habilidades:group("Especiais e Saque")
gSpec:toggle({
    Title = "Carga Máxima do Especial", Desc = "Seu especial sai sempre com carga cheia.",
    Id = "maxcharge", Hotkey = true,
    Callback = function(v)
        Cfg.MaxCharge = v
        if v and not installHook() then Cfg.MaxCharge = false end
    end,
})
gSpec:toggle({
    Title = "Saque Máximo", Desc = "Saque com a potência máxima.",
    Id = "maxserve", Hotkey = true,
    Callback = function(v)
        Cfg.MaxServe = v
        if v and not installHook() then Cfg.MaxServe = false end
    end,
})

local gHit = Jogo.Hitbox:group("Hitbox")
gHit:toggle({
    Title = "Hitbox da Bola", Desc = "Cria uma esfera de alcance em volta da bola.",
    Id = "hb_on", Hotkey = true,
    Callback = function(v)
        hbSet(v)
    end,
})
gHit:slider({
    Title = "Tamanho do Hitbox", Desc = "Alcance em studs (máx. 20). Toque no número pra digitar.",
    Id = "hb_size", Min = 0, Max = 20, Step = 0.1, TypeStep = 0.1, Value = 5,
    Callback = function(v)
        HB.size = v
        hbApply()
    end,
})
gHit:dropdown({
    Title = "Cor do Hitbox", Desc = "Cor da esfera.",
    Id = "hb_color", Options = HB_COLOR_NAMES, Value = "Laranja",
    Callback = function(v)
        local c = HB_COLORS[v]
        if c then
            HB.color, HB.transp = c[1], c[2]
            hbApply()
        end
    end,
})
gHit:button({
    Title = "Remover Hitboxes", Desc = "Apaga as esferas da bola.",
    Callback = hbRemove,
})

local gMove = Jogo.Habilidades:group("Movimento")
local lfFloat = UI.floatButton("LF", 0, leadFeet)
gMove:toggle({
    Title = "Pés de Chumbo", Desc = "Mostra um botão LF pra cair rápido no ar.",
    Id = "leadfeet", Hotkey = true,
    Callback = function(v)
        Cfg.LeadFeet = v
        lfFloat:Show(v)
    end,
})
gMove:keybind({
    Title = "Tecla dos Pés de Chumbo", Desc = "Tecla que ativa a queda (com o recurso ligado).",
    Id = "leadfeet_act", Key = "G", Callback = leadFeet,
})
gMove:toggle({
    Title = "ESP de Pulo", Desc = "Destaca inimigos enquanto pulam.",
    Id = "esp", Hotkey = true,
    Callback = function(v)
        espSet(v)
    end,
})
gMove:dropdown({
    Title = "Cor do ESP", Desc = "Cor do contorno dos inimigos que pulam.",
    Id = "esp_color", Options = { "Branco", "Verde", "Azul", "Vermelho", "Amarelo", "Roxo", "Laranja", "Rosa" },
    Value = "Vermelho",
    Callback = function(v)
        local c = HB_COLORS[v]
        if c then ESP.color = c[1] end
    end,
})
gMove:toggle({
    Title = "Só contorno", Desc = "Esconde o preenchimento do corpo.",
    Id = "esp_outline",
    Callback = function(v) ESP.outlineOnly = v end,
})

local gLines = Jogo.Linhas:group("Linhas nos inimigos")
gLines:toggle({
    Title = "Linhas nos Inimigos", Desc = "Mostra pra onde cada jogador está olhando e se movendo.",
    Id = "lines_on", Hotkey = true,
    Callback = function(v) LN.face = v; lnSet() end,
})
gLines:dropdown({
    Title = "Mostrar", Desc = "Quem recebe a linha.",
    Id = "lines_who", Options = { "Inimigos", "Time", "Todos" }, Value = "Inimigos",
    Callback = function(v) LN.who = v end,
})
gLines:dropdown({
    Title = "Cor da linha", Desc = "Cor das linhas.",
    Id = "lines_color", Options = { "Branco", "Verde", "Azul", "Vermelho", "Amarelo", "Roxo", "Laranja", "Rosa" },
    Value = "Vermelho",
    Callback = function(v)
        local c = HB_COLORS[v]
        if c then LN.color = c[1] end
    end,
})
gLines:slider({
    Title = "Espessura da linha", Desc = "Grossura em studs.",
    Id = "lines_width", Min = 0.05, Max = 1, Step = 0.05, TypeStep = 0.01, Value = 0.15,
    Callback = function(v) LN.width = v end,
})
gLines:slider({
    Title = "Distância da linha", Desc = "Comprimento em studs.",
    Id = "lines_dist", Min = 10, Max = 200, Step = 5, Value = 50,
    Callback = function(v) LN.dist = v end,
})
gLines:toggle({
    Title = "Linha de movimento", Desc = "Mostra para onde o jogador está se movendo, independentemente da direção.",
    Id = "lines_move", Value = false,
    Callback = function(v) LN.move = v; lnSet() end,
})
gLines:dropdown({Title = "Movimento: jogadores", Desc = "Quem recebe a linha de movimento.", Id = "lines_move_who",
    Options = {"Inimigos", "Time", "Todos"}, Value = "Inimigos", Callback = function(v) LN.moveWho = v end})
gLines:dropdown({Title = "Movimento: cor", Id = "lines_move_color", Options = {"Branco", "Verde", "Azul", "Vermelho", "Amarelo", "Roxo", "Laranja", "Rosa"}, Value = "Azul",
    Callback = function(v) local c = HB_COLORS[v]; if c then LN.moveColor = c[1] end end})
gLines:slider({Title = "Movimento: espessura", Id = "lines_move_width", Min = 0.05, Max = 1, Step = 0.05, TypeStep = 0.01, Value = 0.1,
    Callback = function(v) LN.moveWidth = v end})
gLines:slider({Title = "Movimento: distância máxima", Id = "lines_move_dist", Min = 10, Max = 200, Step = 5, Value = 50,
    Callback = function(v) LN.moveDist = v end})

local gPerf = Jogo.Desempenho:group("Otimização e desempenho")
local setSceneAntiLag
gPerf:toggle({
    Title = "Anti-Lag", Desc = "Aplica as categorias selecionadas abaixo.",
    Id = "antilag", Hotkey = true,
    Callback = function(v)
        Cfg.AntiLag = v
        if not v then alRestore() end
        if setSceneAntiLag then setSceneAntiLag(Cfg.AntiLag and AL.opts.scene) end
        if v then alRefresh() end
    end,
})
-- Anti-lag de cenário local: preserva as áreas da quadra identificadas no Explorer.
do
    -- Mantém os valores originais acessíveis à próxima execução para recuperar
    -- uma sessão interrompida antes de terminar a restauração.
    local shared = getgenv().__DaishynSceneRecovery
    if type(shared) ~= "table" then shared = {}; getgenv().__DaishynSceneRecovery = shared end
    for inst, record in pairs(shared) do
        pcall(function() if inst.Parent then inst[record.field] = record.original end end)
        shared[inst] = nil
    end
    local scene = {enabled = false, generation = 0, values = shared, conns = {}, shadows = nil}
    local protected = {court=true, experimentalcourtfloor=true, outercourt=true, zones=true,
        ballcollideonly=true, ballnocollide=true, camera=true, ["câmera"]=true, net=true, void=true}
    local function safeToHide(inst, root)
        if not inst.Parent then return false end
        local node = inst
        while node and node ~= root do
            local name = node.Name:lower()
            if name == "effects" or name == "effect" or name == "vfx" or name:match("^client_ball_") then return false end
            if node:IsA("Model") and Players:GetPlayerFromCharacter(node) then return false end
            if root.Name == "Map" and node.Parent == root then
                if protected[name] or name:find("court", 1, true) or name:find("net", 1, true) then return false end
            end
            node = node.Parent
        end
        return node == root
    end
    local function hide(inst, root)
        if not safeToHide(inst, root) or scene.values[inst] then return end
        local field
        if inst:IsA("BasePart") then field = "LocalTransparencyModifier"
        elseif inst:IsA("Decal") or inst:IsA("Texture") then field = "Transparency" end
        if not field then return end
        local ok, old = pcall(function() return inst[field] end)
        if not ok then return end
        local changed = pcall(function() inst[field] = 1 end)
        if changed then scene.values[inst] = {field = field, original = old} end
    end
    local function restore()
        for root, conn in pairs(scene.conns) do conn:Disconnect(); scene.conns[root] = nil end
        for inst, record in pairs(scene.values) do
            pcall(function()
                if inst.Parent and inst[record.field] == 1 then inst[record.field] = record.original end
            end)
            scene.values[inst] = nil
        end
        if scene.shadows ~= nil then
            scene.shadows = nil
            setShadowOwner("scene", false)
        end
    end
    local function bind(root)
        if not scene.enabled or not root or scene.conns[root] then return end
        local generation = scene.generation
        scene.conns[root] = root.DescendantAdded:Connect(function(inst)
            if scene.enabled and generation == scene.generation then hide(inst, root) end
        end)
        task.spawn(function()
            local all = root:GetDescendants()
            for index, inst in ipairs(all) do
                if not mine() or not scene.enabled or generation ~= scene.generation then return end
                hide(inst, root)
                if index % 200 == 0 then task.wait() end
            end
        end)
    end
    local function setEnabled(on)
        scene.generation += 1
        scene.enabled = on
        restore()
        if on then
            scene.shadows = true
            setShadowOwner("scene", true)
            local lobby, map = workspace:FindFirstChild("Volleyball Lobby"), workspace:FindFirstChild("Map")
            if lobby then bind(lobby) end
            if map then bind(map) end
            if not lobby and not map then notify("Performance", "Lobby e mapa ainda não encontrados.") end
        end
    end
    STATE.connect(workspace.ChildAdded, function(root)
        if scene.enabled and (root.Name == "Volleyball Lobby" or root.Name == "Map") then bind(root) end
    end)
    STATE.onCleanup(function() setEnabled(false) end)
    setSceneAntiLag = function(on)
        if scene.enabled ~= on then setEnabled(on) end
    end
end
gPerf:toggle({Title="Cenário",Id="al_scene",Value=true,Desc="Oculta o cenário fora da quadra e suas sombras.",Callback=function(v)
    AL.opts.scene=v
    if Cfg.AntiLag then alRestore();setSceneAntiLag(v);alRefresh() end
end})
for _,item in ipairs({{"chars","Personagens"},{"ball","Bola"},{"court","Quadra"},{"fx","Efeitos"},{"light","Iluminação e sombras"},{"quality","Qualidade gráfica"}}) do
    gPerf:toggle({Title=item[2],Id="al_"..item[1],Value=true,Callback=function(v) AL.opts[item[1]]=v;alRefresh() end})
end
-- A API não fornece leitura confiável do estado: ações explícitas não fingem sincronização.
do
    local pending=false
    local status=gPerf:note("Ultra Fast Mode: estado nativo não confirmado.")
    local function setUltra(value)
        if pending then status:SetText("Ultra Fast Mode: solicitação em andamento.");return end
        local remote=path(RS,"Packages","_Index","sleitnick_knit@1.7.0","knit","Services","SettingsService","RF","ChangeSetting")
        if not remote or not remote:IsA("RemoteFunction") then status:SetText("Ultra Fast Mode: configuração nativa indisponível.");return end
        pending=true
        local ok,result=pcall(remote.InvokeServer,remote,"UltraFastMode",value)
        pending=false
        if not mine() then return end
        if not ok or result==false then status:SetText("Ultra Fast Mode: solicitação falhou ou foi recusada; ajuste no jogo.")
        else status:SetText("Ultra Fast Mode: solicitação enviada; confirme no jogo.") end
    end
    gPerf:button({Title="Ativar Ultra Fast Mode",Callback=function() setUltra(true) end})
    gPerf:button({Title="Desativar Ultra Fast Mode",Callback=function() setUltra(false) end})
end

local PersonagemPage = UI.tab("Character")
local Personagem = { Movimento = PersonagemPage, Camera = PersonagemPage }
local gChar = Personagem.Movimento:group("Shift Lock")
gChar:toggle({
    Title = "Shift Lock Automático", Desc = "Vira o personagem pra câmera ao pular.",
    Id = "autoshift", Hotkey = true,
    Callback = function(v) slSet(v) end,
})
local delayWarning = gChar:note("", 78, true)
local function updateShiftWarning(value)
    local messages={}
    if value <= 20 then table.insert(messages, UI.lang == "English" and "HITTING WHILE DESYNCED MAY SEND THE BALL AWAY FROM WHERE YOU ARE LOOKING." or "BATER DESYNC PODE FAZER A BOLA IR PARA OUTRO LUGAR ONDE VOCÊ NÃO ESTÁ OLHANDO.") end
    if value >= 20 then table.insert(messages, UI.lang == "English" and "OTHER PLAYERS MAY SEE YOU LAG BEHIND." or "NA VISÃO DE OUTROS, VOCÊ PODE FICAR ATRASADO.") end
    delayWarning:SetText(table.concat(messages, "\n"))
end
gChar:slider({Title = "Delay do Auto Shift (ms)", Desc = "Atraso antes de virar após o pulo. Zero desativa o atraso.",
    Id = "autoshift_delay_ms", Min = 0, Max = 40, Step = 1, TypeStep = 1, Value = 30,
    Callback = function(value) SL.delayMs = math.clamp(math.floor(tonumber(value) or 30), 0, 40);updateShiftWarning(SL.delayMs) end})
updateShiftWarning(SL.delayMs)
local gCam = Personagem.Camera:group("Tremor de Câmera")
gCam:toggle({
    Title = "Desativar Tremor de Câmera", Desc = "Remove o tremor de câmera do jogo.",
    Id = "noshake", Hotkey = true,
    Callback = function(v)
        csSet(v)
        if v then
            task.delay(0.5, function()
                local n = 0
                for _ in pairs(CS.patched) do n += 1 end
                notify("Câmera", UI.trf("Tremor de câmera: %d módulo(s) tratado(s).", n))
            end)
        end
    end,
})

local VisuaisPage = UI.tab("Visuals")
local BallPage = UI.tab("Ball")
local Visuais = { Efeitos = VisuaisPage, Previsao = BallPage, Cosmeticos = VisuaisPage }

local gFx = Visuais.Efeitos:group("Efeito de Ponto")
local effectDropdown = gFx:dropdown({
    Title = "Efeito escolhido", Desc = "Pesquise ou favorite com a estrela.",
    Id = "fx_sel", Options = effects, Value = Cfg.Effect, Favorites = true, Refresh = function() return Catalog.refresh("ScoreEffect") end,
    Callback = function(v)
        Cfg.Effect = v
        if refreshFxColorSummary then refreshFxColorSummary() end
        if UI.paletteEffectName and UI.openEffectPalette then UI.openEffectPalette(v) end
    end,
})
gFx:toggle({
    Title = "Trocar Efeito de Ponto", Desc = "Troca o efeito do seu ponto (só pra você).",
    Id = "fx_on", Hotkey = true,
    Callback = function(v)
        Cfg.EffectOn = v
        fxUpdate()
    end,
})


gFx:toggle({Title = "Efeito sem interação no jogador", Id = "fx_no_player_interaction",
    Desc = "Supernova, BlackHole, Green Energy e TimeStop selecionados.",
    Callback = function(v) FX.noInteraction = v end})
gFx:toggle({Title="Efeito nativo com Ultra Fast", Desc="Tenta acionar o efeito escolhido; o jogo pode ocultá-lo.", Id="fx_visual_only", Callback=function(v)
    FXPreview.enabled=v
    if not v then FXPreview.clear() end
    fxUpdate()
end})
gFx:note("Sem interação: Supernova, Green Energy, BlackHole e os dois TimeStop selecionados. Outros efeitos não foram verificados.")
local gFxColors = Visuais.Efeitos:group("Paleta do efeito selecionado")
do
    local colorFile = FOLDER .. "/effect-colors.json"
    if fsReady() and isfile and isfile(colorFile) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(colorFile)) end)
        if ok and type(data) == "table" then
            for name, item in pairs(data) do
                if type(name) == "string" and type(item) == "table" then
                    local r, g, b = tonumber(item.r), tonumber(item.g), tonumber(item.b)
                    if r and g and b then
                        local color=Color3.fromRGB(math.clamp(r,0,255), math.clamp(g,0,255), math.clamp(b,0,255))
                        if name == "__shared" then FXPalette.sharedColor=color
                        else FXPalette.settings[name] = {enabled = item.enabled == true, choice = "Personalizada", custom = color} end
                    end
                end
            end
        end
    end
    local function persistColors()
        if not fsReady() then return false end
        local data = {}
        for name, item in pairs(FXPalette.settings) do
            if item.custom and typeof(item.custom) == "Color3" then
                data[name] = {enabled = item.enabled == true, r = math.floor(item.custom.R*255+0.5),
                    g = math.floor(item.custom.G*255+0.5), b = math.floor(item.custom.B*255+0.5)}
            end
        end
        if FXPalette.sharedColor then
            local c=FXPalette.sharedColor
            data.__shared={r=math.floor(c.R*255+0.5),g=math.floor(c.G*255+0.5),b=math.floor(c.B*255+0.5)}
        end
        local ok, json = pcall(HttpService.JSONEncode, HttpService, data)
        if not ok then return false end
        return pcall(writefile, colorFile, json)
    end
    FXPalette.persist = persistColors
    local currentColorNote = gFxColors:note("")
    refreshFxColorSummary = function()
        local item = FXPalette.settings[Cfg.Effect]
        local color = FXPalette.sharedColor or (item and item.enabled and (item.choice == "Personalizada" and item.custom or FXPalette.colors[item.choice]))
        local colorText = typeof(color) == "Color3" and UI.tr("Personalizada") or UI.tr("Original")
        currentColorNote:SetText(string.format("%s: %s", tostring(Cfg.Effect), colorText))
    end
    refreshFxColorSummary()
    gFxColors:button({Title = "Cor do efeito selecionado", Desc = "Abre a paleta de cores do efeito escolhido.", Callback = function()
        if type(Cfg.Effect) ~= "string" or Cfg.Effect == "" then
            notify("Paleta", "Selecione um efeito primeiro.")
        elseif UI.openEffectPalette then
            UI.openEffectPalette(Cfg.Effect)
        else
            notify("Paleta", "A paleta ainda está carregando.")
        end
    end})
end

local gList = Visuais.Efeitos:group("Lista de Efeitos (sorteio)")
gList:toggle({
    Title = "Efeito Aleatório", Desc = "Sorteia um efeito a cada ponto (usa a lista).",
    Id = "fx_rand", Hotkey = true,
    Callback = function(v)
        Cfg.EffectRandom = v
        fxUpdate()
    end,
})
local rgbControl, gradientControl
local rgbRows, gradientRows = {}, {}
local function updateColorRows()
    local function show(row,visible)
        if row.Visible==visible then return end
        row.Visible=visible
        if visible and animLevel>0 then row.BackgroundTransparency=1;tween(row,{BackgroundTransparency=0},.15) end
    end
    for _,row in ipairs(rgbRows) do show(row,FXPalette.rgbEnabled) end
    for _,row in ipairs(gradientRows) do show(row,FXPalette.gradientEnabled) end
end
rgbControl=gList:toggle({Title="Efeito RGB", Desc="Alterna as cores dos efeitos durante a emissão.", Id="fx_rgb", Callback=function(v)
    FXPalette.rgbEnabled=v
    if v then FXPalette.gradientEnabled=false;if gradientControl then gradientControl:Set(false,true) end end
    updateColorRows()
end})
gradientControl=gList:toggle({Title="Gradiente", Desc="Transição contínua entre duas cores.", Id="fx_gradient", Callback=function(v)
    FXPalette.gradientEnabled=v
    if v then FXPalette.rgbEnabled=false;rgbControl:Set(false,true) end
    updateColorRows()
end})
gradientRows[#gradientRows+1]=gList:slider({Title="Velocidade do gradiente", Id="fx_gradient_speed", Min=0.25, Max=3, Step=0.25, Value=1, Callback=function(v) FXPalette.gradientSpeed=math.clamp(tonumber(v) or 1,0.25,3) end}).Row
for _,item in ipairs({{"Cor 1 do gradiente","gradientA",Color3.fromRGB(255,100,190)},{"Cor 2 do gradiente","gradientB",Color3.fromRGB(65,120,255)}}) do
    gradientRows[#gradientRows+1]=gList:button({Title=item[1], Desc="Escolher cor", Callback=function()
        if UI.openCustomPalette then UI.openCustomPalette(item[1],function() return FXPalette[item[2]] end,function(c) FXPalette[item[2]]=c or item[3] end)
        else notify("Paleta","A paleta ainda está carregando.") end
    end}).Row
end
rgbRows[#rgbRows+1]=gList:slider({Title="Velocidade RGB", Desc="Velocidade de variação das cores.", Id="fx_rgb_speed", Min=0.25, Max=3, Step=0.25, Value=1, Callback=function(v) FXPalette.rgbSpeed=math.clamp(tonumber(v) or 1,0.25,3) end}).Row
updateColorRows()
local addKey = "Adicionar efeito..."
local addDD
addDD = gList:dropdown({
    Title = "Adicionar à lista", NoConfig = true, Desc = "Escolha um efeito pra entrar no sorteio.",
    Options = effects, Value = addKey, Refresh = function() return Catalog.refresh("ScoreEffect") end,
    Callback = function(v)
        if effectWeights and not effectWeights:Add(v) then notify("Config", "Já está na lista.") end
        addDD:Set(addKey)
    end,
})
effectWeights = gList:weights({
    Id = "fx_list",
    Callback = function(list) Cfg.EffectWeights = list end,
    GetColor = function(name)
        if name == Cfg.Effect and FXPalette.sharedColor then return FXPalette.sharedColor end
        local item = FXPalette.settings[name]
        if item and item.enabled and item.choice == "Personalizada" and typeof(item.custom) == "Color3" then return item.custom end
        if item and item.enabled and FXPalette.colors[item.choice] then return FXPalette.colors[item.choice] end
        return FXPalette.sharedColor or Color3.fromRGB(180, 100, 255)
    end,
    OnSetColor = function(name, color)
        if color then
            FXPalette.sharedColor = color
            FXPalette.settings[name] = {enabled = true, choice = "Personalizada", custom = color}
        else
            FXPalette.sharedColor = nil
            FXPalette.settings[name] = nil
            FXPalette.restore()
        end
        local saved = FXPalette.persist and FXPalette.persist()
        if refreshFxColorSummary then refreshFxColorSummary() end
        notify("Paleta", saved and ("Cor salva para " .. name) or ("Cor aplicada nesta sessão para " .. name))
    end,
})
gList:button({
    Title = "Normalizar %", Desc = "Ajusta tudo pra somar 100%.",
    Callback = function() effectWeights:Normalize() end,
})
gList:button({
    Title = "Limpar lista", Desc = "Remove todos os efeitos da lista.",
    Callback = function() effectWeights:Clear() end,
})

local gPred = Visuais.Previsao:group("Previsão da Bola")
gPred:toggle({
    Title = "Marcador de Queda", Desc = "Mostra onde a bola cai: dentro, fora ou rede.",
    Id = "pred", Hotkey = true,
    Callback = function(v)
        prSet(v)
    end,
})
gPred:toggle({
    Title = "Trajetória da bola", Desc = "Mostra a curva prevista até o local da queda.",
    Id = "pred_trajectory", Value = false,
    Callback = function(v) PR.trajectory = v; if not v then PR.clearPath() end; prSet(PR.on) end,
})
gPred:dropdown({
    Title = "Modo do marcador", Desc = "Marcação, Marcação + tempo ou Completo (dentro/fora/rede).",
    Id = "pred_mode", Options = { "Marcação", "Marcação + tempo", "Completo" }, Value = "Completo",
    Callback = function(v) PR.mode = v end,
})
gPred:dropdown({Title = "Cor do marcador", Desc = "Automática acompanha dentro, fora e rede.", Id = "pred_marker_color",
    Options = {"Automática", "Branco", "Verde", "Azul", "Vermelho", "Amarelo", "Roxo", "Laranja", "Rosa"}, Value = "Automática",
    Callback = function(v) local c = HB_COLORS[v]; PR.markerColor = c and c[1] or nil end})
gPred:dropdown({Title = "Cor da trajetória", Desc = "Automática acompanha dentro, fora e rede.", Id = "pred_path_color",
    Options = {"Automática", "Branco", "Verde", "Azul", "Vermelho", "Amarelo", "Roxo", "Laranja", "Rosa"}, Value = "Automática",
    Callback = function(v) local c = HB_COLORS[v]; PR.trajectoryColor = c and c[1] or nil end})
gPred:slider({
    Title = "Tamanho da marcação", Desc = "Tamanho do círculo no chão.",
    Id = "pred_size", Min = 2, Max = 20, Step = 0.5, TypeStep = 0.1, Value = 6,
    Callback = function(v) PR.size = v end,
})

local gTilt = BallPage:group("Detector de tilt")
gTilt:toggle({Title = "Detector de tilt", Desc = "Mostra uma linha a partir do vetor disponível.", Id = "tilt_estimate",
    Callback = function(v) tiltSet(v) end})
gTilt:toggle({Title="Mostrar meu personagem",Desc="Permite observar a própria linha.",Id="tilt_self",Callback=function(v) Tilt.showSelf=v;if not v then tiltClear(LP) end end})
gTilt:note("Azul: vetor do jogo. Amarelo: câmera (você) ou movimento (outros); aproximações, não confirmação de tilt.")

local gBall = Visuais.Cosmeticos:group("Skin da bola")
local ballDropdown = gBall:dropdown({
    Title = "Skin da bola", Desc = "Pesquise ou favorite com a estrela.",
    Id = "ball_sel", Options = balls, Value = Cfg.Ball, Favorites = true, Refresh = function() return Catalog.refresh("Ball") end,
    Callback = function(v)
        Cfg.Ball = v
        if Cfg.BallOn then ballApplyAll() end
    end,
})
gBall:toggle({
    Title = "Trocar Skin da Bola", Desc = "Aplica em toda bola nova.",
    Id = "ball_on", Hotkey = true,
    Callback = function(v)
        Cfg.BallOn = v
        childUpdate()
        ballApplyAll()
    end,
})
gBall:toggle({
    Title = "Skin Aleatória", Desc = "Sorteia uma skin a cada bola.",
    Id = "ball_rand", Hotkey = true,
    Callback = function(v)
        Cfg.BallRandom = v
        childUpdate()
        ballApplyAll()
    end,
})

gBall:toggle({Title="RGB da Bola / VFX", Desc="Anima as cores da bola e efeitos compatíveis.", Id="ball_rgb", Callback=function(v) BallRGB.set(v) end})

local gJersey = Visuais.Cosmeticos:group("Camisa")
local jerseyTeamDropdown
local jerseyDropdown = gJersey:dropdown({
    Title = "Camisa", Desc = "Pesquise ou favorite com a estrela.",
    Id = "jersey_sel", Options = jerseys, Value = Cfg.Jersey, Favorites = true, Refresh = function() return Catalog.refresh("Jersey") end,
    Callback = function(v)
        Cfg.Jersey = v
        Jersey.team = nil
        local options = jerseyTeams(v)
        if Jersey.teamOverride and not table.find(options, Jersey.teamOverride) then Jersey.teamOverride = nil end
        if jerseyTeamDropdown then
            jerseyTeamDropdown:SetOptions(options)
            jerseyTeamDropdown:Set(Jersey.teamOverride or "Automática")
        end
        if Cfg.JerseyOn then task.spawn(jerseyApply) end
    end,
})
jerseyTeamDropdown = gJersey:dropdown({
    Title = "Cor / time da camisa", Desc = "Usa as variantes disponíveis para a camisa escolhida.",
    Id = "jersey_team_color", Options = jerseyTeams(Cfg.Jersey), Value = "Automática",
    Callback = function(v)
        if v ~= "Automática" and not table.find(jerseyTeams(Cfg.Jersey), v) then
            notify("Camisa", "Essa cor não está disponível para esta camisa.")
            Jersey.teamOverride = nil
            jerseyTeamDropdown:Set("Automática")
            return
        end
        Jersey.teamOverride = v ~= "Automática" and v or nil
        Jersey.team = nil
        if Cfg.JerseyOn then task.spawn(jerseyApply) end
    end,
})
gJersey:toggle({
    Title = "Trocar Camisa", Desc = "Mantém a camisa (reaplica ao renascer).",
    Id = "jersey_on", Hotkey = true,
    Callback = function(v)
        Cfg.JerseyOn = v
        if v then task.spawn(jerseyApply) else jerseyRestore() end
    end,
})

gJersey:toggle({Title = "Sincronizar visuais (teste)", Desc = "Compartilha jerseys, identidade e efeitos no mesmo servidor.",
    Id = "jersey_sync", Value = true, Callback = function(value) SyncJersey.setEnabled(value) end})
gJersey:note("Teste público: informações visuais e servidor são enviados à ponte; identidade ainda não é verificada.")

local gCard = Visuais.Cosmeticos:group("Card do Jogador")
local cardDropdown = gCard:dropdown({
    Title = "Card", Desc = "Pesquise ou favorite com a estrela.",
    Id = "card_sel", Options = cards, Value = Cfg.Card, Favorites = true, Refresh = function() return Catalog.refresh("PlayerCard") end,
    Callback = function(v) Cfg.Card = v end,
})
gCard:toggle({
    Title = "Trocar Card", Desc = "Troca o card do seu ponto.",
    Id = "card_on", Hotkey = true,
    Callback = function(v)
        Cfg.CardOn = v
        cardRefresh()
    end,
})
gCard:toggle({
    Title = "Card Aleatório", Desc = "Sorteia um card a cada ponto.",
    Id = "card_rand", Hotkey = true,
    Callback = function(v)
        Cfg.CardRandom = v
        cardRefresh()
    end,
})
gCard:button({
    Title = "Testar Card", Desc = "Mostra o card agora.",
    Callback = function() task.spawn(cardFire) end,
})

local gRanked = Visuais.Cosmeticos:group("Card de temporada: visual local")
gRanked:input({Title = "Vitórias", Id = "season_card_wins", Value = "0", Placeholder = "0",
    Callback = function(v) local n = tonumber(v); if n and n == n and n >= 0 and n <= 999999999 then RankedCard.wins = math.floor(n); RankedCard.refresh() end end})
gRanked:input({Title = "Derrotas", Id = "season_card_losses", Value = "0", Placeholder = "0",
    Callback = function(v) local n = tonumber(v); if n and n == n and n >= 0 and n <= 999999999 then RankedCard.losses = math.floor(n); RankedCard.refresh() end end})
do
    local names = {}
    for _, rank in ipairs(RankedCard.ranks) do names[#names + 1] = rank[1] end
    gRanked:dropdown({Title = "Rank visual", Id = "season_card_rank", Options = names, Value = "Bronze I",
        Callback = function(v) RankedCard.rank = v; RankedCard.refresh() end})
end
gRanked:toggle({Title = "Personalizar card de temporada", Id = "season_card_enabled",
    Desc = "Usa os mesmos valores em todas as temporadas, apenas na sua tela.",
    Callback = function(v) RankedCard.enabled = v; RankedCard.refresh() end})

Catalog.ui.ScoreEffect = {effectDropdown, addDD}
Catalog.ui.Ball = {ballDropdown}
Catalog.ui.Jersey = {jerseyDropdown}
Catalog.ui.PlayerCard = {cardDropdown}

-- Atualização sob demanda: sem varreduras repetitivas em loop.
Visuais.Cosmeticos:group("Catálogo"):button({
    Title = "Atualizar catálogo", Desc = "Recarrega efeitos, bolas, camisas e cards disponíveis neste cliente.",
    Callback = function()
        for kind, controls in pairs(Catalog.ui) do
            Catalog.dirty[kind] = true
            local values = Catalog.refresh(kind)
            for _, control in ipairs(controls) do control:SetOptions(values) end
        end
        notify("Catálogo", string.format("%d efeitos · %d bolas · %d camisas · %d cards", #effects, #balls, #jerseys, #cards))
    end,
})

local MiscPage = UI.tab("Misc")
local rejoinGroup = MiscPage:group("Sessão")
rejoinGroup:button({Title = "Rollback", Desc = "Tenta reverter ações recentes e entrar novamente.", Emphasize = true, Confirm = true, Destructive = true, ConfirmMessage = "Deseja tentar o rollback e reentrar?", Callback = function()
        local remote = path(RS, "Packages", "_Index", "sleitnick_knit@1.7.0", "knit", "Services", "SettingsService", "RF", "UpdateKeybind")
        if not remote or not remote:IsA("RemoteFunction") then notify("Rollback", "Remote indisponível."); return end
        local ok, result = pcall(remote.InvokeServer, remote, "MouseButton1", true, "Spike\226\128\139\143")
        if not ok or result == false then notify("Rollback", "O pedido falhou ou foi recusado."); return end
        notify("Rollback", "Pedido enviado; reentrando. O rollback não foi confirmado.")
        task.wait(0.5)
        local joined, err = pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LP) end)
        if not joined then notify("Rollback", "Não foi possível reentrar: " .. tostring(err)) end
    end})
rejoinGroup:button({Title = "Rejoin", Desc = "Abre uma confirmação antes de reentrar no servidor.", Emphasize = true, Confirm = true, ConfirmMessage = "Deseja entrar novamente no servidor?", Callback = function()
    local service = game:GetService("TeleportService")
    local ok, err = pcall(function()
        if game.JobId ~= "" then service:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
        else service:Teleport(game.PlaceId, LP) end
    end)
    if not ok then notify("Reentrar", "Não foi possível reentrar: " .. tostring(err)) end
end})

local Misc = { Recompensas = MiscPage, Idioma = MiscPage }
local gRew = Misc.Recompensas:group("Recompensas")
gRew:button({
    Title = "Coletar Missões", Desc = "Resgata as recompensas de missões prontas.",
    Callback = claimQuests,
})
gRew:button({
    Title = "Coletar Recompensas de Nível", Desc = "Resgata as recompensas de nível disponíveis.",
    Callback = claimLevel,
})
gRew:button({
    Title = "Resgatar Todos os Códigos", Desc = "Busca códigos novos e resgata (até 3).",
    Callback = redeemAll,
})
local gLang = Misc.Idioma:group("Idioma")
gLang:dropdown({
    Title = "Idioma", Desc = "Escolha o idioma da interface.",
    Id = "lang", Options = { "Português", "English" }, Value = "Português",
    Callback = function(v)
        UI.setLang(v)
        if fsReady() then pcall(writefile, FOLDER .. "/language.txt", UI.lang) end
    end,
})

local Protecao = UI.tab("Protect")
local gProt = Protecao:group("Custom Protect")
gProt:input({
    Title = "Nome", Desc = "Aparece no lugar do seu nome real.",
    Id = "prot_name", Value = Cfg.Name, Placeholder = "Daishyn",
    Callback = function(text)
        text = cleanName(text)
        if text == "" then text = "Daishyn" end
        Cfg.Name = text
        if Cfg.ProtectOn then
            protNametag()
            protCard()
        end
        if Prot.tabRefresh then Prot.tabRefresh() end
    end,
})
gProt:toggle({
    Title = "Custom Protect", Desc = "Troca seu nome na nametag, avisos e card.",
    Id = "prot_on", Hotkey = true,
    Callback = function(v) setProtect(v) end,
})

local gIdentity = Protecao:group("Identity Customization")
gIdentity:toggle({Title = "Mostrar OG na nametag", Desc = "Altera a visibilidade do ícone localmente.", Id = "identity_og_visible",
    Callback = function(v)
        Prot.ogDesired = v and true or false
        protNametag()
    end})
local ogPreview = gIdentity:note("OG: prévia desativada.")
gIdentity:toggle({Title="Prévia OG", Id="zoom_og_preview", Callback=function(v) ogPreview:SetText(v and "PRÉVIA: [OG] "..(Prot.style ~= "" and Prot.style or "Estilo") or "OG: prévia desativada.") end})
gIdentity:input({Title = "Estilo visual", Id = "identity_style_text", Value = "", Placeholder = "Nome do estilo",
    Callback = function(v) Prot.style = tostring(v):sub(1, 80); Prot.styleColor = nil; Prot.styleGradient = nil; protRefresh() end})
gIdentity:toggle({Title = "Personalizar estilo", Id = "identity_style_on",
    Callback = function(v) Prot.customStyle = v; protRefresh() end})
gIdentity:toggle({Title = "Personalizar maestria", Desc = "Altera localmente a estrela ao lado do estilo.", Id = "identity_mastery_on",
    Callback = function(v) Prot.masteryOn = v; protNametag() end})
gIdentity:input({Title = "Número da maestria", Desc = "Digite o número que deve aparecer na estrela.", Id = "identity_mastery_number", Value = "1", Placeholder = "Número",
    Callback = function(v)
        local value = tostring(v):match("^%s*(%d+)%s*$")
        if not value or #value > 18 then notify("Maestria", "Digite um número inteiro de até 18 dígitos."); return end
        Prot.masteryLevel = value; protNametag()
    end})
gIdentity:dropdown({Title = "Cor da maestria", Id = "identity_mastery_color_choice", Value = "Dourado",
    Options = {"Dourado", "Branco", "Verde", "Azul", "Vermelho", "Amarelo", "Roxo", "Laranja", "Rosa"},
    Callback = function(v)
        local preset = HB_COLORS[v]
        Prot.masteryColor = preset and preset[1] or Color3.fromRGB(255, 191, 0)
        protNametag()
    end})
gIdentity:input({Title = "Nível visual", Id = "identity_level_text", Value = "1", Placeholder = "Número",
    Callback = function(v) local n = tonumber(v); if n and n >= 0 and n < 1000000 then Prot.level = tostring(math.floor(n)); protRefresh() end end})
gIdentity:toggle({Title = "Personalizar nível", Id = "identity_level_on",
    Callback = function(v) Prot.customLevel = v; protRefresh() end})

-- Controles nativos: somente ações confirmadas nas referências fornecidas.
do
    local keys = { actions = { "Block", "Dive", "Set", "JumpSet", "Bump", "Special", "Ultimate" }, draft = {}, boxes = {}, presets = {}, confirmed = {}, presetName = "", renameTo = "" }
    local presetFile = FOLDER .. "/keybind-presets.json"
    local draftFile = FOLDER .. "/keybind-draft.json"
    local function validKey(value)
        local text = tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if text:match("^[a-zA-Z]$") then text=text:upper() end
        if text == "MouseButton1" or text == "MouseButton2" or text == "MouseButton3" then return text end
        local ok, key = pcall(function() return Enum.KeyCode[text] end)
        if ok and key and key ~= Enum.KeyCode.Unknown and key ~= Enum.KeyCode.Escape then return key.Name end
        return nil
    end
    local function getRemote()
        local services = path(RS, "Packages", "_Index", "sleitnick_knit@1.7.0", "knit", "Services")
        return path(services, "SettingsService", "RF", "UpdateKeybind")
    end
    local function savePresets()
        if not fsReady() then return false end
        local ok, json = pcall(HttpService.JSONEncode, HttpService, keys.presets)
        if not ok then return false end
        return pcall(writefile, presetFile, json)
    end
    if isfile and readfile then
        local ok, data = pcall(function()
            if isfile(presetFile) then return HttpService:JSONDecode(readfile(presetFile)) end
        end)
        if ok and type(data) == "table" then
            for name, bindings in pairs(data) do
                if type(name) == "string" and cleanName(name) == name and type(bindings) == "table" then
                    local checked = {}
                    for _, action in ipairs(keys.actions) do
                        local key = validKey(bindings[action])
                        if key then checked[action] = key end
                    end
                    keys.presets[name] = checked
                end
            end
        end
    end
    local function saveDraft()
        if not fsReady() then return false end
        local ok, json = pcall(HttpService.JSONEncode, HttpService, keys.draft)
        return ok and pcall(writefile, draftFile, json) or false
    end
    local restoredDraft = {}
    if isfile and readfile then
        local ok, data = pcall(function()
            if isfile(draftFile) then return HttpService:JSONDecode(readfile(draftFile)) end
        end)
        if ok and type(data) == "table" then restoredDraft = data end
    end
    local function setDraft(bindings)
        for _, action in ipairs(keys.actions) do
            keys.draft[action] = validKey(bindings[action]) or ""
            if keys.boxes[action] then keys.boxes[action]:Set(keys.draft[action]) end
        end
        saveDraft()
    end
    local function validateDraft()
        local used, count = {}, 0
        for _, action in ipairs(keys.actions) do
            local raw = keys.draft[action] or ""
            if raw ~= "" then
                local key = validKey(raw)
                if not key then return false, "Tecla inválida em " .. action end
                if used[key] then return false, "Tecla repetida: " .. key end
                local conflict=UI.findKeyConflict and UI.findKeyConflict(key)
                if conflict then return false, "Conflito com atalho do Zoom: " .. tostring(conflict) .. " (" .. key .. ")" end
                used[key] = true
                count += 1
            end
        end
        if count == 0 then return false, "Preencha ao menos uma tecla." end
        return true
    end
    local applyingKeys = false
    local function applyDraft()
        if applyingKeys or not mine() then return end
        local ok, err = validateDraft()
        if not ok then notify("Keybinds", err); return end
        local remote = getRemote()
        if not remote or not remote:IsA("RemoteFunction") then notify("Keybinds", "UpdateKeybind indisponível."); return end
        applyingKeys = true
        local snapshot = table.clone(keys.draft)
        local accepted, unknown, failed = 0, 0, 0
        for _, action in ipairs(keys.actions) do
            if not mine() then break end
            local key = validKey(snapshot[action])
            if key then
                local sent, result = pcall(function() return remote:InvokeServer(key, true, action) end)
                if not sent or result == false then
                    failed += 1
                elseif result == true then
                    keys.confirmed[action] = key
                    accepted += 1
                else
                    unknown += 1
                end
            end
        end
        applyingKeys = false
        if mine() then notify("Keybinds", string.format("Aceitas: %d · sem confirmação: %d · falhas: %d", accepted, unknown, failed)) end
    end
    local page = UI.tab("Keybinds")
    local group = page:group("Controles do jogo")
    for _, action in ipairs(keys.actions) do
        keys.draft[action] = validKey(restoredDraft[action]) or ""
        keys.boxes[action] = group:input({Title = action == "Set" and "Rec / Set" or (action == "Ultimate" and "Ability / Ultimate" or action), Placeholder = "E ou MouseButton1", Value = keys.draft[action],
            Callback = function(value) local raw=tostring(value or "");local normalized=validKey(raw);keys.draft[action]=normalized or raw;if normalized and normalized~=raw then keys.boxes[action]:Set(normalized) end;saveDraft() end})
    end
    group:button({Title = "Aplicar", Desc = "Envia somente as teclas preenchidas.", Callback = applyDraft})
    group:button({Title = "Limpar campos", Desc = "Não altera controles do jogo.", Callback = function() setDraft({}) end})
    group:button({Title = "Teclas de referência", Desc = "Preenche E, R e mouse; não representa a leitura real do jogo.", Callback = function() setDraft({Block="E", Dive="R", Set="MouseButton1", JumpSet="MouseButton2"}) end})
    local presets = page:group("Presets de teclas")
    local presetNameInput = presets:input({Title = "Nome do preset", Placeholder = "Nome", Callback = function(v) keys.presetName = cleanName(v) end})
    local function presetNames()
        local names = {}; for name in pairs(keys.presets) do names[#names+1] = name end; table.sort(names); return names
    end
    local presetChoice = presets:dropdown({Title = "Selecionar preset", Options = presetNames(), Value = "-", Callback = function(v) keys.presetName = v; presetNameInput:Set(v) end})
    local function refreshPresets(selected) presetChoice:SetOptions(presetNames()); presetChoice:Set(selected or "-"); keys.presetName = selected or ""; presetNameInput:Set(keys.presetName) end
    presets:input({Title = "Novo nome", Placeholder = "Novo nome", Callback = function(v) keys.renameTo = cleanName(v) end})
    presets:button({Title = "Criar / salvar", Callback = function()
        local ok, err = validateDraft()
        if not ok then notify("Keybinds", err); return end
        if keys.presetName == "" then notify("Keybinds", "Digite o nome do preset."); return end
        local old = keys.presets[keys.presetName]
        local draft = {}; for _, action in ipairs(keys.actions) do draft[action] = validKey(keys.draft[action]) end
        keys.presets[keys.presetName] = draft
        if not savePresets() then keys.presets[keys.presetName] = old; notify("Keybinds", "Não foi possível salvar."); return end
        refreshPresets(keys.presetName)
        notify("Keybinds", "Preset salvo localmente.")
    end})
    presets:button({Title = "Carregar", Desc = "Preenche os campos; use Aplicar para enviar.", Callback = function()
        local preset = keys.presets[keys.presetName]
        if not preset then notify("Keybinds", "Preset não encontrado."); return end
        setDraft(preset); notify("Keybinds", "Campos preenchidos; aplique para enviar.")
    end})
    presets:button({Title = "Renomear", Callback = function()
        local old, new = keys.presetName, keys.renameTo
        if not keys.presets[old] or new == "" or keys.presets[new] then notify("Keybinds", "Nome inválido ou já existente."); return end
        keys.presets[new], keys.presets[old] = keys.presets[old], nil
        if not savePresets() then keys.presets[old], keys.presets[new] = keys.presets[new], nil; notify("Keybinds", "Falha ao salvar."); return end
        refreshPresets(new)
        notify("Keybinds", "Preset renomeado.")
    end})
    presets:button({Title = "Excluir", Callback = function()
        local old = keys.presets[keys.presetName]
        if not old then notify("Keybinds", "Preset não encontrado."); return end
        keys.presets[keys.presetName] = nil
        if not savePresets() then keys.presets[keys.presetName] = old; notify("Keybinds", "Falha ao salvar."); return end
        refreshPresets(nil)
        notify("Keybinds", "Preset excluído.")
    end})
end

local gNameStats = Protecao:group("Winstreak e rank local")
gNameStats:input({Title = "Winstreak", Id = "identity_streak_value", Value = "0", Placeholder = "Número",
    Callback = function(v)
        local n = tonumber(v)
        if n and n == n and n >= 0 and n <= 999999999 then NameStats.streak = math.floor(n); NameStats.refresh() end
    end})
gNameStats:toggle({Title = "Personalizar winstreak", Id = "identity_streak_on",
    Callback = function(v) NameStats.streakEnabled = v; NameStats.bindCurrent() end})
do
    local choices = {}; for _, rank in ipairs(RankedCard.ranks) do choices[#choices + 1] = rank[1] end
    gNameStats:dropdown({Title = "Rank da nametag", Id = "identity_nametag_rank", Options = choices, Value = "Bronze I",
        Callback = function(v) NameStats.rank = v; NameStats.refresh() end})
end
gNameStats:toggle({Title = "Personalizar rank da nametag", Id = "identity_nametag_rank_on",
    Callback = function(v) NameStats.rankEnabled = v; NameStats.bindCurrent() end})

do
    local page = UI.tab("Skin")
    local group = page:group("Copiar avatar")
    local query = ""
    local hint = group:note("Digite um usuário ou ID e toque em Buscar. A aplicação é local.")
    local function report(ok, message)
        hint:SetText(message)
        if not ok then notify("Skin", message) end
    end
    group:input({Title = "Usuário ou ID", Id = "skin_copy_query", Value = "", Placeholder = "@usuario ou ID",
        Callback = function(value) query = tostring(value or "") end})
    local function requestPreview(value)
        if group._skinPreview then group._skinPreview:SetStatus("Carregando avatar...") end
        task.spawn(SkinCopy.preview, value, group._skinPreview, function(ok, message)
            if not ok and group._skinPreview then group._skinPreview:SetStatus("Avatar indisponível. Tente novamente.") end
            report(ok, message)
        end)
    end
    local names = {}
    local function onlineNames()
        local out = {}; for _, player in ipairs(Players:GetPlayers()) do if player ~= LP then out[#out + 1] = player.Name end end
        table.sort(out); return out
    end
    names = onlineNames()
    group:dropdown({Title = "Jogadores no servidor", NoConfig = true, Options = names, Value = "Selecionar...", Refresh = onlineNames,
        Callback = function(value) query = value; requestPreview(query) end})
    group._skinPreview = group:avatarPreview()
    group:button({Title = "Buscar avatar", Desc = "Carrega a prévia 3D; arraste para girar.",
        Callback = function() requestPreview(query) end})
    group:button({Title = "Aplicar avatar", Desc = "Troca roupas, acessórios, rosto e cores localmente.",
        Callback = function() SkinCopy.configToken = (SkinCopy.configToken or 0) + 1; task.spawn(SkinCopy.apply, SkinCopy.previewId, true, report) end})
    group:button({Title = "Desfazer", Desc = "Volta à aparência anterior.",
        Callback = function() SkinCopy.configToken = (SkinCopy.configToken or 0) + 1; task.spawn(SkinCopy.undo, report) end})
    group:button({Title = "Restaurar", Desc = "Devolve sua aparência anterior ao teste.",
        Callback = function() SkinCopy.configToken = (SkinCopy.configToken or 0) + 1; SkinCopy.restore(); report(true, "Aparência original restaurada.") end})
    group:note("Prévia e roupas são locais. Alguns formatos de corpo e acessórios podem não ser copiados.")
    local saved = page:group("Skins salvas")
    local skinFile = FOLDER .. "/saved-skins.json"
    local skins = {}
    if fsReady() and isfile and readfile then
        local ok, data = pcall(function() if isfile(skinFile) then return HttpService:JSONDecode(readfile(skinFile)) end end)
        if ok and type(data) == "table" then
            for name, id in pairs(data) do
                if type(name) == "string" and cleanName(name) == name and #name <= 40 and type(id) == "number" and id > 0 and id % 1 == 0 then skins[name] = id end
            end
        end
    end
    local function persistSkins()
        if not fsReady() or type(writefile) ~= "function" then return false end
        local ok, raw = pcall(HttpService.JSONEncode, HttpService, skins)
        return ok and pcall(writefile, skinFile, raw)
    end
    local function skinNames() local list = {}; for name in pairs(skins) do list[#list+1] = name end; table.sort(list); return list end
    local selected, nameInput = nil, nil
    nameInput = saved:input({Title="Nome da skin", NoConfig=true, Placeholder="Nome"})
    local selectedInput
    local function refresh(selectedName)
        selected = selectedName
        selectedInput:SetOptions(skinNames()); selectedInput:Set(selectedName or "-")
        if selectedName then nameInput:Set(selectedName) end
    end
    selectedInput = saved:dropdown({Title="Skin salva", NoConfig=true, Options=skinNames(), Value="-", Callback=function(v) selected=v; nameInput:Set(v) end})
    saved:button({Title="Salvar skin", Hotkey=false, Desc="Salva a conta da prévia ou a aplicada.", Callback=function()
        local name = cleanName(nameInput:Get()):sub(1,40)
        local id = SkinCopy.previewId or SkinCopy.currentId
        if name == "" or not id then notify("Skin", "Digite um nome e busque um avatar primeiro."); return end
        if skins[name] then notify("Skin", "Já existe uma skin com esse nome."); return end
        skins[name]=id
        if not persistSkins() then skins[name]=nil; notify("Skin", "Não consegui salvar a skin."); return end
        refresh(name); notify("Skin", "Skin salva.")
    end})
    saved:button({Title="Carregar skin", Hotkey=false, Desc="Aplica a aparência atual da conta salva.", Callback=function()
        local id=selected and skins[selected]
        if not id then notify("Skin", "Escolha uma skin salva."); return end
        SkinCopy.configToken = (SkinCopy.configToken or 0)+1
        task.spawn(SkinCopy.apply, id, true, report)
    end})
    saved:button({Title="Renomear skin", Hotkey=false, Callback=function()
        local id=selected and skins[selected]; local name=cleanName(nameInput:Get()):sub(1,40)
        if not id or name=="" or skins[name] then notify("Skin", "Escolha a skin e digite um novo nome disponível."); return end
        local old=selected; skins[old]=nil; skins[name]=id
        if not persistSkins() then skins[old]=id; skins[name]=nil; notify("Skin", "Não consegui renomear."); return end
        refresh(name); notify("Skin", "Skin renomeada.")
    end})
    saved:button({Title="Excluir skin", Hotkey=false, Callback=function()
        local id=selected and skins[selected]
        if not id then notify("Skin", "Escolha uma skin salva."); return end
        local old=selected; skins[old]=nil
        if not persistSkins() then skins[old]=id; notify("Skin", "Não consegui excluir."); return end
        refresh(nil); notify("Skin", "Skin excluída da lista local.")
    end})
end

local ConfigPage = UI.tab("Config")
-- Mantém os IDs originais dos controles ao mover o grupo de idioma.
for i, card in ipairs(MiscPage.groups) do if card == gLang.card then table.remove(MiscPage.groups, i); break end end
MiscPage.needsReflow = true; MiscPage:reflow()
ConfigPage.groups[#ConfigPage.groups+1] = gLang.card
ConfigPage.needsReflow = true; ConfigPage:reflow()
local Config = { Aparencia = ConfigPage, Menu = ConfigPage, Salvas = ConfigPage }
local hudGroup=ConfigPage:group("HUD de sessão")
hudGroup:slider({Title="Tamanho dos indicadores",Id="hud_scale",Min=70,Max=150,Step=5,Value=100,Callback=function(v) v2Shell.setHudPreference('size',v) end})
hudGroup:slider({Title="Transparência do HUD",Id="hud_transparency",Min=0,Max=85,Step=5,Value=30,Callback=function(v) v2Shell.setHudPreference('transparency',v) end})
hudGroup:dropdown({Title="Posição do HUD",Id="hud_position",Options={"Esquerda","Centro","Direita"},Value="Centro",Callback=function(v) v2Shell.setHudPreference('position',v) end})
hudGroup:toggle({Title="Exibir ícones no HUD",Id="hud_icons",Value=true,Callback=function(v) v2Shell.setHudPreference('icons',v) end})
local floatPanels = UI.createStatusPanels()
local floatGroup = ConfigPage:group("Janelas flutuantes")
floatGroup:toggle({Title = "Mostrar opções ativas", Id = "float_active_options", Callback = function(v) floatPanels.active.Visible = v end})
floatGroup:toggle({Title = "Mostrar keybinds", Id = "float_keybinds", Callback = function(v) floatPanels.keys.Visible = v end})
floatGroup:toggle({Title = "Mostrar botões de ação", Desc = "Exibe ou oculta botões flutuantes como Pés de Chumbo, sem desligar a função.", Id = "float_action_buttons", Value = true,
    Callback = function(v) UI.setFloatButtonsVisible(v) end})
floatGroup:note("Arraste o título de cada janela para reposicionar.")


local function parseHex(text)
    local h = tostring(text or ""):gsub("[#%s]", "")
    if #h == 3 then h = h:gsub(".", "%0%0") end
    if not h:match("^%x%x%x%x%x%x$") then return nil end
    return Color3.fromRGB(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
end

local ACCENTS = {
    ["Padrão"] = "", Branco = "#F0F0F5", Cinza = "#A8A8B2", Azul = "#5A96FF", Ciano = "#46D2E6",
    Verde = "#50DC82", Roxo = "#A878FF", Rosa = "#FF78C8", Vermelho = "#FF5A64", Laranja = "#FFA046",
}
local BACKGROUNDS = {
    ["Padrão"] = "", Grafite = "#161618", ["Preto puro"] = "#000000", ["Azul escuro"] = "#0A1020",
    ["Roxo escuro"] = "#140C24",
}
local BORDERS = { ["Padrão"] = "", Branco = "#FFFFFF", Cinza = "#555560", Roxo = "#A878FF", Azul = "#5A96FF" }

local chosen = { accent = "Padrão", bg = "Padrão", border = "Padrão" }
local function applyColors()
    UI.setAccent(parseHex(ACCENTS[chosen.accent] or ""))
    UI.setBackground(parseHex(BACKGROUNDS[chosen.bg] or ""))
    UI.setBorder(parseHex(BORDERS[chosen.border] or ""))
end

local gColors = Config.Aparencia:group("Cores")
gColors:dropdown({
    Title = "Cor de destaque", Desc = "Cor principal dos botões e detalhes.",
    Id = "ui_accent", Options = { "Padrão", "Branco", "Cinza", "Azul", "Ciano", "Verde", "Roxo", "Rosa", "Vermelho", "Laranja" },
    Value = "Padrão",
    Callback = function(v)
        chosen.accent = v
        applyColors()
    end,
})

gColors:dropdown({
    Title = "Cor de fundo", Desc = "Cor base do painel.",
    Id = "ui_bg", Options = { "Padrão", "Grafite", "Preto puro", "Azul escuro", "Roxo escuro" }, Value = "Padrão",
    Callback = function(v)
        chosen.bg = v
        applyColors()
    end,
})

gColors:dropdown({
    Title = "Cor das bordas", Desc = "Contorno da janela e dos cards.",
    Id = "ui_border", Options = { "Padrão", "Branco", "Cinza", "Roxo", "Azul" }, Value = "Padrão",
    Callback = function(v)
        chosen.border = v
        applyColors()
    end,
})


local gLook = Config.Aparencia:group("Estilo")
gLook:dropdown({
    Title = "Estilo da GUI", Desc = "Clean: simples. Soft: brilho e degradê.",
    Id = "ui_style", Options = { "Clean", "Soft" }, Value = "Soft",
    Callback = function(v) UI.setStyle(v) end,
})
gLook:dropdown({
    Title = "Fundo", Desc = "Sólido, gradiente ou automático (segue o estilo).",
    Id = "ui_bgmode", Options = { "Automático", "Sólido", "Gradiente" }, Value = "Automático",
    Callback = function(v) UI.setGradient(v) end,
})
gLook:slider({
    Title = "Arredondamento", Desc = "Raio dos cantos dos cards.",
    Id = "ui_radius", Min = 2, Max = 16, Step = 1, Value = 8,
    Callback = function(v) UI.setRadius(v) end,
})
gLook:dropdown({
    Title = "Fonte", Desc = "Fonte usada em toda a GUI.",
    Id = "ui_font", Options = UI.fontNames, Value = "Source Sans",
    Callback = function(v) UI.setFont(v) end,
})
gLook:dropdown({
    Title = "Animações", Desc = "Desligadas, Suaves ou Completas (com brilho e hover).",
    Id = "ui_anim", Options = { "Desligadas", "Suaves", "Completas" }, Value = "Completas",
    Callback = function(v) UI.setAnim(v) end,
})

local notificationGroup = ConfigPage:group("Notificações")
notificationGroup:toggle({Title="Ativar notificações", Desc="Mostra avisos de ações e atalhos; confirmações continuam disponíveis.", Id="ui_notifications", Value=true, Hotkey=false,
    Callback=function(value) UI.setNotifications(value) end})
local gOpen = Config.Aparencia:group("Abrir o painel")
gOpen:dropdown({
    Title = "Botão de abrir", Desc = "Bolha, pílula ou nenhum (só pela tecla do painel).",
    Id = "ui_opener", Options = { "Bolha", "Pílula", "Nenhum" }, Value = "Bolha",
    Callback = function(v) UI.setOpener(v) end,
})
gOpen:keybind({
    Title = "Tecla do painel", Desc = "Toque na caixa e aperte a tecla.",
    Id = "menu", Key = "RightControl", Callback = function() UI.toggle() end,
})
gOpen:dropdown({
    Title = "Transparência da GUI", Desc = "Menor % = mais opaca.",
    Id = "ui_transp", Options = { "0%", "5%", "10%", "15%", "20%", "25%", "30%", "35%", "40%", "45%", "50%", "55%", "60%", "65%", "70%", "75%", "80%", "85%", "90%" }, Value = "0%",
    Callback = function(v) UI.setTransparency(tonumber((tostring(v):gsub("%%", "")))) end,
})
gOpen:dropdown({
    Title = "Transparência da pílula", Desc = "Só o botão pílula.",
    Id = "ui_pill_transp", Options = { "0%", "10%", "20%", "30%", "40%", "50%", "60%", "70%", "80%", "90%" }, Value = "0%",
    Callback = function(v) UI.setPillTransparency(tonumber((tostring(v):gsub("%%", "")))) end,
})
gOpen:dropdown({
    Title = "Transparência da bolha", Desc = "Só o botão bolha.",
    Id = "ui_bubble_transp", Options = { "0%", "10%", "20%", "30%", "40%", "50%", "60%", "70%", "80%", "90%" }, Value = "0%",
    Callback = function(v) UI.setBubbleTransparency(tonumber((tostring(v):gsub("%%", "")))) end,
})
gOpen:toggle({Title = "Mostrar descrições", Desc = "Exibe explicações das opções.", Id = "ui_descriptions", Value = true, Hotkey = false,
    Callback = function(v) UI.setDescriptionsVisible(v) end})
gOpen:dropdown({
    Title = "Tamanho da GUI", Desc = "Escala do painel em %.",
    Id = "ui_scale", Options = { "50%", "55%", "60%", "65%", "70%", "75%", "80%", "85%", "90%", "95%", "100%", "105%", "110%", "115%", "120%", "125%", "130%", "135%", "140%", "145%", "150%" }, Value = "100%",
    Callback = function(v) UI.setScale(tonumber((tostring(v):gsub("%%", "")))) end,
})

gOpen:button({
    Title = "Descarregar Script", Desc = "Desfaz tudo e fecha o menu.", Confirm = true, Destructive = true, ConfirmMessage = "Deseja descarregar o Daishyn Zoom?",
    Callback = function() STATE.teardown() end,
})

local gCfg = Config.Salvas:group("Configurações Salvas")
local cfgNameInput = gCfg:input({
    Title = "Nome da config", NoConfig = true, Desc = "Nome pra criar ou renomear uma config.",
    Placeholder = "minha-config",
})
local selectedCfg = nil
local cfgDD
local autoNote

local function displayName(n)
    return readAutoload() == n and (n .. "  [Auto]") or n
end
local function realName(d)
    return (tostring(d):gsub("  %[Auto%]$", ""))
end
local function cfgLists()
    local list, shown = listConfigs(), {}
    for _, n in ipairs(list) do shown[#shown + 1] = displayName(n) end
    return list, shown
end
local function refreshCfgList(selectName)
    local list, shown = cfgLists()
    cfgDD:SetOptions(shown)
    local want = selectName or selectedCfg
    if want and table.find(list, want) then
        selectedCfg = want
        cfgDD:Set(displayName(want))
        cfgNameInput:Set(want)
    else
        selectedCfg = nil
        cfgDD:Set("-")
    end
end
local function renameConfig(old, new)
    if not (isfile and readfile and writefile and delfile) then return false end
    local ok, raw = pcall(readfile, cfgPath(old))
    if not ok or not pcall(writefile, cfgPath(new), raw) then return false end
    pcall(delfile, cfgPath(old))
    if readAutoload() == old then writeAutoload(new) end
    return true
end
local _, initialShown = cfgLists()
cfgDD = gCfg:dropdown({
    Title = "Config escolhida", NoConfig = true, Desc = "Pesquise ou escolha uma. [Auto] carrega ao iniciar.",
    Options = initialShown, Value = "-",
    Callback = function(v) selectedCfg = realName(v); if selectedCfg ~= "-" then cfgNameInput:Set(selectedCfg) end end,
})
local function needSelected()
    if not selectedCfg then notify("Config", "Escolha uma config na lista.") return false end
    return true
end
-- Somente opções visuais explicitamente permitidas são compartilhadas.
local shareAllowed = {}
for _, id in ipairs({"hb_color","esp_color","esp_outline","lines_color","lines_width","lines_dist","lines_move_color","lines_move_width","lines_move_dist",
    "fx_sel","fx_on","fx_rand","fx_rgb","fx_rgb_speed","pred_mode","pred_marker_color","pred_path_color","pred_size",
    "ball_sel","ball_on","ball_rand","jersey_sel","jersey_team_color","jersey_on","card_sel","card_on","card_rand",
    "ui_accent","ui_bg","ui_border","ui_style","ui_bgmode","ui_radius","ui_font","ui_anim",
    "ui_transp","ui_pill_transp","ui_bubble_transp","ui_scale","ui_descriptions"}) do shareAllowed[id] = true end
local function sharedConfig(data)
    if type(data) ~= "table" then return nil, "Formato inválido." end
    local values, count = {}, 0
    local source = data.format == "daishyn-visual-config" and data.values or data
    if data.format ~= nil and (data.format ~= "daishyn-visual-config" or data.version ~= 1) then return nil, "Versão não suportada." end
    if type(source) ~= "table" then return nil, "Dados inválidos." end
    for id, value in pairs(source) do
        if shareAllowed[id] then
            local current = UI.controls[id]
            local ok, original = false, nil
            if current then ok, original = pcall(current.get) end
            local kind = type(value)
            if current and ok and kind == type(original) and ((kind == "boolean") or (kind == "string" and #value <= 120)
                or (kind == "number" and value == value and math.abs(value) <= 1000000)) then
                values[id] = value; count += 1
            end
        end
    end
    local colors = source.__effect_colors
    if type(colors) == "table" then
        local safe = {}; local n = 0
        for effect, item in pairs(colors) do
            if type(effect) == "string" and #effect <= 80 and effect:match("^[%w_ %-]+$") and type(item) == "table" and type(item.enabled) == "boolean" then
                local r,g,b = item.r,item.g,item.b
                if type(r) == "number" and type(g) == "number" and type(b) == "number" and r >= 0 and r <= 1 and g >= 0 and g <= 1 and b >= 0 and b <= 1 then
                    safe[effect] = {enabled=item.enabled, choice="Personalizada", r=r,g=g,b=b}; n += 1
                    if n >= 100 then break end
                end
            end
        end
        if n > 0 then values.__effect_colors = safe; count += 1 end
    end
    if count == 0 then return nil, "Nenhuma opção visual reconhecida." end
    return {format="daishyn-visual-config", version=1, values=values}, nil
end
-- Exportação usa a config salva selecionada; a importação cria um arquivo novo.
local gExport = ConfigPage:group("Export & Import")
local importBox
gExport:button({
    Title = "→ Exportar", Desc = "Copia o JSON da config escolhida.", Hotkey = false,
    Callback = function()
        if not needSelected() then return end
        if type(readfile) ~= "function" then notify("Config", "Este executor não permite ler arquivos."); return end
        local ok, raw = pcall(readfile, cfgPath(selectedCfg))
        if not ok or type(raw) ~= "string" then notify("Config", "Não consegui ler a config escolhida."); return end
        local decodeOk, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
        if not decodeOk or type(decoded) ~= "table" then notify("Config", "A config escolhida tem JSON inválido."); return end
        local shared, why = sharedConfig(decoded)
        if not shared then notify("Config", why); return end
        local encoded, json = pcall(HttpService.JSONEncode, HttpService, shared)
        if not encoded then notify("Config", "Não consegui montar o JSON."); return end
        raw = json
        local clipboard = (getgenv and getgenv().setclipboard) or (getgenv and getgenv().toclipboard)
            or setclipboard or toclipboard
        if type(clipboard) ~= "function" then notify("Config", "Este executor não permite copiar para a área de transferência."); return end
        local copied = pcall(clipboard, raw)
        notify("Config", copied and "JSON copiado. Compartilhe ou guarde o conteúdo." or "Não consegui copiar o JSON.")
    end,
})
gExport:button({
    Title = "Importar", Desc = "Cria e carrega uma config usando o JSON abaixo e o nome acima.", Hotkey = false, PassRow = true,
    Callback = function(row)
        local name = cleanName(cfgNameInput:Get())
        if name == "" then notify("Config", "Digite um nome para a config importada."); return end
        if cfgExists(name) then notify("Config", "Já existe uma config com esse nome."); return end
        local raw = importBox and importBox:Get() or ""
        if raw == "" then notify("Config", "Cole o conteúdo JSON no campo abaixo."); return end
        if #raw > 1000000 then notify("Config", "O JSON é grande demais."); return end
        local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
        if not ok or type(data) ~= "table" or not raw:match("^%s*{") then notify("Config", "JSON inválido: cole um objeto de configuração."); return end
        local shared, why = sharedConfig(data)
        if not shared then notify("Config", why); return end
        local encoded, clean = pcall(HttpService.JSONEncode, HttpService, shared.values)
        if not encoded then notify("Config", "Não consegui preparar a importação."); return end
        local count = 0; for _ in pairs(shared.values) do count += 1 end
        UI.confirm("Importar", UI.lang=="English" and ("Import " .. count .. " visual options into " .. name .. "?") or ("Importar " .. count .. " opções visuais para " .. name .. "?"), function()
            if cfgExists(name) then notify("Config", "Já existe uma config com esse nome."); return end
            if not fsReady() or type(writefile) ~= "function" then notify("Config", "Este executor não permite salvar arquivos."); return end
            local wrote = pcall(writefile, cfgPath(name), clean)
            if not wrote then notify("Config", "Não consegui salvar a config importada."); return end
            refreshCfgList(name);importBox:Set("");loadConfig(name)
        end)

    end,
})
importBox = gExport:input({
    Title = "JSON para importar", Desc = "Cole aqui o conteúdo copiado do arquivo .json.",
    NoConfig = true, Placeholder = "Cole o JSON aqui", Value = "",
})

gCfg:button({
    Title = "Criar", Desc = "Salva as opções atuais com o nome digitado.",
    Callback = function()
        local name = cleanName(cfgNameInput:Get())
        if name == "" then notify("Config", "Digite um nome primeiro.") return end
        if cfgExists(name) then notify("Config", "Já existe. Use Sobrescrever.") return end
        if saveConfig(name) then
            notify("Config", UI.trf("Criada: %s", name))
            refreshCfgList(name)
        end
    end,
})
gCfg:button({
    Title = "Carregar", Desc = "Aplica a config escolhida.",
    Callback = function()
        if needSelected() then loadConfig(selectedCfg) end
    end,
})
gCfg:button({
    Title = "Sobrescrever", Desc = "Atualiza a escolhida com as opções atuais.", PassRow = true,
    Callback = function(row)
        if not needSelected() then return end
        local name=selectedCfg
        UI.confirm("Sobrescrever", UI.lang=="English" and ("Update configuration " .. name .. "?") or ("Deseja atualizar a configuração " .. name .. "?"), function()
            if saveConfig(name) then notify("Config", UI.trf("Atualizada: %s", name)) end
        end, true)
    end,
})
gCfg:button({
    Title = "Renomear", Desc = "Renomeia a escolhida pro nome digitado.",
    Callback = function()
        if not needSelected() then return end
        local name = cleanName(cfgNameInput:Get())
        if name == "" then notify("Config", "Digite um nome primeiro.") return end
        if cfgExists(name) then notify("Config", "Já existe. Use Sobrescrever.") return end
        if renameConfig(selectedCfg, name) then
            notify("Config", UI.trf("Renomeada: %s", name))
            refreshCfgList(name)
            autoNote:SetText(autoText())
        else
            notify("Config", "Não consegui renomear.")
        end
    end,
})
gCfg:button({
    Title = "Apagar", Desc = "Remove a config escolhida.", PassRow = true,
    Callback = function(row)
        if not needSelected() then return end
        local name = selectedCfg
        UI.confirm("Excluir configuração", UI.lang=="English" and ("Delete configuration " .. name .. "?") or ("Deseja excluir a configuração " .. name .. "?"), function()
            local ok = delfile and pcall(delfile, cfgPath(name))
            if ok then
                if readAutoload() == name then writeAutoload("") end
                notify("Config", UI.trf("Apagada: %s", name))
                if selectedCfg == name then selectedCfg = nil end
                refreshCfgList();autoNote:SetText(autoText())
            else notify("Config", "Não consegui apagar.") end
        end, true)
    end,
})
gCfg:button({
    Title = "Definir como Auto Load", Desc = "Carrega sozinha ao iniciar o script.",
    Callback = function()
        if needSelected() and writeAutoload(selectedCfg) then
            autoNote:SetText(autoText())
            refreshCfgList()
            notify("Config", UI.trf("Auto load: %s", selectedCfg or "-"))
        end
    end,
})
gCfg:button({
    Title = "Limpar Auto Load", Desc = "Para de carregar automaticamente.",
    Callback = function()
        writeAutoload("")
        autoNote:SetText(autoText())
        refreshCfgList()
        notify("Config", "Auto load removido.")
    end,
})
autoNote = gCfg:note(autoText())
-- As opções mais usadas ficam nas primeiras posições da aba Config.
do
    local preferred = {gCfg.card, gOpen.card, floatGroup.card, gColors.card, gLook.card, gExport.card}
    local arranged = {}
    for _, card in ipairs(preferred) do arranged[#arranged+1] = card end
    for _, card in ipairs(ConfigPage.groups) do
        if not table.find(preferred, card) then arranged[#arranged+1] = card end
    end
    ConfigPage.groups = arranged
    for index, card in ipairs(arranged) do card.LayoutOrder = index * 10 end
    gExport.card.LayoutOrder = gColors.card.LayoutOrder + 1
    ConfigPage.needsReflow = true; ConfigPage:reflow()
end

do
    local hideGroup = ConfigPage:group("Ocultar interface")
    hideGroup:keybind({
        Id = "hide_all_ui", Title = "Ocultar tudo",
        Desc = "Aperte novamente para restaurar a interface.",
        Callback = function() if UI.toggleHiddenInterface then UI.toggleHiddenInterface() end end,
    })
    ConfigPage.needsReflow = true; ConfigPage:reflow()
end

do
    local page = UI.tab("Créditos")
    local founder = page:group("tehrze — Founder & Lead Developer")
    founder:text("Fundador e idealizador do Daishyn. Responsável pela direção do projeto, criação de conceitos, desenvolvimento de funcionalidades, elaboração de prompts, gerenciamento das sources, testes e planejamento das atualizações.")
    local codeveloper = page:group("Kyarn — Co-Developer")
    codeveloper:text("Responsável pelo desenvolvimento colaborativo, criação de versões alternativas, elaboração de prompts, implementação de funcionalidades, correções e contribuição com novas ideias para a evolução do Daishyn.")
    local contributor = page:group("Darei — Technical Contributor")
    contributor:text("Contribuiu diretamente para a construção e evolução do Daishyn, compartilhando conhecimentos técnicos, métodos, ideias e demonstrações práticas que auxiliaram no desenvolvimento de diversas funcionalidades do projeto.")
    local darei = page:group("Script do Darei")
    darei:button({Title = "Copiar script do Darei", Desc = "Copia o comando para a área de transferência.", Callback = function()
        local command = 'loadstring(game:HttpGet("https://darei-vbl.netlify.app"))()'
        local copied = false
        for _, name in ipairs({"setclipboard", "toclipboard", "set_clipboard"}) do
            local fn = getgenv()[name]
            if type(fn) == "function" and pcall(fn, command) then copied = true; break end
        end
        notify("Script do Darei", copied and "Comando copiado." or "Não foi possível copiar o comando.")
    end})
    darei:button({Title = "Discord do Darei", Desc = "discord.gg/upNPTf2SP — clique para copiar o convite.", Callback = function()
        local url, copied = "https://discord.gg/upNPTf2SP", false
        for _, name in ipairs({"setclipboard", "toclipboard", "set_clipboard"}) do
            local fn = getgenv()[name]
            if type(fn) == "function" and pcall(fn, url) then copied = true; break end
        end
        notify("Discord do Darei", copied and "Convite copiado!" or ("Convite: " .. url))
    end})
end

UI.setHint("Pílula ou tecla do painel")
UI.select("Main")
print("[Daishyn] pronto.")

for _, entry in ipairs({{'home_session_overlay','sessionOverlay'},{'home_theme','homeTheme'},{'home_session_fps','showFPS'},{'home_session_ping','showPing'},{'home_session_players','showPlayers'},{'home_session_time','showTime'}}) do
    local id,key=entry[1],entry[2]
    UI.controls[id]={get=function() return v2Shell.getPreference(key) end,set=function(value) v2Shell.setPreference(key,value) end}
end
local autoName = readAutoload()
if autoName and mine() then
    loadConfig(autoName, true)
    refreshCfgList(autoName)
end
if introLanguage and UI.controls.lang then UI.controls.lang.set(introLanguage) end
if isfile and readfile then
    local ok, remembered = pcall(function()
        local file = FOLDER .. "/language.txt"
        if isfile(file) then return readfile(file) end
    end)
    if ok and (remembered == "English" or remembered == "Português") then
        UI.setLang(remembered)
        if UI.controls.lang then UI.controls.lang.set(remembered) end
    end
end
-- A janela antiga permanece oculta.
-- V2 usa exatamente a janela do laboratório; páginas originais continuam donas dos controles.
do
    print("[Daishyn V2] Construindo interface nova...")
    local shell = v2Shell
    local tabs, rowsReg, win = UI._v2Bridge.tabs, UI._v2Bridge.rows, UI._v2Bridge.window
    shell.setBeforeAction(function() UI._v2Bridge.close();if UI.closeWeightPalette then UI.closeWeightPalette() end end)
    shell.syncPalette(UI._v2Bridge.palette)
    shell.scale.Scale=math.clamp(UI._v2Bridge.getScale(),0.5,1.25)
    shell.root.GroupTransparency=UI._v2Bridge.getTransparency()
    local interfaceHidden = false
    local savedTransparency, savedShellEnabled, savedLegacyEnabled
    UI.toggleHiddenInterface = function()
        if not interfaceHidden then
            UI._v2Bridge.close()
            if UI.closeWeightPalette then UI.closeWeightPalette() end
            shell.closeSearch()
            local focused = game:GetService("UserInputService"):GetFocusedTextBox()
            if focused then focused:ReleaseFocus() end
            savedTransparency = shell.root.GroupTransparency
            savedShellEnabled = shell.gui.Enabled
            savedLegacyEnabled = UI._v2Bridge.legacyGui.Enabled
            interfaceHidden = true
            shell.root.GroupTransparency = 1
            shell.gui.Enabled = false
            UI._v2Bridge.legacyGui.Enabled = false
        else
            interfaceHidden = false
            shell.root.GroupTransparency = savedTransparency
            shell.gui.Enabled = savedShellEnabled
            UI._v2Bridge.legacyGui.Enabled = savedLegacyEnabled
        end
    end
    do
        local oldScale, oldTransparency, oldTheme, oldStyle, oldBackground, oldAccent, oldFont = UI.setScale, UI.setTransparency, UI.setTheme, UI.setStyle, UI.setBackground, UI.setAccent, UI.setFont
        local oldBorder, oldGradient, oldRadius, oldAnim = UI.setBorder, UI.setGradient, UI.setRadius, UI.setAnim
        UI.setScale=function(value) oldScale(value);shell.setScale(math.clamp((tonumber(value) or 100)/100,0.5,1.25)) end
        UI.setTransparency=function(value)
            oldTransparency(value)
            local amount=math.clamp((tonumber(value) or 0)/100,0,0.9)
            if interfaceHidden then savedTransparency=amount else shell.root.GroupTransparency=amount end
        end
        local function sync() shell.syncPalette(UI._v2Bridge.palette);shell.setAppearance(UI._v2Bridge.getAppearance()) end
        UI.setTheme=function(v) oldTheme(v);sync() end
        UI.setStyle=function(v) oldStyle(v);sync() end
        UI.setBackground=function(v) oldBackground(v);sync() end
        UI.setAccent=function(v) oldAccent(v);sync() end
        UI.setBorder=function(v) oldBorder(v);sync() end
        UI.setGradient=function(v) oldGradient(v);sync() end
        UI.setRadius=function(v) oldRadius(v);sync() end
        UI.setAnim=function(v) oldAnim(v);shell.setAnimations(v~="Desligadas") end
        shell.setAnimations(UI._v2Bridge.getAnimations())
        sync()
        UI.setFont=function(v) oldFont(v);for _,d in ipairs(shell.gui:GetDescendants()) do if d:IsA('TextLabel') or d:IsA('TextButton') or d:IsA('TextBox') then d.Font=d:GetAttribute('sfb') and UI._v2Bridge.font.bold or UI._v2Bridge.font.reg end end end
        local fontControl=UI.controls.ui_font
        if fontControl then local ok,value=pcall(fontControl.get);if ok then UI.setFont(value) end end
    end
    -- A página de Bola mantém os IDs, mas aparece junto em Visuais.
    for _, group in ipairs(BallPage.groups) do table.insert(VisuaisPage.groups, group) end
    table.clear(BallPage.groups);VisuaisPage.needsReflow=true;VisuaisPage:reflow()
    local mapping={Main="Main",Character="Character",Visuals="Visuals",Skin="Skin",Tools="Misc",Protect="Protect",Keybinds="Keybinds",Config="Config",Credits="Créditos"}
    table.clear(shell.index)
    for newName, oldName in pairs(mapping) do
        local oldTab=tabs[oldName]
        if oldTab then
            local placeholder=shell.pages[newName]
            if placeholder then placeholder:Destroy() end
            shell.pages[newName]=oldTab.page
            oldTab.page.Parent=shell.content
            oldTab.page.Position=UDim2.fromOffset(0,0)
            oldTab.page.Size=UDim2.fromScale(1,1)
            oldTab.page.Visible=false
        end
    end
    for _, entry in ipairs(rowsReg) do
        for newName, oldName in pairs(mapping) do
            local oldTab=tabs[oldName]
            if oldTab and entry.row and entry.row:IsDescendantOf(oldTab.page) then
                if entry.title and entry.title ~= "" then
                    local titleKey,groupKey=entry.title,entry.group or "Opções"
                    table.insert(shell.index,{page=newName,section=function() return UI.tr(groupKey) end,name=function() return UI.tr(titleKey) end,search=entry.text or "",row=entry.row,body=entry.page})
                end
                break
            end
        end
    end
    win.Visible=false
    local originalSetLang=UI.setLang
    UI.setLang=function(lang) originalSetLang(lang);shell.setLanguage(UI.lang,UI.tr);updateShiftWarning(SL.delayMs) end
    shell.setLanguage(UI.lang,UI.tr)
    local revealOpener = UI.reveal
    local function setShellVisible(visible)
        UI._v2Bridge.close()
        if UI.closeWeightPalette then UI.closeWeightPalette() end
        shell.closeSearch()
        shell.setVisible(visible)
        shell.restore.Visible=false
    end
    shell.setCloseHandler(function() UI.confirm("Descarregar", "Deseja descarregar o Daishyn Zoom?", function() STATE.teardown() end, true) end)
    shell.setVisibilityHandler(setShellVisible)
    UI.toggle=function() setShellVisible(not shell.root.Visible) end
    UI.isOpen=function() return shell.root.Visible end
    UI.reveal=function() revealOpener();setShellVisible(true) end
    UI.minimizeToBubble=function() setShellVisible(false) end
    revealOpener()
    shell.select("Home")
    shell.gate.Visible=false
    STATE.onCleanup(function() if shell.gui.Parent then shell.gui:Destroy() end end)
    shell.gui.Destroying:Connect(function() STATE.teardown() end)
    print("[Daishyn V2] Interface nova carregada.")
end
if not UI.isOpen or not UI.isOpen() then pcall(UI.toggle) end
notify("Daishyn Zoom", "Carregado. Toque na bolha pra abrir/fechar.")
end
local okMenu, errMenu = xpcall(buildMenu, function(e) return debug.traceback(tostring(e), 2) end)
if not okMenu then
    v2Shell.gateText.Text="Erro ao carregar os controles. Veja o console do executor."
    warn("[Daishyn V2] Erro ao carregar controles: " .. tostring(errMenu))
    showError("buildMenu: " .. tostring(errMenu))
end

end

local ok, err = xpcall(main, function(e) return debug.traceback(tostring(e), 2) end)
if not ok then
    if v2Shell.gate and v2Shell.gate.Parent then v2Shell.gateText.Text="Erro ao iniciar o Daishyn. Veja o console do executor." end
    warn("[Daishyn V2] Erro na inicialização: " .. tostring(err))
    showError(tostring(err))
end
