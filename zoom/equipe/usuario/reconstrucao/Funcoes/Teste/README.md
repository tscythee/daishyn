# Teste isolado das três funções

A aba Teste usa `sistemas.lua` e inicia com os toggles desligados. Pés de Chumbo usa G no ar; nesta revisão usa a lógica da DaishynV8: metadados, efeito, `Jump.stop`, `IsBusy` e queda por velocidade. O encerramento também tenta limpar IsBusy ao desativar ou descarregar; isso adapta a limpeza original e pode interferir com o estado nativo do jogo.

Max Charge usa os campos da V8 (`Charge`, `SpecialCharge`, `HoldDuration` e `CustomClient.HoldDuration`) e altera a tabela original. Continua usando hook global; a instalação filtra o objeto e a remoção é tentada no desligamento, diferentes da V8 original. O hook de passagem já esteve associado a stack overflow no teste anterior; não há garantia de que a V8 resolva. Auto Shift permanece com atraso fixo de 30 ms, sem indicador nativo.

Não testado em Roblox/executor. Execute em sessão limpa, teste uma opção por vez e reinicie o Roblox se o problema aparecer ou o hook não puder ser removido. Nenhuma função é salva automaticamente. A versão completa e a main não foram alteradas.
