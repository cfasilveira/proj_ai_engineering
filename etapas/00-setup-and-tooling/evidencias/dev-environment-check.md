# Evidência: Dev Environment Check
Data: 2026-12-07

## Comando
```bash
cd /home/carlos/Projetos/proj_ai_engineering && python3 .curso/phases/00-setup-and-tooling/01-dev-environment/code/verify.py --route beginner
```

## Diretório de trabalho
`/home/carlos/Projetos/proj_ai_engineering`

## Saída
```
=== AI Engineering from Scratch: Environment Check ===

Route: Beginner course (`--route beginner`)

  [PASS] Python 3.11+ (required now)
         Python 3.12.3 at /usr/bin/python3
  [PASS] Git (required now)
         git version 2.43.0 at /usr/bin/git

Later checks skipped: 9 tools are not needed to start. Add `--show-later` when you want to inspect them.

Result: 2/2 required checks passed
Ready to start Beginner course.
Next: python3 phases/01-math-foundations/01-linear-algebra-intuition/code/vectors.py
```

## Exit code
`0`

## Comentários
- Python 3.12.3 instalado (≥ 3.11) ✓
- Git 2.43.0 instalado ✓
- 2/2 verificações obrigatórias passaram.
- O passo seguinte (math foundations) será dado quando a etapa for concluída.
