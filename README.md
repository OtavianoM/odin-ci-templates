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

## TODO — Swarm de Revisão Multi-LLM (Tier Free / Paralelo por Diretório)

> **Objetivo:** Distribuir a revisão de código em PRs entre múltiplos agentes LLM **tier free** em paralelo, particionando estritamente por **diretório / camada** (*disjoint path sharding*) para:
> 1. **Acelerar** a revisão (execução paralela em jobs independentes).
> 2. **Evitar estouro de cota / rate-limit** (cada provedor analisa apenas seu recorte de diff).
> 3. **Eliminar comentários duplicados** (nenhum diretório/arquivo é analisado por dois agentes ao mesmo tempo).

### Estratégia de Especialização por Provedor (Tier Free)

| Agente / Provedor (Tier Free) | Escopo / Camada Recomendada | Por que funciona melhor aqui |
|---|---|---|
| **Gemini** *(Google AI Studio Free / Gemini Code Assist)* | **Backend Core & Arquitetura** (`src/main/**/service/**`, `domain/**`, `config/**`, `docs/**`) | Janela de contexto grande; excelente para rastrear regras de negócio, fluxos entre camadas e aderência ao `styleguide.md`. |
| **GitHub Models (`GITHUB_TOKEN`)** *(GPT-4o-mini / GPT-4.1-mini / o3-mini)* | **Frontend & Contratos de API** (`frontend/**`, `web/**`, `src/main/**/controller/**`, `dto/**`, `openapi/**`) | Zero configuração extra de billing (usa o próprio `GITHUB_TOKEN`); forte em TypeScript/React/UI e validação de contratos REST. |
| **Groq** *(Llama 3.3 70B / Qwen 2.5 Coder 32B — Free Tier)* | **Testes Unitários, Integração & Scripts** (`src/test/**`, `**/*.spec.ts`, `**/*.test.*`, `scripts/**`) | Latência baixíssima (inferência em LPU); ideal para revisar assertions, mocks, edge cases e cobertura rapidamente. |
| **OpenRouter / Mistral Free** *(Fallback / Infra)* | **Infra, CI/CD & SQL** (`.github/**`, `Dockerfile*`, `k8s/**`, `**/migrations/**`) | Atua como shard dedicado de DevOps/DB ou *fallback* automático caso algum provedor principal atinja rate-limit (HTTP 429). |

### Checklist de Implementação (`ai-swarm-review.yml`)

- [ ] **1. Path Sharding Disjunto (Sem Sobreposição):** Criar step inicial (`plan-shards`) usando `git diff --name-only origin/$BASE...HEAD` que particiona os arquivos alterados em grupos mutuamente exclusivos por diretório/camada e gera uma `matrix` dinâmica (só dispara o agente se houver arquivos no seu shard).
- [ ] **2. Matriz Paralela por Agente:** Executar 1 job por shard em paralelo (`fail-fast: false`), enviando apenas o diff filtrado daquele shard + regras específicas da camada (ex: padrão `PFX` no backend, acessibilidade/tipagem no frontend, qualidade de assertions nos testes).
- [ ] **3. Controle de Cota e Fallback:** Limitar tamanho máximo de diff por shard (ex: ignorar lockfiles/gerados), truncar com prioridade para arquivos de código e configurar fallback automático para outro provedor free em caso de `429 Too Many Requests`.
- [ ] **4. Agregador Único no PR (`consolidate-review`):** Coletar os resultados JSON de cada shard via artifact e publicar **um único comentário consolidado** no PR (atualizando o mesmo comentário em novos commits) separado por seção/camada, evitando spam na timeline.
- [ ] **5. Presets Configuráveis:** Permitir escolher o modo via input do workflow chamador:
  - `mode: fullstack` (Gemini no Back, GitHub Models/GPT no Front, Groq nos Testes).
  - `mode: backend-layered` (Gemini em `service/domain/repository`, GitHub Models/GPT em `controller/dto/security`, Groq em `src/test`).
