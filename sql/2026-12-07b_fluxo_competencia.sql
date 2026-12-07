-- Fluxo de caixa: competência e agrupador de rateio (pagamentos do Diário de Equipe, beta) — 07/12/2026
alter table public.fluxo_caixa add column if not exists competencia text;   -- AAAA-MM (mês trabalhado)
alter table public.fluxo_caixa add column if not exists rateio_id text;     -- linhas do mesmo pagamento rateado
create index if not exists fluxo_caixa_rateio_id_idx on public.fluxo_caixa(rateio_id);
notify pgrst, 'reload schema';
