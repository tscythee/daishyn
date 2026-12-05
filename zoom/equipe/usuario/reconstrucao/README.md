# Reconstrução do Daishyn Zoom

A interface ativa nesta etapa possui apenas Início e Principal. A Principal contém somente o indicador visual local da bola; não há Max Charge, Saque Máximo nem hitbox operacional. Nenhuma dessas funções deve ser considerada corrigida. A aba de teste e os controles demonstrativos foram retirados da interface ativa. A source original e os recortes seguem no histórico e nos arquivos de referência para revisão.

O indicador não altera alcance ou colisão e não substitui a hitbox antiga sem validação do comportamento. A interface carrega o módulo independente pelo GitHub; exige conexão de rede. Não há validação em Roblox ou executor nesta etapa.

A reconstrução integral da aba Principal, incluindo carga, saque, hitbox, movimento, ESP, linhas e otimização, permanece pendente; o hook de Max Charge foi associado a falhas reportadas e stack overflow. A análise disponível está em `Analises/Auditoria-Principal.md`.
