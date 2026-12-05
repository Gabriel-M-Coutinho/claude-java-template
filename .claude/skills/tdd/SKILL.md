---
name: tdd
description: Use ao implementar qualquer funcionalidade ou correção de bug em Java, antes de escrever código de produção. Define o ciclo red → green → refactor do projeto.
---

# TDD no projeto

## 0. Ponto de partida
Rode a suíte de testes (comando na seção "Comandos" do `CLAUDE.md`). Anote o resultado.
- Tudo verde → siga.
- Algo já vermelho → **pare e avise o usuário**. Não misture o seu trabalho com uma falha antiga.

## 1. RED: escreva o teste que falha
- Um comportamento por teste. Nome: `metodo_quandoCondicao_deveResultado`.
- Coloque o teste no espelho do pacote: `src/main/java/com/empresa/pedido/PedidoService.java` → `src/test/java/com/empresa/pedido/PedidoServiceTest.java`.
- Rode só esse teste: `./gradlew test --tests 'com.empresa.pedido.PedidoServiceTest'` (Gradle) ou `./mvnw test -Dtest=PedidoServiceTest` (Maven).
- **Confirme que falhou pelo motivo certo.** Se a falha for de compilação, crie só a assinatura do método (retornando `null`/lançando `UnsupportedOperationException`) e rode de novo. O teste tem que falhar na asserção.
- Se passou de primeira, o teste não prova nada: revise.

## 2. GREEN: código mínimo
- Escreva o mínimo para o teste passar. Nada de "já que estou aqui".
- Rode o teste da classe e, em seguida, **a suíte toda**.

## 3. REFACTOR
- Com tudo verde, melhore nomes, remova duplicação, extraia métodos.
- Rode a suíte depois de cada refatoração.

## Correção de bug
1. Escreva primeiro o teste que **reproduz o bug** (precisa falhar).
2. Corrija.
3. O teste fica para sempre como proteção contra regressão.

## Qual tipo de teste usar
| Alvo | Ferramenta |
|---|---|
| Regra de negócio (Service) | JUnit 5 + Mockito, sem Spring (rápido) |
| Endpoint (Controller) | `@WebMvcTest` + `MockMvc` + `@MockitoBean` no service |
| Consulta/Repository | `@DataJpaTest` (H2 ou Testcontainers) |
| Fluxo completo | `@SpringBootTest` (use pouco, é lento) |

## Proibido
- `@Disabled`, apagar teste, trocar `assertEquals` por algo mais fraco, `catch` vazio para o teste passar.
- Alterar o teste para casar com um código errado. Se você acha que o **teste** está errado, explique ao usuário antes.
