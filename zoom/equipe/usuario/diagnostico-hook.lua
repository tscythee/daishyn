-- Diagnóstico isolado: hook de passagem por 15 segundos; sem modificar argumentos.
-- Executar sozinho em sessão nova e consultar o console F9.
if type(getrawmetatable)~='function' or type(setreadonly)~='function' or type(newcclosure)~='function' then
    warn('[Diagnóstico hook] Executor não oferece as funções necessárias.'); return
end
local ok, mt=pcall(getrawmetatable,game)
if not ok or type(mt)~='table' or type(mt.__namecall)~='function' then
    warn('[Diagnóstico hook] Metatable indisponível.'); return
end
local previous=mt.__namecall
local active=true
local wrapper=newcclosure(function(self,...)
    return previous(self,...)
end)
local installed,err=pcall(function()
    setreadonly(mt,false)
    local wrote,reason=pcall(function() mt.__namecall=wrapper end)
    local locked,lockError=pcall(setreadonly,mt,true)
    if not locked then warn('[Diagnóstico hook] Falha ao proteger metatable: '..tostring(lockError)) end
    if not wrote then error(reason) end
end)
if not installed then warn('[Diagnóstico hook] Não foi possível instalar: '..tostring(err)); return end
print('[Diagnóstico hook] Hook de passagem ativo por 15 segundos. Teste câmera, movimento e pulo; não execute outros scripts.')
task.delay(15,function()
    if not active then return end; active=false
    local removed,result=pcall(function()
        if mt.__namecall~=wrapper then return false end
        setreadonly(mt,false)
        local wrote,reason=pcall(function() mt.__namecall=previous end)
        local locked,lockError=pcall(setreadonly,mt,true)
        if not locked then warn('[Diagnóstico hook] Falha ao proteger metatable: '..tostring(lockError)) end
        if not wrote then error(reason) end
        return true
    end)
    if removed and result then print('[Diagnóstico hook] Finalizado e removido. Teste novamente.')
    else warn('[Diagnóstico hook] Não foi possível remover com segurança; reinicie o Roblox. '..tostring(result)) end
end)
