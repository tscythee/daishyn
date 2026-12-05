# Indicador visual da bola

Origem conceitual: bloco `HB` da source de trabalho, `daishyn-zoom.lua`, versão b3bce3b. Implementação reescrita e independente em `IndicadorDaBola.lua`.

A source anterior cria uma esfera ancorada em cada modelo `CLIENT_BALL_<número>`, acompanha uma peça da bola e remove a esfera ao desligar. A esfera antiga desativa CanCollide, mas não CanTouch ou CanQuery; não foi possível confirmar se algum comportamento do jogo dependia disso.

Esta implementação é apenas um indicador local: desativa colisão, toque e consultas; tamanho fixo de 5 studs de raio e cor laranja. Não amplia alcance nem modifica propriedades da bola original. Observa modelos e peças adicionados/removidos e desconecta eventos e remove as esferas ao desligar ou descarregar.

Não usa autenticação, remotes ou hook. Não pretende representar uma hitbox funcional; tamanho, cor, persistência e outros controles ainda não foram integrados. A escolha da primeira BasePart, a substituição da bola e a sincronização devem ser testadas no jogo. A análise sintática não verifica execução ou desempenho no executor.
