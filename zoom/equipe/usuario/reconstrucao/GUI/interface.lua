-- Interface original do Daishyn Zoom, isolada para reconstrução.
-- Controles de jogo são demonstrativos.
    local function buildV2Shell()
-- Daishyn Zoom | Janela principal e ciclo de vida da interface.
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local HttpService = game:GetService('HttpService')
local RunService = game:GetService('RunService')
local TweenService = game:GetService('TweenService')
local player = Players.LocalPlayer
if not player then error('Daishyn Demo: jogador local indisponível; execute no cliente.') end
local playerGui = player:WaitForChild('PlayerGui')
local existing = playerGui:FindFirstChild('DaishynRebuildOriginalUI')
if existing then existing:Destroy() end

local theme = {bg=Color3.fromRGB(12,12,14), side=Color3.fromRGB(17,17,19), panel=Color3.fromRGB(22,22,24), field=Color3.fromRGB(32,32,35), selected=Color3.fromRGB(43,43,48), text=Color3.fromRGB(241,241,243), muted=Color3.fromRGB(160,160,169), accent=Color3.fromRGB(230,230,235)}
local semantic={discord=Color3.fromRGB(88,101,242),discordHover=Color3.fromRGB(111,123,250),error=Color3.fromRGB(239,83,80),warning=Color3.fromRGB(234,181,79),success=Color3.fromRGB(70,201,139),accent=Color3.fromRGB(232,232,237),muted=Color3.fromRGB(128,128,135)}
local connections, bindings, index, pages, navs = {}, {}, {}, {}, {}
local state = {cards=false, menuKey='RightControl', uiScaleValue=100, uiTransparency=0, descriptions=true, compact=false, animations=true, scale=100, color='Graphite', sessionOverlay=false, homeTheme=true, showFPS=true, showPing=true, showPlayers=true, showTime=true, notifyEnabled=true}
-- Preferências da reconstrução são independentes das configs do Zoom completo.
local prefsPath='DaishynRebuild/interface.json'
local prefsKeys={cards=true,animations=true,notifyEnabled=true,sessionOverlay=true,homeTheme=true,showFPS=true,showPing=true,showPlayers=true,showTime=true,menuKey=true,uiScaleValue=true,uiTransparency=true}
if type(isfile)=='function' and type(readfile)=='function' then
 local ok,data=pcall(function() if isfile(prefsPath) then return HttpService:JSONDecode(readfile(prefsPath)) end end)
 if ok and type(data)=='table' then
  for key in pairs(prefsKeys) do if type(data[key])==type(state[key]) then
   if key=='menuKey' then if Enum.KeyCode[data[key]] then state[key]=data[key] end
   elseif key=='uiScaleValue' then if data[key]>=70 and data[key]<=130 then state[key]=data[key] end
   elseif key=='uiTransparency' then if data[key]>=0 and data[key]<=60 then state[key]=data[key] end
   else state[key]=data[key] end
  end end
 end
end
local function saveUIPrefs()
 if type(isfolder)~='function' or type(makefolder)~='function' or type(writefile)~='function' then return end
 local values={};for key in pairs(prefsKeys) do values[key]=state[key] end
 local ok,err=pcall(function() if not isfolder('DaishynRebuild') then makefolder('DaishynRebuild') end;writefile(prefsPath,HttpService:JSONEncode(values)) end)
 if not ok then warn('[Daishyn Reconstrução] Não foi possível salvar preferências: '..tostring(err)) end
end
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
 local o=create('TextButton',props,parent); o.AutoButtonColor=false; o.BorderSizePixel=0; if not props or not props.Font then o.Font=Enum.Font.BuilderSans end; if not props or not props.TextSize then o.TextSize=14 end; o.Text=text; bind(o,'TextColor3','text'); if token then bind(o,'BackgroundColor3',token); local line=create('UIStroke',{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Thickness=1,Transparency=.62},o);bind(line,'Color','muted') else o.BackgroundTransparency=1 end; return o
end
local gui=create('ScreenGui',{Name='DaishynRebuildOriginalUI',ResetOnSpawn=false,DisplayOrder=998,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},playerGui)
local root=create('CanvasGroup',{Name='Window',AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(1,-24,1,-24),ClipsDescendants=true,BorderSizePixel=0},gui);bind(root,'BackgroundColor3','bg')
create('UISizeConstraint',{MaxSize=Vector2.new(860,540)},root); round(root,12)
local side=frame(root,'side',{Name='Sidebar',Size=UDim2.new(0,160,1,0)})
local brand=label(side,'DAISHYN\nZOOM',15,'text',{Position=UDim2.fromOffset(49,12),Size=UDim2.new(1,-55,0,42),Font=Enum.Font.BuilderSansBold})
local logo=create('ImageLabel',{Name='Logo',BackgroundTransparency=1,Position=UDim2.fromOffset(13,17),Size=UDim2.fromOffset(29,29),Image='rbxthumb://type=Asset&id=93183238335305&w=150&h=150',ScaleType=Enum.ScaleType.Fit},side)
local sidebar= create('ScrollingFrame',{Name='Navigation',BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(8,70),Size=UDim2.new(1,-16,1,-80),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=2,ScrollBarImageColor3=Color3.fromRGB(65,65,70)},side)
create('UIListLayout',{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},sidebar)
padding(sidebar,2,2,4,2)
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
local pageTitlesPT={Teste='Teste',Home='Início',Main='Principal',Character='Personagem',Visuals='Visuais',Ball='Bola',Skin='Aparência',Tools='Ferramentas',Protect='Personalização',Keybinds='Atalhos',Config='Configurações',Credits='Créditos'}
local pageTitlesEN={Teste='Test',Home='Home',Main='Main',Character='Character',Visuals='Visuals',Ball='Ball',Skin='Appearance',Tools='Tools',Protect='Customization',Keybinds='Keybinds',Config='Settings',Credits='Credits'}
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
local sectionRecords={}
local function section(parent,name)
 local box=frame(parent,'panel',{Name=name,Size=UDim2.new(1,-2,0,0),AutomaticSize=Enum.AutomaticSize.Y});round(box,9); padding(box,14,10,14,12)
 local border=create('UIStroke',{Thickness=1,Transparency=.68},box);bind(border,'Color','muted')
 create('UIListLayout',{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},box)
 local heading=button(box,name,nil,{Size=UDim2.new(1,0,0,28),TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.BuilderSansMedium,TextSize=15})
 padding(heading,11,0,0,0)
 local marker=frame(heading,'accent',{Name='TitleMarker',Position=UDim2.fromOffset(-11,5),Size=UDim2.fromOffset(3,18)});round(marker,2)
 local body=frame(box,'panel',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y});create('UIListLayout',{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},body)
 connect(heading.Activated,function() body.Visible=not body.Visible end)
 table.insert(sectionRecords,{page=parent,box=box})
 return body,heading
end
local function addIndex(pageName,sectionName,name,row,heading,body)
 table.insert(index,{page=pageName,section=sectionName,name=name,row=row,heading=heading,body=body})
end
local function toggle(parent,pageName,sectionName,name,key,heading,onChange)
 local row=frame(parent,'panel',{Size=UDim2.new(1,0,0,38)})
 label(row,name,14,'text',{Size=UDim2.new(1,-72,1,0)})
 local btn=button(row,'','field',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,0,.5,0),Size=UDim2.fromOffset(40,22)});round(btn,11)
 local knob=frame(btn,'text',{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(16,16)});round(knob,8)
 local function refresh() knob.Position=UDim2.fromOffset(if state[key] then 21 else 3,3); btn.BackgroundColor3=if state[key] then theme.accent else theme.field;knob.BackgroundColor3=if state[key] and theme.bg.R > .5 then Color3.fromRGB(255,255,255) else theme.text end
 table.insert(refreshControls, refresh)
 connect(btn.Activated,function()
 local value=not state[key]
 if onChange then local ok,accepted,reason=pcall(onChange,value);if not ok or accepted==false then warn('[Daishyn Teste] '..tostring(reason or accepted));return end end
 state[key]=value;for _,update in ipairs(refreshControls) do update() end;if prefsKeys[key] then saveUIPrefs() end
 end);refresh(); addIndex(pageName,sectionName,name,row,heading,parent)
end
local home=page('Home'); local mainPage=page('Main'); local character=page('Character'); local visual=page('Visuals'); local skin=page('Skin'); local tools=page('Tools'); local protect=page('Protect'); local keys=page('Keybinds'); local config=page('Config'); local credits=page('Credits'); local testPage=page('Teste')
local welcome,welcomeHeading=section(home,'Visão geral')
local welcomeHeader=frame(welcome,'panel',{Name='WelcomeHeader',Size=UDim2.new(1,0,0,80)})
label(welcomeHeader,'Bem-vindo ao Daishyn Zoom',18,'text',{Position=UDim2.fromOffset(0,10),Size=UDim2.new(1,-96,0,28),Font=Enum.Font.BuilderSansMedium,TextTruncate=Enum.TextTruncate.AtEnd})
label(welcomeHeader,'Interface • versão visual',13,'muted',{Position=UDim2.fromOffset(0,42),Size=UDim2.new(1,-96,0,22),TextTruncate=Enum.TextTruncate.AtEnd})
create('ImageLabel',{Name='WelcomeLogo',BackgroundTransparency=1,AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-4,.5,0),Size=UDim2.fromOffset(72,72),Image='rbxthumb://type=Asset&id=93183238335305&w=150&h=150',ScaleType=Enum.ScaleType.Fit},welcomeHeader)
local session,sessionHeading=section(home,'Sessão')
local metrics=frame(session,'panel',{Size=UDim2.new(1,0,0,58)})
local metricsLayout=create('UIGridLayout',{CellSize=UDim2.new(.25,-6,0,50),CellPadding=UDim2.fromOffset(8,8),SortOrder=Enum.SortOrder.LayoutOrder},metrics)
local function metric(name,order)
 local cell=frame(metrics,'field',{LayoutOrder=order,Size=UDim2.fromOffset(100,50)});round(cell,6)
 local border=create('UIStroke',{Thickness=1,Transparency=.65},cell);bind(border,'Color','muted')
 local value=label(cell,'—',18,'text',{Position=UDim2.fromOffset(8,2),Size=UDim2.new(1,-16,0,25),Font=Enum.Font.BuilderSansMedium,TextTruncate=Enum.TextTruncate.AtEnd})
 label(cell,name,12,'muted',{Position=UDim2.fromOffset(8,28),Size=UDim2.new(1,-16,0,18),TextTruncate=Enum.TextTruncate.AtEnd})
 return value
end
local fpsValue=metric('FPS',1);local pingValue=metric('Ping',2);local playersValue=metric('Jogadores',3);local timeValue=metric('Sessão',4)
toggle(session,'Home','Sessão','Mostrar sessão no topo','sessionOverlay',sessionHeading)
local sessionHud=create('Frame',{Name='SessionOverlay',AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,8),Size=UDim2.fromOffset(0,30),AutomaticSize=Enum.AutomaticSize.X,BackgroundTransparency=1,Visible=false},gui)
local hudScale=create('UIScale',{Scale=1},sessionHud)
create('UIListLayout',{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},sessionHud)
local hudValues,hudCells={},{}
for index,entry in ipairs({{'FPS','showFPS'},{'Ping','showPing'},{'Jogadores','showPlayers'},{'Sessão','showTime'}}) do
 local cell=frame(sessionHud,'panel',{Size=UDim2.new(0,0,0,30),AutomaticSize=Enum.AutomaticSize.X,BackgroundTransparency=.3,LayoutOrder=index})
 round(cell,7);padding(cell,8,0,8,0)
 create('UIListLayout',{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},cell)
 local text=label(cell,entry[1]..' —',14,'text',{Size=UDim2.new(0,0,1,0),AutomaticSize=Enum.AutomaticSize.X,LayoutOrder=2,Font=Enum.Font.BuilderSansMedium})
 hudValues[entry[2]]=text;hudCells[entry[2]]=cell
end
local function setHudPreference(key,value)
 if key=='size' then hudScale.Scale=math.clamp((tonumber(value) or 100)/100,.7,1.5)
 elseif key=='transparency' then for _,cell in pairs(hudCells) do cell.BackgroundTransparency=math.clamp((tonumber(value) or 30)/100,0,.85) end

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
 local function refreshCheck() check.Text=if state[entry[2]] then 'X' else '';check.BackgroundColor3=if state[entry[2]] then theme.selected else theme.field;hudCells[entry[2]].Visible=state[entry[2]] end
 table.insert(refreshControls,refreshCheck)
 connect(check.Activated,function() state[entry[2]]=not state[entry[2]];for _,update in ipairs(refreshControls) do update() end;saveUIPrefs() end);refreshCheck()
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
local community=session;label(community,'Comunidade',14,'text',{Size=UDim2.new(1,0,0,25),Font=Enum.Font.BuilderSansMedium})
local discord=button(community,'Copiar convite',nil,{Size=UDim2.fromOffset(170,34),BackgroundTransparency=0,BackgroundColor3=semantic.discord,TextColor3=Color3.new(1,1,1)});discord.BackgroundTransparency=0;discord.TextColor3=Color3.new(1,1,1);round(discord,7)
local discordIcon=create('ImageLabel',{Name='DiscordIcon',BackgroundTransparency=1,Position=UDim2.fromOffset(10,8),Size=UDim2.fromOffset(18,18),Image='rbxassetid://18505728250'},discord)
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
 if ok then discordInfo.Text='Convite copiado.';discordInfo.TextColor3=semantic.success;inviteBox.Visible=false
 else discordInfo.Text='Não foi possível copiar. Use o link abaixo:';discordInfo.TextColor3=semantic.error;inviteBox.Visible=true end
 local result=discordResult;task.delay(2,function() if not destroyed and discordResult==result then discordResult=nil;paintDiscord() end end)
end)

-- Escala compartilhada da janela principal.
local uiScale=create('UIScale',{Scale=1},root)

-- Nesta reconstrução, os controles seguintes são visuais e não operam o jogo.
local exampleIndex=0
local function demo(pageObject,pageKey,sectionTitle,names)
 local body,heading=section(pageObject,sectionTitle)
 for _,name in ipairs(names) do
  exampleIndex+=1
  local key='demo'..exampleIndex
  state[key]=false
  toggle(body,pageKey,sectionTitle,name,key,heading)
 end
end
-- Primeiro módulo revisado: somente indicador visual, sem ampliar a área de jogo.
local ballIndicator
local ballOK,ballResult=pcall(function()
 local source=game:HttpGet('https://raw.githubusercontent.com/tscythee/daishyn/trabalho/zoom-usuario/zoom/equipe/usuario/reconstrucao/Funcoes/Principal/Implementacoes/IndicadorDaBola.lua')
 local chunk,err=loadstring(source);if not chunk then error(err) end
 local factory=chunk();if type(factory)~='function' then error('Fábrica inválida') end
 return factory()
end)
if ballOK then ballIndicator=ballResult else warn('[Daishyn] Indicador indisponível: '..tostring(ballResult)) end
local ballSection,ballHeading=section(mainPage,'Indicador da bola')
label(ballSection,'Esfera visual local; não modifica a bola.',12,'muted',{Size=UDim2.new(1,0,0,28),TextWrapped=true})
state.ballIndicator=false
toggle(ballSection,'Main','Indicador da bola','Mostrar indicador','ballIndicator',ballHeading,function(value)
 if not ballIndicator then return false,'Não foi possível carregar o módulo.' end
 return ballIndicator.setEnabled(value)
end)
connect(gui.Destroying,function() if ballIndicator then ballIndicator.destroy();ballIndicator=nil end end)
demo(mainPage,'Main','Especiais e Saque',{'Carga Máxima','Saque Máximo'})
demo(character,'Character','Shift Lock',{'Shift Lock Automático'})
demo(character,'Character','Movimento',{'Pés de Chumbo'})
demo(visual,'Visuals','Efeito de ponto',{'RGB','Gradiente'})
demo(tools,'Tools','Sessão',{'Exemplo de ação'})
local appearance,appearanceHeading=section(config,'Organização da interface')
label(appearance,'Organizar opções em cards',14,'text',{Size=UDim2.new(1,0,0,26)})
toggle(appearance,'Config','Organização da interface','Modo cards (duas colunas)','cards',appearanceHeading)
label(appearance,'Os controles de jogo são demonstrativos nesta etapa.',12,'muted',{Size=UDim2.new(1,0,0,26),TextWrapped=true})
-- Componentes demonstrativos, sem callbacks de jogo ou persistência.
local test,testHeading=section(config,'Componentes de teste')
local testLabel=label(test,'Lista de opções',13,'muted',{Size=UDim2.new(1,0,0,21),LayoutOrder=1})
local dropdown=button(test,'Selecionar opção  ▾','field',{Size=UDim2.new(1,0,0,34),LayoutOrder=2,TextXAlignment=Enum.TextXAlignment.Left});round(dropdown,7);padding(dropdown,10,0,10,0)
local list=frame(test,'panel',{Visible=false,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=3})
create('UIListLayout',{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder},list)
local searchOptions=create('TextBox',{Text='',PlaceholderText='Pesquisar...',ClearTextOnFocus=false,Size=UDim2.new(1,0,0,31),LayoutOrder=1,Font=Enum.Font.BuilderSans,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0},list);bind(searchOptions,'BackgroundColor3','field');bind(searchOptions,'TextColor3','text');padding(searchOptions,8,0,8,0);round(searchOptions,6)
local choices={}
for i,name in ipairs({'Opção A','Opção B','Opção C'}) do
 local choice=button(list,name,'field',{Size=UDim2.new(1,0,0,30),LayoutOrder=i+1});round(choice,6);choices[#choices+1]=choice
 connect(choice.Activated,function() dropdown.Text=name..'  ▾';list.Visible=false;searchOptions:ReleaseFocus() end)
end
connect(searchOptions:GetPropertyChangedSignal('Text'),function() for _,choice in ipairs(choices) do choice.Visible=string.find(string.lower(choice.Text),string.lower(searchOptions.Text),1,true)~=nil end end)
connect(dropdown.Activated,function() list.Visible=not list.Visible end)
local inputLabel=label(test,'Campo de texto',13,'muted',{Size=UDim2.new(1,0,0,21),LayoutOrder=4})
local demoInput=create('TextBox',{Text='',PlaceholderText='Digite aqui...',ClearTextOnFocus=false,Size=UDim2.new(1,0,0,34),LayoutOrder=5,Font=Enum.Font.BuilderSans,TextSize=14,TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0},test);bind(demoInput,'BackgroundColor3','field');bind(demoInput,'TextColor3','text');padding(demoInput,10,0,10,0);round(demoInput,7);local inputStroke=create('UIStroke',{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Thickness=1,Transparency=.62},demoInput);bind(inputStroke,'Color','muted')
local sliderLabel=label(test,'Slider: 50',13,'text',{Size=UDim2.new(1,0,0,24),LayoutOrder=6})
local slider=button(test,'','field',{Size=UDim2.new(1,0,0,18),LayoutOrder=7});round(slider,8)
local fill=frame(slider,'accent',{Size=UDim2.fromScale(.5,1)});round(fill,8)
local swatch=button(test,'Selecionar cor','field',{Size=UDim2.new(1,0,0,34),LayoutOrder=8});round(swatch,7)
local picked=Color3.fromRGB(85,145,235)
local preview=create('Frame',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-9,.5,0),Size=UDim2.fromOffset(18,18),BackgroundColor3=picked,BorderSizePixel=0},swatch);round(preview,9)
local modal=frame(root,'panel',{Name='TestColorPicker',AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(1,-32,0,350),Visible=false,ZIndex=100});create('UISizeConstraint',{MaxSize=Vector2.new(340,350)},modal);round(modal,10)
local modalBorder=create('UIStroke',{Thickness=1,Transparency=.35},modal);bind(modalBorder,'Color','muted')
label(modal,'PALETA DE CORES',15,'text',{Position=UDim2.fromOffset(16,10),Size=UDim2.new(1,-55,0,24),ZIndex=101})
local closeColor=button(modal,'×','field',{Position=UDim2.new(1,-40,0,10),Size=UDim2.fromOffset(28,28),ZIndex=101});round(closeColor,6)
local wheel=create('ImageButton',{Name='ColorWheel',Image='rbxassetid://117857197662540',BackgroundTransparency=1,AutoButtonColor=false,AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,48),Size=UDim2.fromOffset(180,180),ZIndex=101},modal)
local marker=create('Frame',{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(12,12),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=102},wheel);round(marker,6);create('UIStroke',{Color=Color3.new(0,0,0),Thickness=1.5},marker)
local brightnessLabel=label(modal,'Brilho',12,'muted',{Position=UDim2.fromOffset(16,233),Size=UDim2.new(1,-32,0,20),ZIndex=101})
local brightness=button(modal,'','field',{Position=UDim2.fromOffset(16,258),Size=UDim2.new(1,-32,0,16),ZIndex=101});round(brightness,8)
local grad=create('UIGradient',{},brightness)
local thumb=create('Frame',{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(9,22),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=102},brightness);round(thumb,4)
local apply=button(modal,'Aplicar','field',{Position=UDim2.new(.5,4,1,-46),Size=UDim2.new(.5,-20,0,32),ZIndex=101});round(apply,6)
local cancel=button(modal,'Cancelar','field',{Position=UDim2.new(0,16,1,-46),Size=UDim2.new(.5,-20,0,32),ZIndex=101});round(cancel,6)
local h,sat,v=picked:ToHSV()
local function redrawColor()
 local angle=(.5-h)*2*math.pi;marker.Position=UDim2.fromScale(.5+math.cos(angle)*sat*.5,.5+math.sin(angle)*sat*.5)
 grad.Color=ColorSequence.new(Color3.new(0,0,0),Color3.fromHSV(h,sat,1));thumb.Position=UDim2.fromScale(v,.5);brightnessLabel.Text='Brilho: '..math.floor(v*100+.5)..'%'
end
local draggingControl,dragInput
local function updateControl(control,input)
 if control=='slider' then local n=math.clamp((input.Position.X-slider.AbsolutePosition.X)/math.max(1,slider.AbsoluteSize.X),0,1);fill.Size=UDim2.fromScale(n,1);sliderLabel.Text='Slider: '..math.floor(n*100+.5)
 elseif control=='brightness' then v=math.clamp((input.Position.X-brightness.AbsolutePosition.X)/math.max(1,brightness.AbsoluteSize.X),0,1);redrawColor()
 elseif control=='wheel' then local center=wheel.AbsolutePosition+wheel.AbsoluteSize/2;local radius=math.max(1,math.min(wheel.AbsoluteSize.X,wheel.AbsoluteSize.Y)/2);local dx=(input.Position.X-center.X)/radius;local dy=(input.Position.Y-center.Y)/radius;sat=math.clamp(math.sqrt(dx*dx+dy*dy),0,1);if sat>.001 then h=(.5-math.atan2(dy,dx)/(2*math.pi))%1 end;redrawColor() end
end
local function startDrag(control,input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then draggingControl=control;dragInput=input;updateControl(control,input) end end
connect(slider.InputBegan,function(i) startDrag('slider',i) end);connect(wheel.InputBegan,function(i) startDrag('wheel',i) end);connect(brightness.InputBegan,function(i) startDrag('brightness',i) end)
connect(UIS.InputChanged,function(i) if draggingControl and (i==dragInput or (dragInput.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then updateControl(draggingControl,i) end end)
connect(UIS.InputEnded,function(i) if i==dragInput then draggingControl=nil;dragInput=nil end end)
local function closeTestPopups() list.Visible=false;modal.Visible=false;draggingControl=nil;dragInput=nil;searchOptions:ReleaseFocus() end
beforeAction=closeTestPopups
connect(root:GetPropertyChangedSignal('Visible'),function() if not root.Visible then closeTestPopups() end end)
connect(UIS.InputBegan,function(i)
 if i.KeyCode==Enum.KeyCode.Escape then closeTestPopups();return end
 if list.Visible and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then
  local function inside(obj) local p,z=obj.AbsolutePosition,obj.AbsoluteSize;return i.Position.X>=p.X and i.Position.Y>=p.Y and i.Position.X<=p.X+z.X and i.Position.Y<=p.Y+z.Y end
  if not inside(list) and not inside(dropdown) then list.Visible=false;searchOptions:ReleaseFocus() end
 end
end)
connect(swatch.Activated,function() h,sat,v=picked:ToHSV();redrawColor();list.Visible=false;modal.Visible=true end)
connect(closeColor.Activated,closeTestPopups);connect(cancel.Activated,closeTestPopups);connect(apply.Activated,function() picked=Color3.fromHSV(h,sat,v);preview.BackgroundColor3=picked;closeTestPopups() end)

-- Ajustes reais apenas da interface reconstruída.
local options,optionsHeading=section(config,'Ajustes da interface')
toggle(options,'Config','Ajustes da interface','Animações suaves','animations',optionsHeading)
toggle(options,'Config','Ajustes da interface','Notificações de latência','notifyEnabled',optionsHeading)
toggle(options,'Config','Ajustes da interface','Tema colorido da página inicial','homeTheme',optionsHeading)
local scaleButton=button(options,'','field',{Size=UDim2.new(1,0,0,34)});round(scaleButton,6)
local transparencyButton=button(options,'','field',{Size=UDim2.new(1,0,0,34)});round(transparencyButton,6)
local hotkeyButton=button(options,'','field',{Size=UDim2.new(1,0,0,34)});round(hotkeyButton,6)
local captureKey=false
local keyCapturedUntil=0
local function refreshRealSettings()
 shellAnimations=state.animations
 scaleButton.Text='Tamanho da interface: '..state.uiScaleValue..'%'
 transparencyButton.Text='Transparência: '..state.uiTransparency..'%'
 hotkeyButton.Text=captureKey and 'Pressione uma tecla • Esc cancela' or ('Tecla do painel: '..state.menuKey)
 uiScale.Scale=state.uiScaleValue/100
 root.GroupTransparency=state.uiTransparency/100
 if not state.notifyEnabled then hidePingNotice() end
end
table.insert(refreshControls,refreshRealSettings)
connect(scaleButton.Activated,function() state.uiScaleValue=state.uiScaleValue>=130 and 70 or state.uiScaleValue+10;refreshRealSettings();saveUIPrefs() end)
connect(transparencyButton.Activated,function() state.uiTransparency=state.uiTransparency>=60 and 0 or state.uiTransparency+10;refreshRealSettings();saveUIPrefs() end)
connect(hotkeyButton.Activated,function() captureKey=true;refreshRealSettings() end)
connect(UIS.InputBegan,function(input,processed)
 if not captureKey or UIS:GetFocusedTextBox() or input.UserInputType~=Enum.UserInputType.Keyboard then return end
 captureKey=false;keyCapturedUntil=os.clock()+.3
 if input.KeyCode~=Enum.KeyCode.Escape and input.KeyCode~=Enum.KeyCode.Unknown then state.menuKey=input.KeyCode.Name;saveUIPrefs() end
 refreshRealSettings()
end)
refreshRealSettings()
local hudOptions,hudHeading=section(config,'HUD de sessão')
toggle(hudOptions,'Config','HUD de sessão','Exibir FPS','showFPS',hudHeading)
toggle(hudOptions,'Config','HUD de sessão','Exibir Ping','showPing',hudHeading)
toggle(hudOptions,'Config','HUD de sessão','Exibir jogadores','showPlayers',hudHeading)
toggle(hudOptions,'Config','HUD de sessão','Exibir tempo de sessão','showTime',hudHeading)

-- Módulo operacional isolado. Ele só altera o jogo ao ativar os toggles da página Teste.
local labStatus
local labModule
local moduleOK,moduleValue=pcall(function()
 local source=game:HttpGet('https://raw.githubusercontent.com/tscythee/daishyn/trabalho/zoom-usuario/zoom/equipe/usuario/reconstrucao/Funcoes/Teste/sistemas.lua')
 local chunk,err=loadstring(source);if not chunk then error(err) end
 local factory=chunk();if type(factory)~='function' then error('Módulo inválido') end
 return factory({})
end)
if moduleOK then labModule=moduleValue else warn('[Daishyn Teste] Falha ao carregar funções: '..tostring(moduleValue)) end
local lab,labHeading=section(testPage,'Teste de funções')
labStatus=label(lab,'Pés de Chumbo: use G no ar. Max Charge usa hook experimental.',12,'muted',{Size=UDim2.new(1,0,0,42),TextWrapped=true})
for _,entry in ipairs({{'Pés de Chumbo','feet'},{'Max Charge','charge'},{'Auto Shift','shift'}}) do
 local display,key=entry[1],entry[2];state['lab_'..key]=false
 toggle(lab,'Teste','Teste de funções',display,'lab_'..key,labHeading,function(value)
  if not labModule then labStatus.Text='Módulo indisponível: consulte o console.';return false end
  local accepted,reason=labModule.set(key,value)
  if not accepted then labStatus.Text=tostring(reason);return false end
  labStatus.Text=display..(value and ' ativado.' or ' desativado.')..' Pés de Chumbo: tecla G.'
  return true
 end)
end
connect(gui.Destroying,function() if labModule then labModule.destroy();labModule=nil end end)

local columns={}
for _,p in ipairs({mainPage,character,visual,skin,tools,protect,keys,config,credits,testPage}) do
 local container=create('Frame',{Name='CardColumns',BackgroundTransparency=1,Size=UDim2.new(1,-2,0,0),AutomaticSize=Enum.AutomaticSize.Y},p)
 create('UIListLayout',{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder},container)
 local left=create('Frame',{Name='Left',BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=1},container)
 local right=create('Frame',{Name='Right',BackgroundTransparency=1,Size=UDim2.new(.5,-5,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=2},container)
 for _,col in ipairs({left,right}) do create('UIListLayout',{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder},col) end
 columns[p]={left=left,right=right}
end
local function refreshCardLayout()
 for p,cols in pairs(columns) do
  local available=p.AbsoluteSize.X / math.max(uiScale.Scale,.01)
  local two=state.cards and available>=500
  cols.left.Size=two and UDim2.new(.5,-5,0,0) or UDim2.new(1,0,0,0)
  cols.right.Visible=two
  local order=0
  for _,record in ipairs(sectionRecords) do
   if record.page==p then
    order+=1;record.box.LayoutOrder=order
    record.box.Parent=(two and order%2==0) and cols.right or cols.left
   end
  end
 end
end
for p in pairs(columns) do connect(p:GetPropertyChangedSignal('AbsoluteSize'),refreshCardLayout) end
table.insert(refreshControls,refreshCardLayout);refreshCardLayout()

selectPage('Home')
local search=frame(root,'panel',{Name='Search',AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,56),Size=UDim2.new(1,-32,0,250),Visible=false,ZIndex=10});create('UISizeConstraint',{MaxSize=Vector2.new(400,250)},search);round(search,10)
local input=create('TextBox',{Text='',PlaceholderText='Pesquisar opções...',ClearTextOnFocus=false,Position=UDim2.fromOffset(12,12),Size=UDim2.new(1,-24,0,36),Font=Enum.Font.BuilderSans,TextSize=14,TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0,ZIndex=11},search);bind(input,'BackgroundColor3','field');bind(input,'TextColor3','text');bind(input,'PlaceholderColor3','muted');round(input,6);padding(input,10,0,10,0)
local results=create('ScrollingFrame',{Position=UDim2.fromOffset(12,56),Size=UDim2.new(1,-24,1,-68),BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ZIndex=11},search);padding(results,3,3,7,3);create('UIListLayout',{Padding=UDim.new(0,8)},results)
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
   local b=button(results,'','field',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,ZIndex=12});round(b,5);padding(b,8,5,8,5)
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
 for name,b in pairs(navs) do
  b.Text=if compact then '' else (pageTitles[name] or name)
  local inset=b:FindFirstChildOfClass('UIPadding')
  local icon=b:FindFirstChild('Icon')
  local mark=b:FindFirstChild('ActiveMark')
  if inset then inset.PaddingLeft=UDim.new(0,if compact then 0 else 38);inset.PaddingRight=UDim.new(0,if compact then 0 else 4) end
  if icon then icon.AnchorPoint=if compact then Vector2.new(.5,0) else Vector2.new(0,0);icon.Position=if compact then UDim2.new(.5,0,0,7) else UDim2.fromOffset(-27,7) end
  if mark then mark.Position=UDim2.fromOffset(if compact then 2 else -38,6) end
 end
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
for _,refresh in ipairs(refreshControls) do refresh() end
local gate=frame(content,'bg',{Name='LoadingGate',Size=UDim2.fromScale(1,1),ZIndex=90})
local gateText=label(gate,'Verificando acesso e carregando a interface...',14,'muted',{Position=UDim2.fromOffset(18,16),Size=UDim2.new(1,-36,0,80),TextWrapped=true,ZIndex=91})
return {gui=gui,root=root,restore=restore,getMenuKey=function() return state.menuKey end,canToggle=function() return not captureKey and os.clock()>keyCapturedUntil end,content=content,pages=pages,index=index,select=selectPage,gate=gate,gateText=gateText,scale=uiScale,sidebar=sidebar,title=title,titleIcon=titleIcon,searchButton=searchButton,collapse=collapse,minimize=minimize,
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

local env = getgenv and getgenv() or _G
if type(env.__DaishynRebuildCleanup)=='function' then pcall(env.__DaishynRebuildCleanup) end
local ok,shell=pcall(buildV2Shell)
if not ok then warn('[Daishyn Reconstrução] Falha ao abrir interface: '..tostring(shell));return end
shell.gate.Visible=false
local UIS=game:GetService('UserInputService')
local alive=true
local keyConnection
local function cleanup()
 if not alive then return end
 alive=false
 if keyConnection then keyConnection:Disconnect() end
 if env.__DaishynRebuildCleanup==cleanup then env.__DaishynRebuildCleanup=nil end
 if shell.gui.Parent then shell.gui:Destroy() end
end
env.__DaishynRebuildCleanup=cleanup
shell.setCloseHandler(cleanup)
shell.setVisibilityHandler(function(visible) shell.root.Visible=visible;shell.restore.Visible=not visible end)
keyConnection=UIS.InputBegan:Connect(function(input,processed)
 if processed or UIS:GetFocusedTextBox() then return end
 if shell.canToggle() and input.KeyCode.Name==shell.getMenuKey() then shell.root.Visible=not shell.root.Visible;shell.restore.Visible=not shell.root.Visible end
end)
shell.gui.Destroying:Connect(cleanup)
