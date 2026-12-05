# Aba Principal reconstruída

Esta pasta contém as implementações carregadas pela GUI reconstruída:

- `Principal.lua`: hook compartilhado de carga/saque, Pés de Chumbo e tecla, Anti-Lag por categoria e solicitações Ultra Fast Mode. Começam desligados. A habilitação de carga/saque é recusada se o executor ou serviço correspondente estiver indisponível.
- `IndicadorDaBola.lua`: esfera local com tamanho e cor, usando CanTouch/CanQuery como a source anterior. A equivalência com a hitbox do jogo não está comprovada.
- `ESPDePulo.lua`: destaque local de adversários pulando.
- `Linhas.lua`: linhas locais de direção e movimento.

Dependências: Roblox client, serviços e caminhos de jogo especificados nos módulos, executor com suporte a `HttpGet` e `loadstring`; carga/saque adicionalmente dependem das primitivas de hook. A API e os nomes dos objetos do jogo podem mudar. A interface usa apenas Início e Principal.

As categorias de Anti-Lag são reimplementações independentes que preservam propriedades lidas e só restauram se ainda tiverem o valor aplicado. Não são equivalentes comprovadas de todos os detalhes do legado. Atalhos e valores das opções da aba não são persistidos. Ultra Fast Mode envia solicitação, não consegue confirmar o estado nativo.

Max Charge já foi associado a travamentos e a erros C stack overflow em testes anteriores. Ainda usa uma camada global e não há prova de que o conflito foi resolvido. Não executado no Roblox/executor. Os botões são reais e não exemplos: ativá-los altera o cliente e, em carga/saque e Ultra Fast, pode enviar ou modificar solicitações. Não alegar que funcionam ou estão corrigidos sem testes práticos.
