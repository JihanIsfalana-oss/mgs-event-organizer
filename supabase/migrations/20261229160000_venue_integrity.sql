-- MG'S Event Organizer: integritas venue (tahap 2c; SRS 13.3, butir 13 dan 33; ERD v2 R3, R4, R6)
-- Prasyarat: 20261229150000. Aditif, tidak menghapus data, tidak mengubah fungsi yang ada.

-- 1. Prasyarat: events.venue_id wajib terisi (sudah NOT NULL di init_schema, diperiksa ulang).
do $$
begin
  if exists (select 1 from public.events where venue_id is null) then
    raise exception 'ada events.venue_id kosong, perbaiki data dulu';
  end if;
end
$$;

-- 2. Kunci referensi untuk FK komposit.
alter table public.events drop constraint if exists events_id_venue_uq;
alter table public.events add constraint events_id_venue_uq unique (id, venue_id);

alter table public.stands drop constraint if exists stands_id_venue_uq;
alter table public.stands add constraint stands_id_venue_uq unique (id, venue_id);

-- 3. Kolom venue_id pada registrasi: tambah nullable, backfill dari event, lalu NOT NULL.
alter table public.event_registrations add column if not exists venue_id uuid;

update public.event_registrations r
   set venue_id = e.venue_id
  from public.events e
 where e.id = r.event_id
   and r.venue_id is null;

do $$
begin
  if exists (select 1 from public.event_registrations where venue_id is null) then
    raise exception 'ada event_registrations.venue_id kosong setelah backfill';
  end if;
end
$$;

alter table public.event_registrations alter column venue_id set not null;

-- 4. Trigger pengisi venue_id saat insert, sehingga create_registration tidak perlu diubah.
create or replace function public.set_registration_venue()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.venue_id is null then
    select e.venue_id into new.venue_id
      from public.events e
     where e.id = new.event_id;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_event_registrations_set_venue on public.event_registrations;
create trigger trg_event_registrations_set_venue
  before insert on public.event_registrations
  for each row execute function public.set_registration_venue();

-- 5. FK komposit: registrasi harus berada di venue event-nya, dan stand harus berada di venue yang sama.
alter table public.event_registrations drop constraint if exists er_event_venue_fk;
alter table public.event_registrations add constraint er_event_venue_fk
  foreign key (event_id, venue_id) references public.events (id, venue_id) on delete restrict;

alter table public.event_registrations drop constraint if exists er_stand_venue_fk;
alter table public.event_registrations add constraint er_stand_venue_fk
  foreign key (stand_id, venue_id) references public.stands (id, venue_id) on delete restrict;

insert into supabase_migrations.schema_migrations (version, name)
  values ('20261229160000', 'venue_integrity')
  on conflict (version) do nothing;