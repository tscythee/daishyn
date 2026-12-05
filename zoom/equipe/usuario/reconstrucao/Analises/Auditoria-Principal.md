# Auditoria da aba Principal — em andamento

Referência: `zoom/equipe/usuario/daishyn-zoom.lua`, branch `trabalho/zoom-usuario`, último commit que alterou a source `b3bce3b`. A source da reconstrução e as extrações anteriores não são equivalentes funcionais. Esta análise é estática e não constitui validação exaustiva nem teste em execução.

## Inventário e dependências

- **Carga Máxima do Especial / Saque Máximo:** usam `Cfg`, `installHook`/`uninstallHook` e `BallService.RF.Interact` / `GameService.RF.Serve`; compartilham `__namecall`, geração e limpeza. O usuário relatou falhas e stack overflow durante testes envolvendo Max Charge/hook. Causa interna não comprovada. O hook pode permanecer inativo quando outro hook é instalado depois.
- **Hitbox da Bola / tamanho / cor / remover:** usa `HB`, `hbApply`, `hbSet`, `hbRemove`, identificadores de modelos e `childUpdate`. `childUpdate` é compartilhado com as skins de bola. A esfera original não colide, porém não desativa CanTouch/CanQuery; sua função em interações do jogo não foi determinada. O IndicadorDaBola reconstruído desativa essas propriedades e é somente visual; não é substituto equivalente comprovado.
- **Pés de Chumbo / tecla:** usa estado `Cfg`, `LF`, personagem, Heartbeat, módulo de metadados e efeito do jogo. A implementação atual altera velocidade; a V8 também usa IsBusy e Jump.stop. Há relato de falhas em combinação com Max Charge. O módulo experimental da aba Teste não representa um resultado validado.
- **ESP de Pulo / cor / contorno:** depende de `ESP`, equipes, personagem e estado do Humanoid, além de Heartbeat e remoção de Highlights. Verificar troca de equipe/personagem, morte e limpeza.
- **Linhas de visão e movimento / seletores / cor / espessura / distância:** usa `LN`, `Players`, equipes, partes ancoradas e RenderStepped. Verificar desaparecimento de jogadores, equipes, reativação, destruição e custo por quadro.
- **Anti-Lag / cenário / personagens / bola / quadra / efeitos / iluminação / qualidade:** usa `AL`, `setShadowOwner`, persistência temporária de propriedades, fila Heartbeat, monitoramento de descendentes, Lighting, Terrain e sistema separado de cenário com `__DaishynSceneRecovery`. A coordenação de propriedade e restauração entre esses sistemas e efeitos visuais demanda revisão e teste em jogo; comparações condicionais de valores não demonstram restauração completa em todos os casos.
- **Ultra Fast Mode:** solicita `SettingsService.RF.ChangeSetting`. A própria source informa que o estado nativo não está confirmado; recebimento de resposta não comprova que o jogo aplicou a opção. Teste prático e disponibilidade do remote são necessários.

## Condições antes da integração

1. Identificar e documentar as dependências reais e a propriedade dos recursos de cada função; evitar copiar callbacks que dependem de variáveis da source antiga.
2. Resolver ou isolar a interação entre hook e executor com diagnóstico confiável; não declarar Max Charge funcional apenas com análise sintática.
3. Definir comportamento esperado da hitbox antiga com o usuário e testar a interação real antes de substituí-la por um indicador visual.
4. Consolidar as escritas concorrentes em cenário/iluminação e verificar restauração, recarga, desligamento e personagem/bola recriados.
5. Validar a aba inteira em cliente Roblox/executor: controles, combinação, rede, desempenho, restauração e ciclo de vida. Neste ambiente esses testes não foram realizados.

## Situação

Inventário inicial da aba concluído; revisão completa por código e runtime, adaptação e integração integral permanecem pendentes. Nenhuma source operacional foi removida ou substituída por este relatório.
