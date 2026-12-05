---
name: reuse-check
description: Use antes de criar uma classe, método utilitário, DTO, validação, exceção ou query nova, para verificar se algo equivalente já existe no projeto.
---

# Já existe algo que faz isso?

Objetivo: achar código equivalente **sem varrer o projeto inteiro**. Busque do mais barato ao mais caro e pare assim que tiver a resposta.

## 1. Lugar óbvio (sempre)
- O pacote da própria feature (ex.: `pedido/`, `cliente/`).
- Os pacotes compartilhados: `config/`, `security/` e qualquer `util/` ou `common/`.
- A seção "Estrutura" do `CLAUDE.md`, que lista os reutilizáveis importantes.

## 2. Busca por intenção (grep)
Busque por **palavras do que a coisa faz**, não pelo nome que você daria:
- Verbos e substantivos: `format`, `parse`, `valid`, `cpf`, `email`, `slug`, `hash`, `token`, `date`.
- Tipo de retorno e parâmetros: `LocalDate`, `BigDecimal`, `Optional<User>`.
- Para query: `findBy`, `existsBy`, `@Query` no repository da entidade.
- Para exceção: `extends RuntimeException`, `ResponseStatusException`.

Use o Grep com `-i` em `src/main/java`. Duas ou três buscas costumam bastar.

## 3. Biblioteca antes de código próprio
Antes de escrever utilitário, confirme que o Java, o Spring ou uma dependência já presente não resolve:
`String.isBlank`, `Objects.requireNonNullElse`, `java.time`, `StringUtils` do Spring, Bean Validation (`@Email`, `@Pattern`)...

## 4. Projeto grande
Se as buscas acima trouxerem resultados demais, delegue ao subagente **Explore** e peça só a conclusão ("existe algo que valida CPF? onde?").

## Decisão
- **Existe e serve:** reutilize.
- **Existe quase:** estenda ou generalize, cobrindo com teste, em vez de duplicar.
- **Não existe:** crie no lugar certo. Se for reutilizável, adicione uma linha na seção "Estrutura" do `CLAUDE.md`.

Diga ao usuário, em uma linha, o que encontrou ("reutilizei `X`" ou "não havia nada equivalente, criei `Y`").
