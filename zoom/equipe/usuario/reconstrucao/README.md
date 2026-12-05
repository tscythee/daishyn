# Reconstrução do Daishyn Zoom

A interface é extraída da janela principal do Daishyn Zoom da área do usuário, isolada dos módulos de jogo, autenticação e persistência. As opções de jogo apresentadas são demonstrações sem efeito no jogo. A página inicial usa os indicadores reais já existentes na janela original.

Em Configurações > Organização da interface, ative o modo cards para organizar seções em duas colunas quando houver espaço; desative para a lista original. A escolha e os controles demonstrativos duram apenas a sessão. O modo cards muda a disposição dos mesmos componentes, sem criar outra GUI.

Ainda não houve validação em Roblox ou executor. Testar especialmente escala e coluna única no celular, rolagem, pesquisa, navegação, reexecução, Right Control e descarregamento. A autenticação e as funções operacionais serão migradas em etapas posteriores.

Organização: `GUI/` contém a implementação visual e os IDs utilizados; `Sistemas/` e `Funcoes/` estão preparados para a migração gradual. A entrada `interface.lua` carrega `GUI/interface.lua` da mesma branch; requer conexão para as duas leituras. Nesta etapa a implementação da GUI continua em um único arquivo.
