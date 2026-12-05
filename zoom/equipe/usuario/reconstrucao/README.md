# Reconstrução do Daishyn Zoom

A interface ativa possui somente Início e Principal. A aba Principal contém os controles das seções Especiais e Saque, Hitbox, Movimento, Linhas nos inimigos e Otimização e desempenho da source anterior. As implementações independentes e suas limitações estão em `Funcoes/Principal/Implementacoes`.

A source anterior permanece disponível para consulta, assim como o histórico. Os controles e atalhos da aba Principal iniciam no estado padrão e não são persistidos nesta etapa. A entrada `interface.lua` contém a GUI e os módulos reunidos em uma única source; o loader faz uma única requisição para obtê-la. Os arquivos separados continuam sendo a fonte de manutenção e `Ferramentas/gerar_bundle.py` recompõe o arquivo executável sem rede.

Foi realizada análise sintática e verificações estáticas. Não houve execução em Roblox ou executor. Em especial, o hook global de Max Charge está associado a relatos anteriores de C stack overflow; não está comprovado como corrigido. A resposta a Ultra Fast Mode não confirma o estado nativo, e a equivalência da hitbox exige teste em jogo.

## Ciclo de vida da interface

A entrada registra o cancelamento antes das requisições, tenta encerrar ciclos conhecidos de execuções anteriores do Daishyn e controla a criação da nova janela. A ScreenGui da reconstrução fica desabilitada até a montagem concluir; uma execução substituída descarta respostas tardias e encerra conexões e módulos conhecidos. Apenas nomes conhecidos são limpos. Hooks ou conexões que versões anteriores ou outros scripts não consigam remover podem exigir reinício completo do cliente. Não foi comprovado que uma segunda interface causava os travamentos.
