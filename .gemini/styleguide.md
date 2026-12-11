# ODIN Code Review Styleguide (Gemini Code Assist)

Responda sempre em **Português do Brasil (pt-BR)**, de forma objetiva, direta e com sugestões práticas de código quando possível.

## 1. Prioridades de Revisão (em ordem)
1. **Segurança & Credenciais**:
   - Sinalize imediatamente chaves, tokens, senhas hardcoded, SQL injection, SSRF, XSS, falta de validação de entrada ou exposição de dados sensíveis em logs/exceções.
   - Verifique isolamento multi-tenant (`tenantId` / `userId`) em queries e endpoints.
2. **Bugs, Concorrência & Resiliência**:
   - Aponte `NullPointerException` potenciais, vazamento de recursos (streams/conexões não fechadas), race conditions, transações mal delimitadas (`@Transactional`) e chamadas HTTP sem timeout/retry.
3. **Qualidade & Manutenibilidade (KISS & DRY)**:
   - Prefira código simples, legível e cirúrgico; evite abstrações prematuras ou duplicação desnecessária.
   - Sinalize métodos muito longos ou com múltiplas responsabilidades.
4. **Padrão Java ODIN**:
   - Logs estruturados devem seguir o padrão `PFX`:
     `private static final String PFX = "** <NomeDaClasse> * ";`
     `log.info(PFX + "[TRACE] <metodo> - <mensagem>", args);`
   - Não usar `System.out.println` ou `e.printStackTrace()`.
5. **Testes Automatizados**:
   - Toda nova regra de negócio ou correção de bug relevante deve vir acompanhada de testes unitários cobrindo caminho feliz e bordas/erros.

## 2. O que NÃO fazer
- Não faça comentários meramente cosméticos (espaçamento, ordem de imports) quando não afetarem legibilidade ou compilação.
- Agrupe apontamentos repetitivos em um único comentário claro.
