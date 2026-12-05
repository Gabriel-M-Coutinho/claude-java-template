#!/usr/bin/env bash
# Hook "PreToolUse" (Bash): bloqueia comandos perigosos ou que vazam segredos.

cmd=$(jq -r '.tool_input.command // empty')
[ -z "$cmd" ] && exit 0

block() { echo "Bloqueado: $1" >&2; exit 2; }

# Segredos via shell (cat .env, source .env, etc.) — .env.example é liberado
if echo "$cmd" | grep -qE '(^|[[:space:]/])\.env(\.[a-zA-Z0-9_]+)?([[:space:]]|$|;|\|)' &&
   ! echo "$cmd" | grep -qE '\.env\.(example|sample|template)'; then
  block "o comando acessa um arquivo .env (segredos). Use o .env.example."
fi

# Git destrutivo
echo "$cmd" | grep -qE 'git\s+push\s+.*(--force|-f\b)' && block "git push --force. Peça ao usuário."
echo "$cmd" | grep -qE 'git\s+reset\s+--hard'          && block "git reset --hard descarta trabalho. Peça ao usuário."
echo "$cmd" | grep -qE 'git\s+clean\s+-[a-zA-Z]*f'      && block "git clean apaga arquivos não versionados. Peça ao usuário."
echo "$cmd" | grep -qE 'git\s+(add\s+(-A|--all|\.)|commit\s+-a)' \
  && block "não use 'git add .'/-A: adicione os arquivos pelo nome, para não commitar segredos ou lixo por acidente."

# Commit direto na main/master
if echo "$cmd" | grep -qE 'git\s+commit'; then
  branch=$(git -C "${CLAUDE_PROJECT_DIR:-.}" branch --show-current 2>/dev/null)
  case "$branch" in main|master) block "commit direto na '$branch'. Crie uma branch (feature/..., fix/...)." ;; esac
fi

# Pular testes
echo "$cmd" | grep -qE '(-x\s+test|-DskipTests|-Dmaven\.test\.skip)' \
  && block "não pule os testes. Se um teste falha, corrija-o."

# Apagar coisas grandes
echo "$cmd" | grep -qE 'rm\s+-[a-zA-Z]*r[a-zA-Z]*\s+(/|~|\$HOME|\.|src)(\s|/?$)' && block "rm -r em diretório crítico."

exit 0
