# Daishyn Zoom — áreas de trabalho da equipe

Esta pasta contém duas cópias independentes da mesma versão inicial. A source publicada normalmente continua em [`zoom/daishyn-zoom.lua`](../daishyn-zoom.lua); estas cópias são áreas de desenvolvimento e não atualizam automaticamente a source principal.

| Responsável | Branch de trabalho | Source | Registro |
| --- | --- | --- | --- |
| Dono do projeto e seu Codex | `trabalho/zoom-usuario` | [`usuario/daishyn-zoom.lua`](usuario/daishyn-zoom.lua) | [`usuario/CHANGELOG.md`](usuario/CHANGELOG.md) |
| Kyarn e seu Codex | `trabalho/zoom-kyarn` | [`kyarn/daishyn-zoom.lua`](kyarn/daishyn-zoom.lua) | [`kyarn/CHANGELOG.md`](kyarn/CHANGELOG.md) |

As duas cópias partiram da source principal no commit `ae77227` (versão mais recente disponível quando criadas). A branch anterior `desenvolvimento/zoom-revisao-interface` era mais antiga e mantinha mudanças de tilt que não entraram na versão principal; ela permanece no histórico.

Cada pessoa deve trabalhar em sua branch e apenas na própria área. Não sobrescreva, importe ou use a source da outra área como base para sua implementação. Ambas as pastas aparecem nas duas branches porque fazem parte da estrutura inicial; isso não significa que devam ser editadas pela outra equipe.

Em cada alteração, atualize o CHANGELOG da própria área com descrição, comportamento, validações feitas, limitações e pendências conhecidas. Não afirme que algo funciona no Roblox ou executor sem teste prático. A decisão de incorporar uma alteração na source principal deve ser coordenada entre os responsáveis, com revisão do estado atual, comparação das mudanças e resolução de conflitos. Não substitua automaticamente a source principal nem a área de outra pessoa. Se for necessário integrar alterações, combine antes qual mudança deve ser portada e revise-a no destino; não copie o arquivo inteiro indiscriminadamente.

Sempre confira branch, estado do Git e alterações remotas antes de editar ou publicar. Evite reescrever histórico compartilhado. Como ambas as pessoas usam a mesma conta GitHub, o nome do commit não identifica necessariamente o responsável: registre o responsável no CHANGELOG.
