# ODIN CI Templates (`OtavianoM/odin-ci-templates`)

Repositório público centralizado de **GitHub Actions Reusable Workflows** e regras de revisão de código (**Gemini Code Assist**) para todos os projetos privados e públicos da conta `OtavianoM` no plano **GitHub Free**.

> **Por que este repositório é público?**
> No plano GitHub Free pessoal, repositórios privados só podem chamar Reusable Workflows (`workflow_call`) hospedados em repositórios **públicos**. Este repositório contém **apenas workflows genéricos** (nenhum segredo ou código proprietário).

## Workflows Disponíveis

| Workflow | O que executa | Principais Inputs |
|---|---|---|
| `security.yml` | `Gitleaks` (segredos) + `Trivy` (CVEs) + `Semgrep` (SAST) | `trivy-severity`, `fail-on-trivy`, `run-semgrep`, `fail-on-semgrep` |
| `java-ci.yml` | Maven build, JUnit, cobertura `JaCoCo` e análise estática `SpotBugs` | `working-directory`, `java-version`, `run-spotbugs`, `fail-on-spotbugs`, `run-jacoco` |
| `node-ci.yml` | `npm ci`, `lint`, `typecheck`, `test` (`--if-present`) e `build` | `working-directory`, `node-version`, `run-build` |
| `python-ci.yml` | `pip` install, `ruff` lint e `pytest --cov` | `working-directory`, `python-version`, `run-ruff`, `fail-on-ruff` |
| `k6.yml` | Testes de performance k6 (smoke no PR ou load via `workflow_dispatch`) | `script-path`, `vus`, `duration`, `base-url` + secret `K6_BASE_URL` |
| `deploy.yml` | Disparo de Deploy Hook (Render, Vercel, Railway, etc.) na `main` | `environment`, `http-method` + secret `DEPLOY_HOOK_URL` |

## Como conectar em qualquer projeto (3 passos)

1. Copie `examples/caller-ci.yml` para `.github/workflows/ci.yml` do seu repositório e ajuste apenas os jobs da sua stack.
2. Copie `.gemini/styleguide.md` para `.gemini/styleguide.md` do seu repositório (para o **Gemini Code Assist for GitHub** revisar seus PRs no padrão ODIN).
3. *(Opcional)* Configure os secrets no repositório chamador (`Settings > Secrets and variables > Actions`):
   - `DEPLOY_HOOK_URL` — para CD automático após merge na `main`.
   - `K6_BASE_URL` (e opcionalmente `K6_AUTH_TOKEN`) — para executar testes de performance k6.

## Arquitetura
- Especificação: `docs/architecture.md`
- Diagrama Draw.io: `docs/architecture.drawio`
