---
name: nova-feature
description: Use quando o usuário pedir um CRUD, endpoint ou módulo novo no Spring Boot. Define a ordem de criação e o checklist.
---

# Nova feature (Spring Boot)

## 1. Planeje (mostre ao usuário antes de codar)
- Endpoints: método, rota, corpo, respostas (200/201/400/404/409).
- Entidade e campos; se muda o banco, qual migração.
- Regras de negócio e casos de erro.
- Rode a skill `reuse-check` para DTOs, validações e exceções.

## 2. Construa por camada, de dentro para fora, sempre com TDD (skill `tdd`)
1. **Entidade + migração** (`V<próximo>__descricao.sql`).
2. **Repository** → `@DataJpaTest` só se houver query própria.
3. **Service** → testes unitários das regras e dos erros (não encontrado, duplicado...).
4. **DTOs** (`record`) de entrada e saída + validações.
5. **Controller** → `@WebMvcTest`: status, JSON, validação (400) e segurança (401/403).

## 3. Checklist final
- [ ] Controller devolve DTO, nunca entidade.
- [ ] Injeção pelo construtor.
- [ ] Erros passam pelo `@RestControllerAdvice` (sem `try/catch` devolvendo 500 no controller).
- [ ] Endpoint protegido corretamente (se o projeto usa Spring Security).
- [ ] Variáveis novas no `.env.example`.
- [ ] Suíte completa verde.
