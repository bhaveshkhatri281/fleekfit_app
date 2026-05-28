-- ============================================================
-- FleekFit — Complete Production Database Schema for Supabase
-- ============================================================
-- Run this entire file in the Supabase Dashboard → SQL Editor
-- ============================================================

-- -----------------------------------------------------------
-- 1. TABLES
-- -----------------------------------------------------------

-- Profiles (auto-created on user sign-up via trigger)
create table if not exists profiles (
  id uuid references auth.users on delete cascade primary key,
  full_name text,
  username text,
  bio text,
  email text,
  avatar_url text,
  phone_number text,
  gender text,
  country text,
  language text,
  preferred_styles text[],
  preferred_categories text[],
  preferred_sizes text[],
  notification_preferences jsonb default '{"orders": true, "wishlist": true, "collections": false, "promotions": false, "restock": false}'::jsonb,
  marketing_preferences jsonb default '{"email": false, "sms": false}'::jsonb,
  role text default 'customer',
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Product categories
create table if not exists categories (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  slug text not null unique,
  image_url text,
  description text,
  sort_order integer default 0,
  is_active boolean default true,
  created_at timestamp with time zone default now()
);

create index if not exists idx_categories_slug on categories(slug);
create index if not exists idx_categories_sort on categories(sort_order);

-- Products
create table if not exists products (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  description text,
  price numeric(10,2) not null,
  compare_at_price numeric(10,2),
  category_id uuid references categories(id) on delete set null,
  images text[] default '{}',
  sizes text[] default '{}',
  colors text[] default '{}',
  stock_quantity integer default 0,
  is_featured boolean default false,
  is_new_arrival boolean default false,
  is_trending boolean default false,
  material text,
  care_instructions text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

create index if not exists idx_products_category on products(category_id);
create index if not exists idx_products_featured on products(is_featured) where is_featured = true;
create index if not exists idx_products_trending on products(is_trending) where is_trending = true;
create index if not exists idx_products_new_arrival on products(is_new_arrival) where is_new_arrival = true;
create index if not exists idx_products_price on products(price);

-- Product collections (editorial / campaign groupings)
create table if not exists product_collections (
  id uuid default gen_random_uuid() primary key,
  name text not null,
  slug text not null unique,
  description text,
  image_url text,
  season text,
  sort_order integer default 0,
  is_active boolean default true,
  created_at timestamp with time zone default now()
);

create index if not exists idx_collections_slug on product_collections(slug);

-- Pivot: collection ↔ product
create table if not exists collection_products (
  id uuid default gen_random_uuid() primary key,
  collection_id uuid references product_collections(id) on delete cascade,
  product_id uuid references products(id) on delete cascade,
  sort_order integer default 0,
  created_at timestamp with time zone default now(),
  unique(collection_id, product_id)
);

create index if not exists idx_cp_collection on collection_products(collection_id);
create index if not exists idx_cp_product on collection_products(product_id);

-- User addresses
create table if not exists addresses (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references profiles(id) on delete cascade,
  full_name text not null,
  phone text,
  address_line_1 text not null,
  address_line_2 text,
  city text not null,
  state text not null,
  pincode text not null,
  is_default boolean default false,
  created_at timestamp with time zone default now()
);

create index if not exists idx_addresses_user on addresses(user_id);

-- Cart items
create table if not exists cart_items (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references profiles(id) on delete cascade,
  product_id uuid references products(id) on delete cascade,
  variant_id text not null,
  quantity integer not null default 1 check (quantity > 0),
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now(),
  unique(user_id, product_id, variant_id)
);

create index if not exists idx_cart_items_user on cart_items(user_id);

-- Wishlist items
create table if not exists wishlist_items (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references profiles(id) on delete cascade,
  product_id uuid references products(id) on delete cascade,
  created_at timestamp with time zone default now(),
  unique(user_id, product_id)
);

-- Orders
create table if not exists orders (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references profiles(id) on delete cascade,
  order_number text not null unique,
  status text not null default 'processing',
  subtotal numeric(10,2) not null,
  delivery_fee numeric(10,2) default 0,
  tax_amount numeric(10,2) default 0,
  total_amount numeric(10,2) not null,
  payment_method text,
  address_id uuid references addresses(id),
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Order items
create table if not exists order_items (
  id uuid default gen_random_uuid() primary key,
  order_id uuid references orders(id) on delete cascade,
  product_id uuid references products(id),
  product_name_snapshot text not null,
  product_image_snapshot text,
  variant_id text not null,
  quantity integer not null,
  product_price_snapshot numeric(10,2) not null,
  created_at timestamp with time zone default now()
);

-- Style preferences
create table if not exists style_preferences (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references profiles(id) on delete cascade,
  style_key text not null,
  created_at timestamp with time zone default now()
);

-- -----------------------------------------------------------
-- 2. ROW LEVEL SECURITY (RLS)
-- -----------------------------------------------------------

alter table profiles enable row level security;
alter table addresses enable row level security;
alter table cart_items enable row level security;
alter table wishlist_items enable row level security;
alter table orders enable row level security;
alter table order_items enable row level security;
alter table style_preferences enable row level security;
alter table style_preferences enable row level security;
alter table products enable row level security;
alter table categories enable row level security;
alter table product_collections enable row level security;
alter table collection_products enable row level security;

-- Profiles policies
create policy "Users can view own profile"
  on profiles for select using (auth.uid() = id);
create policy "Users can update own profile"
  on profiles for update using (auth.uid() = id);

-- -----------------------------------------------------------
-- 3. REALTIME PUBLICATION
-- -----------------------------------------------------------

begin;
  drop publication if exists supabase_realtime;
  create publication supabase_realtime;
commit;

alter publication supabase_realtime add table profiles;
alter publication supabase_realtime add table cart_items;
alter publication supabase_realtime add table wishlist_items;
alter publication supabase_realtime add table orders;
alter publication supabase_realtime add table order_items;
alter publication supabase_realtime add table style_preferences;
alter publication supabase_realtime add table products;

-- -----------------------------------------------------------
-- 4. STORAGE BUCKETS & POLICIES
-- -----------------------------------------------------------

insert into storage.buckets (id, name, public) values 
  ('product-images', 'product-images', true),
  ('profile-avatars', 'profile-avatars', true),
  ('editorial-banners', 'editorial-banners', true),
  ('collection-assets', 'collection-assets', true)
on conflict (id) do nothing;

-- Avatars policies
create policy "Avatar images are publicly accessible."
  on storage.objects for select using ( bucket_id = 'profile-avatars' );
create policy "Anyone can upload an avatar."
  on storage.objects for insert with check ( bucket_id = 'profile-avatars' );
create policy "Anyone can update an avatar."
  on storage.objects for update with check ( bucket_id = 'profile-avatars' );
create policy "Anyone can delete an avatar."
  on storage.objects for delete using ( bucket_id = 'profile-avatars' );
create policy "Users can insert own profile"
  on profiles for insert with check (auth.uid() = id);

-- Cart policies
create policy "Users can manage own cart"
  on cart_items for all using (auth.uid() = user_id);

-- Wishlist policies
create policy "Users can manage own wishlist"
  on wishlist_items for all using (auth.uid() = user_id);

-- Orders policies
create policy "Users can view own orders"
  on orders for select using (auth.uid() = user_id);
create policy "Users can create own orders"
  on orders for insert with check (auth.uid() = user_id);

-- Order items policies
create policy "Users can view own order items"
  on order_items for select using (
    auth.uid() = (select user_id from orders where id = order_id)
  );

-- Addresses policies
create policy "Users can manage own addresses"
  on addresses for all using (auth.uid() = user_id);

-- Style preferences policies
create policy "Users can manage own style preferences"
  on style_preferences for all using (auth.uid() = user_id);

-- Products — public read
create policy "Anyone can view products"
  on products for select using (true);

-- Categories — public read
create policy "Anyone can view categories"
  on categories for select using (true);

-- Collections — public read
create policy "Anyone can view collections"
  on product_collections for select using (true);
create policy "Anyone can view collection products"
  on collection_products for select using (true);

-- -----------------------------------------------------------
-- 3. TRIGGER — Auto-create profile on user sign-up
-- -----------------------------------------------------------

create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, full_name, email, avatar_url)
  values (
    new.id,
    new.raw_user_meta_data->>'full_name',
    new.email,
    new.raw_user_meta_data->>'avatar_url'
  );
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- -----------------------------------------------------------
-- 4. UPDATED_AT TRIGGER
-- -----------------------------------------------------------

create or replace function public.update_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists set_updated_at_profiles on profiles;
create trigger set_updated_at_profiles
  before update on profiles
  for each row execute procedure public.update_updated_at();

drop trigger if exists set_updated_at_products on products;
create trigger set_updated_at_products
  before update on products
  for each row execute procedure public.update_updated_at();

drop trigger if exists set_updated_at_orders on orders;
create trigger set_updated_at_orders
  before update on orders
  for each row execute procedure public.update_updated_at();

drop trigger if exists set_updated_at_cart_items on cart_items;
create trigger set_updated_at_cart_items
  before update on cart_items
  for each row execute procedure public.update_updated_at();
