#!/usr/bin/env bash
# Hook "Stop": roda os testes quando o Claude tenta encerrar a tarefa.
#  - Testes passaram  -> exit 0 (deixa encerrar)
#  - Testes falharam  -> exit 2 + resumo do erro no stderr (o Claude lê e corrige)
#  - Sem mudança no código desde o último verde -> não roda de novo (economiza tempo)
#  - 3 tentativas seguidas falhando -> libera e pede ajuda ao usuário

set -u
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

input=$(cat)
state_dir=".claude/.state"
mkdir -p "$state_dir"
tries_file="$state_dir/test-tries"
green_file="$state_dir/last-green"
MAX_TRIES=3

# --- Descobre o comando de teste ---------------------------------------------
if [ -x ./gradlew ]; then
  test_cmd=(./gradlew test --console=plain)
  watch=(src build.gradle build.gradle.kts settings.gradle settings.gradle.kts)
elif [ -x ./mvnw ]; then
  test_cmd=(./mvnw -q -B test)
  watch=(src pom.xml)
elif [ -f pom.xml ] && command -v mvn >/dev/null; then
  test_cmd=(mvn -q -B test)
  watch=(src pom.xml)
else
  exit 0 # não é projeto Java com build conhecido
fi

# --- Pula se nada mudou desde a última execução verde ------------------------
fingerprint() {
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    {
      git rev-parse HEAD 2>/dev/null
      git diff HEAD -- "${watch[@]}" 2>/dev/null
      git ls-files --others --exclude-standard -- "${watch[@]}" 2>/dev/null |
        while read -r f; do echo "$f"; cat "$f"; done
    } | sha1sum | cut -d' ' -f1
  else
    find "${watch[@]}" -type f -newer "$green_file" 2>/dev/null | head -1
  fi
}
fp=$(fingerprint)
if [ -f "$green_file" ] && [ -n "$fp" ] && [ "$fp" = "$(cat "$green_file")" ]; then
  rm -f "$tries_file"
  exit 0
fi

# --- Controle de tentativas (evita loop infinito) ----------------------------
if [ "$(echo "$input" | jq -r '.stop_hook_active // false' 2>/dev/null)" = "true" ]; then
  n=$(( $(cat "$tries_file" 2>/dev/null || echo 0) + 1 ))
else
  n=1
fi
echo "$n" > "$tries_file"

# Já recebeu o "PARE" e explicou ao usuário: deixa encerrar.
# (o contador zera na próxima mensagem do usuário, quando stop_hook_active volta a false)
if [ "$n" -gt $((MAX_TRIES + 1)) ]; then
  exit 0
fi

# --- Roda os testes ----------------------------------------------------------
out=$("${test_cmd[@]}" 2>&1)
status=$?

if [ $status -eq 0 ]; then
  echo "$fp" > "$green_file"
  rm -f "$tries_file"
  exit 0
fi

if [ "$n" -gt "$MAX_TRIES" ]; then
  echo "Os testes continuam falhando após $MAX_TRIES tentativas. PARE: explique ao usuário o que está falhando e o que você já tentou, e peça orientação." >&2
  exit 2
fi

# Resumo curto do erro (a saída completa do Gradle/Maven encheria o contexto)
summary=$(echo "$out" | grep -E \
  "FAILED|\[ERROR\]|error:|\.java:[0-9]+|Exception|Error:|expected|but was|Caused by|at [a-z][a-z0-9_]*\.[a-z]" \
  | grep -vE "at (org\.junit|org\.gradle|java\.base|jdk\.|sun\.|org\.apache\.maven)" \
  | head -50)
[ -z "$summary" ] && summary=$(echo "$out" | tail -40)

{
  echo "TESTES FALHARAM (tentativa $n de $MAX_TRIES). Você não pode encerrar com testes quebrando."
  echo "Corrija o CÓDIGO. Só altere o teste se ele estiver comprovadamente errado — e explique por quê."
  echo "Nunca use @Disabled, nunca apague testes, nunca enfraqueça asserções."
  echo "---"
  echo "$summary"
} >&2
exit 2
