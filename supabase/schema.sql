-- DesignVault customer showroom additions. Review and apply in Supabase SQL Editor after inspecting existing objects.
create table if not exists public.customer_requests (
 id uuid primary key default gen_random_uuid(),
 name text not null check (char_length(name) between 2 and 100),
 email text not null check (char_length(email) between 5 and 200),
 project_type text not null check (char_length(project_type) between 2 and 100),
 selected_product text check (char_length(selected_product) <= 120),
 details text not null check (char_length(details) between 10 and 4000),
 budget text check (char_length(budget) <= 100),
 timeline text check (char_length(timeline) <= 100),
 status text not null default 'new' check (status in ('new','reviewing','quoted','accepted','closed')),
 created_at timestamptz not null default now()
);
alter table public.customer_requests enable row level security;
drop policy if exists "Public can submit project requests" on public.customer_requests;
create policy "Public can submit project requests" on public.customer_requests for insert to anon, authenticated with check (status='new');
drop policy if exists "Allowlisted admins read project requests" on public.customer_requests;
create policy "Allowlisted admins read project requests" on public.customer_requests for select to authenticated using (exists(select 1 from public.admin_users a where a.user_id=auth.uid()));
drop policy if exists "Allowlisted admins update project requests" on public.customer_requests;
create policy "Allowlisted admins update project requests" on public.customer_requests for update to authenticated using (exists(select 1 from public.admin_users a where a.user_id=auth.uid())) with check (exists(select 1 from public.admin_users a where a.user_id=auth.uid()));

create table if not exists public.showroom_comments (
 id uuid primary key default gen_random_uuid(),
 display_name text not null check (char_length(display_name) between 2 and 60),
 email text not null check (char_length(email) between 5 and 200),
 product_slug text not null default 'general' check (char_length(product_slug) <= 100),
 content text not null check (char_length(content) between 3 and 1200),
 approved boolean not null default false,
 created_at timestamptz not null default now()
);
create index if not exists showroom_comments_approved_created_idx on public.showroom_comments(approved,created_at desc);
alter table public.showroom_comments enable row level security;
drop policy if exists "Public can read approved showroom comments" on public.showroom_comments;
create policy "Public can read approved showroom comments" on public.showroom_comments for select to anon, authenticated using (approved=true);
drop policy if exists "Public can submit pending showroom comments" on public.showroom_comments;
create policy "Public can submit pending showroom comments" on public.showroom_comments for insert to anon, authenticated with check (approved=false);
drop policy if exists "Allowlisted admins moderate showroom comments" on public.showroom_comments;
create policy "Allowlisted admins moderate showroom comments" on public.showroom_comments for update to authenticated using (exists(select 1 from public.admin_users a where a.user_id=auth.uid())) with check (exists(select 1 from public.admin_users a where a.user_id=auth.uid()));
