-- Interface independente da nova linha. Nenhum sistema é iniciado por este módulo.
return function(parent,onClose)
 local instances={}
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
 make('TextLabel',{Text='DAISHYN ZOOM',Font=Enum.Font.GothamBold,TextSize=14,TextColor3=Color3.fromRGB(240,240,240),TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,Size=UDim2.new(1,0,0,32),LayoutOrder=0},sidebar)
 local heading=make('TextLabel',{Text='',Font=Enum.Font.GothamBold,TextSize=18,TextColor3=Color3.fromRGB(240,240,240),TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,Position=UDim2.fromOffset(178,15),Size=UDim2.new(1,-230,0,28)},window)
 local close=make('TextButton',{Text='X',Font=Enum.Font.Gotham,TextSize=16,TextColor3=Color3.fromRGB(220,220,220),BackgroundTransparency=1,Position=UDim2.new(1,-40,0,12),Size=UDim2.fromOffset(28,28)},window)
 local pages={};local active
 local api={}
 function api:select(name)
  if not pages[name] then return end
  active=name;heading.Text=name
  for key,page in pairs(pages) do page.frame.Visible=(key==name);page.button.BackgroundTransparency=(key==name and 0 or 1) end
 end
 function api:page(name)
  assert(not pages[name],'Página duplicada')
  local button=make('TextButton',{Text=name,Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=Color3.fromRGB(230,230,230),BackgroundColor3=Color3.fromRGB(47,47,47),BackgroundTransparency=1,AutoButtonColor=false,Size=UDim2.new(1,0,0,34),LayoutOrder=#instances+1},sidebar);corner(button,6)
  local frame=make('ScrollingFrame',{Name=name,Visible=false,BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(174,52),Size=UDim2.new(1,-190,1,-65),ScrollBarThickness=3,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new()},window)
  make('UIListLayout',{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder},frame)
  pages[name]={frame=frame,button=button};instances[#instances+1]=button.Activated:Connect(function() api:select(name) end)
  local page={}
  function page:section(title)
   local card=make('Frame',{BackgroundColor3=Color3.fromRGB(29,29,29),BorderSizePixel=0,Size=UDim2.new(1,-6,0,0),AutomaticSize=Enum.AutomaticSize.Y},frame);corner(card,7);border(card)
   make('UIPadding',{PaddingTop=UDim.new(0,12),PaddingBottom=UDim.new(0,12),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)},card)
   make('UIListLayout',{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder},card)
   make('TextLabel',{Text=title,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=Color3.fromRGB(240,240,240),TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,Size=UDim2.new(1,0,0,25),LayoutOrder=0},card)
   local section={}
   function section:label(text)
    return make('TextLabel',{Text=text,Font=Enum.Font.Gotham,TextSize=13,TextColor3=Color3.fromRGB(195,195,195),TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true,BackgroundTransparency=1,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y},card)
   end
   function section:button(label,callback)
    local control=make('TextButton',{Text=label,Font=Enum.Font.Gotham,TextSize=13,TextColor3=Color3.fromRGB(230,230,230),BackgroundColor3=Color3.fromRGB(43,43,43),AutoButtonColor=true,Size=UDim2.new(1,0,0,34)},card);corner(control,5);border(control)
    instances[#instances+1]=control.Activated:Connect(callback)
    return control
   end
   function section:toggle(label,initial,callback)
    local value=initial==true
    local control=section:button('',function() end)
    local function update() control.Text=label..(value and '   [ON]' or '   [OFF]') end
    update()
    instances[#instances+1]=control.Activated:Connect(function() local nextValue=not value;local ok,result=pcall(callback,nextValue);if ok and result~=false then value=nextValue;update() end end)
    return control
   end
   function section:input(label,initial,callback)
    local box=make('TextBox',{PlaceholderText=label,Text=tostring(initial or ''),ClearTextOnFocus=false,Font=Enum.Font.Gotham,TextSize=13,TextColor3=Color3.fromRGB(230,230,230),BackgroundColor3=Color3.fromRGB(43,43,43),Size=UDim2.new(1,0,0,34)},card);corner(box,5);border(box)
    instances[#instances+1]=box.FocusLost:Connect(function(enter) callback(box.Text,enter) end)
    return box
   end
   function section:choice(label,options,initial,callback)
    assert(#options>0,'A lista de opções não pode estar vazia')
    local index=table.find(options,initial) or 1
    local control
    control=section:button('',function()
     local nextIndex=index%#options+1
     local ok,result=pcall(callback,options[nextIndex])
     if ok and result~=false then index=nextIndex;control.Text=label..': '..tostring(options[index]) end
    end)
    control.Text=label..': '..tostring(options[index])
    return control
   end
   return section
  end
  if not active then self:select(name) end
  return page
 end
 function api:show() gui.Enabled=true end
 function api:destroy() for _,connection in ipairs(instances) do connection:Disconnect() end;table.clear(instances);gui:Destroy() end
 instances[#instances+1]=close.Activated:Connect(function() if onClose then onClose() else api:destroy() end end)
 return api
end
