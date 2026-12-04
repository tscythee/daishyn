# Revisão de interface — histórico

**Atualização posterior:** as categorias de Anti-Lag, Ultra Fast Mode, o indicador de Auto Shift e os controles Bump, Special e Ultimate foram reintegrados. O detector agora lê o vetor Gameplay_TiltDirection quando disponível. Os trechos abaixo descrevem a revisão anterior e suas observações continuam úteis para validação.

A revisão parte do código atual, sem acesso ao cliente em execução ou à hierarquia de interface do jogo. Ela precisa de validação no executor e em computador e dispositivo móvel antes de substituir a versão estável.

## Diagnóstico e alterações

- O fluxo antigo cria uma janela da interface anterior, usa seus componentes e depois os move para a janela nova. A janela antiga e sua camada de overlays ainda têm dependências; removê-las sem migrar todos os controles quebraria a interface. O bootstrap agora tenta encerrar a execução anterior antes da escolha de idioma e da consulta de autorização. Foi removida a tela de inicialização independente de seis segundos. Não foi possível medir a latência da API nem a duração de inicialização no jogo.
- Os dois botões de cenário acionavam a mesma rotina. As demais opções antigas de Anti-Lag eram mostradas, mas a rotina delas não era iniciada pelo botão principal. A interface agora mantém o modo de cenário e sombras e migra a antiga opção duplicada para o mesmo controle. A restauração evita sobrescrever propriedades cujo valor tenha sido alterado depois.
- Fast Mode não possuía comando de desligamento confirmado nem leitura confiável do estado. Fast Mode e Ultra Fast Mode foram retirados da interface e não são aplicados automaticamente por esta revisão. O código antigo de otimização não usado permanece no arquivo e exige refatoração separada.
- O Rejoin usava um estado verde especial no retorno do hover. A ação voltou a usar o fundo normal, com títulos Rollback e Rejoin ampliados; confirmações e lógica operacional permanecem.
- Os controles de RGB e gradiente passam a exibir somente as opções do modo ativo; os valores continuam no sistema de perfis.
- O HUD de sessão usa caixas dimensionadas pelo conteúdo e controles para tamanho, transparência, posição e ícones. O alerta de latência usa três amostras acima de 100 ms, três abaixo de 90 ms para retorno ao normal e intervalo de 120 segundos. Ele não diagnostica a origem da latência.
- O botão Discord passa a usar Blurple e indicação de sucesso ou erro. Letras de A a Z nos controles existentes são normalizadas; teclas duplicadas ou conflitantes com atalhos conhecidos do Zoom são recusadas na aplicação. Os controles de jogo continuam usando o mecanismo existente, que não foi validado como API pública.

## Pendente e riscos

- A imagem não revela a hierarquia nem a API do botão nativo de Shift Lock. Nenhuma propriedade desse botão foi alterada para evitar modificar o elemento errado ou conflitar com o controle do jogo. Teste autorizado e identificação do elemento são necessários.
- Bump, Rec, Special e Ability não foram adicionados: não foi possível confirmar os identificadores aceitos pelo jogo nem uma interface oficial para reconfigurá-los. Não é seguro presumir que os rótulos da tela sejam os identificadores de ação.
- A arquitetura permanece híbrida. A limpeza foi antecipada, mas não há garantia de que uma reinicialização durante qualquer callback assíncrono ou uma falha do executor limpe todas as rotinas. A eliminação completa da janela antiga exige migração mais ampla.
- As opções dependentes aparecem com uma transição discreta e são ocultadas sem animação; o padrão ainda não foi estendido a todas as outras funcionalidades.
- A posição do HUD é escolhida entre esquerda, centro e direita no topo, não por arraste livre. Os ícones usam símbolos de texto, cuja renderização deve ser conferida no dispositivo.
- A integração atual com o jogo e os remotes existentes não foi confirmada como oficialmente suportada. Não foi feito teste prático nem medição real de desempenho.

## Testes recomendados

1. Executar duas vezes durante a seleção de idioma, consulta de acesso, inicialização e depois do descarregamento; conferir janelas, notificações, conexões e rotinas.
2. Testar Anti-Lag ao trocar de mapa, alterar cenário e descarregar; carregar um perfil antigo com a opção de cenário ativada.
3. Verificar hover, clique e confirmação de Rollback e Rejoin, sem confirmar a ação até verificar o diálogo.
4. Alternar RGB e gradiente, editar cores e velocidade, salvar e carregar perfil; verificar alturas e rolagem em tela pequena.
5. Testar HUD com apenas FPS e Ping, todas as opções e nenhuma; mudar tamanho, transparência, posição e ícones e salvar perfil.
6. Com monitoramento real de ping, testar oscilações e latência sustentada, timeout, X, clique fora, janela minimizada e descarregamento.
7. Conferir botão do Discord quando a área de transferência estiver disponível e indisponível; testar teclas maiúsculas, minúsculas, inválidas, duplicadas e conflitantes.
