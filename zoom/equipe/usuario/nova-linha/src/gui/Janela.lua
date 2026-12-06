-- Interface independente da nova linha. Nenhum sistema é iniciado por este módulo.
return function(parent,onClose)
 local instances={}
 local TweenService=game:GetService('TweenService')
 local function make(class,props,parentObject)
  local object=Instance.new(class)
  for key,value in pairs(props or {}) do object[key]=value end
  object.Parent=parentObject
  return object
 end
 local function corner(parentObject,radius) make('UICorner',{CornerRadius=UDim.new(0,radius)},parentObject) end
 local function border(parentObject) make('UIStroke',{Color=Color3.fromRGB(72,72,72),Thickness=1},parentObject) end
 local gui=make('ScreenGui',{Name='DaishynNovaLinha',ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Enabled=false},parent)
 local window=make('Frame',{Name='Janela',BackgroundColor3=Color3.fromRGB(20,20,20),BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(0.92,0,0.82,0),ClipsDescendants=true},gui)
 corner(window,10);border(window)
 local constraint=make('UISizeConstraint',{MinSize=Vector2.new(300,220),MaxSize=Vector2.new(720,460)},window)
 local sidebar=make('ScrollingFrame',{Name='Navegacao',Size=UDim2.new(0,158,1,0),BackgroundColor3=Color3.fromRGB(15,15,15),BorderSizePixel=0,ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},window)
 make('UIPadding',{PaddingTop=UDim.new(0,14),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10),PaddingBottom=UDim.new(0,12)},sidebar)
 make('UIListLayout',{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},sidebar)
 make('TextLabel',{Text='DZ   DAISHYN ZOOM',Font=Enum.Font.GothamBold,TextSize=14,TextColor3=Color3.fromRGB(240,240,240),TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,Size=UDim2.new(1,0,0,32),LayoutOrder=0},sidebar)
 local heading=make('TextLabel',{Text='',Font=Enum.Font.GothamBold,TextSize=18,TextColor3=Color3.fromRGB(240,240,240),TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,Position=UDim2.fromOffset(178,15),Size=UDim2.new(1,-420,0,28),TextTruncate=Enum.TextTruncate.AtEnd},window)
 local close=make('TextButton',{Text='X',Font=Enum.Font.Gotham,TextSize=16,TextColor3=Color3.fromRGB(220,220,220),BackgroundTransparency=1,Position=UDim2.new(1,-40,0,12),Size=UDim2.fromOffset(28,28)},window)
 local search=make('TextBox',{PlaceholderText='Pesquisar',Text='',ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=12,TextColor3=Color3.fromRGB(230,230,230),BackgroundColor3=Color3.fromRGB(38,38,38),Position=UDim2.new(1,-224,0,12),Size=UDim2.fromOffset(140,28),TextXAlignment=Enum.TextXAlignment.Left},window);corner(search,5);border(search)
 make('UIPadding',{PaddingLeft=UDim.new(0,26),PaddingRight=UDim.new(0,5)},search)
 make('ImageLabel',{BackgroundTransparency=1,Position=UDim2.fromOffset(7,6),Size=UDim2.fromOffset(15,15),Image='rbxassetid://121018724060431',ImageColor3=Color3.fromRGB(155,155,155)},search)
 local minimize=make('TextButton',{Text='-',Font=Enum.Font.Gotham,TextSize=20,TextColor3=Color3.fromRGB(220,220,220),BackgroundTransparency=1,Position=UDim2.new(1,-76,0,12),Size=UDim2.fromOffset(28,28)},window)
 local pages={};local active;local api={}
 local indexed={}
 local function filter()
  local query=string.lower(search.Text)
  local matches={}
  for _,entry in ipairs(indexed) do
   local groupMatch=query=='' or string.find(string.lower(entry.page..' '..entry.title),query,1,true)~=nil
   local any=groupMatch
   for _,item in ipairs(entry.controls) do local match=groupMatch or string.find(string.lower(item.name),query,1,true)~=nil;item.object.Visible=match;any=any or match end
   entry.card.Visible=any;if any then matches[entry.page]=true end
  end
  for name,page in pairs(pages) do page.button.Visible=query=='' or matches[name]==true end
  if query~='' and not matches[active] then for _,entry in ipairs(indexed) do if matches[entry.page] then api:select(entry.page);break end end end
 end
 instances[#instances+1]=search:GetPropertyChangedSignal('Text'):Connect(filter)
 local hidden=false
 instances[#instances+1]=minimize.Activated:Connect(function()
  hidden=not hidden;sidebar.Visible=not hidden;search.Visible=not hidden;heading.Visible=not hidden
  for name,page in pairs(pages) do page.frame.Visible=not hidden and name==active end
  constraint.MinSize=hidden and Vector2.new(300,48) or Vector2.new(300,220)
  window.Size=hidden and UDim2.fromOffset(300,48) or UDim2.new(.92,0,.82,0)
 end)
 function api:select(name)
  if not pages[name] then return end
  active=name;heading.Text=name
  for key,page in pairs(pages) do page.frame.Visible=(key==name);page.button.BackgroundTransparency=(key==name and 0 or 1) end
 end
 function api:page(name)
  assert(not pages[name],'Página duplicada')
  local button=make('TextButton',{Text=name,Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=Color3.fromRGB(230,230,230),BackgroundColor3=Color3.fromRGB(47,47,47),BackgroundTransparency=1,AutoButtonColor=false,Size=UDim2.new(1,0,0,34),LayoutOrder=#instances+1},sidebar);corner(button,6)
  local iconIds={['Início']='98755624629571',['Principal']='85538382643347'}
  if iconIds[name] then
   button.Text='       '..name;button.TextXAlignment=Enum.TextXAlignment.Left
   make('ImageLabel',{BackgroundTransparency=1,Position=UDim2.fromOffset(10,9),Size=UDim2.fromOffset(16,16),Image='rbxassetid://'..iconIds[name],ImageColor3=Color3.fromRGB(220,220,220)},button)
  end
  local frame=make('ScrollingFrame',{Name=name,Visible=false,BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(174,60),Size=UDim2.new(1,-190,1,-72),ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},window)
  local columns={};local layouts={};local cards={}
  for n=1,2 do
   columns[n]=make('Frame',{Name='Coluna'..n,BackgroundTransparency=1,Size=UDim2.new(.5,-6,0,0),Position=UDim2.new(n==1 and 0 or .5,n==1 and 0 or 6,0,0),AutomaticSize=Enum.AutomaticSize.Y},frame)
   layouts[n]=make('UIListLayout',{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder},columns[n])
  end
  local function resizeCanvas()
   frame.CanvasSize=UDim2.fromOffset(0,math.max(layouts[1].AbsoluteContentSize.Y,layouts[2].AbsoluteContentSize.Y)+12)
  end
  local function reflow()
   local wide=frame.AbsoluteSize.X>=480
   columns[1].Size=wide and UDim2.new(.5,-6,0,0) or UDim2.new(1,-8,0,0)
   columns[2].Visible=wide
   for i,card in ipairs(cards) do local col=wide and ((i-1)%2+1) or 1;if card.Parent~=columns[col] then card.Parent=columns[col] end end
   resizeCanvas()
  end
  frame.AutomaticCanvasSize=Enum.AutomaticSize.None
  instances[#instances+1]=frame:GetPropertyChangedSignal('AbsoluteSize'):Connect(reflow)
  for _,layout in ipairs(layouts) do instances[#instances+1]=layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(resizeCanvas) end
  pages[name]={frame=frame,button=button};instances[#instances+1]=button.Activated:Connect(function() api:select(name) end)
  local page={}
  function page:section(title)
   local card=make('Frame',{BackgroundColor3=Color3.fromRGB(29,29,29),BorderSizePixel=0,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y},columns[1]);corner(card,7);border(card)
   cards[#cards+1]=card;card.LayoutOrder=#cards;reflow()
   make('UIPadding',{PaddingTop=UDim.new(0,12),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)},card)
   make('UIListLayout',{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},card)
   make('TextLabel',{Text=title,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=Color3.fromRGB(240,240,240),TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,Size=UDim2.new(1,0,0,25),LayoutOrder=0},card)
   local section={}
   local function styleRow(row)
    row.BackgroundTransparency=1;row.BorderSizePixel=0
   end
   local entry={page=name,title=title,card=card,controls={}};indexed[#indexed+1]=entry
   local function index(object,label) entry.controls[#entry.controls+1]={object=object,name=label};filter();return object end
   function section:label(text)
    return index(make('TextLabel',{Text=text,Font=Enum.Font.Gotham,TextSize=13,TextColor3=Color3.fromRGB(195,195,195),TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y},card),text)
   end
   function section:button(label,callback)
    local control=make('TextButton',{Text=label,Font=Enum.Font.Gotham,TextSize=13,TextColor3=Color3.fromRGB(230,230,230),BackgroundColor3=Color3.fromRGB(43,43,43),AutoButtonColor=true,Size=UDim2.new(1,0,0,34)},card);styleRow(control)
    instances[#instances+1]=control.Activated:Connect(callback)
    return index(control,label)
   end
   function section:toggle(label,initial,callback)
    local value=initial==true
    local control=make('TextButton',{Text='',BackgroundTransparency=1,AutoButtonColor=false,Size=UDim2.new(1,0,0,38)},card);styleRow(control)
    make('TextLabel',{Text=label,BackgroundTransparency=1,Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,-54,1,0),Font=Enum.Font.Gotham,TextSize=13,TextColor3=Color3.fromRGB(230,230,230),TextXAlignment=Enum.TextXAlignment.Left},control)
    local track=make('Frame',{BackgroundColor3=Color3.fromRGB(57,57,57),AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,0,.5,0),Size=UDim2.fromOffset(38,20)},control);corner(track,10);border(track)
    local knob=make('Frame',{BackgroundColor3=Color3.fromRGB(235,235,235),Size=UDim2.fromOffset(14,14)},track);corner(knob,7)
    local function update() knob.Position=value and UDim2.new(1,-17,.5,-7) or UDim2.new(0,3,.5,-7);track.BackgroundColor3=value and Color3.fromRGB(120,120,120) or Color3.fromRGB(57,57,57) end
    update()
    instances[#instances+1]=control.Activated:Connect(function() local nextValue=not value;local ok,result=pcall(callback,nextValue);if ok and result~=false then value=nextValue;update() end end)
    return index(control,label)
   end
   function section:input(label,initial,callback)
    local box=make('TextBox',{PlaceholderText=label,Text=tostring(initial or ''),ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=13,TextColor3=Color3.fromRGB(230,230,230),BackgroundColor3=Color3.fromRGB(43,43,43),Size=UDim2.new(1,0,0,34)},card);corner(box,5);border(box);make('UIPadding',{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)},box)
    instances[#instances+1]=box.FocusLost:Connect(function(enter) callback(box.Text,enter) end)
    return index(box,label)
   end
   function section:choice(label,options,initial,callback)
    assert(#options>0,'A lista de opções não pode estar vazia')
    local index=table.find(options,initial) or 1
    local control
    control=section:button(label,function()
     local nextIndex=index%#options+1
     local ok,result=pcall(callback,options[nextIndex])
     if ok and result~=false then index=nextIndex;control.Text=label..': '..tostring(options[index]) end
    end)
    control.Text=label..': '..tostring(options[index])
    return control
   end
   return section
  end
  filter()
  if not active then self:select(name) end
  return page
 end
 local inputService=game:GetService('UserInputService')
 local drag=make('Frame',{Name='Arrastar',BackgroundTransparency=1,Active=true,Position=UDim2.fromOffset(158,0),Size=UDim2.new(1,-380,0,48)},window)
 local startInput,startPos,startPoint
 instances[#instances+1]=drag.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then startInput=input;startPoint=input.Position;startPos=window.Position end
 end)
 instances[#instances+1]=inputService.InputChanged:Connect(function(input)
  if startInput and (input==startInput or (startInput.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then
   local delta=input.Position-startPoint;window.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
  end
 end)
 instances[#instances+1]=inputService.InputEnded:Connect(function(input) if input==startInput then startInput=nil end end)
 function api:show() gui.Enabled=true end
 function api:destroy() for _,connection in ipairs(instances) do connection:Disconnect() end;table.clear(instances);gui:Destroy() end
 instances[#instances+1]=close.Activated:Connect(function() if onClose then onClose() else api:destroy() end end)
 return api
end
