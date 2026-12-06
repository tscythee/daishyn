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
