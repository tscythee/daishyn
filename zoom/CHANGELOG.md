# Alterações do Daishyn Zoom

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
