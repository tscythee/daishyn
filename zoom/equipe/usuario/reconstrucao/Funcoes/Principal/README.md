# Principal — extrações para revisão

Os arquivos `.lua.txt` são recortes fiéis da source, não módulos executáveis. `MaxCharge` e `MaxServe` compartilham o mesmo hook e por isso incluem o mesmo bloco; o registro dos toggles está em `GUI/Registro-original-das-abas.lua.txt`. O Pés de Chumbo está nesta pasta porque foi registrado na aba Principal da source anterior. As dependências de cada trecho e o hash da origem estão no cabeçalho.

O hook de Max Charge está sob investigação após relatos de C stack overflow e falhas de controle. Não foi validado para reutilização. A migração de cada opção requer isolamento, injeção das dependências, limpeza e teste.
