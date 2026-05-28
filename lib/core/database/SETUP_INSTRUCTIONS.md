# FleekFit — Supabase Database Setup Instructions

Follow these steps to set up the FleekFit database in your Supabase project.

---

## Prerequisites

- A Supabase project has been created
- You have access to the Supabase Dashboard for your project
- The project URL and publishable (anon) key are already set in the `.env` file

---

## Step 1 — Create the Database Schema

1. Go to your [Supabase Dashboard](https://supabase.com/dashboard)
2. Select your FleekFit project
3. Navigate to **SQL Editor** in the left sidebar
4. Click **"New query"**
5. Open the file `lib/core/database/schema.sql` from this project
6. Copy and paste the **entire contents** of `schema.sql` into the SQL Editor
7. Click **"Run"** (or press `Ctrl+Enter` / `Cmd+Enter`)
8. You should see a success message: `Success. No rows returned.`

---

## Step 2 — Insert Sample Data

1. In the SQL Editor, click **"New query"** again
2. Open the file `lib/core/database/seed_data.sql` from this project
3. Copy and paste the **entire contents** of `seed_data.sql` into the SQL Editor
4. Click **"Run"**
5. You should see a success message: `Success. No rows returned.`

---

## Step 3 — Verify the Setup

1. Navigate to **Table Editor** in the left sidebar
2. You should see the following tables listed:
   - `profiles`
   - `categories`
   - `products`
   - `addresses`
   - `cart_items`
   - `wishlist_items`
   - `orders`
   - `order_items`
   - `style_preferences`
3. Click on **`categories`** — you should see 2 rows (Outerwear, Bottoms)
4. Click on **`products`** — you should see 4 rows (the sample products)
5. Click on **`profiles`** — this will be empty until a user signs up

---

## Step 4 — Verify Row Level Security (RLS)

1. Navigate to **Authentication** → **Policies** in the left sidebar
2. Confirm that RLS is enabled on all user-data tables
3. Verify policies exist for:
   - `profiles` — select, update, insert (own data only)
   - `cart_items` — all operations (own data only)
   - `wishlist_items` — all operations (own data only)
   - `orders` — select and insert (own data only)
   - `order_items` — select (own data only, via order relationship)
   - `addresses` — all operations (own data only)
   - `style_preferences` — all operations (own data only)
   - `products` — public select
   - `categories` — public select

---

## Step 5 — Verify the Auto-Profile Trigger

1. Navigate to **Database** → **Functions** in the left sidebar
2. Confirm that the function `handle_new_user` exists
3. Navigate to **Database** → **Triggers**
4. Confirm that the trigger `on_auth_user_created` exists on `auth.users`
5. When a new user signs up, a corresponding row in `profiles` will be created automatically

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| `relation "profiles" already exists` | The schema has already been applied. Drop the tables first or skip this step. |
| `permission denied for table auth.users` | Make sure you are running the SQL as the `postgres` role (default in the SQL Editor). |
| RLS blocking all queries | Ensure the user is authenticated. Anonymous/unauthenticated requests will be blocked on user tables. |
| Trigger not firing | Check that the function and trigger were created successfully in the Database section. |

---

## Notes

- The `.env` file contains your Supabase credentials and is git-ignored for security
- Products and categories are publicly readable (no auth required)
- All user-specific data (cart, wishlist, orders, addresses) requires authentication
- The profile is auto-created when a user signs up via the `on_auth_user_created` trigger
