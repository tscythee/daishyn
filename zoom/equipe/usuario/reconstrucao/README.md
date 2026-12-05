# Reconstrução do Daishyn Zoom

A interface ativa possui somente Início e Principal. A aba Principal contém os controles das seções Especiais e Saque, Hitbox, Movimento, Linhas nos inimigos e Otimização e desempenho da source anterior. As implementações independentes e suas limitações estão em `Funcoes/Principal/Implementacoes`.

A source anterior permanece disponível para consulta, assim como o histórico. Os controles e atalhos da aba Principal iniciam no estado padrão e não são persistidos nesta etapa. A interface usa requisições ao GitHub para carregar os módulos da mesma branch.

Foi realizada análise sintática e verificações estáticas. Não houve execução em Roblox ou executor. Em especial, o hook global de Max Charge está associado a relatos anteriores de C stack overflow; não está comprovado como corrigido. A resposta a Ultra Fast Mode não confirma o estado nativo, e a equivalência da hitbox exige teste em jogo.
