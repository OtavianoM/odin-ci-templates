# Arquitetura — ODIN CI Templates (`odin-ci-templates`)

## 1. O que vai fazer
Repositório público centralizado de **GitHub Actions Reusable Workflows (`workflow_call`)** e padrões de revisão de código por IA (**Gemini Code Assist**) para todos os projetos privados e públicos da conta `OtavianoM` no plano **GitHub Free**.

Entrega uma esteira CI/CD completa, modular e gratuita (100% dentro da cota de 2.000 min/mês do GitHub Actions em `ubuntu-latest`):
- **Segurança & SAST (`security.yml`)**: `Gitleaks` (segredos vazados), `Trivy` (CVEs em dependências/Dockerfile) e `Semgrep` (análise estática multi-linguagem).
- **CI Multi-Stack (`java-ci.yml`, `node-ci.yml`, `python-ci.yml`)**: build, testes automatizados, relatório de cobertura e análise estática (`SpotBugs` no Java, lint/typecheck no Node, `ruff`/`pytest` no Python) sem exigir alterações invasivas em projetos existentes.
- **Performance (`k6.yml`)**: smoke test rápido em PRs (ou sob demanda) e load test manual via `workflow_dispatch` com thresholds objetivos.
- **CD (`deploy.yml`)**: disparo automático pós-merge na `main` via Deploy Hook (Render, Vercel ou webhook genérico).
- **AI Code Review (`.gemini/styleguide.md`)**: revisão linha a linha em PRs via **Gemini Code Assist for GitHub** (0 minutos de Actions consumidos).

## 2. Como vai fazer
1. **Repositório Público de Templates (`OtavianoM/odin-ci-templates`)**: contém apenas workflows genéricos, exemplos e documentação (zero código proprietário ou secrets).
2. **Herança via `workflow_call`**: cada repositório privado (ex.: `video-scheduler-saas`) declara apenas um arquivo `.github/workflows/ci.yml` enxuto (~40–60 linhas) chamando os jobs desejados com `@main` (ou tag semântica `@v1`).
3. **Zero-Config por Projeto**:
   - `java-ci.yml` invoca `jacoco-maven-plugin` e `spotbugs-maven-plugin` via coordenadas completas do Maven quando não declarados no `pom.xml`.
   - `node-ci.yml` usa `--if-present` para `lint` e `test`, garantindo compatibilidade imediata com projetos React/Vite/Next/Node.
   - `python-ci.yml` detecta `requirements.txt` ou `pyproject.toml`, roda `ruff` e `pytest --cov`.
4. **Governança Local + Remota**:
   - Localmente: hook `.git/hooks/pre-push` bloqueia push direto/force/delete na `main`.
   - Remotamente: status checks do GitHub Actions + comentários inline do Gemini Code Assist no PR antes do merge.

## 3. Gargalos e Problemas Previstos
| Risco / Gargalo | Impacto | Mitigação Aplicada |
|---|---|---|
| **Cota de 2.000 min/mês (GitHub Free)** | Pipelines lentos podem esgotar minutos em meses intensos | Uso exclusivo de `ubuntu-latest` (1x), cache de dependências (`maven`, `npm`, `pip`), `concurrency` com `cancel-in-progress: true` e `k6` opcional via flag |
| **GitHub Free não bloqueia botão Merge em repo privado** | Alguém pode clicar em Merge mesmo com check vermelho | Hook local `pre-push` bloqueia push direto na `main` + disciplina de merge apenas com checks verdes e review do Gemini |
| **Secrets não compartilhados em conta pessoal Free** | Cada repo privado precisa configurar seus próprios secrets de deploy/k6 | `deploy.yml` e `k6.yml` são 100% opt-in e só executam se habilitados/com URL configurada |
| **Falsos positivos de SAST (`Semgrep` / `SpotBugs`)** | Pode travar PRs legítimos no início da adoção | Inputs `fail-on-findings` / `fail-on-spotbugs` configuráveis (padrão `false` para adoção gradual, podendo virar `true` quando estabilizado) |
| **Alterações quebrando múltiplos repos via `@main`** | Uma mudança no template afeta todos os projetos | Recomenda-se versionar releases estáveis (`v1`, `v1.0.0`) após validação inicial |
