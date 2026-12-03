-- Tabelas do ManuApp no Supabase (mesmas do SQLite, sem as colunas de controle)

create table setor (
  id text primary key,
  nome text not null
);

create table equipamento (
  id text primary key,
  nome text not null,
  codigo text not null,
  setor_id text not null references setor(id)
);

create table tecnico (
  id text primary key,
  nome text not null,
  especialidade text not null,
  telefone text not null
);

create table ordem_servico (
  id text primary key,
  descricao text not null,
  status text not null,
  data text not null,
  foto text,
  equipamento_id text not null references equipamento(id),
  tecnico_id text not null references tecnico(id)
);

-- Projeto acadêmico sem login: liberamos leitura/escrita para o app (chave pública).
alter table setor enable row level security;
alter table equipamento enable row level security;
alter table tecnico enable row level security;
alter table ordem_servico enable row level security;

create policy "acesso app" on setor for all to anon using (true) with check (true);
create policy "acesso app" on equipamento for all to anon using (true) with check (true);
create policy "acesso app" on tecnico for all to anon using (true) with check (true);
create policy "acesso app" on ordem_servico for all to anon using (true) with check (true);
