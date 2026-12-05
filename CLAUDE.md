# <NOME DO PROJETO>

<!-- Uma ou duas frases: o que é o sistema e para quem. -->

## Comandos
<!-- Apague o bloco do build que o projeto NÃO usa. -->
**Gradle**
- Todos os testes: `./gradlew test`
- Um teste: `./gradlew test --tests 'pacote.ClasseTest'`
- Compilar rápido: `./gradlew compileJava compileTestJava`
- Rodar a app: `./gradlew bootRun`

**Maven**
- Todos os testes: `./mvnw test`
- Um teste: `./mvnw test -Dtest=ClasseTest`
- Compilar rápido: `./mvnw test-compile`
- Rodar a app: `./mvnw spring-boot:run`

## Estrutura
Organizado **por feature** (ex.: `pedido/`, `cliente/`): cada pasta tem Controller, Service, Repository, entidade e DTOs.
Código compartilhado: `config/` (configuração, tratamento de erro), `security/`, `common/`.
<!-- Ajuste ao projeto. Liste aqui os utilitários/serviços reutilizáveis importantes, uma linha cada, ex.:
- `common/DocumentoValidator` — valida CPF/CNPJ
- `config/ApiExceptionHandler` — converte exceções em respostas HTTP -->

## Fluxo de trabalho (obrigatório)
1. **Antes de alterar:** rode os testes. Se algo já falha, avise o usuário antes de mexer.
2. **TDD:** teste que falha → código mínimo para passar → refatorar. Detalhes: skill `tdd`.
3. **Antes de criar classe ou método:** procure se já existe (skill `reuse-check`).
4. **Mudança grande** (feature nova, mais de 3 arquivos): mostre um plano curto antes de codar.
5. Os testes rodam automaticamente ao final (hook). Se falharem, corrija antes de encerrar.

## Regras invioláveis
- Nunca apague, desabilite (`@Disabled`) ou enfraqueça um teste para fazê-lo passar.
- Nunca leia, edite ou commite `.env` ou outros segredos. Variável nova → `.env.example` sem valor.
- Nunca altere uma migração de banco (Flyway/Liquibase) que já existe: crie a próxima versão.
- Não adicione dependências no build sem perguntar.

## Convenções Java
- Injeção de dependência **pelo construtor** (campos `private final`), sem `@Autowired` em campo.
- DTOs como `record`. Controller nunca devolve entidade JPA, só DTO.
- Validação com Bean Validation nos DTOs (`@Valid`).
- Erros: lance exceções; o `@RestControllerAdvice` converte para HTTP.
- Nomes: classes `PascalCase`, métodos e campos `camelCase`, constantes `UPPER_SNAKE`.
- REST: recurso no plural, verbo HTTP faz a ação (`POST /pedidos`, `GET /pedidos/{id}`).
- Métodos curtos, com uma responsabilidade cada. Sem código comentado nem `System.out`.

## Testes
- **Service:** teste unitário com JUnit 5 + Mockito (`@ExtendWith(MockitoExtension.class)`).
- **Controller:** `@WebMvcTest` + MockMvc (valida status, JSON e validação).
- **Repository/consulta:** `@DataJpaTest` (H2 em memória ou Testcontainers).
- Nome: `metodo_quandoCondicao_deveResultado`. Estrutura Arrange / Act / Assert.
- Cada bug corrigido ganha um teste que o reproduz.

## Git
- Nunca commite direto na `main`: branch `feature/...` ou `fix/...`.
- Commits só quando o usuário pedir. Mensagem no padrão Conventional Commits (`feat:`, `fix:`, `test:`, `refactor:`).
- Adicione os arquivos pelo nome (`git add arquivo`), nunca `git add .`.
