-- Agenda operacional (produção e instalação) — usada pelo Meu Dia e pelo Modo TV.
-- Aditiva: cria UMA tabela nova. Nenhuma tabela ou coluna existente é alterada.
-- Pode rodar mais de uma vez sem erro.
--
-- Como aplicar: Supabase → SQL Editor → New query → colar tudo → Run.

create table if not exists public.agenda_operacional (
  id          uuid primary key default gen_random_uuid(),
  tipo        text not null check (tipo in ('producao', 'instalacao')),
  data_inicio date not null,
  data_fim    date not null,
  projeto_id  uuid references public.projetos(id) on delete set null,
  cliente     text,           -- nome mostrado; fica mesmo se o projeto for excluído
  ambiente    text,           -- Cozinha, Sala, Roupeiro, Cozinha + Cristaleira…
  equipe      text,           -- "Jhonata e Élida"
  observacao  text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  constraint agenda_operacional_periodo_chk check (data_fim >= data_inicio)
);

create index if not exists agenda_operacional_periodo_idx
  on public.agenda_operacional (data_inicio, data_fim);
create index if not exists agenda_operacional_projeto_idx
  on public.agenda_operacional (projeto_id);

-- Mesmo padrão de acesso das demais tabelas do sistema.
alter table public.agenda_operacional enable row level security;
-- Um comando por regra (num bloco único, uma regra que já existisse faria as
-- outras sumirem em silêncio — foi o que travou o gerador de propostas).
drop policy if exists "Permitir leitura publica"   on public.agenda_operacional;
create policy "Permitir leitura publica"   on public.agenda_operacional for select using (true);
drop policy if exists "Permitir insercao publica"  on public.agenda_operacional;
create policy "Permitir insercao publica"  on public.agenda_operacional for insert with check (true);
drop policy if exists "Permitir alteracao publica" on public.agenda_operacional;
create policy "Permitir alteracao publica" on public.agenda_operacional for update using (true) with check (true);
drop policy if exists "Permitir exclusao publica"  on public.agenda_operacional;
create policy "Permitir exclusao publica"  on public.agenda_operacional for delete using (true);

-- Tempo real: a TV do galpão atualiza sozinha quando a agenda muda.
do $$ begin
  alter publication supabase_realtime add table public.agenda_operacional;
exception when duplicate_object then null;
end $$;

-- Para desfazer (apaga a agenda inteira):
-- drop table public.agenda_operacional;
