-- Laboratório das três funções. Não compartilha estados nem salva configs do Zoom.
return function(ctx)
 local Players=game:GetService('Players')
 local UIS=game:GetService('UserInputService')
 local Run=game:GetService('RunService')
 local RS=game:GetService('ReplicatedStorage')
 local player=Players.LocalPlayer
 local alive=true
 local state={feet=false,shift=false,charge=false}
 local connections={}
 local function connect(signal,fn) local c=signal:Connect(fn);table.insert(connections,c);return c end
 -- Pés de Chumbo baseado na V8: metadados, IsBusy, efeito e Jump.stop.
 local feetConn, generation=nil,0
 local busyController
 local function stopFeet()
  generation+=1
  if feetConn then feetConn:Disconnect();feetConn=nil end
  if busyController then local controller=busyController;busyController=nil;pcall(function() controller.IsBusy:set(false) end) end
 end
 local function activateFeet()
  if not alive or not state.feet then return end
  local char=player.Character;local root=char and char.PrimaryPart;local hum=char and char:FindFirstChildOfClass('Humanoid')
  if not root or not hum or hum.Health<=0 then return end
  stopFeet();local current=generation
  local meta={Acceleration=-10000,TerminalVelocity=-300,Duration=2}
  local ok,err=pcall(function()
   local mod=require(RS.Content.Ability.LeadFeet)
   if type(mod)=='table' and type(mod.Metadata)=='table' then meta=mod.Metadata end
   local gc=require(RS.Packages.Knit).GetController('GameController')
   if not alive or not state.feet or generation~=current or player.Character~=char then return end
   if gc then gc.IsBusy:set(false) end
   require(RS.Content.Effect):Play('LeadFeetFX')({Player=player})
   require(game:GetService('ReplicatedFirst').Controllers.GameController.Actions.Move.Jump).stop()
   if gc then gc.IsBusy:set(true);busyController=gc end
  end)
  if not ok then warn('[Daishyn Teste] Lead Feet V8: '..tostring(err)) end
  if generation~=current then return end
  if not alive or not state.feet or player.Character~=char then stopFeet();return end
  local untilT=os.clock()+(tonumber(meta.Duration) or 2)
  feetConn=Run.Heartbeat:Connect(function(dt)
   if not alive or not state.feet or current~=generation or player.Character~=char or not root.Parent or not hum.Parent or hum.Health<=0 or hum.FloorMaterial~=Enum.Material.Air or os.clock()>=untilT then stopFeet();return end
   local velocity=root.AssemblyLinearVelocity
   root.AssemblyLinearVelocity=Vector3.new(velocity.X,math.max(velocity.Y+(tonumber(meta.Acceleration) or -10000)*dt,tonumber(meta.TerminalVelocity) or -300),velocity.Z)
  end)
 end
 connect(UIS.InputBegan,function(input,processed) if not processed and not UIS:GetFocusedTextBox() and input.KeyCode==Enum.KeyCode.G then activateFeet() end end)
 connect(player.CharacterAdded,stopFeet)
 local shiftConn,stateConn,shiftHum,previousRotation,shiftGeneration=nil,nil,nil,nil,0
 local function restoreRotation()
  shiftGeneration+=1
  if shiftHum and shiftHum.Parent and previousRotation~=nil then pcall(function() if shiftHum.AutoRotate==false then shiftHum.AutoRotate=previousRotation end end) end
  shiftHum=nil;previousRotation=nil
 end
 local bindGeneration=0
 local function bindCharacter(char)
  bindGeneration+=1;local binding=bindGeneration
  if shiftConn then shiftConn:Disconnect();shiftConn=nil end
  if stateConn then stateConn:Disconnect();stateConn=nil end
  restoreRotation()
  local hum=char:WaitForChild('Humanoid',10);local root=char:WaitForChild('HumanoidRootPart',10)
  if not alive or binding~=bindGeneration or player.Character~=char or not hum or not root then return end
  stateConn=hum.StateChanged:Connect(function(_,nextState)
   if nextState==Enum.HumanoidStateType.Landed or nextState==Enum.HumanoidStateType.Running or nextState==Enum.HumanoidStateType.Dead or nextState==Enum.HumanoidStateType.Swimming or nextState==Enum.HumanoidStateType.Climbing then restoreRotation() end
  end)
  shiftConn=hum:GetPropertyChangedSignal('Jump'):Connect(function()
   if not alive or not state.shift or not hum.Jump then return end
   local current=shiftGeneration
   task.delay(.03,function()
    if not alive or not state.shift or current~=shiftGeneration or player.Character~=char or not hum.Parent or not root.Parent then return end
    local status=hum:GetState()
    if status~=Enum.HumanoidStateType.Jumping and status~=Enum.HumanoidStateType.Freefall and hum.FloorMaterial~=Enum.Material.Air then return end
    local cam=workspace.CurrentCamera;if not cam then return end
    local facing=Vector3.new(cam.CFrame.LookVector.X,0,cam.CFrame.LookVector.Z)
    if facing.Magnitude>0 then
     if shiftHum~=hum then restoreRotation();shiftHum=hum;previousRotation=hum.AutoRotate end
     root.CFrame=CFrame.lookAt(root.Position,root.Position+facing.Unit);hum.AutoRotate=false
    end
   end)
  end)
 end
 connect(player.CharacterAdded,function(char) task.spawn(bindCharacter,char) end)
 if player.Character then task.spawn(bindCharacter,player.Character) end
 local hook={}
 local function removeHook()
  if not hook.mt then return true end
  local mt=hook.mt
  local ok,result=pcall(function()
   if mt.__namecall~=hook.wrapper then return false end
   setreadonly(mt,false);local wrote,err=pcall(function() mt.__namecall=hook.previous end);local locked=pcall(setreadonly,mt,true)
   if not locked then warn('[Daishyn Teste] Falha ao proteger metatable.') end
   if not wrote then error(err) end;return true
  end)
  if not ok or not result then warn('[Daishyn Teste] Hook não removido; reinicie o Roblox.');return false end
  hook={};return true
 end
 local function installHook()
  if hook.mt then return true end
  if type(getrawmetatable)~='function' or type(setreadonly)~='function' or type(getnamecallmethod)~='function' or type(newcclosure)~='function' then return false,'Executor sem suporte ao hook.' end
  local function path(obj,...)
   for _,name in ipairs({...}) do obj=obj and obj:FindFirstChild(name) end;return obj
  end
  local remote=path(RS,'Packages','_Index','sleitnick_knit@1.7.0','knit','Services','BallService','RF','Interact')
  if not remote then return false,'Interact não encontrado nesta sessão.' end
  local ok,err=pcall(function()
   local mt=getrawmetatable(game);local previous=mt.__namecall
   local wrapper=newcclosure(function(self,...)
    if not alive or not state.charge or self~=remote then return previous(self,...) end
    if getnamecallmethod()=='InvokeServer' then
     local input=...
     if type(input)=='table' and input.Move=='Spike' then
      input.Charge=1;input.SpecialCharge=1;input.HoldDuration=1
      if type(input.CustomClient)=='table' then input.CustomClient.HoldDuration=1 else input.CustomClient={HoldDuration=1} end
     end
    end
    return previous(self,...)
   end)
   setreadonly(mt,false);local wrote,writeErr=pcall(function() mt.__namecall=wrapper end);local locked=pcall(setreadonly,mt,true)
   if not locked then warn('[Daishyn Teste] Falha ao proteger metatable.') end
   if not wrote then error(writeErr) end
   hook={mt=mt,previous=previous,wrapper=wrapper}
  end)
  if not ok then return false,tostring(err) end
  return true
 end
 return {
  set=function(key,value)
   if not alive or state[key]==nil then return false,'Função indisponível.' end
   if key=='charge' and value then local ok,err=installHook();if not ok then return false,err end end
   state[key]=value
   if key=='feet' and not value then stopFeet() end
   if key=='shift' and not value then restoreRotation() end
   if key=='charge' and not value then removeHook() end
   return true
  end,
  destroy=function()
   if not alive then return end;alive=false;state.charge=false;state.feet=false;state.shift=false;bindGeneration+=1
   stopFeet();restoreRotation();if shiftConn then shiftConn:Disconnect() end;if stateConn then stateConn:Disconnect() end
   for _,c in ipairs(connections) do c:Disconnect() end;removeHook()
  end,
 }
end
