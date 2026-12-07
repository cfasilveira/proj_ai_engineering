#!/usr/bin/env bash
# botor.sh — gerenciador de etapas do curso AI Engineering from Scratch
#
# Ciclo: carrega a phase atual -> ao concluir, descarta e baixa a próxima.
# Uso:
#   botor.sh init               clone o curso (sparse) e carrega a etapa 1
#   botor.sh status             mostra o progresso
#   botor.sh list               lista as 20 etapas do curso
#   botor.sh load <n>           carrega a etapa n (descarta as demais)
#   botor.sh advance            descarta a etapa atual e carrega a próxima
#   botor.sh evidence <n>       lista as evidências da etapa n
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CURSO="$ROOT/.curso"
PROG="$ROOT/progresso.json"
REPO_URL="https://github.com/rohitg00/ai-engineering-from-scratch.git"
PY=python3

log() { printf '\033[1;34m[botor]\033[0m %s\n' "$*"; }
die() { printf '\033[1;31m[botor]\033[0m %s\n' "$*" >&2; exit 1; }

require_curso() { [ -d "$CURSO/.git" ] || die "curso não clonado. Rode: scripts/botor.sh init"; }

# Lista as phases do curso em ordem: "NN nome-dir" (NN = código da phase)
phase_list() {
  require_curso
  git -C "$CURSO" ls-tree --name-only HEAD phases/ \
    | sed 's|phases/||' \
    | sort
}

# phase_dir <etapa> — etapa 1..20 mapeia para a 1ª..20ª phase (00..19)
phase_dir() {
  local n="${1:?etapa necessária}" d
  d=$(phase_list | sed -n "${n}p")
  [ -n "$d" ] || die "etapa $n não existe (use: scripts/botor.sh list)"
  printf '%s\n' "$d"
}

# número da phase (NN) de uma etapa
phase_code() { phase_list | sed -n "${1}p" | cut -c1-2; }

# total de etapas
phase_count() { phase_list | wc -l | tr -d ' '; }

# ---- JSON -----------------------------------------------------------------
prog_get() { $PY - "$PROG" "$1" <<'EOF'
import json, sys
print(json.load(open(sys.argv[1])).get(sys.argv[2], ""))
EOF
}

prog_set() {  # prog_set <campo> <valor-json>
  $PY - "$PROG" "$1" "$2" <<'EOF'
import json, sys
path, key, raw = sys.argv[1], sys.argv[2], sys.argv[3]
data = json.load(open(path))
try:
    data[key] = json.loads(raw)
except (ValueError, json.JSONDecodeError):
    data[key] = raw
json.dump(data, open(path, "w"), ensure_ascii=False, indent=2)
open(path, "a").write("\n")
EOF
}

# Carrega a phase <n> via sparse-checkout (descarta todo o resto)
load_phase() {
  local n="$1" dir
  require_curso
  dir=$(phase_dir "$n")
  log "carregando etapa $n — phases/$dir"
  git -C "$CURSO" sparse-checkout set --cone "phases/$dir" >/dev/null 2>&1 \
    || git -C "$CURSO" sparse-checkout set "phases/$dir"
  git -C "$CURSO" checkout -q
  mkdir -p "$ROOT/etapas/$dir/exercicios" "$ROOT/etapas/$dir/evidencias"
  $PY - "$PROG" "$n" "$dir" <<'EOF'
import json, sys, datetime
path, n, d = sys.argv[1], int(sys.argv[2]), sys.argv[3]
data = json.load(open(path))
data["etapa_atual"] = n
data["etapa_atual_dir"] = d
data["atualizado_em"] = datetime.datetime.now().isoformat(timespec="seconds")
json.dump(data, open(path, "w"), ensure_ascii=False, indent=2)
open(path, "a").write("\n")
EOF
  log "etapa $n pronta em etapas/$dir/"
}

# ---- comandos --------------------------------------------------------------
cmd_init() {
  if [ ! -d "$CURSO/.git" ]; then
    log "clonando o curso (sparse, blob:none)…"
    git clone --filter=blob:none --sparse --depth 1 "$REPO_URL" "$CURSO" >/dev/null 2>&1 \
      || die "falha ao clonar o curso"
  fi
  # garante modo sparse (nada de material extra em disco)
  git -C "$CURSO" sparse-checkout init --cone >/dev/null 2>&1 || true
  [ -f "$PROG" ] || cat > "$PROG" <<'EOF'
{
  "curso": "rohitg00/ai-engineering-from-scratch",
  "etapa_atual": 0,
  "etapa_atual_dir": "",
  "concluidas": [],
  "atualizado_em": ""
}
EOF
  local atual
  atual=$(prog_get etapa_atual)
  if [ "${atual:-0}" -ge 1 ] 2>/dev/null; then
    log "retomando na etapa $atual"
    load_phase "$atual"
  else
    load_phase 1
  fi
}

cmd_status() {
  [ -f "$PROG" ] || die "progresso.json ausente. Rode: scripts/botor.sh init"
  $PY - "$PROG" <<'EOF'
import json, sys
d = json.load(open(sys.argv[1]))
print(f"Etapa atual : {d.get('etapa_atual')} — {d.get('etapa_atual_dir')}")
print(f"Concluídas  : {len(d.get('concluidas', []))} → {[c['n'] for c in d.get('concluidas', [])]}")
print(f"Atualizado  : {d.get('atualizado_em')}")
EOF
}

cmd_list() {
  local i=1 total dir atual marca concluida
  total=$(phase_count)
  atual=$(prog_get etapa_atual)
  concluida=$(prog_get concluidas)
  while [ "$i" -le "$total" ]; do
    dir=$(phase_list | sed -n "${i}p")
    marca=" "
    printf '%s' "$concluida" | grep -q "\"n\": $i" && marca="✔"
    [ "$atual" = "$i" ] && marca="▶"
    printf ' %s etapa %-2s  phases/%s\n' "$marca" "$i" "$dir"
    i=$((i + 1))
  done
}

cmd_load() {
  [ $# -ge 1 ] || die "uso: botor.sh load <n>"
  load_phase "$1"
}

cmd_advance() {
  require_curso
  local atual dir
  atual=$(prog_get etapa_atual)
  [ "${atual:-0}" -ge 1 ] || die "nenhuma etapa ativa"
  dir=$(prog_get etapa_atual_dir)

  # validação mecânica: exige evidências gravadas
  local nev
  nev=$(find "$ROOT/etapas/$dir/evidencias" -type f 2>/dev/null | wc -l | tr -d ' ')
  [ "$nev" -gt 0 ] || die "etapa $atual sem evidências em etapas/$dir/evidencias/ — conclua os exercícios antes de avançar"

  # registra a conclusão
  $PY - "$PROG" "$atual" "$dir" <<'EOF'
import json, sys, datetime
path, n, d = sys.argv[1], int(sys.argv[2]), sys.argv[3]
data = json.load(open(path))
if not any(c["n"] == n for c in data["concluidas"]):
    data["concluidas"].append({"n": n, "dir": d, "concluida_em": datetime.datetime.now().isoformat(timespec="seconds")})
data["concluidas"].sort(key=lambda c: c["n"])
json.dump(data, open(path, "w"), ensure_ascii=False, indent=2)
open(path, "a").write("\n")
EOF
  log "etapa $atual concluída ✔"

  # descarta a atual e carrega a próxima
  local proxima=$((atual + 1))
  if ! phase_dir "$proxima" >/dev/null 2>&1; then
    log "🎉 curso concluído! (nenhuma etapa após a $atual)"
    return 0
  fi
  load_phase "$proxima"
}

cmd_evidence() {
  local n="${1:-$(prog_get etapa_atual)}" dir
  dir=$(phase_dir "$n")
  log "evidências da etapa $n ($dir):"
  find "$ROOT/etapas/$dir/evidencias" -type f 2>/dev/null | sed "s|$ROOT/||" || true
}

case "${1:-}" in
  init)     cmd_init ;;
  status)   cmd_status ;;
  list)     cmd_list ;;
  load)     shift; cmd_load "$@" ;;
  advance)  cmd_advance ;;
  evidence) shift; cmd_evidence "$@" ;;
  *)        grep '^#   botor.sh' "$0" | sed 's/^# *//'; exit 1 ;;
esac
