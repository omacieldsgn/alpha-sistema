-- Gerador de propostas comerciais.
-- Aditiva: cria uma tabela nova, nao mexe em nada existente.
--
-- A proposta e um documento, nao dado relacional: ninguem consulta "todos os
-- modulos M01 de cozinha". Ela e sempre lida e gravada inteira. Por isso o
-- corpo (ambientes, modulos, especificacoes, parcelas) vive em `dados` jsonb,
-- em vez de quatro tabelas filhas que so existiriam para ser reagrupadas.
--
-- Fora do json ficam apenas os campos que a LISTA precisa para ordenar e
-- rotular sem abrir o documento, e a FK para o projeto.
--
-- projeto_id e nulo quando a proposta foi feita do zero, para um contato que
-- ainda nao virou projeto. O on delete set null preserva a proposta como
-- historico comercial mesmo que o projeto seja apagado depois.
create table if not exists public.propostas (
  id uuid primary key default gen_random_uuid(),
  projeto_id uuid references public.projetos(id) on delete set null,
  cliente_nome text not null,
  valor_total numeric not null default 0,
  dados jsonb not null default '{}'::jsonb,
  created_at timestamp with time zone default timezone('utc'::text, now()),
  updated_at timestamp with time zone default timezone('utc'::text, now())
);

create index if not exists propostas_projeto_id_idx on public.propostas (projeto_id);
create index if not exists propostas_created_at_idx on public.propostas (created_at desc);

alter table public.propostas enable row level security;

-- Mesmas politicas abertas das demais tabelas: o app e estatico e usa a chave anon.
--
-- Um bloco por politica, de proposito. Num unico `do $$` com quatro creates,
-- o handler de excecao desfaz TUDO que o bloco fez: basta uma politica ja
-- existir para as outras tres sumirem em silencio, e a tabela fica com RLS
-- ligada e nenhuma politica — leitura devolve vazio e escrita e recusada.
do $$ begin
  create policy "Permitir leitura publica" on public.propostas for select using (true);
exception when duplicate_object then null;
end $$;

do $$ begin
  create policy "Permitir insercao publica" on public.propostas for insert with check (true);
exception when duplicate_object then null;
end $$;

do $$ begin
  create policy "Permitir alteracao publica" on public.propostas for update using (true);
exception when duplicate_object then null;
end $$;

do $$ begin
  create policy "Permitir exclusao publica" on public.propostas for delete using (true);
exception when duplicate_object then null;
end $$;

-- Para desfazer:
-- drop table if exists public.propostas;
