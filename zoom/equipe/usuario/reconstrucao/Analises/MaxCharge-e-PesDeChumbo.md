# Comparação de Max Charge e Pés de Chumbo

## Escopo e método

Comparação estática das revisões disponíveis nas referências Git locais do repositório daishyn para `zoom/daishyn-zoom.lua`, `zoom/equipe/usuario/daishyn-zoom.lua` e o módulo de teste `reconstrucao/Funcoes/Teste/sistemas.lua`, incluindo o conteúdo das 30 sources `.lua` presentes na cópia local de OldVersions. OldVersions foi atualizado via fetch. Foram agrupadas por texto as declarações nomeadas `installHook`, `leadFeet` e `activateFeet`, e revistos também o estado, a ativação e a limpeza nas versões relevantes. Cópias e commits herdados não são versões funcionais independentes. Não foram executados scripts nem testado no Roblox/executor; scripts com nomes diferentes ou código ofuscado não podem ser considerados integralmente analisados por este método.

## Max Charge

- DaishynV8 e a source antiga de Daishyn usam hook global `__namecall`; em `Interact:InvokeServer` para Spike, alteram diretamente a tabela original, definindo `Charge`, `SpecialCharge`, `HoldDuration` e `CustomClient.HoldDuration`. Não restauram o hook ao desativar a opção.
- Os dez arquivos locais classificados em OldVersions como DaishynZoom de versões não identificadas têm o mesmo corpo nomeado de `installHook` entre si; nele também são alterados os quatro campos. A limpeza associada deve ser examinada no contexto de cada arquivo e não deve ser inferida apenas pelo hash da função.
- Na source `1ebef3d` e nas versões posteriores anteriores a `aa9f207`, o hook da área principal altera apenas `SpecialCharge` na tabela recebida. O código de limpeza tenta restaurar a cadeia no descarregamento; a opção desligada não necessariamente remove o hook imediatamente.
- Em `aa9f207`, a opção passou a alterar `SpecialCharge` em uma cópia rasa da tabela e a tentar remover o hook quando Max Charge e Max Serve estão desligados. Outros hooks posteriores podem impedir a restauração segura.
- Em `b3bce3b`, o teste do objeto passou a acontecer antes de `mine()` e `getnamecallmethod()` para chamadas de objetos não relacionados. O hook continua global.
- Em `1160fae`, o módulo da reconstrução foi adaptado para um hook próprio e uma cópia da tabela. Em `57b1dc5`, alterei os quatro campos à maneira da V8, diretamente na tabela original, mas mantive filtro por objeto e tentativa de remoção. **Essa versão é uma adaptação, não a implementação integral da V8.**

## Pés de Chumbo

- Na V8 e na source principal anterior a `aa9f207`, procura metadados, usa o `GameController`, altera `IsBusy`, dispara `LeadFeetFX` e chama `Jump.stop`; em seguida aplica velocidade vertical a cada Heartbeat. A V8 tenta limpar `IsBusy` ao terminar a rotina, mas a limpeza no descarregamento apenas desconecta a rotina; erro ou interrupção em caminhos diferentes merece revisão.
- Em `aa9f207`, removi as escritas em `IsBusy` e a chamada `Jump.stop`, preservei o efeito e passei a carregar metadados assincronamente. Adicionei encerramento por desativação, aterrissagem, morte, troca de personagem, geração e tempo; a variação de dt é limitada. A aceleração padrão ainda é intensa e continua alterando velocidade.
- Em `1160fae`, o módulo de teste usa os valores padrão, sem metadados e efeito visual. Em `57b1dc5`, readaptei a abordagem V8, incluindo `IsBusy`, `Jump.stop`, efeito e metadados, com limpeza adicional ao desligar ou descarregar. A tentativa de limpar `IsBusy` pode interferir com outros estados do jogo; não é idêntica à V8.

## O que os testes relatados mostram

- O usuário observou falhas ao ativar Max Charge, inclusive antes de um Spike; em outra sequência, Pés de Chumbo sozinho e junto do Auto Shift não reproduziram, mas a combinação com Max Charge reproduziu. Isso torna o hook/interação com Max Charge uma hipótese importante, sem excluir outros fatores.
- O teste isolado anterior instalou um hook de passagem e a foto mostrou muitos `C stack overflow` em módulos de câmera/controle. Se a foto corresponde a esse teste isolado, é evidência de incompatibilidade ou recursão ligada ao hook ou à sua cadeia naquele ambiente; não identifica qual componente da cadeia é responsável. O diagnóstico ativo foi substituído por monitor sem hook.
- O teste rotulado V8 da reconstrução também apresentou falha, mas não equivale a executar a V8 completa. Não foi estabelecido qual versão, executor, estado da sessão ou combinação é causa única.

## Próximos passos

Não restaurar automaticamente nenhuma variante de hook. Investigar uma forma compatível de observação/interceptação com documentação do executor e dados do jogo, sem mexer no estado nativo às cegas. Se os detalhes não estiverem disponíveis, obter um caso mínimo e identificar versão do executor e mensagem de erro. Antes de migrar, definir contratos de dependências e validar ativação, ação, desativação, reexecução, troca de personagem e limpeza. Não é possível afirmar correção nem compatibilidade sem testes.
