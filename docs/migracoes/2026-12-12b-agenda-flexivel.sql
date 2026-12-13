-- Agenda operacional flexível: direcionamentos, visitas técnicas, entregas,
-- assistência e itens livres (com ou sem projeto/cliente).
-- Aditiva: amplia os tipos aceitos e cria três colunas opcionais.
-- Nenhum agendamento existente é alterado. Pode rodar mais de uma vez.
--
-- Como aplicar: Supabase → SQL Editor → New query → colar tudo → Run.

alter table public.agenda_operacional
  drop constraint if exists agenda_operacional_tipo_check;
alter table public.agenda_operacional
  add constraint agenda_operacional_tipo_check
  check (tipo in ('producao', 'instalacao', 'medicao', 'entrega', 'assistencia', 'direcionamento', 'outro'));

alter table public.agenda_operacional add column if not exists titulo text;      -- "Priorizar a cozinha do Harley"
alter table public.agenda_operacional add column if not exists hora time;        -- opcional
alter table public.agenda_operacional add column if not exists prioridade text not null default 'normal';

do $$ begin
  alter table public.agenda_operacional
    add constraint agenda_operacional_prioridade_chk check (prioridade in ('normal', 'alta'));
exception when duplicate_object then null;
end $$;

-- Para desfazer (só depois de excluir os itens dos tipos novos):
-- alter table public.agenda_operacional drop constraint agenda_operacional_prioridade_chk;
-- alter table public.agenda_operacional drop column prioridade, drop column hora, drop column titulo;
-- alter table public.agenda_operacional drop constraint agenda_operacional_tipo_check;
-- alter table public.agenda_operacional add constraint agenda_operacional_tipo_check check (tipo in ('producao', 'instalacao'));
