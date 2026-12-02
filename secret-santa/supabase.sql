-- Secret Santa: run in the SQL Editor of a dedicated Supabase project.
-- All sensitive records live in a private schema, unavailable to browser roles.
begin;
create schema if not exists ss_private;
revoke all on schema ss_private from public, anon, authenticated;
create table if not exists ss_private.rooms (
  code text primary key default upper(substr(replace(gen_random_uuid()::text,'-',''),1,12)),
  title text not null check (char_length(title) between 1 and 80),
  budget integer not null check (budget between 0 and 100000000),
  gift_date date,
  admin_token uuid not null unique default gen_random_uuid(),
  drawn boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists ss_private.people (
  id uuid primary key default gen_random_uuid(),
  room_code text not null references ss_private.rooms(code) on delete cascade,
  name text not null check (char_length(name) between 1 and 60),
  wish text not null default '' check (char_length(wish)<=500),
  token uuid not null unique default gen_random_uuid(),
  target uuid,
  joined_at timestamptz not null default now(),
  unique(room_code,id), unique(room_code,target),
  foreign key (room_code,target) references ss_private.people(room_code,id),
  check (target is null or id<>target)
);
create unique index if not exists ss_name_unique on ss_private.people(room_code,lower(name));
alter table ss_private.rooms enable row level security;
alter table ss_private.people enable row level security;
revoke all on all tables in schema ss_private from public, anon, authenticated;
create or replace function public.ss_action(op text,p jsonb default '{}'::jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  r ss_private.rooms%rowtype;
  me ss_private.people%rowtype;
  dest ss_private.people%rowtype;
  is_admin boolean := false;
  is_person boolean := false;
  c text := upper(trim(coalesce(p->>'code','')));
  t text := coalesce(p->>'token','');
  nm text := trim(coalesce(p->>'name',''));
  w text := trim(coalesce(p->>'wish',''));
  ids uuid[];
  targets uuid[];
  n integer;
  i integer;
  attempts integer := 0;
  valid boolean;
begin
  if op='create' then
    if char_length(trim(coalesce(p->>'title',''))) not between 1 and 80 then raise exception 'Guruh nomini tekshiring.'; end if;
    if coalesce(p->>'budget','') !~ '^[0-9]{1,9}$' then raise exception 'Budjetni tekshiring.'; end if;
    if (p->>'budget')::integer > 100000000 then raise exception 'Budjet juda katta.'; end if;
    insert into ss_private.rooms(title,budget,gift_date)
    values(trim(p->>'title'),(p->>'budget')::integer,nullif(p->>'date','')::date)
    returning * into r;
    return jsonb_build_object('code',r.code,'admin_token',r.admin_token);
  end if;
  -- Lock per room for atomic join/remove/draw; all reads see committed results.
  select * into r from ss_private.rooms where code=c for update;
  if not found then raise exception 'Xona topilmadi. Kodni tekshiring.'; end if;
  if op='join' then
    if r.drawn then raise exception 'Qur’a o‘tkazilgan. Ro‘yxat yopiq.'; end if;
    if char_length(nm) not between 1 and 60 or char_length(w)>500 then raise exception 'Ism yoki istak uzunligini tekshiring.'; end if;
    if (select count(*) from ss_private.people where room_code=c)>=100 then raise exception 'Xona to‘lgan.'; end if;
    if exists(select 1 from ss_private.people where room_code=c and lower(name)=lower(nm)) then raise exception 'Bu ism band. Familiyangizni ham yozing.'; end if;
    insert into ss_private.people(room_code,name,wish) values(c,nm,w) returning * into me;
    return jsonb_build_object('code',c,'person_token',me.token);
  end if;
  if t !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then raise exception 'Maxfiy kalit noto‘g‘ri.'; end if;
  is_admin := r.admin_token=t::uuid;
  select * into me from ss_private.people where room_code=c and token=t::uuid;
  is_person := found;
  if not is_admin and not is_person then raise exception 'Maxfiy kalit noto‘g‘ri.'; end if;
  if op='status' then
    return jsonb_build_object('code',r.code,'title',r.title,'budget',r.budget,'date',r.gift_date,'drawn',r.drawn,'admin',is_admin,
      'people',(select coalesce(jsonb_agg(jsonb_build_object('id',id,'name',name) order by joined_at,id),'[]'::jsonb) from ss_private.people where room_code=c),
      'me',case when is_person then jsonb_build_object('name',me.name,'wish',me.wish) else null end);
  elsif op='remove' then
    if not is_admin or r.drawn then raise exception 'Ro‘yxatni o‘zgartirib bo‘lmaydi.'; end if;
    delete from ss_private.people where room_code=c and id=(p->>'id')::uuid;
  elsif op='wish' then
    if not is_person then raise exception 'Ishtirokchi bo‘lish kerak.'; end if;
    if char_length(w)>500 then raise exception 'Istak 500 belgidan oshmasin.'; end if;
    update ss_private.people set wish=w where id=me.id;
  elsif op='draw' then
    if not is_admin then raise exception 'Faqat tashkilotchi qur’a tashlay oladi.'; end if;
    if r.drawn then raise exception 'Qur’a allaqachon o‘tkazilgan.'; end if;
    select array_agg(id order by id) into ids from ss_private.people where room_code=c;
    n:=coalesce(cardinality(ids),0);
    if n<3 then raise exception 'Kamida 3 ishtirokchi kerak.'; end if;
    -- Uniform shuffle with rejection of all self-matches. No mapping is returned.
    loop
      attempts:=attempts+1;
      if attempts>1000 then raise exception 'Qur’a xatosi. Qayta urinib ko‘ring.'; end if;
      select array_agg(x order by random()) into targets from unnest(ids) as a(x);
      valid:=true;
      for i in 1..n loop
        if ids[i]=targets[i] then valid:=false; exit; end if;
      end loop;
      exit when valid;
    end loop;
    for i in 1..n loop
      update ss_private.people set target=targets[i] where id=ids[i];
    end loop;
    update ss_private.rooms set drawn=true where code=c;
  elsif op='reveal' then
    if not is_person or not r.drawn then raise exception 'Qur’a hali tayyor emas.'; end if;
    select * into dest from ss_private.people where room_code=c and id=me.target;
    if not found then raise exception 'Natija topilmadi.'; end if;
    return jsonb_build_object('name',dest.name,'wish',dest.wish);
  else
    raise exception 'Noma’lum amal.';
  end if;
  return jsonb_build_object('ok',true);
end;
$$;
revoke all on function public.ss_action(text,jsonb) from public, anon, authenticated;
grant execute on function public.ss_action(text,jsonb) to anon, authenticated;
commit;
notify pgrst,'reload schema';
