-- Gerado por Ferramentas/gerar_bundle.py; editar os arquivos de origem.
-- Entrada da reconstrução: controla a execução antes de qualquer carregamento de rede.
local env = getgenv and getgenv() or _G
local previous=env.__DaishynRebuildStart
if type(previous)=='table' and type(previous.cancel)=='function' then pcall(previous.cancel) end
if type(env.__DaishynRebuildCleanup)=='function' then pcall(env.__DaishynRebuildCleanup) end
-- Encerra somente ciclos de vida conhecidos de versões anteriores do Daishyn.
local oldBootstrap=env.__DaishynBootstrap
if type(oldBootstrap)=='table' and type(oldBootstrap.cancel)=='function' then pcall(oldBootstrap.cancel) end
local oldState=env.__DaishynState
if type(oldState)=='table' and type(oldState.teardown)=='function' then pcall(oldState.teardown) end
local legacy=env.__ScyFeState
if type(legacy)=='table' and type(legacy.teardown)=='function' then pcall(legacy.teardown) end
local boot={cancelled=false,modules={}}
function boot.cancel(skipDestroy)
 if boot.cancelled then return end
 boot.cancelled=true
 if boot.dispose then pcall(boot.dispose) end
 for _,module in ipairs(boot.modules) do if type(module)=='table' and type(module.destroy)=='function' then local ok,err=pcall(module.destroy);if not ok then warn('[Daishyn] Falha ao encerrar módulo: '..tostring(err)) end end end
 table.clear(boot.modules)
 if boot.gui and not skipDestroy then pcall(function() boot.gui:Destroy() end) end
 if env.__DaishynRebuildStart==boot then env.__DaishynRebuildStart=nil end
 if env.__DaishynRebuildCleanup==boot.cancel then env.__DaishynRebuildCleanup=nil end
end
env.__DaishynRebuildStart=boot
env.__DaishynRebuildCleanup=boot.cancel

local factories={}
factories['IndicadorDaBola']=(function()
-- Indicador local da bola: fábrica independente, sem hooks ou remotes.
return function()
 local RunService=game:GetService('RunService')
 local enabled,destroyed=false,false
 local childAdded,childRemoved,renderConn
 local entries={}
 local size=5
 local color=Color3.fromRGB(255,165,0)
 local transparency=.3
 local function isBall(model) return model:IsA('Model') and model.Name:match('^CLIENT_BALL_%d+$')~=nil end
 local function cleanup(model)
  local entry=entries[model];if not entry then return end
  entries[model]=nil
  for _,connection in ipairs(entry.connections) do connection:Disconnect() end
  if entry.part then entry.part:Destroy() end
 end
 local function findBase(model,marker)
  for _,node in ipairs(model:GetDescendants()) do if node:IsA('BasePart') and node~=marker then return node end end
 end
 local function track(model)
  if not enabled or not isBall(model) or entries[model] then return end
  local marker=Instance.new('Part');marker.Name='DaishynBallIndicator';marker.Shape=Enum.PartType.Ball;marker.Anchored=true;marker.CanCollide=false;marker.CanTouch=true;marker.CanQuery=true;marker.CastShadow=false;marker.Material=Enum.Material.ForceField;marker.Color=color;marker.Transparency=transparency;marker.Size=Vector3.new(size*2,size*2,size*2)
  local entry={part=marker,connections={}};entries[model]=entry
  local function refresh() if entries[model]~=entry then return end;entry.base=findBase(model,marker);marker.Transparency=entry.base and transparency or 1 end
  marker.Parent=model
  table.insert(entry.connections,model.DescendantAdded:Connect(function(node) if node~=marker and node:IsA('BasePart') then refresh() end end))
  table.insert(entry.connections,model.DescendantRemoving:Connect(function(node) if node==entry.base then entry.base=nil;marker.Transparency=1;task.defer(refresh) end end))
  refresh()
 end
 local function setEnabled(value)
  if destroyed then return false,'Indicador já descarregado.' end
  value=value==true;if enabled==value then return true end;enabled=value
  if value then
   childAdded=workspace.ChildAdded:Connect(track);childRemoved=workspace.ChildRemoved:Connect(cleanup)
   for _,model in ipairs(workspace:GetChildren()) do track(model) end
   renderConn=RunService.RenderStepped:Connect(function()
    for model,entry in pairs(entries) do if model.Parent and entry.base and entry.base.Parent then entry.part.CFrame=entry.base.CFrame end end
   end)
  else
   if childAdded then childAdded:Disconnect();childAdded=nil end;if childRemoved then childRemoved:Disconnect();childRemoved=nil end;if renderConn then renderConn:Disconnect();renderConn=nil end
   local models={};for model in pairs(entries) do table.insert(models,model) end;for _,model in ipairs(models) do cleanup(model) end
  end
  return true
 end
 local function setStyle(radius,newColor,newTransparency)
  if destroyed then return false end
  if type(radius)=='number' then size=math.clamp(radius,.1,20) end
  if typeof(newColor)=='Color3' then color=newColor end
  if type(newTransparency)=='number' then transparency=math.clamp(newTransparency,0,1) end
  for _,entry in pairs(entries) do entry.part.Size=Vector3.new(size*2,size*2,size*2);entry.part.Color=color;entry.part.Transparency=entry.base and transparency or 1 end
  return true
 end
 local function remove() local models={};for model in pairs(entries) do table.insert(models,model) end;for _,model in ipairs(models) do cleanup(model) end end
 return {setEnabled=setEnabled,setStyle=setStyle,remove=remove,destroy=function() if destroyed then return end;setEnabled(false);destroyed=true end}
end

end)()
factories['ESPDePulo']=(function()
-- Destaque local de adversários enquanto pulam; não altera seus personagens.
return function()
 local Players=game:GetService('Players');local Run=game:GetService('RunService');local localPlayer=Players.LocalPlayer
 local enabled,destroyed=false,false;local conn;local highlights={};local elapsed=0
 local color=Color3.fromRGB(255,0,0);local outlineOnly=false
 local function clear(player) local h=highlights[player];if h then highlights[player]=nil;h:Destroy() end end
 local function clearAll() local keys={};for player in pairs(highlights) do keys[#keys+1]=player end;for _,player in ipairs(keys) do clear(player) end end
 local function step(dt)
  elapsed+=dt;if elapsed<.1 then return end;elapsed=0
  for player in pairs(highlights) do if not player.Parent then clear(player) end end
  for _,player in ipairs(Players:GetPlayers()) do
   if player~=localPlayer then
    local char=player.Character;local hum=char and char:FindFirstChildOfClass('Humanoid');local enemy=player.Team and localPlayer.Team and player.Team~=localPlayer.Team
    local st=hum and hum:GetState();local jumping=st==Enum.HumanoidStateType.Jumping or st==Enum.HumanoidStateType.Freefall
    if enemy and char and hum and hum.Health>0 and jumping then
     local h=highlights[player];if not h or h.Parent~=char then clear(player);h=Instance.new('Highlight');h.Name='DaishynJumpESP';h.Adornee=char;h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop;h.Parent=char;highlights[player]=h end
     h.FillColor=color;h.OutlineColor=color;h.FillTransparency=outlineOnly and 1 or .72;h.OutlineTransparency=0
    else clear(player) end
   end
  end
 end
 local function setEnabled(v)
  if destroyed then return false,'ESP descarregado.' end;v=v==true;if enabled==v then return true end;enabled=v
  if conn then conn:Disconnect();conn=nil end
  if v then conn=Run.Heartbeat:Connect(step) else clearAll() end;return true
 end
 return {setEnabled=setEnabled,setColor=function(c) if typeof(c)=='Color3' then color=c end end,setOutline=function(v) outlineOnly=v==true end,destroy=function() if destroyed then return end;setEnabled(false);destroyed=true end}
end

end)()
factories['Linhas']=(function()
-- Linhas locais de direção e movimento com atualização compartilhada.
return function()
 local Players=game:GetService('Players');local Run=game:GetService('RunService');local LP=Players.LocalPlayer
 local state={face=false,move=false,who='Inimigos',moveWho='Inimigos',dist=50,moveDist=50,width=.15,moveWidth=.1,color=Color3.fromRGB(255,0,0),moveColor=Color3.fromRGB(0,0,255)}
 local entries,conn,destroyed={},nil,false
 local function clear(p,key)
  local row=entries[p];if not row then return end
  if key then if row[key] then row[key]:Destroy();row[key]=nil end else for _,part in pairs(row) do part:Destroy() end;entries[p]=nil end
 end
 local function draw(p,key,origin,target,color,width)
  local camera=workspace.CurrentCamera;if not camera then return end
  local row=entries[p];if not row then row={};entries[p]=row end
  local part=row[key];if not part or not part.Parent then part=Instance.new('Part');part.Name='DaishynDirection';part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.CastShadow=false;part.Material=Enum.Material.Neon;part.Transparency=.25;part.Parent=camera;row[key]=part elseif part.Parent~=camera then part.Parent=camera end
  part.Size=Vector3.new(width,width,math.max((target-origin).Magnitude,.1));part.CFrame=CFrame.lookAt((origin+target)/2,target);part.Color=color
 end
 local function step()
  for p in pairs(entries) do if not p.Parent then clear(p) end end
  for _,p in ipairs(Players:GetPlayers()) do if p~=LP then
   local same=p.Team~=nil and p.Team==LP.Team
   local function eligible(option) return option=='Todos' or (option=='Time' and same) or (option=='Inimigos' and not same) end
   local show=state.face and eligible(state.who);local move=state.move and eligible(state.moveWho)
   local char=p.Character;local root=char and char:FindFirstChild('HumanoidRootPart');local hum=char and char:FindFirstChildOfClass('Humanoid')
   if (show or move) and root and hum and hum.Health>0 then
    local pos=root.Position;local look=root.CFrame.LookVector;local flat=Vector3.new(look.X,0,look.Z)
    if show and flat.Magnitude>.01 then draw(p,'face',pos,pos+flat.Unit*state.dist,state.color,state.width) else clear(p,'face') end
    local vel=root.AssemblyLinearVelocity;local motion=Vector3.new(vel.X,0,vel.Z)
    if move and motion.Magnitude>2 then draw(p,'move',pos,pos+motion.Unit*math.min(state.moveDist,motion.Magnitude*2.5+6),state.moveColor,state.moveWidth) else clear(p,'move') end
   else clear(p) end
  end end
 end
 local function sync()
  if (state.face or state.move) and not conn then conn=Run.RenderStepped:Connect(step)
  elseif not (state.face or state.move) then if conn then conn:Disconnect();conn=nil end;local keys={};for p in pairs(entries) do keys[#keys+1]=p end;for _,p in ipairs(keys) do clear(p) end end
 end
 return {set=function(key,value) if destroyed or state[key]==nil then return false end;state[key]=value;sync();return true end,destroy=function() if destroyed then return end;state.face=false;state.move=false;sync();destroyed=true end}
end

end)()
factories['Principal']=(function()
-- Sistemas exclusivos da aba Principal; fábrica, sem ativação automática.
return function(notify)
 local Players=game:GetService('Players');local Run=game:GetService('RunService');local UIS=game:GetService('UserInputService')
 local RS=game:GetService('ReplicatedStorage');local Lighting=game:GetService('Lighting');local LP=Players.LocalPlayer
 local alive=true;local connections={};local opts={charge=false,serve=false,feet=false,antilag=false,scene=true,chars=true,ball=true,court=true,fx=true,light=true,quality=true}
 local function say(message) if notify then notify(message) else warn('[Daishyn] '..message) end end
 local function connect(signal,fn) local c=signal:Connect(fn);connections[#connections+1]=c;return c end
 local function path(root,...) for _,n in ipairs({...}) do root=root and root:FindFirstChild(n) end;return root end
 local function service(...) return path(RS,'Packages','_Index','sleitnick_knit@1.7.0','knit','Services',...) end
 -- Max Charge e Max Serve compartilham uma única camada e preservam a cadeia existente.
 local hook={};local function unhook()
  if not hook.mt then return true end
  local ok,result=pcall(function()
   if hook.mt.__namecall~=hook.wrapper then return false end
   setreadonly(hook.mt,false);local wrote,err=pcall(function() hook.mt.__namecall=hook.previous end);local locked=pcall(setreadonly,hook.mt,true)
   if not locked then warn('[Daishyn] Falha ao proteger metatable') end;if not wrote then error(err) end;return true
  end)
  if ok and result then hook={};return true end
  say('Não foi possível remover o hook; reinicie o Roblox se houver problemas.');return false
 end
 local function hookOn()
  local interact=service('BallService','RF','Interact');local serve=service('GameService','RF','Serve')
  if interact and not interact:IsA('RemoteFunction') then interact=nil end
  if serve and not serve:IsA('RemoteFunction') then serve=nil end
  if hook.mt then
   if interact then hook.interact=interact end
   if serve then hook.serve=serve end
   return true
  end
  if type(getrawmetatable)~='function' or type(setreadonly)~='function' or type(getnamecallmethod)~='function' or type(newcclosure)~='function' then return false,'Executor sem suporte ao hook.' end
  if not interact and not serve then return false,'Serviços de bola e saque indisponíveis.' end
  local ok,err=pcall(function()
   local mt=getrawmetatable(game);local previous=mt.__namecall
   local wrapper=newcclosure(function(self,...)
    if not alive or not ((opts.charge and hook.interact and self==hook.interact) or (opts.serve and hook.serve and self==hook.serve)) then return previous(self,...) end
    if getnamecallmethod()~='InvokeServer' then return previous(self,...) end
    local args=table.pack(...)
    if opts.charge and self==hook.interact then
     local input=args[1];if type(input)=='table' and input.Move=='Spike' then local copied,packet=pcall(table.clone,input);if copied and pcall(function() packet.SpecialCharge=1 end) then args[1]=packet;return previous(self,table.unpack(args,1,args.n)) end end
    elseif opts.serve and self==hook.serve and args.n>=2 then args[2]=5;return previous(self,table.unpack(args,1,args.n)) end
    return previous(self,...)
   end)
   setreadonly(mt,false);local wrote,reason=pcall(function() mt.__namecall=wrapper end);local locked=pcall(setreadonly,mt,true)
   if not locked then warn('[Daishyn] Falha ao proteger metatable') end;if not wrote then error(reason) end
   hook={mt=mt,previous=previous,wrapper=wrapper,interact=interact,serve=serve}
  end)
  if not ok then return false,tostring(err) end;return true
 end
 local function setCharge(key,value)
  if not value then opts[key]=false;if not opts.charge and not opts.serve then unhook() end;return true end
  local ok,err=hookOn();if not ok then return false,err end
  if (key=='charge' and not hook.interact) or (key=='serve' and not hook.serve) then if not opts.charge and not opts.serve then unhook() end;return false,'Serviço correspondente indisponível.' end
  opts[key]=true;return true
 end
 -- Pés de Chumbo: mesmo comportamento da source recente, sem modificar IsBusy.
 local feetConn,feetGeneration=nil,0;local feetKey=Enum.KeyCode.G;local capturing=false
 local function stopFeet() feetGeneration+=1;if feetConn then feetConn:Disconnect();feetConn=nil end end
 local function drop()
  if not alive or not opts.feet then return end
  local char=LP.Character;local root=char and char.PrimaryPart;local hum=char and char:FindFirstChildOfClass('Humanoid')
  if not root or not hum or hum.Health<=0 or hum.FloorMaterial~=Enum.Material.Air then return end
  stopFeet();local gen=feetGeneration;local start=os.clock();local meta={Acceleration=-10000,TerminalVelocity=-300,Duration=2}
  task.spawn(function()
   local ok,mod=pcall(function() return require(RS.Content.Ability.LeadFeet) end)
   if not alive or feetGeneration~=gen then return end
   if ok and type(mod)=='table' and type(mod.Metadata)=='table' then
    for _,key in ipairs({'Acceleration','TerminalVelocity','Duration'}) do local value=mod.Metadata[key];if type(value)=='number' and value==value and math.abs(value)<1e6 and (key~='Duration' or value>0) then meta[key]=value end end
   end
   pcall(function() require(RS.Content.Effect):Play('LeadFeetFX')({Player=LP}) end)
  end)
  feetConn=Run.Heartbeat:Connect(function(dt)
   if feetGeneration~=gen then return end
   if not alive or not opts.feet or LP.Character~=char or not root.Parent or not hum.Parent or hum.Health<=0 or hum.FloorMaterial~=Enum.Material.Air or os.clock()-start>=meta.Duration then stopFeet();return end
   local v=root.AssemblyLinearVelocity;root.AssemblyLinearVelocity=Vector3.new(v.X,math.max(v.Y+meta.Acceleration*math.min(dt,.1),meta.TerminalVelocity),v.Z)
  end)
 end
 connect(UIS.InputBegan,function(i,processed) if not capturing and not processed and not UIS:GetFocusedTextBox() and i.KeyCode==feetKey then drop() end end)
 connect(LP.CharacterAdded,stopFeet)
 -- Anti-lag: uma única camada mantém os valores que modifica e os restaura condicionalmente.
 local saved={};local childConn,workConn;local queue={};local cursor=1;local taskGeneration=0;local renderQuality,gameQuality
 local particles={ParticleEmitter=true,Trail=true,Beam=true,Smoke=true,Fire=true,Sparkles=true,PointLight=true,SpotLight=true,SurfaceLight=true}
 local function setProperty(obj,key,value)
  local ok,old=pcall(function() return obj[key] end);if not ok then return end
  local row=saved[obj];if not row then row={};saved[obj]=row end
  if not row[key] then row[key]={original=old} end
  local changed=pcall(function() obj[key]=value end);if changed then row[key].applied=value end
 end
 local function isScene(node)
  local root=workspace:FindFirstChild('Volleyball Lobby');local map=workspace:FindFirstChild('Map');local cursorNode=node
  while cursorNode and cursorNode~=root and cursorNode~=map do
   local name=cursorNode.Name:lower()
   if name=='effects' or name=='effect' or name=='vfx' or name:match('^client_ball_') or name=='net' or name:find('court',1,true) then return false end
   if cursorNode:IsA('Model') and Players:GetPlayerFromCharacter(cursorNode) then return false end
   cursorNode=cursorNode.Parent
  end
  return cursorNode~=nil
 end
 local function classify(node)
  if particles[node.ClassName] then return 'fx' end
  local current=node
  while current and current~=workspace do
   if current.Name:match('^CLIENT_BALL_%d+$') then return 'ball' end
   if current:IsA('Model') then local p=Players:GetPlayerFromCharacter(current);if p then if p==LP then return nil end;return 'chars' end end
   current=current.Parent
  end
  return 'court'
 end
 local function apply(node)
  if not node.Parent then return end
  if opts.scene and isScene(node) then
   if node:IsA('BasePart') then setProperty(node,'LocalTransparencyModifier',1)
   elseif node:IsA('Decal') or node:IsA('Texture') then setProperty(node,'Transparency',1) end
  end
  local cat=classify(node);if not cat or not opts[cat] then return end
  if particles[node.ClassName] then setProperty(node,'Enabled',false)
  elseif node:IsA('BasePart') then
   setProperty(node,'Material',Enum.Material.SmoothPlastic);setProperty(node,'Reflectance',0);setProperty(node,'CastShadow',false)
   if cat=='chars' and node.Parent and node.Parent:IsA('Accessory') then setProperty(node,'Transparency',1) end
   if node:IsA('MeshPart') then setProperty(node,'TextureID','');setProperty(node,'RenderFidelity',Enum.RenderFidelity.Performance) end
  elseif node:IsA('Decal') or node:IsA('Texture') then setProperty(node,'Transparency',1)
  elseif node:IsA('SpecialMesh') then setProperty(node,'TextureId','')
  elseif node:IsA('SurfaceAppearance') then for _,key in ipairs({'ColorMap','MetalnessMap','NormalMap','RoughnessMap'}) do setProperty(node,key,'') end
  elseif cat=='chars' and node:IsA('Shirt') then setProperty(node,'ShirtTemplate','')
  elseif cat=='chars' and node:IsA('Pants') then setProperty(node,'PantsTemplate','')
  elseif cat=='chars' and node:IsA('ShirtGraphic') then setProperty(node,'Graphic','') end
 end
 local function restore()
  taskGeneration+=1;if childConn then childConn:Disconnect();childConn=nil end;if workConn then workConn:Disconnect();workConn=nil end;queue={};cursor=1
  for obj,fields in pairs(saved) do for key,record in pairs(fields) do pcall(function() if obj[key]==record.applied then obj[key]=record.original end end) end end;saved={}
  if renderQuality~=nil then pcall(function() if settings().Rendering.QualityLevel==Enum.QualityLevel.Level01 then settings().Rendering.QualityLevel=renderQuality end end);renderQuality=nil end
  if gameQuality~=nil then pcall(function() local u=UserSettings():GetService('UserGameSettings');if u.SavedQualityLevel==Enum.SavedQualitySetting.QualityLevel1 then u.SavedQualityLevel=gameQuality end end);gameQuality=nil end
 end
 local function startAntiLag()
  local gen=taskGeneration
  if opts.light or opts.scene then setProperty(Lighting,'GlobalShadows',false) end
  if opts.light then
   setProperty(Lighting,'Technology',Enum.Technology.Compatibility);setProperty(Lighting,'FogEnd',1e9);setProperty(Lighting,'ShadowSoftness',0)
   for _,obj in ipairs(Lighting:GetChildren()) do if obj:IsA('PostEffect') then setProperty(obj,'Enabled',false) elseif obj:IsA('Atmosphere') then for _,key in ipairs({'Density','Haze','Glare'}) do setProperty(obj,key,0) end elseif obj:IsA('Sky') then setProperty(obj,'CelestialBodiesShown',false);setProperty(obj,'StarCount',0) end end
   local terrain=workspace:FindFirstChildOfClass('Terrain');if terrain then for _,item in ipairs({{'Decoration',false},{'WaterWaveSize',0},{'WaterWaveSpeed',0},{'WaterReflectance',0},{'WaterTransparency',1}}) do setProperty(terrain,item[1],item[2]) end end
  end
  if opts.quality then
   pcall(function() local r=settings().Rendering;renderQuality=r.QualityLevel;r.QualityLevel=Enum.QualityLevel.Level01 end)
   pcall(function() local u=UserSettings():GetService('UserGameSettings');gameQuality=u.SavedQualityLevel;u.SavedQualityLevel=Enum.SavedQualitySetting.QualityLevel1 end)
  end
  childConn=workspace.DescendantAdded:Connect(function(node) if alive and opts.antilag and taskGeneration==gen then queue[#queue+1]=node end end)
  queue=workspace:GetDescendants();cursor=1
  workConn=Run.Heartbeat:Connect(function() local count=0;while cursor<=#queue and count<120 do local node=queue[cursor];queue[cursor]=false;cursor+=1;count+=1;if node and node.Parent then apply(node) end end;if cursor>#queue then queue={};cursor=1 end end)
 end
 local function refreshAntiLag() restore();if alive and opts.antilag then startAntiLag() end end
 local ultraPending=false
 local function ultra(value)
  if ultraPending then return false,'Solicitação em andamento.' end
  local remote=service('SettingsService','RF','ChangeSetting');if not remote or not remote:IsA('RemoteFunction') then return false,'Configuração nativa indisponível.' end
  ultraPending=true;task.spawn(function() local ok,result=pcall(remote.InvokeServer,remote,'UltraFastMode',value);ultraPending=false;if alive then say((ok and result~=false) and 'Solicitação enviada; confirme no jogo.' or 'Solicitação falhou ou foi recusada.') end end)
  return true
 end
 local function set(key,value)
  if not alive then return false,'Sistema descarregado.' end
  if key=='charge' or key=='serve' then return setCharge(key,value==true) end
  if key=='feet' then opts.feet=value==true;if not opts.feet then stopFeet() end;return true end
  if key=='captureKey' then capturing=value==true;return true end
  if key=='feetKey' then if typeof(value)~='EnumItem' or value.EnumType~=Enum.KeyCode then return false,'Tecla inválida.' end;feetKey=value;return true end
  if opts[key]~=nil then opts[key]=value==true;if key=='antilag' or opts.antilag then refreshAntiLag() end;return true end
  return false,'Opção desconhecida.'
 end
 return {set=set,drop=drop,ultra=ultra,destroy=function() if not alive then return end;opts.charge=false;opts.serve=false;opts.feet=false;opts.antilag=false;alive=false;stopFeet();restore();unhook();for _,c in ipairs(connections) do c:Disconnect() end end}
end

end)()

local function runGui(...)
-- Interface da reconstrução; carregada por interface.lua.
local boot,factories=...
if type(boot)~='table' or type(boot.cancel)~='function' then error('Use a entrada da reconstrução para iniciar a interface.') end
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
if boot.cancelled then return end
for _,existing in ipairs(playerGui:GetChildren()) do
 if existing:IsA('ScreenGui') and (existing.Name=='DaishynZoomDemo' or existing.Name=='DaishynRebuildOriginalUI') then existing:Destroy() end
end

local theme = {bg=Color3.fromRGB(12,12,14), side=Color3.fromRGB(17,17,19), panel=Color3.fromRGB(22,22,24), field=Color3.fromRGB(32,32,35), selected=Color3.fromRGB(43,43,48), text=Color3.fromRGB(241,241,243), muted=Color3.fromRGB(160,160,169), accent=Color3.fromRGB(230,230,235)}
local semantic={discord=Color3.fromRGB(88,101,242),discordHover=Color3.fromRGB(111,123,250),error=Color3.fromRGB(239,83,80),warning=Color3.fromRGB(234,181,79),success=Color3.fromRGB(70,201,139),accent=Color3.fromRGB(232,232,237),muted=Color3.fromRGB(128,128,135)}
local connections, bindings, index, pages, navs = {}, {}, {}, {}, {}
local state = {cards=true, menuKey='RightControl', uiScaleValue=100, uiTransparency=0, descriptions=true, compact=false, animations=true, scale=100, color='Graphite', sessionOverlay=false, homeTheme=true, showFPS=true, showPing=true, showPlayers=true, showTime=true, notifyEnabled=true}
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
local function connect(signal, callback) if boot.cancelled then error('Inicialização cancelada') end;local c=signal:Connect(callback); table.insert(connections,c); return c end
local function create(class, props, parent)
 if boot.cancelled then error('Inicialização cancelada') end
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
local gui=create('ScreenGui',{Name='DaishynRebuildOriginalUI',Enabled=false,ResetOnSpawn=false,DisplayOrder=998,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},playerGui)
boot.gui=gui
boot.dispose=function() destroyed=true;for _,c in ipairs(connections) do pcall(function() c:Disconnect() end) end;table.clear(connections) end
connect(gui.Destroying,function() boot.cancel(true) end)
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
local hotkeys,bindCapture={},nil
local keyCapturedUntil=0
local mainModule
local hotkeyEligible={maxcharge=true,maxserve=true,hb_on=true,leadfeet=true,esp=true,lines_on=true,antilag=true}
local function toggle(parent,pageName,sectionName,name,key,heading,onChange)
 local row=frame(parent,'panel',{Size=UDim2.new(1,0,0,38)})
 label(row,name,14,'text',{Size=UDim2.new(1,if hotkeyEligible[key] then -118 else -72,1,0),TextTruncate=Enum.TextTruncate.AtEnd})
 local btn=button(row,'','field',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,0,.5,0),Size=UDim2.fromOffset(40,22)});round(btn,11)
 local knob=frame(btn,'text',{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(16,16)});round(knob,8)
 local function refresh() knob.Position=UDim2.fromOffset(if state[key] then 21 else 3,3); btn.BackgroundColor3=if state[key] then theme.accent else theme.field;knob.BackgroundColor3=if state[key] and theme.bg.R > .5 then Color3.fromRGB(255,255,255) else theme.text end
 table.insert(refreshControls, refresh)
 local function setValue(value)
  if onChange then local ok,accepted,reason=pcall(onChange,value);if not ok or accepted==false then warn('[Daishyn] '..tostring(reason or accepted));return end end
  state[key]=value;for _,update in ipairs(refreshControls) do update() end;if prefsKeys[key] then saveUIPrefs() end
 end
 connect(btn.Activated,function() setValue(not state[key]) end)
 if hotkeyEligible[key] then
  local bindButton=button(row,'+','field',{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-47,.5,0),Size=UDim2.fromOffset(44,24),TextSize=12});round(bindButton,5)
  local record={key=nil,button=bindButton,activate=function() setValue(not state[key]) end};hotkeys[#hotkeys+1]=record
  connect(bindButton.Activated,function() if bindCapture then bindCapture.button.Text=bindCapture.key and bindCapture.key.Name or '+' end;bindCapture=record;if mainModule then mainModule.set('captureKey',true) end;bindButton.Text='...' end)
 end
 refresh(); addIndex(pageName,sectionName,name,row,heading,parent)
end
connect(UIS.InputBegan,function(i,processed)
 if i.UserInputType~=Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
 if bindCapture then
  local record=bindCapture;bindCapture=nil;keyCapturedUntil=os.clock()+.3
  if i.KeyCode~=Enum.KeyCode.Escape and i.KeyCode~=Enum.KeyCode.Unknown and i.KeyCode.Name~=state.menuKey and i.KeyCode~=Enum.KeyCode.G then
   local conflict=false;for _,other in ipairs(hotkeys) do if other~=record and other.key==i.KeyCode then conflict=true;break end end
   if not conflict then record.key=i.KeyCode else warn('[Daishyn] Atalho já usado.') end
  end
  record.button.Text=record.key and record.key.Name or '+';task.defer(function() if mainModule and not bindCapture then mainModule.set('captureKey',false) end end);return
 end
 if processed then return end
 for _,record in ipairs(hotkeys) do if record.key==i.KeyCode then record.activate();break end end
end)
local home=page('Home'); local mainPage=page('Main')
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
local uiScale=create('UIScale',{Scale=state.uiScaleValue/100},root)
root.GroupTransparency=state.uiTransparency/100
shellAnimations=state.animations

-- Sistemas isolados e uma fonte de controle por opção da aba Principal.
local statusMessage
local function loadSystem(file)
 local ok,result=pcall(function()
  if boot.cancelled then error('Inicialização cancelada') end
  local factory=factories[file];if type(factory)~='function' then error('Fábrica inválida: '..file) end
  local module=factory(function(message) warn('[Daishyn] '..message);if statusMessage and statusMessage.Parent then statusMessage.Text=tostring(message) end end)
  if boot.cancelled then if type(module)=='table' and type(module.destroy)=='function' then pcall(module.destroy) end;error('Inicialização cancelada') end
  if type(module)~='table' or type(module.destroy)~='function' then error('Módulo sem limpeza: '..file) end
  table.insert(boot.modules,module)
  return module
 end)
 if boot.cancelled then error('Inicialização cancelada') end
 if not ok then warn('[Daishyn] Falha em '..file..': '..tostring(result));return nil end;return result
end
local ballIndicator=loadSystem('IndicadorDaBola')
local espModule=loadSystem('ESPDePulo')
local linesModule=loadSystem('Linhas')
mainModule=loadSystem('Principal')
local function report(message) if statusMessage and statusMessage.Parent then statusMessage.Text=tostring(message or '') end end
local function run(system,method,...)
 if not system or type(system[method])~='function' then report('Sistema indisponível. Confira a conexão e o console.');return false end
 local ok,accepted,reason=pcall(system[method],...)
 if not ok or accepted==false then report(tostring(reason or accepted));return false end
 return true
end
-- Controles internos preservam valores enquanto a janela está aberta.
local function numeric(parent,title,min,max,step,initial,callback)
 local row=frame(parent,'panel',{Size=UDim2.new(1,0,0,62)})
 local caption=label(row,title,13,'text',{Size=UDim2.new(1,-86,0,24)})
 local field=create('TextBox',{Text=tostring(initial),ClearTextOnFocus=false,Size=UDim2.fromOffset(64,25),Position=UDim2.new(1,-64,0,0),Font=Enum.Font.BuilderSans,TextSize=13,TextXAlignment=Enum.TextXAlignment.Center,BorderSizePixel=0},row);bind(field,'BackgroundColor3','field');bind(field,'TextColor3','text');round(field,5)
 local bar=button(row,'','field',{Position=UDim2.fromOffset(0,38),Size=UDim2.new(1,0,0,14)});round(bar,7)
 local fill=frame(bar,'accent',{Size=UDim2.fromScale((initial-min)/(max-min),1)});round(fill,7)
 local value=initial;local activeInput
 local function apply(n)
  if type(n)~='number' or n~=n then field.Text=tostring(value);return end
  n=math.clamp(math.floor((math.clamp(n,min,max)-min)/step+.5)*step+min,min,max);value=tonumber(string.format('%.3f',n));field.Text=tostring(value);fill.Size=UDim2.fromScale((value-min)/(max-min),1);callback(value)
 end
 local function update(i) apply(min+math.clamp((i.Position.X-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1)*(max-min)) end
 connect(bar.InputBegan,function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then activeInput=i;update(i) end end)
 connect(UIS.InputChanged,function(i) if activeInput and (i==activeInput or (activeInput.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement)) then update(i) end end)
 connect(UIS.InputEnded,function(i) if i==activeInput then activeInput=nil end end)
 connect(field.FocusLost,function() apply(tonumber(field.Text)) end)
 local box=parent.Parent;local heading=box and box:FindFirstChildWhichIsA('TextButton');if box then addIndex('Main',box.Name,title,row,heading,parent) end
end
local openList,openTrigger,openSearch
local function dropDown(parent,title,choices,initial,callback)
 local wrapper=frame(parent,'panel',{Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y})
 create('UIListLayout',{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},wrapper)
 label(wrapper,title,13,'text',{Size=UDim2.new(1,0,0,22),LayoutOrder=1})
 local selected=button(wrapper,initial..'  ▾','field',{Size=UDim2.new(1,0,0,32),LayoutOrder=2});round(selected,6)
 local list=frame(wrapper,'panel',{Visible=false,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=3})
 create('UIListLayout',{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder},list)
 local search=create('TextBox',{Text='',PlaceholderText='Pesquisar...',ClearTextOnFocus=false,Size=UDim2.new(1,0,0,30),LayoutOrder=1,Font=Enum.Font.BuilderSans,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,BorderSizePixel=0},list);bind(search,'BackgroundColor3','field');bind(search,'TextColor3','text');padding(search,8,0,8,0);round(search,6)
 local buttons={}
 for i,value in ipairs(choices) do local choice=button(list,value,'field',{Size=UDim2.new(1,0,0,30),LayoutOrder=i+1});round(choice,6);buttons[#buttons+1]=choice;connect(choice.Activated,function() selected.Text=value..'  ▾';list.Visible=false;search:ReleaseFocus();openList=nil;openTrigger=nil;openSearch=nil;callback(value) end) end
 connect(search:GetPropertyChangedSignal('Text'),function() for _,choice in ipairs(buttons) do choice.Visible=string.find(string.lower(choice.Text),string.lower(search.Text),1,true)~=nil end end)
 connect(selected.Activated,function() if openList and openList~=list then openList.Visible=false;if openSearch then openSearch:ReleaseFocus() end end;list.Visible=not list.Visible;openList=list.Visible and list or nil;openTrigger=list.Visible and selected or nil;openSearch=list.Visible and search or nil end)
 local box=parent.Parent;local heading=box and box:FindFirstChildWhichIsA('TextButton');if box then addIndex('Main',box.Name,title,wrapper,heading,parent) end
 return selected
end
beforeAction=function() if openList then openList.Visible=false;openList=nil;openTrigger=nil;if openSearch then openSearch:ReleaseFocus();openSearch=nil end end end
connect(root:GetPropertyChangedSignal('Visible'),function() if not root.Visible then beforeAction() end end)
connect(UIS.InputBegan,function(i)
 if i.KeyCode==Enum.KeyCode.Escape then beforeAction();return end
 if openList and (i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch) then
  local function inside(obj) local p,z=obj.AbsolutePosition,obj.AbsoluteSize;return i.Position.X>=p.X and i.Position.X<=p.X+z.X and i.Position.Y>=p.Y and i.Position.Y<=p.Y+z.Y end
  if not inside(openList) and (not openTrigger or not inside(openTrigger)) then beforeAction() end
 end
end)
local palette={['Invisível']={Color3.new(1,1,1),1},['Branco']={Color3.new(1,1,1),.3},['Verde']={Color3.fromRGB(0,255,0),.3},['Azul']={Color3.fromRGB(0,0,255),.3},['Vermelho']={Color3.fromRGB(255,0,0),.3},['Amarelo']={Color3.fromRGB(255,255,0),.3},['Roxo']={Color3.fromRGB(150,90,255),.3},['Laranja']={Color3.fromRGB(255,165,0),.3},['Rosa']={Color3.fromRGB(255,105,180),.3}}
local colorNames={'Branco','Verde','Azul','Vermelho','Amarelo','Roxo','Laranja','Rosa'}
local special,specialHeading=section(mainPage,'Especiais e Saque')
statusMessage=label(special,'Max Charge e Saque Máximo usam hook global; compatibilidade não confirmada.',12,'muted',{Size=UDim2.new(1,0,0,38),TextWrapped=true})
state.maxcharge=false;state.maxserve=false
toggle(special,'Main','Especiais e Saque','Carga Máxima do Especial','maxcharge',specialHeading,function(v) return run(mainModule,'set','charge',v) end)
toggle(special,'Main','Especiais e Saque','Saque Máximo','maxserve',specialHeading,function(v) return run(mainModule,'set','serve',v) end)
local ball,ballHeading=section(mainPage,'Hitbox')
state.hb_on=false
toggle(ball,'Main','Hitbox','Hitbox da Bola','hb_on',ballHeading,function(v) return run(ballIndicator,'setEnabled',v) end)
numeric(ball,'Tamanho do Hitbox',0,20,.1,5,function(v) if ballIndicator then ballIndicator.setStyle(v,nil,nil) end end)
dropDown(ball,'Cor do Hitbox',{'Invisível','Branco','Verde','Azul','Vermelho','Amarelo','Roxo','Laranja','Rosa'},'Laranja',function(v) if ballIndicator then local c=palette[v];ballIndicator.setStyle(nil,c[1],c[2]) end end)
local removeBall=button(ball,'Remover Hitboxes','field',{Size=UDim2.new(1,0,0,34)});round(removeBall,6);connect(removeBall.Activated,function() if ballIndicator then ballIndicator.remove() end end);addIndex('Main','Hitbox','Remover Hitboxes',removeBall,ballHeading,ball)
local move,moveHeading=section(mainPage,'Movimento')
state.leadfeet=false;state.esp=false;state.esp_outline=false
local floating=button(gui,'LF','field',{Position=UDim2.new(0,12,.6,0),Size=UDim2.fromOffset(44,44),Visible=false});round(floating,22)
connect(floating.Activated,function() if mainModule then mainModule.drop() end end)
toggle(move,'Main','Movimento','Pés de Chumbo','leadfeet',moveHeading,function(v) local ok=run(mainModule,'set','feet',v);if ok then floating.Visible=v end;return ok end)
local captureFeet=false
local feetKey=Enum.KeyCode.G
local keyButton=button(move,'Tecla dos Pés de Chumbo: G','field',{Size=UDim2.new(1,0,0,34)});round(keyButton,6)
connect(keyButton.Activated,function() captureFeet=true;if mainModule then mainModule.set('captureKey',true) end;keyButton.Text='Pressione uma tecla; Esc cancela' end);addIndex('Main','Movimento','Tecla dos Pés de Chumbo',keyButton,moveHeading,move)
connect(UIS.InputBegan,function(i,processed)
 if not captureFeet or i.UserInputType~=Enum.UserInputType.Keyboard or UIS:GetFocusedTextBox() then return end
 captureFeet=false;keyCapturedUntil=os.clock()+.3;task.defer(function() if mainModule then mainModule.set('captureKey',false) end end)
 local duplicate=false;for _,record in ipairs(hotkeys) do if record.key==i.KeyCode then duplicate=true;break end end
 if i.KeyCode~=Enum.KeyCode.Escape and i.KeyCode~=Enum.KeyCode.Unknown and i.KeyCode.Name~=state.menuKey and not duplicate then feetKey=i.KeyCode;if mainModule then mainModule.set('feetKey',feetKey) end elseif duplicate then warn('[Daishyn] Tecla já usada por um atalho.') end
 keyButton.Text='Tecla dos Pés de Chumbo: '..feetKey.Name
end)
toggle(move,'Main','Movimento','ESP de Pulo','esp',moveHeading,function(v) return run(espModule,'setEnabled',v) end)
dropDown(move,'Cor do ESP',colorNames,'Vermelho',function(v) if espModule then espModule.setColor(palette[v][1]) end end)
toggle(move,'Main','Movimento','Só contorno','esp_outline',moveHeading,function(v) if not espModule then return false end;espModule.setOutline(v);return true end)
local lines,linesHeading=section(mainPage,'Linhas nos inimigos')
state.lines_on=false;state.lines_move=false
local function setLines(key,value) return run(linesModule,'set',key,value) end
toggle(lines,'Main','Linhas nos inimigos','Linhas nos Inimigos','lines_on',linesHeading,function(v) return setLines('face',v) end)
dropDown(lines,'Mostrar',{'Inimigos','Time','Todos'},'Inimigos',function(v) setLines('who',v) end)
dropDown(lines,'Cor da linha',colorNames,'Vermelho',function(v) setLines('color',palette[v][1]) end)
numeric(lines,'Espessura da linha',.05,1,.05,.15,function(v) setLines('width',v) end)
numeric(lines,'Distância da linha',10,200,5,50,function(v) setLines('dist',v) end)
toggle(lines,'Main','Linhas nos inimigos','Linha de movimento','lines_move',linesHeading,function(v) return setLines('move',v) end)
dropDown(lines,'Movimento: jogadores',{'Inimigos','Time','Todos'},'Inimigos',function(v) setLines('moveWho',v) end)
dropDown(lines,'Movimento: cor',colorNames,'Azul',function(v) setLines('moveColor',palette[v][1]) end)
numeric(lines,'Movimento: espessura',.05,1,.05,.1,function(v) setLines('moveWidth',v) end)
numeric(lines,'Movimento: distância máxima',10,200,5,50,function(v) setLines('moveDist',v) end)
local performance,performanceHeading=section(mainPage,'Otimização e desempenho')
state.antilag=false
toggle(performance,'Main','Otimização e desempenho','Anti-Lag','antilag',performanceHeading,function(v) return run(mainModule,'set','antilag',v) end)
for _,item in ipairs({{'Cenário','scene'},{'Personagens','chars'},{'Bola','ball'},{'Quadra','court'},{'Efeitos','fx'},{'Iluminação e sombras','light'},{'Qualidade gráfica','quality'}}) do
 local title,key=item[1],item[2];local id='al_'..key;state[id]=true
 toggle(performance,'Main','Otimização e desempenho',title,id,performanceHeading,function(v) return run(mainModule,'set',key,v) end)
end
local ultraStatus=label(performance,'Ultra Fast Mode: estado nativo não confirmado.',12,'muted',{Size=UDim2.new(1,0,0,34),TextWrapped=true})
for _,entry in ipairs({{'Ativar Ultra Fast Mode',true},{'Desativar Ultra Fast Mode',false}}) do
 local action=button(performance,entry[1],'field',{Size=UDim2.new(1,0,0,34)});round(action,6)
 connect(action.Activated,function() if run(mainModule,'ultra',entry[2]) then ultraStatus.Text='Solicitação enviada; confirme no jogo.' else ultraStatus.Text='Indisponível ou solicitação em andamento.' end end);addIndex('Main','Otimização e desempenho',entry[1],action,performanceHeading,performance)
end


-- A tecla de abertura permanece a preferência existente; captura será integrada posteriormente.
local captureKey=false
local columns={}
for _,p in ipairs({mainPage}) do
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

local ok,shell=pcall(buildV2Shell)
if boot.cancelled then return end
if not ok then boot.cancel();warn('[Daishyn Reconstrução] Falha ao abrir interface: '..tostring(shell));return end
shell.gate.Visible=false
local UIS=game:GetService('UserInputService')
shell.setCloseHandler(function() boot.cancel() end)
shell.setVisibilityHandler(function(visible) shell.root.Visible=visible;shell.restore.Visible=not visible end)
local keyConnection=UIS.InputBegan:Connect(function(input,processed)
 if boot.cancelled or processed or UIS:GetFocusedTextBox() then return end
 if shell.canToggle() and input.KeyCode.Name==shell.getMenuKey() then shell.root.Visible=not shell.root.Visible;shell.restore.Visible=not shell.root.Visible end
end)
local priorDispose=boot.dispose
boot.dispose=function() keyConnection:Disconnect();if priorDispose then priorDispose() end end
if not boot.cancelled then shell.gui.Enabled=true end

end
local ran,problem=pcall(runGui,boot,factories)
if not ran then boot.cancel();warn('[Daishyn] Falha ao iniciar a interface: '..tostring(problem)) end
