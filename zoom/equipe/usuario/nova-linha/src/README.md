# Nova linha modular

Esta etapa contém apenas a biblioteca de interface e o carregador independente. Ela não contém as funções de jogo nem substitui a versão completa.

`gui/Janela.lua` retorna uma fábrica com `page`, `section`, `label`, `button`, `toggle`, `input` e `choice`. Os callbacks pertencem ao consumidor da biblioteca. `loader.lua` carrega somente essa interface, cria a página inicial e substitui uma execução anterior desta mesma linha.

O carregamento usa `HttpGet` e `loadstring` fornecidos pelo ambiente de execução. Os arquivos são publicados separadamente; disponibilidade e sincronização dependem do GitHub. Sistemas, persistência e opções de jogo serão integrados em etapas posteriores.
