#!/usr/bin/env bash
# Hook "PreToolUse" (Read/Edit/Write): impede o Claude de ler ou alterar arquivos sensíveis.
# exit 2 = bloqueia a ação e mostra o motivo ao Claude.

input=$(cat)
file=$(echo "$input" | jq -r '.tool_input.file_path // .tool_input.path // empty')
[ -z "$file" ] && exit 0
name=$(basename "$file")

# Exemplos/modelos são liberados
case "$name" in
  .env.example|.env.sample|.env.template) exit 0 ;;
esac

# Segredos: nem ler, nem escrever
case "$name" in
  .env|.env.*|*.pem|*.key|*.p12|*.jks|*.keystore|id_rsa*|id_ed25519*|credentials*.json)
    echo "Bloqueado: '$name' pode conter segredos. Não leia nem edite. Se precisar de uma variável nova, adicione-a no .env.example (sem valor) e peça ao usuário para preencher o .env." >&2
    exit 2 ;;
esac

# Arquivos que só devem ser alterados de propósito
tool=$(echo "$input" | jq -r '.tool_name // empty')
if [ "$tool" != "Read" ]; then
  case "$file" in
    */db/migration/V*__*.sql)
      # migração JÁ existente não pode mudar (Flyway quebra o checksum); criar nova é ok
      if [ -f "$file" ]; then
        echo "Bloqueado: migrações Flyway já aplicadas não podem ser alteradas. Crie uma nova migração (próximo número de versão)." >&2
        exit 2
      fi ;;
    */gradle/wrapper/*|*/.mvn/wrapper/*)
      echo "Bloqueado: não altere o wrapper do build. Peça ao usuário se for realmente necessário." >&2
      exit 2 ;;
  esac
fi
exit 0
