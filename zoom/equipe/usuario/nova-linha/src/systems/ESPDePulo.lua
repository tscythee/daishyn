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
