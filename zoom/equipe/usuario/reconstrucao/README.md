# Reconstrução do Daishyn Zoom

A interface ativa nesta etapa possui apenas Início e Principal. Principal contém o indicador visual local de bola, com tamanho/cor/remoção; ESP de pulo; e linhas locais de direção e movimento. Os sistemas estão em `Funcoes/Principal/Implementacoes` e são carregados sob demanda da branch. Todas as opções iniciam desligadas; configurações dessas funções não são salvas.

O indicador de bola desativa colisão, toque e consultas; é apenas visual e não substitui uma hitbox operacional. Max Charge, Saque Máximo, Pés de Chumbo e Anti-Lag ainda não foram migrados para a aba Principal. O hook de Max Charge está associado a relatos de stack overflow e não está corrigido. A source anterior continua disponível para comparação.

Os módulos foram verificados estaticamente, mas não executados no Roblox ou executor. Testar aparecimento, mudanças de time/personagem/bola/câmera, ativação e desativação, reexecução e descarregamento. Exige rede para carregar a interface e os módulos.
