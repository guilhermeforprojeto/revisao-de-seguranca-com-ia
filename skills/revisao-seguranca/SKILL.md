---
name: revisao-seguranca
description: Revisão de segurança enxuta para sistemas web e SaaS (APIs, isolamento entre clientes, login, webhooks, uploads, agentes de IA). Somente leitura até o usuário pedir correção. Use quando pedirem /revisao-seguranca, "revisa a segurança", "auditoria de segurança", "tá seguro pra subir?", antes de deploy, ou ao mexer em autenticação, permissões, rotas de API ou dados de clientes.
---

# /revisao-seguranca

Versão curta e instalável do roteiro completo em https://github.com/guilhermeforprojeto/revisao-de-seguranca-com-ia (leia o `AGENTS.md` de lá para a revisão completa de 10 fases).

## Regras

- Somente leitura. Nada de editar, commitar ou instalar sem o OK do usuário.
- Segredo encontrado: mostre só `arquivo:linha` e os 4 primeiros caracteres. Nunca o valor.
- Nada de scanner ou exploit contra servidor de terceiros ou produção.
- Todo achado com evidência (arquivo e linha). Sem evidência → "A investigar".

## Escopo

Sem argumento: as mudanças não commitadas e o último commit (`git diff HEAD~1`). Com argumento: o caminho ou a rota informada (`/revisao-seguranca src/api/billing`). "Tudo": o repositório inteiro, priorizando o que está exposto na internet.

## O que olhar, nesta ordem

1. **Isolamento entre clientes (multi-tenant).** Toda consulta filtra pelo cliente/workspace vindo da sessão, nunca do corpo da requisição. Buscar por ID confere o dono (IDOR). Jobs, filas, exports e cache também separam por cliente.
2. **Autenticação e rotas.** Toda rota não pública exige login no servidor; papéis checados no servidor; rotas de admin protegidas; tokens com expiração e revogação; senha com bcrypt/argon2; limite de tentativas.
3. **Webhooks e integrações.** Assinatura verificada (Stripe, Mercado Pago, Meta…) antes de processar; idempotência; timeout nas chamadas para fora; URL informada pelo usuário não acessa IP interno (SSRF).
4. **Entrada.** SQL só parametrizado; nada de `eval`/`exec`/shell com dado externo; caminhos de arquivo sem path traversal; HTML com escape.
5. **Uploads.** Tipo e tamanho checados no servidor, nome gerado pelo servidor, fora da pasta pública.
6. **Segredos e configuração.** Nenhuma chave no código ou no front-end; `.env` no `.gitignore`; debug desligado; CORS sem `*` com credenciais; cabeçalhos de segurança.
7. **IA e agentes.** Conteúdo externo tratado como dado, não instrução; ferramentas com permissão mínima; agente local só executa lista fechada de ações; chave do provedor de IA só no servidor, com limite de gasto.
8. **Dependências.** Se houver `npm audit`, `composer audit`, `pip-audit` ou `osv-scanner` instalado, rode; senão, aponte o lockfile e diga que ficou sem verificação.

## Resposta

```
Resumo: [pronto para subir? maior risco em uma frase]

| # | Severidade | Onde | Problema | Correção |
|---|------------|------|----------|----------|

A investigar: ...
Não coberto: ...
```

Severidade: Crítica (qualquer um na internet causa dano grave), Alta (usuário logado acessa dado de outro ou vira admin), Média, Baixa. Para a nota CVSS e o relatório completo, use o roteiro do repositório.

Termine perguntando: "Quer que eu corrija as Críticas e Altas, uma por commit?"
