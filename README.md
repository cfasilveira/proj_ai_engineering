# 🎓 AI Engineering — Portfólio de Exercícios

Portfólio público dos exercícios e evidências do curso
**[AI Engineering from Scratch](https://github.com/rohitg00/ai-engineering-from-scratch)**
(20 etapas · 542 lições · MIT), conduzido pelo tutor **botor**.

> **Progresso:** ▶ etapa 1/20 — *Setup & Tooling* · ✔ 0 concluídas

## 🤖 Sobre o `botor`

`botor` é um agent do [OpenCode](https://opencode.ai) que atua como tutor do curso:

- carrega **apenas a etapa atual** do curso (sparse checkout) e descarta a anterior;
- ensina lição a lição, corrige exercícios e faz quizzes;
- ao ouvir **"etapa concluída"** (ou sem acento), valida (evidências + quiz), descarta a etapa atual,
  baixa a próxima, commita e publica aqui.

### Comandos do aluno

| Comando | O que o botor faz |
|---------|--------------------|
| **`inicie o tutor`** (ou `continuar`, `retomar`) | Retomada proativa: mostra a etapa e a lição onde você parou e **começa a lição na hora** |
| **`etapa concluida`** (ou com acento) | Valida evidências + quiz, descarta a etapa atual, baixa a próxima e publica |

Comandos do gerenciador de etapas:

```bash
scripts/botor.sh status    # progresso atual
scripts/botor.sh list      # as 20 etapas
scripts/botor.sh load <n>  # pular para a etapa n
scripts/botor.sh advance   # descarta a atual e carrega a próxima
scripts/botor.sh evidence  # evidências da etapa atual
```

## 📋 Trilha (20 etapas)

| # | Etapa | Status |
|:-:|-------|:------:|
| 1 | Setup & Tooling | ▶ em andamento |
| 2 | Math Foundations | ⬜ |
| 3 | ML Fundamentals | ⬜ |
| 4 | Deep Learning Core | ⬜ |
| 5 | Computer Vision | ⬜ |
| 6 | NLP: Foundations to Advanced | ⬜ |
| 7 | Speech & Audio | ⬜ |
| 8 | Transformers Deep Dive | ⬜ |
| 9 | Generative AI | ⬜ |
| 10 | Reinforcement Learning | ⬜ |
| 11 | LLMs from Scratch | ⬜ |
| 12 | LLM Engineering | ⬜ |
| 13 | Multimodal AI | ⬜ |
| 14 | Tools & Protocols | ⬜ |
| 15 | Agent Engineering | ⬜ |
| 16 | Autonomous Systems | ⬜ |
| 17 | Multi-Agent & Swarms | ⬜ |
| 18 | Infrastructure & Production | ⬜ |
| 19 | Ethics, Safety & Alignment | ⬜ |
| 20 | Capstone Projects | ⬜ |

## 📂 Estrutura

```
├── README.md              # este arquivo (progresso)
├── progresso.json         # etapa atual + histórico
├── scripts/botor.sh       # gerenciador de etapas (fetch/descarte)
├── .opencode/agents/botor.md  # o tutor
├── etapas/<phase>/
│   ├── exercicios/        # código implementado
│   └── evidencias/        # saídas de terminal, testes, resultados
└── .curso/                # material da etapa atual (não versionado)
```

## ▶ Como estudar

1. Abra o OpenCode neste projeto e escolha o agente **botor**.
2. Estude a etapa atual, faça os exercícios e salve as evidências.
3. Diga **"etapa concluída"** (ou sem acento: `etapa concluida`) — o botor valida, publica e carrega a próxima.
