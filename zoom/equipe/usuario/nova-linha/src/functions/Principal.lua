return function(window,modules,report)
 local system,ball,esp,lines=modules.Principal,modules.IndicadorDaBola,modules.ESPDePulo,modules.Linhas
 local page=window:page('Principal')
 local function invoke(object,method,...)
  local ok,result,detail=pcall(object[method],...)
  if not ok or result==false then report(tostring(ok and detail or result));return false end
  return true
 end
 local spec=page:section('Especiais e Saque')
 spec:toggle('Carga máxima do especial',false,function(v) return invoke(system,'set','charge',v) end)
 spec:toggle('Saque máximo',false,function(v) return invoke(system,'set','serve',v) end)
 local hit=page:section('Hitbox')
 hit:toggle('Hitbox da bola',false,function(v) return invoke(ball,'setEnabled',v) end)
 local radius=5;local color=Color3.fromRGB(255,255,255)
 hit:input('Tamanho: 0.1 a 20','5',function(text) local number=tonumber(text);if number and number>=.1 and number<=20 then radius=number;ball.setStyle(radius,color) else report('Tamanho inválido: use um número entre 0.1 e 20.') end end)
 local palette={Branco=Color3.fromRGB(255,255,255),Vermelho=Color3.fromRGB(255,50,50),Azul=Color3.fromRGB(40,120,255),Verde=Color3.fromRGB(60,220,100),Amarelo=Color3.fromRGB(255,220,30),Roxo=Color3.fromRGB(170,70,255),Laranja=Color3.fromRGB(255,150,30),Rosa=Color3.fromRGB(255,100,190)}
 local names={'Branco','Vermelho','Azul','Verde','Amarelo','Roxo','Laranja','Rosa'}
 hit:choice('Cor',names,'Branco',function(v) color=palette[v];return ball.setStyle(radius,color) end)
 hit:button('Remover hitboxes',ball.remove)
 local movement=page:section('Movimento')
 movement:toggle('Pés de Chumbo',false,function(v) return invoke(system,'set','feet',v) end)
 movement:input('Tecla dos Pés de Chumbo','G',function(v) local key=Enum.KeyCode[string.upper(v)];if key then invoke(system,'set','feetKey',key) else report('Tecla inválida.') end end)
 movement:toggle('ESP de Pulo',false,function(v) return invoke(esp,'setEnabled',v) end)
 movement:choice('Cor do ESP',names,'Vermelho',function(v) esp.setColor(palette[v]) end)
 movement:toggle('Só contorno',false,function(v) esp.setOutline(v) end)
 local direction=page:section('Linhas nos inimigos')
 direction:toggle('Linha de direção',false,function(v) return lines.set('face',v) end)
 direction:toggle('Linha de movimento',false,function(v) return lines.set('move',v) end)
 for _,entry in ipairs({{'Jogadores','who'},{'Movimento: jogadores','moveWho'}}) do direction:choice(entry[1],{'Inimigos','Time','Todos'},'Inimigos',function(v) return lines.set(entry[2],v) end) end
 for _,entry in ipairs({{'Cor da linha','color','Vermelho'},{'Cor do movimento','moveColor','Azul'}}) do direction:choice(entry[1],names,entry[3],function(v) return lines.set(entry[2],palette[v]) end) end
 for _,entry in ipairs({{'Espessura','width',.05,1,.15},{'Distância','dist',10,200,50},{'Espessura do movimento','moveWidth',.05,1,.1},{'Distância do movimento','moveDist',10,200,50}}) do direction:input(entry[1],tostring(entry[5]),function(v) local n=tonumber(v);if n and n>=entry[3] and n<=entry[4] then lines.set(entry[2],n) else report('Valor inválido para '..entry[1]) end end) end
 local perf=page:section('Otimização e desempenho')
 perf:toggle('Anti-Lag',false,function(v) return invoke(system,'set','antilag',v) end)
 for _,entry in ipairs({{'Cenário','scene'},{'Jogadores','chars'},{'Bola','ball'},{'Quadra','court'},{'Efeitos','fx'},{'Iluminação','light'},{'Qualidade','quality'}}) do perf:toggle(entry[1],true,function(v) return invoke(system,'set',entry[2],v) end) end
 perf:button('Ativar Ultra Fast Mode',function() invoke(system,'ultra',true) end)
 perf:button('Desativar Ultra Fast Mode',function() invoke(system,'ultra',false) end)
end
