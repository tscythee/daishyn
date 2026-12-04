# Alterações do Daishyn Zoom

## Ajustes de desempenho, tilt e Shift Lock

- Impede que o carregamento automático de um perfil ative o Anti-Lag; corrige a migração de perfis que tinham a opção antiga de cenário e o Anti-Lag explicitamente desligado.
- Substitui o indicador de estado não confirmado do Ultra Fast Mode por ações explícitas de ativar e desativar; o jogo precisa confirmar o resultado.
- Apresenta a prévia de tilt em linhas e permite incluir o próprio jogador. Azul representa vetor recebido do jogo; amarelo representa uma aproximação baseada na câmera local ou no movimento de outros jogadores.
- Exibe o indicador azul do Auto Shift durante a atuação no salto, restaura a cor anterior ao terminar e deixa o controle nativo livre fora desse período.

Os comportamentos no jogo, o significado do atributo de tilt e a interação com o Shift Lock nativo precisam de validação prática.


## Controles, tilt e otimização

- Exibe o vetor `Gameplay_TiltDirection` dos outros jogadores quando disponível; caso contrário, mostra a estimativa de movimento identificada como tal.
- Sincroniza a cor dos indicadores MouseLock e MouseLockComputer com o Auto Shift, preservando o último valor observado e respeitando o estado nativo quando identificável.
- Acrescenta Bump, Special e Ability / Ultimate aos controles, apresenta Rec / Set, normaliza letras e remove os botões Capturar.
- Reativa as categorias de Anti-Lag e devolve o Ultra Fast Mode como uma solicitação explícita à configuração nativa do jogo. A restauração das categorias preserva alterações feitas por outros sistemas depois da aplicação.
- Necessita de validação em jogo para os vetores, a sincronização nativa, os atalhos e a configuração Ultra Fast Mode.


## Revisão de interface — teste

- Reorganiza o HUD de sessão em indicadores individuais e adiciona ajustes essenciais.
- Acrescenta aviso de latência persistente com tolerância a oscilações e intervalo entre alertas.
- Antecipada a limpeza da execução anterior e removido o painel de inicialização separado.
- Compacta o Anti-Lag de cenário; remove controles sem efeito e suspende Fast Mode e Ultra Fast Mode enquanto seus estados não forem confirmados.
- Ajusta a apresentação de Rejoin, Rollback, Discord e das opções dependentes de RGB e gradiente.
- Normaliza letras e identifica conflitos entre os atalhos configurados e atalhos do Zoom.

Esta versão ainda exige teste no jogo; Shift Lock nativo, controles adicionais e a remoção integral da arquitetura híbrida permanecem pendentes. Consulte REVISAO_INTERFACE_TESTE.md.


## Gradiente, RGB da bola e verificação

- Adiciona gradiente de duas cores aos Score Effects, com seletores circulares e velocidade ajustável. RGB e gradiente são modos alternativos no mesmo efeito.
- Adiciona RGB independente para bolas e componentes visuais compatíveis, incluindo a substituição visual local. As cores são restauradas ao desativar quando a propriedade ainda corresponde à cor aplicada pelo script.
- Compartilha o relógio das animações de cor, iniciado somente quando há componentes ativos, e salva os controles e as cores do gradiente nos perfis.
- Mantém o painel de verificação oculto durante a consulta inicial, evita solicitações simultâneas e distingue conta não autorizada de falha de comunicação.
- Documenta os requisitos de backend para sessões assinadas. A autenticação continua dependente da API em cada execução; não foi criado cache local de autorização.

### Verificação e limitações

- Sintaxe Luau e caminhos de estado, persistência e descarregamento revisados estaticamente. Ainda não testado no Roblox ou executor.
- A animação de Score Effects depende da identificação de componentes compatíveis e dura até oito segundos; o RGB da bola acompanha componentes dentro dos modelos de bola ou de suas cópias locais. Efeitos fora dessas estruturas podem não ser detectados.


## Notificações e avisos da interface

- Ações e atalhos, incluindo Max Charge, usam notificações laterais que não capturam cliques no jogo.
- Confirmações e avisos da interface usam janelas centrais redesenhadas. Clicar fora ou em Não cancela a confirmação.
- Adiciona uma opção em Configurações para ativar ou desativar avisos. Confirmações continuam disponíveis e a preferência pode ser salva nos perfis.
- Destaca os avisos do Auto Shift em vermelho e letras maiúsculas, com altura adaptada ao texto.

### Verificação e limitações

- Sintaxe Luau e encaminhamento de avisos revisados estaticamente.
- Notificações, toque fora do pop-up, layout, efeitos e persistência precisam de teste no Roblox e no executor.

## Verificação, idioma, diálogos e Score Effects

- Exibe a escolha de idioma antes da verificação quando ainda não existe idioma salvo, com cartões para português e inglês.
- Usa a janela principal para apresentar a verificação, os dados da conta, a opção de ocultá-los e os atalhos do Discord. A liberação continua condicionada à resposta autorizada da API existente.
- Substitui os avisos de canto por diálogos centrais e usa confirmação Sim/Não nas ações de rejoin, rollback, importação, exclusão, substituição e descarregamento.
- Acrescenta animação RGB nos componentes compatíveis dos efeitos criados perto do ponto. A detecção depende da estrutura do recurso de cada efeito e dura até oito segundos.
- Amplia a observação de sons do efeito equipado para além da pasta Effects, mantendo o filtro por IDs identificados e proximidade ou nome reconhecido.

### Verificação e limitações

- Sintaxe Luau e condições de autorização, confirmação e limpeza revisadas estaticamente.
- O fluxo de autorização, os diálogos, o áudio e o RGB ainda precisam de teste no Roblox e no executor. A supressão de som depende do reconhecimento da origem e dos IDs do efeito equipado.
- As bandeiras da escolha de idioma usam gráficos simplificados montados na própria interface.

## Busca, seleção, efeitos e indicadores

- Coloca Rejoin abaixo de Rollback em Ferramentas > Sessão. Ambos exigem dois cliques.
- Acrescenta RGB e controle de velocidade para os Score Effects; a variação é aplicada às sequências de cor de partículas, trilhas e feixes compatíveis.
- Limita o delay do Auto Shift a 40 ms e exibe os avisos correspondentes. Em 20 ms, os dois avisos são exibidos.
- Exibe nome da opção e caminho de navegação em resultados de pesquisa, com suporte a português e inglês.
- Atualiza a tradução da barra lateral e simplifica a apresentação das janelas flutuantes.
- Ajusta as cores de FPS e ping. Valores de 91 a 99 ms seguem amarelos.
- Oculta as VFX da bola original durante a substituição visual e restaura os valores ao desativar. Efeitos criados fora do modelo da bola exigem verificação prática.
- Cancela a confirmação pendente ao clicar fora da opção e remove o destaque amarelo.

### Verificação e limitações

- A sintaxe Luau e os caminhos de restauração e configuração foram revisados estaticamente.
- Ainda são necessários testes no Roblox e no executor, especialmente para as VFX de cada bola e os efeitos que clonam ou geram partículas de forma específica.
- O RGB varia ao longo da vida das partículas compatíveis. Luzes recebem a cor do momento em que o efeito é aplicado.

## Status da sessão, cores de efeitos e Auto Shift

- Aplica cores aos valores dos status na Home, sem colorir o fundo dos cards. FPS abaixo de 30 e ping a partir de 200 ms aparecem em vermelho.
- Permite escolher FPS, ping, jogadores e tempo para o indicador no topo. As opções da Home passam a integrar os perfis de configuração.
- Mostra um alerta temporário quando o ping do cliente ao servidor permanece em 300 ms ou mais por três medições consecutivas, com intervalo entre avisos.
- Preserva a cor escolhida ao mudar o efeito selecionado e ao salvar ou carregar perfis. Cores por efeito continuam disponíveis para o sorteio.
- Corrige o cancelamento das animações ao mudar visibilidade, escala ou preferência de animações.
- Adiciona atraso de Auto Shift em milissegundos e invalida ações pendentes ao desligar ou trocar de personagem.

### Verificação e limitações

- Sintaxe Luau e caminhos de configuração revisados estaticamente.
- FPS, ping, indicadores, cores dos efeitos e atraso ainda precisam de teste no Roblox e no executor. A renderização de cores depende dos recursos de cada efeito.
- A escolha de 30 FPS, 200 ms e 300 ms foi feita para o comportamento inicial e pode ser ajustada após testes.

## Início, janelas flutuantes e reentrada

- Adiciona um indicador opcional no topo com FPS, ping, jogadores e tempo da sessão, obtidos no cliente.
- Adiciona personalização colorida opcional para a página Início e muda o botão de convite para verde.
- Reduz o tamanho das janelas flutuantes e aplica transparência.
- Ajusta a visibilidade do gradiente e adiciona animação de abertura respeitando a opção de animações.
- Acrescenta reentrada no servidor atual com confirmação por dois cliques.
- Destaca em amarelo as confirmações de reentrada, descarregamento, importação e gerenciamento de configurações.

### Verificação e limitações

- Análise sintática Luau e revisão estática dos caminhos de eventos e configuração.
- Os controles, medições, reentrada e aparência ainda precisam de teste no Roblox e no executor.
- As novas opções da Home permanecem ativas somente durante a sessão atual.

## Ajustes de configurações e efeito de ponto

- Sincroniza cores, bordas, estilo, gradiente e arredondamento da janela atual com os controles de Configurações.
- Preserva a cor de destaque ao mudar o estilo ou o fundo.
- Faz a abertura e o fechamento da janela respeitarem a opção de botão Bolha, Pílula ou Nenhum.
- Remove campos de entrada hexadecimal da interface e mantém seletores de cores predefinidas. A cor de maestria passa a usar uma lista de cores.
- Move Efeito Aleatório para Lista de Efeitos (sorteio), mantendo seu identificador de configuração.

### Verificação e limitações

- Análise sintática Luau e revisão estática dos caminhos de configuração e abertura realizadas.
- A execução em Roblox e em executor ainda precisa ser testada.
- Valores personalizados inseridos em campos hexadecimais de configurações antigas não são aplicados pelos campos removidos. As demais opções salvas mantêm seus identificadores.
