# Repescagem da aba Principal na GUI existente

## Base e escopo

Base `zoom/equipe/usuario/daishyn-zoom.lua`, da branch exclusiva `trabalho/zoom-usuario`. Não é a GUI separada em `reconstrucao/GUI`. O código já registra a aba Principal e as outras abas na janela existente; a revisão preserva as mesmas abas, 98 IDs explícitos e caminhos de configuração. Nenhuma interface nova foi criada por esta revisão.

## GUI e vínculos

A janela `DaishynZoomDemo` é criada em `buildV2Shell`. `UI.tab` monta os controles nas páginas da janela e destrói o placeholder correspondente; os grupos auxiliares de `BallPage` são transferidos e a página auxiliar é destruída no final. Há uma ScreenGui separada para falhas de inicialização, o que não comprova uma segunda janela normal em execução. Componentes e helpers antigos são reutilizados pela janela existente; reutilização de código não prova uma interface paralela. Não foi possível verificar a memória do cliente ou todas as situações de erro/reexecução.

## Revisão por bloco

- **Especiais e Saque:** as referências aos remotes eram procuradas uma vez durante a inicialização; agora são procuradas quando cada função é ligada, com recusa se ausente ou de tipo incompatível. A cadeia de hook e a cópia dos argumentos foram mantidas. Os testes do usuário associam ativação/hook a travamentos e stack overflow; a origem ainda não está confirmada nem foi corrigida comprovadamente.
- **Hitbox:** a esfera dependia de uma primeira tentativa pouco depois da criação do modelo; se uma BasePart aparecesse depois, a esfera podia não ser criada. Adicionado observador por modelo que tenta novamente quando peças aparecem, com descarte dos observadores ao desligar/descarregar. As propriedades de toque e consulta da esfera não foram mudadas.
- **Pés de Chumbo:** uma chamada antiga de Heartbeat já agendada podia atingir `lfStop()` após uma nova geração de queda e desconectar a conexão atual. Uma geração antiga agora retorna sem parar a nova. A força, os metadados e o efeito foram preservados; o comportamento em partida e a interação com Max Charge não foram comprovados.
- **ESP de Pulo / cor / só contorno:** adicionada limpeza de referências dos jogadores que saem e verificação de vida antes de destacar. Demais filtros e valores preservados.
- **Linhas de direção e movimento / filtros / cores / espessuras / distâncias:** as partes passam para a câmera atual se ela for substituída; sem câmera disponível, não são criadas. Filtros e opções existentes preservados.
- **Anti-Lag e categorias:** a restauração de sombras e de qualidade agora evita sobrescrever um valor alterado posteriormente, quando identificável. A restauração por categoria de objetos e o sistema de cenário compartilhado continuam dependentes de validação em jogo; valores coincidentes não distinguem quem os definiu.
- **Ultra Fast Mode:** revisado o fluxo existente: usa `ChangeSetting` e explicitamente informa que o estado real não é confirmado. Não se verificou o contrato do servidor e não foi alterado.

## Validação e limites

Análise sintática Luau da source completa; comparação automática dos 98 IDs e das 10 chamadas UI.tab com a versão anterior; revisão estática dos caminhos novos de ativação, troca de câmera e desligamento. Não houve execução no Roblox, executor ou análise de rede. Os controles da aba foram mantidos, mas não foram validados individualmente em tempo de execução. O conflito global de Max Charge continua aberto; a presença do código não significa correção funcional ou compatibilidade com o executor. A auditoria integral de cada sistema e da GUI ainda não está concluída.
