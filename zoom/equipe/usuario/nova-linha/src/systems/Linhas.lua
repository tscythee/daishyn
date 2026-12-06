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
