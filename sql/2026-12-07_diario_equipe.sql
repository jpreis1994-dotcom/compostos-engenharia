-- Diário de Equipe (BETA) — 07/12/2026
-- Cria as tabelas do diário (onde cada um trabalhou em cada dia) e carrega
-- novembro/2026 a partir da planilha rateio_os_2_10.xlsx (até 20/11).
-- Pode rodar mais de uma vez: não duplica.
begin;
create table if not exists public.equipe_membros (
  id bigint generated always as identity primary key,
  nome text not null unique,
  forma_pagamento text not null default 'MENSAL' check (forma_pagamento in ('MENSAL','DIARIA','ACOMPANHAMENTO')),
  valor_referencia numeric(12,2),
  ativo boolean not null default true,
  ordem integer not null default 0,
  created_at timestamptz not null default now()
);
create table if not exists public.diario_equipe (
  id bigint generated always as identity primary key,
  data date not null,
  membro_id bigint not null references public.equipe_membros(id),
  situacao text not null default 'OS' check (situacao in ('OS','SEM_OS','FOLGA')),
  os_numero integer,
  peso numeric(6,2) not null default 1,
  com_cartao boolean not null default false,
  observacao text,
  created_at timestamptz not null default now()
);
create index if not exists diario_equipe_data_idx on public.diario_equipe(data);
alter table public.equipe_membros enable row level security;
alter table public.diario_equipe enable row level security;
drop policy if exists "Permitir tudo autenticado" on public.equipe_membros;
create policy "Permitir tudo autenticado" on public.equipe_membros for all to authenticated using (true) with check (true);
drop policy if exists "Permitir tudo autenticado" on public.diario_equipe;
create policy "Permitir tudo autenticado" on public.diario_equipe for all to authenticated using (true) with check (true);

insert into public.equipe_membros (nome, forma_pagamento, valor_referencia, ordem)
select * from (values
  ('Hugo', 'ACOMPANHAMENTO', null::numeric, 10),
  ('José Wemerson', 'MENSAL', 2100::numeric, 20),
  ('Lucas', 'MENSAL', 6000::numeric, 30),
  ('João Batista Cardoso', 'ACOMPANHAMENTO', 250::numeric, 40)
) as t(nome, forma_pagamento, valor_referencia, ordem)
where not exists (select 1 from public.equipe_membros m where m.nome = t.nome);

insert into public.diario_equipe (data, membro_id, situacao, os_numero, peso, com_cartao)
select t.data::date, m.id, t.situacao, t.os_numero, t.peso, t.com_cartao
from (values
  ('2026-11-02', 'Hugo', 'FOLGA', null, 1, false),
  ('2026-11-02', 'José Wemerson', 'FOLGA', null, 1, false),
  ('2026-11-02', 'Lucas', 'FOLGA', null, 1, false),
  ('2026-11-03', 'Hugo', 'OS', 155, 1, false),
  ('2026-11-03', 'José Wemerson', 'OS', 155, 1, false),
  ('2026-11-03', 'Lucas', 'OS', 155, 1, true),
  ('2026-11-04', 'Hugo', 'OS', 155, 1, false),
  ('2026-11-04', 'José Wemerson', 'OS', 155, 1, false),
  ('2026-11-04', 'Lucas', 'OS', 155, 1, true),
  ('2026-11-05', 'Hugo', 'OS', 155, 1, false),
  ('2026-11-05', 'José Wemerson', 'OS', 155, 1, false),
  ('2026-11-05', 'Lucas', 'OS', 155, 1, true),
  ('2026-11-06', 'José Wemerson', 'OS', 238, 1, false),
  ('2026-11-06', 'José Wemerson', 'OS', 269, 1, false),
  ('2026-11-06', 'Lucas', 'OS', 238, 1, true),
  ('2026-11-06', 'Lucas', 'OS', 269, 1, true),
  ('2026-11-09', 'José Wemerson', 'OS', 273, 1, false),
  ('2026-11-09', 'José Wemerson', 'OS', 274, 1, false),
  ('2026-11-09', 'Lucas', 'OS', 273, 1, true),
  ('2026-11-09', 'Lucas', 'OS', 274, 1, true),
  ('2026-11-10', 'José Wemerson', 'FOLGA', null, 1, false),
  ('2026-11-10', 'Lucas', 'SEM_OS', null, 1, false),
  ('2026-11-11', 'José Wemerson', 'OS', 275, 1, false),
  ('2026-11-11', 'Lucas', 'OS', 275, 1, true),
  ('2026-11-02', 'João Batista Cardoso', 'FOLGA', null, 1, false),
  ('2026-11-03', 'João Batista Cardoso', 'OS', 165, 1, false),
  ('2026-11-04', 'João Batista Cardoso', 'OS', 165, 1, false),
  ('2026-11-05', 'João Batista Cardoso', 'OS', 165, 1, false),
  ('2026-11-06', 'João Batista Cardoso', 'OS', 165, 1, false),
  ('2026-11-09', 'João Batista Cardoso', 'OS', 165, 1, false),
  ('2026-11-10', 'João Batista Cardoso', 'OS', 165, 1, false),
  ('2026-11-11', 'João Batista Cardoso', 'OS', 165, 1, false),
  ('2026-11-12', 'José Wemerson', 'OS', 165, 1, false),
  ('2026-11-12', 'Lucas', 'OS', 266, 1, true),
  ('2026-11-12', 'João Batista Cardoso', 'OS', 165, 1, false),
  ('2026-11-13', 'José Wemerson', 'OS', 266, 1, false),
  ('2026-11-13', 'Lucas', 'OS', 266, 1, true),
  ('2026-11-13', 'João Batista Cardoso', 'OS', 165, 1, false),
  ('2026-11-20', 'Hugo', 'FOLGA', null, 1, false),
  ('2026-11-20', 'José Wemerson', 'FOLGA', null, 1, false),
  ('2026-11-20', 'Lucas', 'FOLGA', null, 1, false),
  ('2026-11-20', 'João Batista Cardoso', 'FOLGA', null, 1, false)
) as t(data, nome, situacao, os_numero, peso, com_cartao)
join public.equipe_membros m on m.nome = t.nome
where not exists (
  select 1 from public.diario_equipe d
  where d.data = t.data::date and d.membro_id = m.id and d.situacao = t.situacao
    and d.os_numero is not distinct from t.os_numero
);
commit;
notify pgrst, 'reload schema';
select (select count(*) from public.equipe_membros) as membros, (select count(*) from public.diario_equipe) as dias_lancados;
