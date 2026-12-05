# Teste isolado das três funções

O arquivo `sistemas.lua` retorna uma fábrica usada exclusivamente pela aba Teste da GUI reconstruída. Os toggles começam desligados e não são salvos. Pés de Chumbo é acionado com G enquanto estiver no ar; usa valores padrão da source anterior, sem o efeito visual e sem carregar metadados do jogo. Auto Shift usa atraso fixo de 30 ms e restaura AutoRotate; o indicador azul do botão nativo ainda não foi integrado.

Max Charge usa o mesmo princípio do Zoom anterior: hook global para Interact/Spike, com cópia da tabela. É experimental: há relatos anteriores de C stack overflow e travamento quando hooks foram instalados. Não ativa automaticamente. Caso apresente problemas, desative o toggle, descarregue e reinicie o Roblox se necessário. A remoção é tentada somente se o hook continuar sendo o atual; um hook posterior pode impedir a remoção. Se o executor não oferecer as funções ou Interact não existir, a ativação é recusada.

Revisão estática e análise sintática não demonstram compatibilidade; nenhum teste em Roblox ou executor foi executado. A versão completa e a main não foram alteradas. Teste em sessão limpa e cada função separadamente antes de combiná-las.
