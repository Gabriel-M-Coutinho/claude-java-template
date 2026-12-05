#!/usr/bin/env bash
# Instala o padrão Claude em um projeto Java existente.
# Uso: ./install.sh /caminho/do/projeto
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
dest="${1:?Uso: ./install.sh /caminho/do/projeto}"
dest="$(cd "$dest" && pwd)"

command -v jq >/dev/null || { echo "Instale o jq primeiro (sudo dnf install jq)."; exit 1; }

mkdir -p "$dest/.claude"
cp -r "$src/.claude/hooks" "$src/.claude/skills" "$src/.claude/commands" "$dest/.claude/"
chmod +x "$dest/.claude/hooks/"*.sh

if [ -f "$dest/.claude/settings.json" ]; then
  echo "! $dest/.claude/settings.json já existe: não sobrescrevi. Junte manualmente com $src/.claude/settings.json"
else
  cp "$src/.claude/settings.json" "$dest/.claude/"
fi

if [ -f "$dest/CLAUDE.md" ]; then
  echo "! CLAUDE.md já existe: não sobrescrevi. Modelo em $src/CLAUDE.md"
else
  cp "$src/CLAUDE.md" "$dest/"
  echo "-> Edite o CLAUDE.md: nome do projeto, comandos e estrutura."
fi

# Itens que não devem ir para o git
gi="$dest/.gitignore"
touch "$gi"
for line in ".claude/.state/" ".claude/settings.local.json" ".env" ".env.*" "!.env.example"; do
  grep -qxF -- "$line" "$gi" || echo "$line" >> "$gi"
done

echo "Padrão instalado em $dest"
