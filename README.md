# Padrão Claude Code para projetos Java

Regras e automações para o Claude programar em Java **sem quebrar nada**: TDD, testes automáticos ao final de cada tarefa, reaproveitamento de código e proteção de segredos.

## O que tem aqui

| Arquivo | O que faz | Tipo |
|---|---|---|
| `CLAUDE.md` | Regras e convenções do projeto, lidas pelo Claude em toda sessão | orientação |
| `.claude/hooks/run-tests.sh` | Ao final de cada tarefa roda os testes; se falharem, **impede o Claude de encerrar** e mostra o erro para ele corrigir | **obrigatório** |
| `.claude/hooks/protect-files.sh` | Bloqueia ler ou editar `.env`, chaves e migrações Flyway já existentes | **obrigatório** |
| `.claude/hooks/guard-bash.sh` | Bloqueia `cat .env`, `push --force`, `reset --hard`, `git add .`, commit na `main` e pular testes | **obrigatório** |
| `.claude/skills/tdd` | Passo a passo do ciclo red → green → refactor | orientação |
| `.claude/skills/reuse-check` | Como procurar código existente sem varrer o projeto todo | orientação |
| `.claude/skills/nova-feature` | Ordem e checklist para criar CRUD/endpoint no Spring Boot | orientação |
| `.claude/commands/revisar.md` | Comando `/revisar`: revisa o diff antes do commit | sob demanda |
| `install.sh` | Copia o padrão para um projeto | — |

**Orientação** é o que o Claude lê e normalmente segue. **Obrigatório** é executado pelo Claude Code: o modelo não tem como ignorar.

## Instalar em um projeto

```bash
./install.sh ~/Documentos/meu-projeto
```

Depois, edite o `CLAUDE.md` do projeto (nome, comandos, estrutura). Requer `jq`.
Ao abrir o Claude Code no projeto pela primeira vez, ele pede para você aprovar os hooks.

## Como funciona o hook de testes

1. O Claude termina a tarefa e tenta encerrar.
2. O hook roda `./gradlew test` (ou Maven). Se o código não mudou desde a última vez que passou, ele não roda de novo.
3. Se falhar, o Claude recebe só o **resumo** do erro (teste, esperado × obtido, linha) e continua trabalhando.
4. Após 3 tentativas sem sucesso, ele para e pede ajuda, em vez de ficar em loop.

## Ajustes comuns

- **Testes muito lentos:** troque, em `run-tests.sh`, `./gradlew test` por uma task só de testes unitários.
- **Liberar um bloqueio:** edite o `case` correspondente em `protect-files.sh` ou `guard-bash.sh`.
- **Preferências só suas:** use `.claude/settings.local.json` (fica fora do git).
