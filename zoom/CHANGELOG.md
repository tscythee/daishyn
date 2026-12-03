# Alterações do Daishyn Zoom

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
