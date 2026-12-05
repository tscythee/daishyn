# Revisão da GUI e dos sistemas da versão por abas

Base: branch `trabalho/zoom-usuario`, commit `ab78821`. Esta revisão se refere à reconstrução em `reconstrucao/`, não substitui a source completa anterior nem a branch `trabalho/zoom-usuario-repescagem`. Análise estática; não houve execução em Roblox/executor ou inspeção de memória em jogo.

## GUI

- `interface.lua` na raiz carrega `GUI/interface.lua`, que monta uma ScreenGui chamada `DaishynRebuildOriginalUI`. Um encerramento anterior registrado em `__DaishynRebuildCleanup` é solicitado antes de criar a próxima; a GUI usa `Destroying` para encerrar conexões e sistemas carregados. A implementação usa código da janela original, mas isso não prova a existência de uma janela antiga simultânea.
- Os dados visuais são lidos de `DaishynRebuild/interface.json`, separado dos perfis `Daishyn` e `ScyFeVisuals`. Valores previamente salvos podem substituir padrões. Os controles de Principal não são persistidos.
- A GUI carrega quatro módulos por HTTP ao montar a janela. Falhas são registradas e o controle correspondente pode ficar indisponível. As chamadas são feitas na montagem; o impacto de lentidão da rede ainda não foi medido.
- A GUI registra conexões e as desconecta em `Destroying`; existe uma rotina de sessão que termina após a flag `destroyed`. O término e a interação com erros de inicialização ainda requerem teste em executor. Não se pode comprovar ausência de referências órfãs apenas por inspeção.
- Nesta revisão, o padrão de cards foi alterado para verdadeiro, como solicitado. Uma preferência `cards=false` previamente salva continua prevalecendo. O layout cai para uma coluna quando não há largura suficiente. A tela Configurações está fora das duas abas atuais; a opção para mudar a organização permanece pendente para quando ela for integrada.

## Sistemas

- Anti-Lag: o código `p==LP and nil or 'chars'` sempre resultava em `'chars'` para um jogador válido no Lua, pois `nil or 'chars'` retorna `'chars'`. O ramo foi alterado explicitamente para retornar nil para o personagem local. Isso não impede que a categoria de efeitos afete componentes de efeito do personagem local, nem comprova que o erro seja a causa do bug.
- Pés de Chumbo: um callback antigo de Heartbeat poderia chamar `stopFeet` depois de uma nova geração e desconectar a rotina mais recente. Um callback de geração anterior agora retorna sem tocar na nova conexão. Não se alterou aceleração, velocidade terminal ou efeito.
- Max Charge e Max Serve: o hook existente retinha as referências dos remotes obtidas na primeira ativação, inclusive referência ausente para a outra função. Ao ativar uma opção, remotes disponíveis e do tipo RemoteFunction são verificados novamente e atualizados. O hook global e a lógica de dados permanecem; não há evidência de que o stack overflow tenha sido resolvido.
- Os demais módulos e a persistência não foram declarados integralmente auditados. As fontes antigas permanecem como referência; não se provou que uma opção desativada elimina todo código relacionado a ela.

## Validação

Análise sintática Luau e verificações estáticas de árvore, padrão de cards, proteção da geração, classificação do personagem e atualização das referências. Não houve execução do jogo, medição de desempenho ou teste de compatibilidade com executor; verificar em PC/celular, reexecução, desligamento, troca de personagem, anti-lag e estados de hooks antes de considerar as funções corrigidas.
