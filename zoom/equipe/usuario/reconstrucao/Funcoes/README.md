# Funções e opções da source anterior

A organização é por área de registro da interface: Principal, Personagem, Visuais, Bola, Ferramentas, Personalização e Configurações. Em `Opcoes/`, cada `.lua.txt` contém o trecho de registro do controle, título/ID, callback e linha de origem extraídos da source `b3bce3b`. Foram encontrados 147 registros com título ou ID. A classificação é baseada na ordem dos blocos da source; algumas abas auxiliares e controles criados dinamicamente podem precisar de revisão manual.

Os registros de opção referenciam estados e rotinas declarados em outros pontos; não são funções autônomas nem verificações de funcionamento. Os recortes operacionais iniciais de MaxCharge, MaxServe e Pés de Chumbo estão em `Principal/`. Em `Sistemas/Referencia/`, os blocos originais foram preservados para consulta e extração das demais implementações. A source completa permanece intacta. A separação em módulos realmente reutilizáveis, auditoria de cada função e testes ainda não foram concluídos.

A implementação do Max Charge está sob investigação devido a travamentos relatados; o recorte antigo não deve ser entendido como correção.
