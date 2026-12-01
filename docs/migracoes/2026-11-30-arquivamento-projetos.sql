-- Arquivamento de projetos entregues.
-- Aditiva: nenhum dado existente muda (a coluna nasce nula em todas as linhas).
--
-- Por que uma coluna e nao um valor em projetos.status: o status e derivado,
-- nao armazenado de forma estavel. A cada carregamento a funcao
-- atualizarProgressoEStatusLocal() recalcula o status a partir das etapas
-- concluidas e sobrescreve o que estiver no banco — um status 'arquivado'
-- duraria ate o proximo refresh.
--
-- Nulo = projeto vivo, aparece no painel, no badge e no Chao de Fabrica.
-- Com data = entregue e fora da operacao do dia, acessivel na aba "Arquivados".
alter table public.projetos
  add column if not exists arquivado_em timestamp with time zone;

create index if not exists projetos_arquivado_em_idx
  on public.projetos (arquivado_em);

-- Para desfazer (os projetos arquivados voltam todos para a operacao):
-- drop index if exists public.projetos_arquivado_em_idx;
-- alter table public.projetos drop column arquivado_em;
