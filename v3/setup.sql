create table admins(uid uuid primary key);
create table cars(id bigint generated always as identity primary key,
 owner uuid not null default auth.uid(), owner_name text not null, phone text not null,
 reg text not null, make text not null, year int not null, fuel text not null, km int not null,
 price int not null check(price>0), photo text not null check(length(photo)<400000),
 created_at timestamptz default now());
create table offers(id bigint generated always as identity primary key,
 car_id bigint not null references cars on delete cascade, buyer uuid not null default auth.uid(),
 name text not null, phone text not null, amount int not null check(amount>0),
 created_at timestamptz default now());
create function is_admin() returns boolean language sql security definer set search_path=public
 as $$ select exists(select 1 from admins where uid=auth.uid()) $$;
alter table admins enable row level security;
alter table cars enable row level security;
alter table offers enable row level security;
create policy own_cars on cars for all to authenticated using(owner=auth.uid()) with check(owner=auth.uid());
create policy admin_read on cars for select to authenticated using(is_admin());
create policy admin_delete on cars for delete to authenticated using(is_admin());
create policy offer_add on offers for insert to authenticated with check(buyer=auth.uid());
create policy offer_read on offers for select to authenticated using(
 buyer=auth.uid() or is_admin() or exists(select 1 from cars c where c.id=car_id and c.owner=auth.uid()));
create view listings as select id,owner_name,make,year,fuel,km,price,photo from cars;
revoke all on listings from anon,authenticated;
grant select on listings to anon,authenticated;
