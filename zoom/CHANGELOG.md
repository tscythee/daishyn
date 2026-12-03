# Alterações do Daishyn Zoom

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
