# Migração da GUI e configurações

Fonte de referência preservada: `../../daishyn-zoom.lua` na branch `trabalho/zoom-usuario`. A GUI da reconstrução está em `GUI/interface.lua`. Funções de jogo permanecem na source de referência, não são executadas pela reconstrução e ainda não foram separadas uma por arquivo.

## Existentes nesta etapa

- Janela original, navegação, recolhimento da barra lateral, pesquisa dos controles cadastrados, minimizar, reabrir, tecla configurável, limpeza e reexecução.
- Organização em cards ou lista; bordas, títulos e ícones. Preferências isoladas em `DaishynRebuild/interface.json`, quando o executor oferece leitura e escrita. Não importa nem altera os perfis `Daishyn` ou `ScyFeVisuals`.
- Ajustes funcionais de tamanho, transparência, animações, notificações de latência, cores da página inicial e conteúdo do HUD. Os dados do HUD são obtidos no cliente; configurações de tamanho, posição e transparência do HUD ainda não foram migradas.
- Dropdown com pesquisa, campo, slider, toggle e seletor de cores são demonstrações nesta etapa; não representam ainda uma biblioteca reutilizável completa.

## Ainda não migrados

- Biblioteca completa de controles, validação, estados e callbacks reutilizáveis; seletores múltiplos, tooltips e pop-ups de confirmação.
- Idioma completo e persistente; cores, fundo, bordas, arredondamento, fonte e modos de animação; escala responsiva avançada e botão flutuante com opções bolha/pílula/nenhum.
- Gestão de perfis com importação, exportação, favoritos e carregamento automático; janelas flutuantes e configuração avançada do HUD; traduções e pesquisa para todos os componentes futuros.
- Autenticação e verificação de jogo, que exigem revisão própria antes da integração.

O formato isolado guarda somente preferências da interface da reconstrução. A ausência de funções de arquivo no executor impede persistência. Validação prática de tudo isso ainda é necessária.
