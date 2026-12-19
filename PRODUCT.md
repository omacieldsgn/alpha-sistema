# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

**Gestor (Jhonata, proprietário).** Usa no computador, na mesa. Cadastra projetos, acompanha a produção, lança custos e parcelas, e gera a proposta e o contrato de cada projeto. Dono da conta: vê tudo e toca em tudo.

**Marceneiro e instalador.** Usam no celular, de pé, no galpão ou na casa do cliente. Veem só as etapas atribuídas a eles e mudam o status da etapa da vez. É por isso que o painel do colaborador e o Meu Dia são mobile-first, não uma versão reduzida da tela grande.

**A equipe no galpão, sem tocar em nada.** O modo TV roda numa tela da fábrica. Ninguém opera: é leitura à distância, em pé, de passagem.

**O cliente final.** Não entra no sistema. Recebe a proposta e o contrato prontos, quase sempre pelo WhatsApp, e quase sempre abre no celular. Essa é a única superfície do produto que uma pessoa de fora vê.

## Product Purpose

Sistema de gestão interna de uma marcenaria de móveis planejados, do cadastro do cliente à instalação. Substitui planilhas espalhadas, lembrete por WhatsApp e "está aqui" por "sei onde está".

Sucesso é o gestor saber, sem perguntar a ninguém, em que etapa está cada projeto e quanto já entrou de cada contrato; e o marceneiro saber, sem perguntar, qual é a etapa dele hoje.

## Positioning

Foi construído para uma marcenaria específica, com o vocabulário dela — ambiente, módulo, chapa, etapa, instalação. Um ERP genérico cobriria mais e serviria pior: a etapa de produção aqui é customizável por projeto, porque cada projeto de planejado tem uma sequência própria.

O `docs/BLUEPRINT.md` existe para replicar o sistema em outra marcenaria. Então o produto é, de fato, duas coisas: o sistema da Alpha e o molde dele.

## Operating Context

- **Mesa, computador** — gestão: projetos, financeiro, propostas, contratos.
- **Galpão, celular na mão** — etapas de produção, uma de cada vez.
- **Galpão, tela na parede** — modo TV, leitura passiva.
- **Casa do cliente, instalação** — celular, muitas vezes com internet ruim.
- **WhatsApp** — por onde proposta e contrato chegam ao cliente. O documento precisa funcionar na prévia do WhatsApp, dos Arquivos do iPhone e do Gmail, que desenham o HTML e **não rodam script**. Essa restrição já derrubou duas versões da capa da proposta (sequência de quadros em canvas, e depois vídeo hospedado) e é a razão de a capa hoje ser um WebP animado embutido no próprio arquivo.
- **Google Agenda** — integração bidirecional real, não exportação.

## Capabilities and Constraints

**O que faz**
1. Cadastro e acompanhamento de projetos, do cliente à instalação
2. Kanban de produção com etapas customizáveis por projeto
3. Financeiro: contratos, parcelas, custos por camada
4. Agenda integrada ao Google Calendar, bidirecional
5. Relatório do cliente em PDF e HTML compartilhável
6. Painel diário do colaborador, mobile-first
7. Meu Dia: todas as etapas ativas, de todos os projetos
8. Comercial: gerador de propostas e de contratos

**O que não faz, por decisão**
- Não é ERP: sem NF-e, sem estoque profundo, sem folha.
- **Não é CRM**: o Comercial gera a proposta e o contrato de um projeto que já existe. Sem funil, sem prospecção, sem acompanhamento de lead. Confirmado em 19/12/2026, depois que o módulo Comercial ficou pronto.
- Não é software de projetação: sem CAD, sem plano de corte automático.

**Restrições técnicas**
- Aplicação inteira em **um `index.html`** (~19.400 linhas), HTML + CSS + JS inline. Sem framework, **sem build step**. O motivo é onboarding: dá para ler o sistema todo de uma vez. O blueprint registra o limite combinado — passando de 20 mil linhas, dividir por seções com `<script src>`, ainda sem framework.
- Supabase Postgres com RLS; Realtime nas etapas. Auth por email e senha.
- GitHub → Vercel, deploy automático a cada push em `main`. Servido como estático.
- O gerador da proposta do cliente vive em `proposta-moderna.js` e também roda como função serverless em `api/proposta.js`.
- Arquivos do repositório usam **CRLF**. Qualquer script que edite `index.html` ou `proposta-moderna.js` precisa normalizar, editar e devolver o CRLF.
- Bibliotecas de terceiros ficam em `vendor/`, byte a byte como vieram do npm (`.gitattributes` com `vendor/** -text`). Hoje: jsPDF 4.2.1 e html2canvas 1.4.1, carregadas só na primeira exportação.
- O documento que vai ao cliente precisa se bastar: sem servidor, sem script, sem pedido de rede.

**Pendência conhecida**
- O deploy automático da Vercel parou de publicar. Cinco commits estão no GitHub e nenhum chegou ao site. Ainda não diagnosticado no painel da Vercel.

## Brand Commitments

**Nome:** Alpha Móveis Planejados.

**Paleta** (`alpha-design-tokens.md`, lei a partir de 19/12/2026):

| Token | Hex | Papel |
|---|---|---|
| `taupe` | `#6D6250` | **Cor da marca** |
| `grafite` | `#211D19` | Base escura |
| `branco` | `#F7F4EE` | Base clara |
| `tauari` | `#A9825A` | Acento quente |
| `areia` | `#D9CDBA` | Neutro suave |
| `floresta` | `#2F332B` | Profundidade |
| `azul-astral` | `#33506B` | Apoio interno de documentos — nunca cor de marca |

Rosa está fora da paleta. `#F5F1EA` é o fundo de documento. Taupe Lobo foi extraído do vetor original da marca.

**Tipografia:** Fraunces e Inter, do Google Fonts, em runtime.

**Contraste:** corpo ≥ 4,5:1, título grande ≥ 3:1.

**Assets:** `SIMBOLO SISTEMA .svg`, `galpao-tv.webp` (foto real do galpão, fundo do modo TV), `proposta-midia/capa-h.webp` e `capa-v.webp` (capa animada da proposta, duas orientações), `proposta-og.jpg`.

## Evidence on Hand

- `docs/BLUEPRINT.md` — especificação completa do sistema, escrita para replicar em outra marcenaria.
- `docs/FASE-1.md`
- `docs/migracoes/*.sql` — sete migrações, de setembro a dezembro de 2026.
- `alpha-design-tokens.md` — paleta, contraste calculado, regras. Alguns itens ainda marcados `[DECIDIR]`.
- `README.md` — instalação e deploy.
- Base real em uso: 19 projetos ativos, R$ 202.957 em receitas acumuladas.
- **Não há** depoimento, case, benchmark ou número de marketing. Nada disso deve ser inventado.

## Product Principles

1. **Um arquivo que uma pessoa consegue ler.** A arquitetura foi escolhida pelo onboarding, não pela elegância. Toda proposta de dividir o sistema responde a isso primeiro.
2. **O documento do cliente não depende de nada.** Nem de servidor, nem de script, nem de rede. Ele vai parar numa prévia do WhatsApp, e tem que funcionar lá.
3. **Celular não é a versão reduzida.** Para o marceneiro, o celular é a tela principal. É onde a etapa da vez tem que aparecer sem rolagem.
4. **O vocabulário é o da marcenaria.** Ambiente, módulo, chapa, etapa, instalação. Não "item", "registro", "entidade".
5. **Só o que foi confirmado.** Nada de preço, depoimento ou número de exemplo num sistema que mostra dinheiro real.

## Accessibility & Inclusion

Contraste mínimo WCAG registrado nos tokens: corpo ≥ 4,5:1, título grande ≥ 3:1.

O modo TV é lido a vários metros de distância, o que o torna um caso de tipografia grande e contraste alto, não de densidade.

A proposta do cliente respeita `prefers-reduced-motion`: a capa animada é substituída por quadro parado.
