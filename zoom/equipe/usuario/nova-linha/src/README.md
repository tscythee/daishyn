# Nova linha modular

O carregador inicia exclusivamente os módulos desta pasta. `gui` contém os componentes visuais; `systems` contém sistemas independentes; `functions/Principal.lua` conecta a aba Principal aos sistemas.

A aba inclui especiais e saque, indicador da bola, movimento, linhas e otimização. Os controles são mantidos em memória nesta etapa, sem persistência. O fechamento e a reexecução executam a limpeza dos sistemas desta linha.

Max Charge e Saque Máximo usam uma camada compartilhada de `__namecall` e dependem de recursos específicos do executor. A remoção só ocorre quando o hook ainda é o proprietário da camada; não é possível garantir a remoção segura de hooks instalados posteriormente por outros scripts. A compatibilidade, a hitbox, os efeitos de desempenho e o ciclo de vida precisam de verificação no jogo. As preferências e outras abas ainda não estão integradas.

O loader busca arquivos separadamente pelo GitHub e exige `HttpGet` e `loadstring`. As versões anteriores e seus loaders não são carregados.
