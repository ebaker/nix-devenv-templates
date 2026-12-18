-- Up Migration
create table notes (
  id serial primary key,
  text text not null,
  created_at timestamptz not null default now()
);

-- Down Migration
drop table notes;
