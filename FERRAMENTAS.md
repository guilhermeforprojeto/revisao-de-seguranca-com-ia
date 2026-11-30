# Ferramentas

Ferramentas de linha de comando e skills para Claude Code que a revisão usa, e quando usar cada uma. Todas foram conferidas nos repositórios oficiais; mesmo assim, **leia o `SKILL.md` e os scripts antes de instalar** qualquer skill: ela roda com as permissões do seu usuário.

## Ferramentas de linha de comando

| Ferramenta | Fase | O que faz | Instalar |
| --- | --- | --- | --- |
| [Gitleaks](https://github.com/gitleaks/gitleaks) | 2 | Acha chaves, tokens e senhas no código e no histórico do git | `brew install gitleaks`, `winget install gitleaks`, ou binário da página de releases |
| [OSV-Scanner](https://github.com/google/osv-scanner) | 3 | Vulnerabilidades conhecidas nas dependências de quase todos os ecossistemas | `go install github.com/google/osv-scanner/v2/cmd/osv-scanner@latest` ou binário |
| [Semgrep](https://github.com/semgrep/semgrep) | 4 | Análise estática com regras prontas (OWASP, por linguagem) | `pip install semgrep` ou `brew install semgrep` |
| [Trivy](https://github.com/aquasecurity/trivy) | 6 | Dockerfile, Kubernetes, Terraform, imagens e dependências | `brew install trivy` ou binário |
| Auditor do gerenciador | 3 | `npm audit`, `pip-audit`, `composer audit`, `cargo audit`, `govulncheck` | Já vem ou um `install` |

## Skills para Claude Code

| Skill / repositório | Foco | Quando usar | Cuidado |
| --- | --- | --- | --- |
| [trailofbits/skills](https://github.com/trailofbits/skills) | Auditoria avançada: `static-analysis` (Semgrep, CodeQL, SARIF), `audit-context-building`, `fp-check`, `insecure-defaults`, `sharp-edges`, `supply-chain-risk-auditor`, `differential-review`, `agentic-actions-auditor` | A melhor base para revisão de código. Instale só os plugins que vai usar | Licença CC BY-SA 4.0. A Snyk deu risco médio a configurações que clonam e carregam skills externas automaticamente: instale manualmente |
| [Jeffallan/claude-skills](https://github.com/Jeffallan/claude-skills) — Security Reviewer | DevSecOps: orquestra scanners e gera relatório com severidade e plano de correção | Quando quiser um segundo revisor com outro formato de relatório | Vem dentro do plugin `fullstack-dev-skills`, que traz muitas outras skills; instale e desative as que não usar |
| [BagelHole/DevOps-Security-Agent-Skills](https://github.com/BagelHole/DevOps-Security-Agent-Skills) — `linux-hardening` | Servidor Linux: CIS Benchmarks, SSH, sysctl, usuários, firewall | Só com VPS ou servidor próprio. Em hospedagem compartilhada (cPanel) você não tem root para aplicar | Mudanças em SSH e firewall podem te trancar fora do servidor: aplique com outra sessão aberta |
| [Masriyan/Claude-Code-CyberSecurity-Skill](https://github.com/Masriyan/Claude-Code-CyberSecurity-Skill) | 22 skills de segurança: varredura de vulnerabilidades, web, logs/SIEM, resposta a incidentes, cadeia de suprimentos | Use só as **defensivas** (02 Vulnerability Scanner, 09 Web Security, 12 Log Analysis & SIEM, 07 Incident Response, 20 Supply Chain) | Traz também skills **ofensivas** (exploit, red team) e scripts Python; antivírus pode acusar. Não instale a coleção inteira globalmente |
| [FlorianBruniaux/claude-code-ultimate-guide](https://github.com/FlorianBruniaux/claude-code-ultimate-guide) | Guia de Claude Code com seção de hardening e um prompt de auditoria de permissões (`tools/permissions-audit-prompt.md`) | Para revisar a configuração do próprio Claude Code (permissões, hooks, MCPs) | Não achamos nele um comando "quick audit" de código; a triagem rápida deste repositório (fases 2, 3 e injeção) cumpre esse papel |
| [anthropics/claude-code-security-review](https://github.com/anthropics/claude-code-security-review) | Oficial da Anthropic: GitHub Action que revisa PRs e comenta as falhas, e o comando `/security-review` que já vem no Claude Code | Em todo PR (Action) e antes de cada commit grande (comando). Exemplo em [`exemplos/github-actions/claude-security-review.yml`](exemplos/github-actions/claude-security-review.yml) | Precisa de chave da API. O próprio README avisa que a Action não é protegida contra prompt injection: use só em PRs de pessoas confiáveis e ative "Require approval for all external contributors" |
| [affaan-m/ECC](https://github.com/affaan-m/ECC) (Everything Claude Code) | Pacote grande de skills, agentes e regras. Para segurança: `skills/security-review`, `skills/security-scan` e `skills/laravel-security` | Copie só essas pastas para `.claude/skills/`, em vez do plugin inteiro | O plugin completo carrega muita coisa e pesa no contexto; escolha um fluxo só (ECC **ou** Superpowers **ou** gstack) |
| [sickn33/antigravity-awesome-skills](https://github.com/sickn33/antigravity-awesome-skills) | Coleção enorme de skills. Úteis aqui: `api-security-best-practices`, `top-web-vulnerabilities`, `security-auditor`, `laravel-security-audit`, `cloudflare-security-audit` | Pegue a skill da sua stack, uma por vez | Coleção com fontes de terceiros e licenças diferentes por skill; leia cada uma |

> A lista `vijaythecoder/awesome-claude-skills`, citada em alguns guias, não existe (ou não é pública) no momento desta revisão.

### Instalação dos plugins da Trail of Bits

No Claude Code:

```text
/plugin marketplace add trailofbits/skills
/plugin menu
```

E escolha só os plugins da tabela acima.

## Teste dinâmico (só no seu ambiente)

| Ferramenta | O que faz | Comando |
| --- | --- | --- |
| [OWASP ZAP](https://github.com/zaproxy/zaproxy) | Navega pela aplicação rodando e aponta falhas de configuração, cabeçalhos, cookies e formulários. O modo baseline é passivo | `docker run --rm -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t URL` |
| [Nuclei](https://github.com/projectdiscovery/nuclei) | Milhares de modelos YAML para CVEs conhecidas, painéis expostos e configuração errada | `nuclei -u URL -tags misconfig,exposure,panel -rl 10` |

Só contra local ou homologação que sejam seus. Testar serviço de terceiros sem autorização é crime em muitos países, inclusive no Brasil.

## Proteção em produção

Revisão acha falha no código; estas ferramentas seguram ataque com o sistema no ar.

| Ferramenta | O que faz | Onde cabe |
| --- | --- | --- |
| [Coraza](https://github.com/corazawaf/coraza) | WAF em Go compatível com o OWASP Core Rule Set (ModSecurity): bloqueia SQL injection, XSS e bots antes do backend | VPS/container, na frente da aplicação (Caddy, proxy próprio) |
| [CrowdSec](https://github.com/crowdsecurity/crowdsec) | Lê os logs (Nginx, Apache, SSH, app) e bloqueia IPs maliciosos, com lista compartilhada pela comunidade | VPS/servidor próprio |
| [oauth2-proxy](https://github.com/oauth2-proxy/oauth2-proxy) | Coloca login (Google, GitHub, OIDC) na frente de painéis e serviços internos sem login próprio | VPS/container, na frente de admin, Grafana, filas |
| Cloudflare (WAF, rate limiting, bot fight) | Mesma ideia sem servidor próprio | **Hospedagem compartilhada / cPanel**, onde não há root para instalar os de cima |

## Referências para consultar durante a revisão

| Referência | Para quê |
| --- | --- |
| [OWASP Cheat Sheet Series](https://github.com/OWASP/CheatSheetSeries) | Como fazer certo: autenticação, sessão, REST, GraphQL, CSRF, upload, cabeçalhos, multi-tenant. A IA cita a folha certa em cada correção |
| [API Security Checklist](https://github.com/shieldfy/API-Security-Checklist) | Checklist curto de API: autenticação, acesso, entrada, processamento, saída, CI/CD, monitoramento. Bom para conferir antes de lançar |

## No CI

Exemplos prontos em [`exemplos/github-actions/`](exemplos/github-actions): Gitleaks em todo push/PR e Semgrep em PRs. Copie para `.github/workflows/` do seu projeto.
