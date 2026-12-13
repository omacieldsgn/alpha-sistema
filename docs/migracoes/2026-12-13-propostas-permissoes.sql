-- Faz o gerador de propostas voltar a salvar.
--
-- Diagnóstico (13/12/2026): a tabela public.propostas existe e está com RLS
-- ligada, mas sem as regras de permissão. Resultado: o banco recusa toda
-- gravação ("new row violates row-level security policy for table
-- propostas") e a lista de propostas salvas volta vazia. É o efeito da
-- primeira versão da migração 2026-11-30-propostas.sql, que criava as quatro
-- regras num bloco só — quando uma falhava, as outras sumiam junto.
--
-- Este script recria as quatro regras, um comando por regra.
-- Pode rodar mais de uma vez. Não apaga nem altera nenhuma proposta.
--
-- Como aplicar: Supabase → SQL Editor → New query → colar tudo → Run.

alter table public.propostas enable row level security;

drop policy if exists "Permitir leitura publica" on public.propostas;
create policy "Permitir leitura publica" on public.propostas for select using (true);

drop policy if exists "Permitir insercao publica" on public.propostas;
create policy "Permitir insercao publica" on public.propostas for insert with check (true);

drop policy if exists "Permitir alteracao publica" on public.propostas;
create policy "Permitir alteracao publica" on public.propostas for update using (true) with check (true);

drop policy if exists "Permitir exclusao publica" on public.propostas;
create policy "Permitir exclusao publica" on public.propostas for delete using (true);
