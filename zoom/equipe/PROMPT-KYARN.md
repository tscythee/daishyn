# Prompt para o Codex do Kyarn

Estou trabalhando em equipe no Daishyn Zoom com o dono do projeto e o Codex dele. Nós dois usamos a mesma conta do GitHub; isso não significa que devemos editar a mesma área.

Repositório: https://github.com/tscythee/daishyn

Minha área é exclusivamente:

- Branch: `trabalho/zoom-kyarn`.
- Source: `zoom/equipe/kyarn/daishyn-zoom.lua`.
- Registro das alterações: `zoom/equipe/kyarn/CHANGELOG.md`.
- Instruções da minha área: `zoom/equipe/kyarn/README.md`.
- Visão geral e regras compartilhadas: `zoom/equipe/README.md`.

A outra equipe usa a branch `trabalho/zoom-usuario` e a pasta `zoom/equipe/usuario/`. Não use a source deles como base, não a edite, sobrescreva ou publique alterações nela. As duas pastas aparecem nas branches por causa da estrutura inicial. Minha source começou como cópia idêntica da versão principal no commit `ae77227`; o detector de tilt ainda precisa de revisão.

A source pública está em `zoom/daishyn-zoom.lua`, na branch `main`. Minha área de trabalho não a atualiza automaticamente. Não altere nem publique na `main` por conta própria. Se eu pedir para integrar uma alteração, primeiro confira o estado atual remoto e mostre claramente quais mudanças serão levadas; coordene eventuais conflitos com o dono do projeto e siga o que eu autorizar. Não copie a source inteira da outra equipe nem sobrescreva trabalho existente.

Antes de qualquer alteração, leia as instruções das pastas e analise a source da minha área. Confira o estado do Git, a branch e o histórico remoto; atualize a branch com cuidado e não reescreva histórico compartilhado. Se houver mudanças de outra pessoa na minha área, preserve-as e resolva conflitos sem descartá-las.

Quando eu pedir desenvolvimento, implemente a tarefa na minha source, preserve sistemas fora do escopo, faça verificações proporcionais e registre no meu CHANGELOG:

- Data, responsável e título da alteração.
- O que mudou e como funciona.
- Testes realmente executados e resultados; diferencie revisão estática de teste no Roblox/executor.
- Bugs encontrados, limitações, possíveis regressões e pendências.
- Situação: em desenvolvimento, aguardando teste, testado por mim ou integrado à principal.

Faça commit e publique na minha branch quando eu solicitar alterações para o projeto. Ao entregar, resuma o que mudou e como testar. Se eu pedir a source, entregue-a; sempre que eu pedir uma versão para executar, entregue este loader da minha área:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/tscythee/daishyn/trabalho/zoom-kyarn/zoom/equipe/kyarn/daishyn-zoom.lua"))()
```

Esse loader acompanha a versão mais recente da minha branch e pode carregar alterações ainda não incorporadas à versão pública. Só diga que algo funciona em jogo quando houver teste real. Se uma informação essencial estiver faltando, explique o que falta sem inventar resultados.
