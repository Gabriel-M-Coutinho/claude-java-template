---
description: Revisa as alterações atuais (git diff) antes do commit
---

Revise as alterações não commitadas deste projeto (`git status` e `git diff HEAD`).

Verifique e reporte em uma lista curta, do mais grave ao menos grave:
1. **Testes:** todo comportamento novo ou alterado tem teste? Algum teste foi apagado, desabilitado ou enfraquecido?
2. **Bugs:** null, campos obrigatórios não preenchidos, transação faltando, query N+1, tratamento de erro.
3. **Segurança:** segredo no código, endpoint sem proteção, entidade exposta, validação faltando.
4. **Duplicação:** algo novo que já existia no projeto (aplique a skill `reuse-check`).
5. **Convenções do CLAUDE.md:** injeção por construtor, DTO record, nomes, REST.

Depois rode a suíte de testes (comando no `CLAUDE.md`) e informe o resultado.
Não altere nada: só aponte. Ao final, sugira uma mensagem de commit no padrão Conventional Commits.
