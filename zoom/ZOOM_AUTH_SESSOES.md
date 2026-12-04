# Sessões do Zoom Auth: trabalho necessário no backend

A API atualmente consultada pelo cliente é `GET /v1/access/<userId>` e retorna o UserId e um booleano de autorização. O repositório do serviço não está disponível neste projeto. O cliente continua consultando a API a cada execução: nenhum arquivo local é tratado como prova de autorização.

Para implementar sessões de fato, o backend e o processo de verificação do Discord precisam definir e implementar em conjunto:

- Comprovação de que quem solicita a sessão controla a conta Roblox associada ao UserId. Um UserId fornecido pelo cliente, por si só, não comprova identidade. A viabilidade dessa comprovação no executor precisa ser avaliada; não embutir segredo de assinatura no script público.
- Emissão de credencial curta assinada no servidor, com identificador de sessão, UserId, emissor, público, emissão e expiração. O servidor deve validar assinatura e dados de identidade, inclusive na renovação.
- Renovação autenticada e rotação de credenciais, armazenamento local limitado às capacidades do executor e tratamento seguro de arquivos inacessíveis ou corrompidos. Não registrar tokens em logs ou na interface.
- Revogação de sessão e de conta no servidor, checagem de revogação na renovação e um limite explícito de validade para credenciais já emitidas. Sem contato com o servidor não é possível garantir revogação imediata.
- Respostas distintas e documentadas para conta não autorizada, sessão expirada ou revogada, erro de rede, limite de requisições e indisponibilidade. Aplicar timeout e nova tentativa controlada.
- Contrato versionado dos endpoints, testes de assinatura, expiração, rotação, revogação, indisponibilidade e troca de conta. O cliente só deve aproveitar uma sessão após as garantias de identidade e verificação estarem implementadas.

A implementação atual apenas mantém a tela de verificação oculta durante a primeira consulta, evita requisições simultâneas pelo botão e permite nova tentativa depois de falha. Ela não implementa cache de autorização nem garante funcionamento offline.
