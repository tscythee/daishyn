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
  local marker=Instance.new('Part');marker.Name='DaishynBallIndicator';marker.Shape=Enum.PartType.Ball;marker.Anchored=true;marker.CanCollide=false;marker.CanTouch=false;marker.CanQuery=false;marker.CastShadow=false;marker.Material=Enum.Material.ForceField;marker.Color=color;marker.Transparency=transparency;marker.Size=Vector3.new(size*2,size*2,size*2)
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
