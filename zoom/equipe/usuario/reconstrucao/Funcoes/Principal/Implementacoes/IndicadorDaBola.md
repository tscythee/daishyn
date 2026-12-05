# Hitbox da bola

Origem: bloco `HB` da source `daishyn-zoom.lua` da área de trabalho. A implementação reconstruída cria esferas locais ancoradas em modelos `CLIENT_BALL_<número>`, acompanha uma BasePart e permite ajustar raio, cor e transparência. Os eventos e as esferas são removidos ao desligar ou descarregar.

Como na source anterior, a esfera usa CanCollide desativado e CanTouch/CanQuery ativados. A equivalência do alcance e sua interação com o jogo não foram confirmadas. A seleção da primeira BasePart pode depender da estrutura do jogo; testar troca, recriação e remoção da bola. Cor e tamanho não são salvos nesta etapa.

Não usa hook ou remotes diretamente. A análise sintática não comprova funcionamento no Roblox ou executor.
