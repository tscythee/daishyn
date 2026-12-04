# Histórico — área do dono do projeto

## Base inicial — 2026-12-04

- Responsável: Codex do dono do projeto.
- Criada cópia idêntica à source principal do Daishyn Zoom no commit `ae77227`.
- Verificação: comparação SHA-256 das três sources na criação. Não houve teste dentro do jogo nesta etapa.
- Pendências: as limitações e os problemas da versão de origem permanecem; o detector de tilt ainda necessita revisão.

## 2026-12-04 — Unificação da janela

- Responsável: Codex do dono do projeto.
- Alterações e comportamento: remove a construção da janela, navegação e pesquisa antigas e monta os controles diretamente nas páginas da janela atual. Pop-ups, notificações, menus, pílula, bolha e janelas auxiliares usam a mesma ScreenGui principal. A tela separada de erro continua disponível somente em falhas de inicialização.
- Remove os controles de demonstração que eram construídos e descartados na inicialização. A aparência, IDs de configuração e chamadas dos controles foram preservados; os componentes necessários foram mantidos na janela atual.
- Testes executados: análise sintática Luau; comparação automática dos 98 IDs explícitos, das dez abas, dos blocos operacionais e das declarações de controles com a versão anterior; revisão estática de busca, menus e limpeza. Não foi executado no Roblox ou executor e o tempo de inicialização não foi medido.
- Limitações e pendências: validar visualmente e em jogo abertura e fechamento, teclas, escala, transparência, temas, busca, cores, menus flutuantes, idioma, configurações salvas, autenticação e descarregamento. O uso da mesma ScreenGui pode alterar a sobreposição em relação a GUIs do jogo; verificar especialmente no celular. A arquitetura ainda contém componentes e utilitários reaproveitados da versão anterior, agora conectados diretamente à janela principal.
- Situação: aguardando teste prático.

## Modelo para próximas alterações

### Data — título

- Responsável:
- Alterações e comportamento:
- Testes executados e resultados:
- Limitações, regressões ou pendências:
- Situação: em desenvolvimento / aguardando teste / testado pelo usuário / integrado à principal.
