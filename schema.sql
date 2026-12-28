-- Execute este arquivo no SQL Editor do projeto Supabase da barbearia.
create table if not exists public.barbershop_bookings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  booking_date date not null,
  booking_time time not null,
  service text not null check (service in ('Corte clássico', 'Barba & toalha', 'Corte + barba')),
  status text not null default 'confirmed' check (status in ('confirmed', 'cancelled')),
  created_at timestamptz not null default now(),
  constraint booking_business_days check (extract(dow from booking_date) between 1 and 6),
  constraint booking_business_hours check (booking_time >= time '09:00' and booking_time <= time '18:00')
);

create unique index if not exists barbershop_one_active_booking_per_slot
  on public.barbershop_bookings (booking_date, booking_time)
  where status = 'confirmed';

alter table public.barbershop_bookings enable row level security;

drop policy if exists "Customers can view their own bookings" on public.barbershop_bookings;
create policy "Customers can view their own bookings"
  on public.barbershop_bookings for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Customers can book for themselves" on public.barbershop_bookings;
create policy "Customers can book for themselves"
  on public.barbershop_bookings for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Customers can cancel their own bookings" on public.barbershop_bookings;
create policy "Customers can cancel their own bookings"
  on public.barbershop_bookings for update to authenticated
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

create or replace function public.get_taken_slots(p_day date)
returns table (start_time time)
language sql
stable
security definer
set search_path = ''
as $$
  select b.booking_time
  from public.barbershop_bookings as b
  where b.booking_date = p_day and b.status = 'confirmed'
$$;

revoke all on function public.get_taken_slots(date) from public;
grant execute on function public.get_taken_slots(date) to anon, authenticated;
grant select, insert, update on public.barbershop_bookings to authenticated;

