# Histórico — área do dono do projeto

## Base inicial — 2026-12-04

- Responsável: Codex do dono do projeto.
- Criada cópia idêntica à source principal do Daishyn Zoom no commit `ae77227`.
- Verificação: comparação SHA-256 das três sources na criação. Não houve teste dentro do jogo nesta etapa.
- Pendências: as limitações e os problemas da versão de origem permanecem; o detector de tilt ainda necessita revisão.

## 2026-12-04 — Unificação da janela

- Responsável: Codex do dono do projeto.
- Alterações e comportamento: remove a construção da janela, navegação e pesquisa antigas e monta os controles diretamente nas páginas da janela atual. Pop-ups, notificações, menus, pílula, bolha e janelas auxiliares usam a mesma ScreenGui principal. A tela separada de erro continua disponível somente em falhas de inicialização.
- Remove os controles de demonstração que eram construídos e descartados na inicialização. A aparência, IDs de configuração e chamadas dos controles foram preservados; os componentes necessários foram mantidos na janela atual.
- Testes executados: análise sintática Luau; comparação automática dos 98 IDs explícitos, das dez abas, dos blocos operacionais e das declarações de controles com a versão anterior; revisão estática de busca, menus e limpeza. Não foi executado no Roblox ou executor e o tempo de inicialização não foi medido.
- Limitações e pendências: validar visualmente e em jogo abertura e fechamento, teclas, escala, transparência, temas, busca, cores, menus flutuantes, idioma, configurações salvas, autenticação e descarregamento. O uso da mesma ScreenGui pode alterar a sobreposição em relação a GUIs do jogo; verificar especialmente no celular. A arquitetura ainda contém componentes e utilitários reaproveitados da versão anterior, agora conectados diretamente à janela principal.
- Situação: aguardando teste prático.

## 2026-12-04 — Revisão de câmera, movimento e inputs

- Responsável: Codex do dono do projeto.
- Auto Shift: restaura o AutoRotate do Humanoid ao aterrissar, trocar de personagem, desativar ou descarregar; invalida rotações atrasadas que já não pertençam ao salto atual e evita que uma ligação antiga substitua a do personagem novo.
- Pés de Chumbo: deixa de modificar o estado interno IsBusy e de parar a ação nativa de pulo; interrompe a queda em aterrissagem, desativação, morte, troca de personagem ou descarregamento. Metadados e efeito visual não bloqueiam o início da queda.
- Tremor: remove a escrita contínua em CameraOffset, cancela tarefas de busca de módulos ao desativar e restaura apenas funções que ainda pertençam ao script. A Supernova local usa a câmera atual no callback de tremor.
- Inputs: centraliza os eventos globais de arraste e sliders, evita callbacks quando o valor não mudou e restaura a rolagem ao finalizar ou descarregar. Observadores de interface ignoram a própria GUI do Zoom.
- Carga e saque: preserva os argumentos e evita alterar a tabela original do jogo; remove o hook quando ambas as opções estão desligadas e isso é seguro, ou o mantém inativo se outro hook estiver encadeado depois dele.
- Testes executados: análise sintática da source e da Supernova embutida; comparação dos IDs e abas; verificações estáticas dos caminhos de restauração, encerramento e argumentos. Não houve execução no Roblox, executor ou medição real de FPS/rede.
- Limitações e pendências: testar sem opções e com cada recurso separadamente, sobretudo em PC e celular. A barra e o processamento do saque nativos pertencem ao jogo; não foi possível verificar nem alterar sua implementação interna. A causa do relato com todas as opções desligadas permanece em investigação. Por ter estado potencialmente preso na versão anterior, reentrar no jogo antes do teste garante uma sessão limpa.
- Situação: aguardando teste prático.

## 2026-12-04 — Revisão de bloqueio de controles

- Responsável: Codex do dono do projeto.
- Ao ocultar a interface, cancela diálogos pendentes, fecha os menus e libera somente foco e arrastes pertencentes ao Zoom. A troca de página também encerra interações de controles.
- A previsão da bola, quando ativada, limita os cálculos de trajetória a até 30 atualizações por segundo; a hitbox visual deixa de procurar a peça principal em todos os quadros.
- Adiciona `diagnostico-controles.lua`, ferramenta local e temporária para registrar no F9 o estado do Humanoid, câmera, foco, camadas de interface e se entradas selecionadas foram processadas. Ela se encerra após 15 segundos, não altera controles, não grava arquivos e não envia dados.
- Comparação histórica: o bloco operacional entre a interface e o menu permaneceu idêntico na unificação da janela; isso não comprova nem descarta uma interação com o jogo.
- Testes executados: análise sintática Luau das duas sources e verificações estáticas de fechamento, foco, ciclos e IDs. Não executado no Roblox ou executor; não houve medição de desempenho.
- Limitações e pendências: a causa do bloqueio relatado ainda não está confirmada. O cancelamento de um diálogo em segundo plano e a retenção de foco eram possibilidades verificadas no código, sem comprovação de que expliquem todos os sintomas. Validar a precisão e a fluidez da previsão, o fechamento de diálogos e o comportamento no PC e celular.
- Situação: aguardando teste prático.

## 2026-12-05 — Paleta e investigação dos controles

- A paleta agora pertence à janela principal, fecha quando ela é ocultada ou a GUI é desativada e não abre depois do fechamento. A camada de menus acompanha a visibilidade da janela, e o descarregamento encerra a paleta. Uma falha na construção também aciona limpeza.
- O diagnóstico temporário registra a visibilidade da janela e da paleta e a liberação das teclas de movimento, pulo e clique, sem registrar texto digitado.
- Comparação estática de seis pontos do histórico: `3b972c3`, `ae77227`, `b7c7b22`, `ffb9e69`, `aa9f207` e `2fe26f3`. Não há confirmação de qual versão funcionava; a análise não comprova que a paleta causou o atraso da câmera ou o bloqueio do saque. A opção Saque Máximo altera o argumento de potência quando ativada.
- Validação: análise sintática Luau e revisão estática da visibilidade, das conexões e dos caminhos de limpeza. Não houve execução no jogo ou teste em executor.
- Pendências: testar troca de aba, fechamento, reexecução, escala, toque e mouse; verificar câmera e saque em sessão limpa e obter diagnóstico caso persistam. A correção da paleta não confirma a resolução dos demais sintomas.
- Situação: aguardando teste prático.

## 2026-12-05 — Revisão da esfera da Hitbox

- A esfera criada pela Hitbox da Bola passa a ter CanTouch e CanQuery desativados, além de CanCollide. Antes podia participar de eventos de toque e consultas espaciais apesar de não colidir; a relação com os travamentos relatados não foi comprovada.
- Revisados estaticamente Pés de Chumbo, Auto Shift, Carga Máxima e histórico ao redor da introdução do gradiente. A origem do saque travado, falha de pulo e câmera continua não confirmada. A Carga Máxima altera somente chamadas de interação Spike; Saque Máximo é uma opção separada que altera o argumento do saque.
- Validação: análise sintática Luau; não houve teste em executor ou jogo. Testar se a Hitbox continua cumprindo a função esperada, pois desativar consultas e toques pode afetar mecânicas que dependam delas. Se necessário, reverter especificamente esta mudança.
- Situação: aguardando teste prático e diagnóstico em reprodução.

## 2026-12-05 — Proteção de configurações e revisão da Hitbox

- Novos perfis recebem um número de formato; arquivos inválidos, acima de 1 MiB ou de formato desconhecido são recusados sem apagar os dados. Valores de tipos incompatíveis e números não finitos são ignorados ao aplicar controles.
- Perfis antigos continuam disponíveis manualmente, porém não são carregados automaticamente até serem revisados e salvos novamente. A importação de perfis do ScyFeVisuals deixa de copiar sua seleção de carregamento automático.
- Erros na atualização da nametag e na inicialização automática passam a ser registrados e tratados, evitando encerrar a inicialização por esses caminhos. Isso não corrige necessariamente a origem de uma recursão na nametag.
- Revertida a alteração experimental de CanTouch/CanQuery da esfera da Hitbox, pois poderia afetar seu funcionamento e não foi comprovada como causa dos travamentos. Mantidas as demais revisões de câmera e input e a limpeza da paleta, sujeitas a teste.
- O usuário informou que a remoção dos dados locais Daishyn e ScyFeVisuals eliminou os sintomas. Qual arquivo, configuração ou interação era responsável ainda não foi identificado; nenhum arquivo antigo foi examinado.
- Validação: análise sintática Luau e inspeção estática de importação e carregamento. Não houve testes em Roblox ou executor; testar perfis antigos e novos, salvar/carregar, auto load, configurações inválidas e reinicialização.

## 2026-12-05 — Base independente de reconstrução

- Responsável: Codex do dono do projeto. Criada em `reconstrucao/interface.lua` uma base isolada, com navegação provisória, escalonamento, arraste, Right Control, botão de reabertura e limpeza de conexões na reexecução ou descarregamento. As seções não possuem funções de jogo.
- A source existente e seus dados permanecem separados. A identificação do jogo e a autenticação não foram migradas; o fluxo que aguarda a partida ainda precisa ser identificado e corrigido em etapa posterior, preservando as verificações essenciais.
- Validação: análise sintática Luau e revisão estática do ciclo de vida. Não houve testes em jogo, executor, PC ou celular. Validar arraste, área útil, sobreposição, teclado, toque, reexecução e descarregamento; organização e visual ainda podem mudar.
- Situação: base inicial aguardando teste prático; não é uma versão funcional completa do Zoom.

## 2026-12-05 — Referência Parasite Hub

- Arquivada na área do usuário uma cópia de `SecretFornNoTopo.txt`, enviada para consulta futura de interface e organização. O arquivo é de terceiros, mantém seu cabeçalho e não integra nem é executado pelo Zoom.
- Validação: SHA-256 da cópia comparado com o anexo; conteúdos idênticos. Não houve execução nem revisão completa do código ou da licença.

## 2026-12-05 — Organização visual da reconstrução

- Base isolada recebe seções demonstrativas e alternância entre Cards e Compacta em Configurações. A mesma coleção de controles é usada nos dois modos; Cards usa duas colunas quando há espaço e Compacta usa uma coluna. Os estados dos exemplos são mantidos durante a sessão.
- Exemplos não executam funções do jogo; a preferência não é salva entre execuções. A source de testes anterior e a main não foram alteradas.
- Validação: análise sintática Luau e revisão estática. Não houve teste em Roblox ou executor. Validar layout, rolagem, toque, dimensões, troca de modos, ciclo de vida e estados em PC e celular.

## 2026-12-05 — Interface original na reconstrução

- Substituída a maquete anterior pela construção da janela real do Zoom, isolada dos módulos de jogo, autenticação e configurações salvas. Foram adicionadas seções demonstrativas e uma opção para alternar a mesma estrutura entre lista e cards, com duas colunas quando há espaço.
- Preservados a navegação, pesquisa, indicadores da sessão e componentes visuais da janela original. Os controles de jogo desta etapa não executam funções. A organização não é persistida.
- Validação: análise sintática Luau e revisão estática; não executado no jogo ou executor. Testar especialmente layout, rolagem, redimensionamento, pesquisa, Right Control e descarregamento no PC e celular.

## 2026-12-05 — Organização da reconstrução e acabamento dos cards

- A GUI isolada foi movida para `reconstrucao/GUI/interface.lua`; a entrada anterior permanece como carregador estável. Pastas `Sistemas` e `Funcoes` foram preparadas para migração gradual; a GUI ainda não está dividida em módulos individuais.
- Adicionadas bordas discretas nos cards e botões de fundo, incluindo toggles, e marcador vertical no título das seções. A GUI atual ainda não possui sliders ou tabelas migrados; o mesmo acabamento será necessário ao implementá-los.
- Documentados os IDs de imagem usados pela janela. Nenhuma funcionalidade operacional foi migrada.
- Validação: análise sintática Luau da entrada e da GUI e verificação estática; sem execução no jogo ou executor. Testar carregamento das duas requisições, bordas, títulos, navegação, escala, cartões, reexecução e descarregamento.

## 2026-12-05 — Componentes de interface demonstrativos

- Ajustado o espaçamento da barra lateral para reduzir o recorte das bordas. Em Configurações > Componentes de teste, adicionados dropdown com pesquisa, campo de texto, slider e seletor circular com brilho, confirmação e cancelamento. O seletor usa o mesmo Asset ID da paleta anterior; as interações são isoladas do jogo e mantidas somente na sessão.
- Fechamento do dropdown por clique externo ou troca de aba e fechamento da paleta ao trocar de aba, ocultar o painel ou pressionar Escape. Sem persistência ou funções operacionais de jogo.
- Validação: análise sintática Luau e revisão estática. Sem testes no Roblox ou executor; testar clipping, pesquisa, clique fora, toque, arraste, escala, paleta, foco e descarregamento. Outros componentes ainda serão acrescentados gradualmente.

## 2026-12-05 — Primeira migração das configurações visuais

- Adicionadas preferências da interface reconstruída para tamanho, transparência, animações, notificações de latência, tecla de abertura, organização e indicadores do HUD. Dados armazenados separadamente em DaishynRebuild/interface.json se o executor suportar arquivos; nenhuma configuração anterior é importada automaticamente.
- Atualizados o sincronismo dos seletores de HUD e o bloqueio do atalho durante captura de tecla. Criado GUI/MIGRACAO.md para mapear o que já existe e o que ainda precisa ser migrado da source anterior.
- Não foram migradas funções de jogo, autenticação, perfis completos, biblioteca completa de componentes ou todas as opções de personalização. Não houve teste no Roblox/executor. Validar persistência, valores inválidos, reexecução, atalhos, HUD, animações e layout antes de expandir.

## 2026-12-05 — Bordas da navegação e pesquisa

- Ajustado o posicionamento dos ícones e do indicador na barra lateral recolhida, com margem própria para preservar os contornos. A barra expandida conserva seu posicionamento anterior.
- Acrescentadas margens e espaçamento na lista de resultados da pesquisa para evitar recorte e aproximação excessiva das bordas.
- Validação: análise sintática Luau e revisão estática; sem teste em Roblox ou executor. Verificar as duas posições da barra, resultados extensos, rolagem e escala em PC e celular.

## 2026-12-05 — Página inicial e organização futura das funções

- Adicionada a logo do Daishyn à direita da visão geral; revisados tamanhos e espaçamento dos textos. FPS, Ping, jogadores e sessão receberam caixas individuais com bordas finas.
- Comunidade foi integrada à seção Sessão, com botão de convite abaixo dos indicadores. Removida a seção estática de atualizações. O ícone do Discord usa agora o mesmo Asset ID diretamente, sem miniatura; a qualidade real e disponibilidade ainda precisam de verificação em jogo.
- Documentada a organização futura por aba e um arquivo para cada função. Nenhuma função operacional foi extraída nesta etapa.
- Validação: análise sintática Luau e revisão estática; não testado no Roblox/executor. Verificar as imagens, recorte de textos, layout em telas menores, indicadores e cópia do convite.

## 2026-12-05 — Investigação do Max Charge e hook global

- O usuário relatou que câmera, movimento e pulo começam a falhar imediatamente ao ativar Max Charge, antes do Spike. O hook global consultava mine() e getnamecallmethod() para chamadas não relacionadas; agora filtra primeiro a identidade dos objetos e os estados ativos, encaminhando chamadas não relacionadas diretamente ao hook anterior.
- Mantidos a alteração de SpecialCharge, o comportamento de Max Serve e a tentativa de limpeza existente. O filtro reduz trabalho por chamada, mas o hook ainda é global: não há comprovação de que essa seja a causa nem garantia de compatibilidade com o executor ou outros hooks.
- Validação: análise sintática Luau e revisão estática. Sem execução no Roblox/executor ou medição de desempenho. Testar em sessão nova, com apenas Max Charge, antes e depois de um Spike, desativação e descarregamento; se persistir, desligar e reentrar.

## 2026-12-05 — Diagnóstico isolado de hook

- Após o relato de que ativar Max Charge causa o bug e desativar faz parar, adicionado `diagnostico-hook.lua`: hook de passagem que não altera argumentos, durante 15 segundos, para distinguir instalação de hook de processamento do Max Charge. Tenta restaurar apenas se continuar sendo o hook atual; avisa no F9 se não conseguir.
- Usar sozinho após reentrar, sem Zoom ou outros scripts. Isso não reproduz todos os comportamentos do Max Charge, portanto o resultado não comprova uma causa única. A versão V8 mantém hook global e modifica mais campos, sem evidência de que resolva o problema.
- Validado apenas com análise sintática; sem execução no Roblox ou executor. O script principal não foi alterado.

## 2026-12-05 — Monitoramento de erros sem hook

- Após relato e imagem de múltiplos C stack overflow durante o diagnóstico anterior, substituído `diagnostico-hook.lua` por monitor somente de leitura. Ele agrupa categorias de erro e resume quadros e intervalo; não registra o conteúdo integral, não grava arquivo, não envia dados e não instala hook.
- A coleta termina após 20 segundos ou ao detectar stack overflow, mas não remove hooks de outros scripts nem impede erros do jogo. O relato é compatível com conflito ao instalar hook de passagem, mas não demonstra a causa interna. Recomenda-se reiniciar o Roblox antes de novo teste.
- Validação: análise sintática Luau e revisão estática. Não testado no Roblox/executor; captura depende da entrega de eventos LogService e o resumo pode não chegar a ser executado durante travamento severo.

## 2026-12-05 — Resultado visual do diagnóstico

- O monitor de erros agora tenta mostrar início e resumo em um painel local, além do console, para facilitar a verificação quando a saída do executor não aparecer no F9. O botão X fecha a coleta e o painel. Não adiciona hooks, gravação ou envio de dados.
- Validação: análise sintática Luau e revisão estática; não executado no Roblox/executor. O painel depende de PlayerGui e o monitor ainda depende dos eventos LogService, cuja disponibilidade pode variar.

## 2026-12-05 — Organização da source para reconstrução

- Preservados em `Sistemas/Referencia` blocos da source original com identificação de linhas e hash; o registro completo de abas está em `GUI/Registro-original-das-abas.lua.txt`. Separados recortes operacionais iniciais de Max Charge, Max Serve e Pés de Chumbo.
- Extraídos 147 registros de opções com título ou ID, organizados pela região da aba de origem em `Funcoes/<aba>/Opcoes`. São trechos literais com callbacks, não módulos executáveis; a classificação e controles dinâmicos exigem conferência manual.
- A separação completa por implementação, verificação individual, adaptação de dependências e testes ainda estão pendentes. O Max Charge continua em investigação e não foi corrigido nesta etapa. A GUI e a source anterior permanecem preservadas.
- Validação: extração baseada em árvore sintática Luau, inspeção de recortes e referência de origem. Não foi executado no Roblox ou executor.

## 2026-12-05 — Aba Teste com três funções

- Adicionada aba Teste na GUI reconstruída, com módulo separado para Pés de Chumbo (G), Max Charge e Auto Shift. Toggles iniciam desligados, sem persistência. Interrupção da rotina de queda, limpeza de conexões e restauração de rotação ao desligar/descarregar; Max Charge tenta restaurar o hook apenas se ainda for o atual.
- Pés de Chumbo usa os padrões de velocidade da source, sem metadados e efeito original; Auto Shift tem atraso fixo de 30 ms, sem indicador nativo. Max Charge é experimental e usa hook global, associado a relatos de stack overflow. Compatibilidade e correção não estão comprovadas.
- Validação: análise sintática Luau e revisão estática; não executado no Roblox/executor. Testar funções separadamente, desligamento, reexecução, troca de personagem e descarregamento. Se ocorrer travamento, reiniciar Roblox.

## 2026-12-05 — Teste de Max Charge e Pés de Chumbo da V8

- Adaptada a lógica de Max Charge da DaishynV8 para a aba Teste, alterando os quatro campos originais na tabela recebida. O hook continua com filtro de objeto e tentativa de remoção; não é cópia integral do gerenciamento de hook da V8.
- Adaptado Pés de Chumbo da V8 com metadados, efeito, Jump.stop, IsBusy e queda; adicionada tentativa de limpeza de IsBusy ao desligar/descarregar. Auto Shift permanece igual.
- Validação: análise sintática Luau; não testado em Roblox/executor. O hook global já esteve associado a stack overflow e IsBusy afeta estado do jogo. Não está comprovado que esta versão resolva os travamentos; testar uma função por vez em sessão limpa.

## 2026-12-05 — Comparação histórica de Max Charge e Pés de Chumbo

- Registrada análise em `reconstrucao/Analises/MaxCharge-e-PesDeChumbo.md`, comparando as declarações encontradas nas revisões disponíveis e nas sources Lua da cópia local de OldVersions, bem como estados e limpeza relevantes. Nenhuma lógica foi alterada.
- A comparação é estática; declarações com outros nomes e código ofuscado podem não ter sido identificados. Nenhuma versão foi comprovada como corrigida ou executada no Roblox.

## 2026-12-05 — Primeira função reconstruída: indicador da bola

- Reimplementado em módulo próprio o indicador visual local da bola e conectado à aba Principal da GUI reconstruída, desligado por padrão. Sem hooks ou remotes; observa a criação/remoção da bola e encerra conexões e esferas ao desligar ou descarregar.
- A implementação antiga permitia toque e consultas na esfera. A nova não permite; é apenas visual e não substitui comportamento dependente de detecção. Usa tamanho e cor fixos por enquanto. Detalhes em Funcoes/Principal/Implementacoes/IndicadorDaBola.md.
- Análise sintática Luau e revisão estática; sem teste em jogo ou executor. Validar aparição, troca/recriação da bola, desligamento, reexecução, descarregamento e desempenho. Max Charge permanece em investigação.

## 2026-12-05 — Auditoria inicial da aba Principal

- Documentado o inventário e dependências em `reconstrucao/Analises/Auditoria-Principal.md`, incluindo hook compartilhado, hitbox, movimento, ESP, linhas, Anti-Lag e Ultra Fast Mode. Há falhas relatadas e comportamentos não comprovados que impedem considerar a integração completa.
- Revisão estática inicial; não houve teste em Roblox ou executor e a auditoria exaustiva ainda não foi concluída. Nenhuma função operacional foi modificada por esta etapa.

## 2026-12-05 — Limpeza da interface para Início e Principal

- Removidas da interface ativa as abas secundárias, a aba Teste e seus controles demonstrativos. Preservados Início e o indicador visual de bola em Principal; a source histórica e arquivos de referência continuam disponíveis.
- A integração da aba Principal ainda está incompleta: Max Charge, Saque Máximo, hitbox operacional e demais sistemas não foram reimplementados nem considerados corrigidos. O indicador é apenas visual. A remoção da tela Configurações torna suas preferências anteriores inacessíveis temporariamente.
- Validação sintática Luau e inspeção estática; sem teste no Roblox ou executor. A causa do stack overflow relacionado ao hook ainda não foi estabelecida.

## 2026-12-05 — Reintegração parcial da aba Principal

- Indicador visual da bola recebe controles de tamanho, cor e remoção. Adicionados módulos de ESP de Pulo e linhas locais de direção/movimento, com controles, limpeza e nenhuma ativação automática.
- A aba Principal ainda não está completa: Max Charge, Saque Máximo, Pés de Chumbo e Anti-Lag não foram migrados; indicador visual não equivale à hitbox operacional. Cor e dimensões das linhas usam valores discretos, não os sliders da versão anterior. A persistência dos controles ainda não foi integrada.
- Análise sintática Luau e revisão estática. Não houve testes no Roblox/executor; validar modelos, atualização, ciclo de vida, times, troca de câmera e desempenho.

## 2026-12-05 — Reintegração da aba Principal

- Reintegrados os 31 controles identificados na aba original: carga/saque; hitbox, tamanho, cor e remoção; Pés de Chumbo com botão e tecla; ESP; linhas e respectivos ajustes; Anti-Lag por categoria; ações Ultra Fast Mode. GUI mantém apenas Início e Principal. Sliders, listas com pesquisa e captura de atalhos foram adicionados à aba.
- Criado `Funcoes/Principal/Implementacoes/Principal.lua` para carga/saque, queda e desempenho; integrados os módulos separados de hitbox, ESP e linhas. Recursos e conexões tentam ser restaurados ao desativar ou descarregar. As categorias Anti-Lag foram reimplementadas e não têm equivalência integral comprovada. Atalhos e valores não são persistidos.
- Corrigida a correspondência das propriedades CanTouch/CanQuery da esfera com a source anterior, mas o comportamento como hitbox não foi validado. Ultra Fast Mode apenas solicita a alteração; o estado real não é conhecido. O hook continua global e o Max Charge permanece associado a relatos de stack overflow, sem prova de correção.
- Validação: análise sintática Luau de loader, GUI e módulos, comparação estática dos 31 rótulos e revisão dos caminhos de desligamento, filtro e restauração. Não executado no Roblox/executor; funcionamento, desempenho, interações, recursos do executor e compatibilidade exigem teste prático.

## 2026-12-05 — Revisão da versão por abas

- Preservada a GUI existente; alterado somente o padrão de organização para cards, respeitando uma preferência já salva. A opção para alternar entre cards e coluna fica pendente da aba Configurações, que ainda não foi integrada.
- No sistema Principal, corrigida classificação do personagem local no Anti-Lag, evitado que Heartbeat antigo interrompa uma queda nova e atualizadas referências de remotes ao religar carga/saque. O hook global permanece e o stack overflow relatado não foi comprovadamente resolvido.
- Revisão da janela, configurações e caminhos de inicialização/limpeza em `reconstrucao/Analises/Revisao-GUI-e-sistemas.md`. Sintaxe Luau e verificações estáticas; sem execução em jogo ou executor.

## 2026-12-05 — Inicialização com uma GUI

- A ScreenGui da reconstrução inicia desabilitada e só aparece após a montagem. A entrada instala o controle de cancelamento antes do download, encerra ciclos de vida conhecidos de versões anteriores e descarta respostas de inicializações substituídas.
- Durante a montagem, conexões e módulos concluídos ficam registrados para limpeza antecipada, inclusive em caso de erro ou reexecução. Apenas nomes conhecidos de ScreenGui anteriores são removidos. O visual e os controles não foram redesenhados.
- Análise estática encontrou uma criação explícita da ScreenGui principal no loader/GUI/módulos da reconstrução anteriores à mudança; havia, entretanto, exibição parcial durante carregamento e janela para reexecução antes de registrar a limpeza. Não está comprovado que isso causava os travamentos relatados. Hooks anteriores ou módulos que falhem antes de retornar podem não ser removidos completamente.
- Validação: análise sintática Luau de loader, GUI e módulos e verificações estáticas dos caminhos de cancelamento, exibição e limpeza. Sem execução no Roblox/executor; validar carregamento, reexecução rápida, erros de rede e descarregamento. O bug de Max Charge permanece aberto.

## 2026-12-05 — Source única da GUI reconstruída

- Reunidas a GUI existente e as fábricas dos quatro módulos em `reconstrucao/interface.lua`, gerada por `Ferramentas/gerar_bundle.py` a partir das fontes separadas. O loader passa a baixar um único arquivo; a execução não faz novas requisições para carregar GUI ou sistemas. Mantidos o desenho, a ScreenGui única, o controle de reexecução e a montagem inicialmente invisível.
- A ligação observada de Max Charge é um toggle com um callback que chama `set('charge', valor)` no módulo Principal; quando habilitado, instala um hook global. A inspeção não demonstrou ativação dupla da opção pela GUI nem permite identificar o que o usuário observou como UI anterior. O hook continua associado a relatos de stack overflow e não foi corrigido ou testado em jogo.
- Validação: geração repetida com hash idêntico; análise sintática Luau da source montada e das origens; verificação estática de uma criação de ScreenGui e ausência de HttpGet/loadstring internos. Sem testes no Roblox ou executor.

## Modelo para próximas alterações

### Data — título

- Responsável:
- Alterações e comportamento:
- Testes executados e resultados:
- Limitações, regressões ou pendências:
- Situação: em desenvolvimento / aguardando teste / testado pelo usuário / integrado à principal.
