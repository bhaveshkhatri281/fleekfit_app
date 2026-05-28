-- ============================================================
-- FleekFit — Premium Fashion Seed Data
-- ============================================================
-- Run AFTER schema.sql in Supabase Dashboard → SQL Editor
-- ============================================================

-- -----------------------------------------------------------
-- 1. Categories (5)
-- -----------------------------------------------------------

insert into categories (name, slug, description, image_url, sort_order) values
  ('Outerwear',    'outerwear',    'Coats, blazers, and layering pieces',  'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=800', 1),
  ('Tops',         'tops',         'Shirts, knits, and essential layering', 'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=800', 2),
  ('Bottoms',      'bottoms',      'Trousers, skirts, and tailored fits',   'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=800', 3),
  ('Knitwear',     'knitwear',     'Cashmere, merino, and premium knits',   'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=800', 4),
  ('Accessories',  'accessories',  'Belts, scarves, and finishing touches',  'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800', 5)
on conflict (slug) do nothing;

-- -----------------------------------------------------------
-- 2. Products (15)
-- -----------------------------------------------------------

do $$
declare
  cat_outerwear uuid;
  cat_tops uuid;
  cat_bottoms uuid;
  cat_knitwear uuid;
  cat_accessories uuid;
begin
  select id into cat_outerwear  from categories where slug = 'outerwear';
  select id into cat_tops       from categories where slug = 'tops';
  select id into cat_bottoms    from categories where slug = 'bottoms';
  select id into cat_knitwear   from categories where slug = 'knitwear';
  select id into cat_accessories from categories where slug = 'accessories';

  -- 1. Structured Wool Overcoat
  insert into products (name, description, price, compare_at_price, category_id, images, sizes, colors, stock_quantity, is_featured, is_new_arrival, is_trending, material, care_instructions) values
  ('Structured Wool Overcoat',
   'A refined double-breasted overcoat in premium wool blend. Structured shoulders with a relaxed silhouette that drapes effortlessly over tailored or casual looks. The definitive cold-weather investment.',
   7490, 8990, cat_outerwear,
   array['https://images.unsplash.com/photo-1539533018447-63fcce2678e3?w=800', 'https://images.unsplash.com/photo-1544923246-77307dd270b0?w=800', 'https://images.unsplash.com/photo-1548624313-0396c75e4b1a?w=800'],
   array['S', 'M', 'L', 'XL'], array['Charcoal', 'Camel'], 18, true, true, true,
   '70% Wool, 20% Polyamide, 10% Cashmere', 'Dry clean only');

  -- 2. Relaxed Linen Shirt
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_featured, is_new_arrival, material, care_instructions) values
  ('Relaxed Linen Shirt',
   'Breathable pure linen with a relaxed camp collar. Designed for warm-weather ease — lightweight, slightly textured, and effortlessly elegant whether worn tucked or untucked.',
   2890, cat_tops,
   array['https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=800', 'https://images.unsplash.com/photo-1603252109303-2751441dd157?w=800'],
   array['S', 'M', 'L', 'XL'], array['White', 'Sand'], 35, true, true,
   '100% European Linen', 'Machine wash cold, hang dry');

  -- 3. Pleated Wide Leg Trousers
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_featured, is_trending, material, care_instructions) values
  ('Pleated Wide Leg Trousers',
   'Front-pleated trousers with a wide, fluid leg. Cut from a soft wool-blend crepe that moves beautifully. A modern silhouette for contemporary wardrobes.',
   4490, cat_bottoms,
   array['https://images.unsplash.com/photo-1594938298603-c8148c4dae35?w=800', 'https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=800'],
   array['28', '30', '32', '34', '36'], array['Black', 'Olive'], 28, true, true,
   '65% Wool, 35% Polyester', 'Dry clean recommended');

  -- 4. Cashmere Blend Crew Knit
  insert into products (name, description, price, compare_at_price, category_id, images, sizes, colors, stock_quantity, is_featured, is_new_arrival, is_trending, material, care_instructions) values
  ('Cashmere Blend Crew Knit',
   'Ultra-soft cashmere-wool blend in a relaxed crew neck. Fine-gauge knit with ribbed cuffs and hem. The essential layer for transitional dressing.',
   5990, 6990, cat_knitwear,
   array['https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=800', 'https://images.unsplash.com/photo-1434389677669-e08b4cda3a00?w=800'],
   array['S', 'M', 'L', 'XL'], array['Oatmeal', 'Navy'], 22, true, true, true,
   '60% Wool, 40% Cashmere', 'Hand wash or dry clean');

  -- 5. Minimal Leather Belt
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_featured, material, care_instructions) values
  ('Minimal Leather Belt',
   'A sleek belt in full-grain Italian leather with a brushed silver buckle. The perfect finishing detail for both tailored trousers and relaxed denim.',
   1490, cat_accessories,
   array['https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800'],
   array['S', 'M', 'L'], array['Black', 'Tan'], 45, true,
   'Full-grain Italian leather', 'Wipe with leather conditioner');

  -- 6. Cotton Poplin Dress Shirt
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_new_arrival, material, care_instructions) values
  ('Cotton Poplin Dress Shirt',
   'Crisp poplin construction with a slim-tailored fit. Mother-of-pearl buttons, French seams, and a cutaway collar — refined details for modern formality.',
   2490, cat_tops,
   array['https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=800', 'https://images.unsplash.com/photo-1598033129183-c4f50c736c10?w=800'],
   array['S', 'M', 'L', 'XL', 'XXL'], array['White', 'Light Blue'], 40, true,
   '100% Cotton Poplin', 'Machine wash, iron medium heat');

  -- 7. Draped Trench Coat
  insert into products (name, description, price, compare_at_price, category_id, images, sizes, colors, stock_quantity, is_trending, material, care_instructions) values
  ('Draped Trench Coat',
   'A contemporary take on the classic trench. Fluid drape, oversized lapels, and a detachable belt. Water-resistant cotton gabardine for unpredictable weather.',
   8990, 10990, cat_outerwear,
   array['https://images.unsplash.com/photo-1544923246-77307dd270b0?w=800', 'https://images.unsplash.com/photo-1548624313-0396c75e4b1a?w=800'],
   array['S', 'M', 'L', 'XL'], array['Khaki', 'Black'], 12, true,
   'Cotton Gabardine', 'Dry clean only');

  -- 8. Slim Tapered Trousers
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_trending, material, care_instructions) values
  ('Slim Tapered Trousers',
   'Modern slim-fit trousers with a tapered leg. Crafted from premium stretch fabric for all-day comfort and a sharp, clean silhouette.',
   3490, cat_bottoms,
   array['https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=800'],
   array['28', '30', '32', '34', '36'], array['Charcoal', 'Navy'], 32, true,
   '97% Cotton, 3% Elastane', 'Machine wash cold');

  -- 9. Merino Turtleneck
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_featured, is_trending, material, care_instructions) values
  ('Merino Turtleneck',
   'Fine-gauge merino wool turtleneck with a slim, contemporary fit. Naturally temperature-regulating and exceptionally soft against the skin.',
   3990, cat_knitwear,
   array['https://images.unsplash.com/photo-1434389677669-e08b4cda3a00?w=800', 'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=800'],
   array['S', 'M', 'L', 'XL'], array['Black', 'Cream'], 25, true, true,
   '100% Extra-fine Merino Wool', 'Hand wash cold');

  -- 10. Silk Blend Camisole
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_new_arrival, material, care_instructions) values
  ('Silk Blend Camisole',
   'Delicate silk-blend camisole with adjustable straps and a bias cut that skims the body. A versatile layer for evening or beneath tailored blazers.',
   2290, cat_tops,
   array['https://images.unsplash.com/photo-1564257631407-4deb1f99d992?w=800'],
   array['XS', 'S', 'M', 'L'], array['Champagne', 'Black'], 30, true,
   '70% Silk, 30% Polyester', 'Dry clean only');

  -- 11. Textured Knit Cardigan
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_new_arrival, material, care_instructions) values
  ('Textured Knit Cardigan',
   'A chunky-gauge cardigan with a textured basketweave pattern. Oversized fit with horn buttons — the kind of piece that elevates weekend dressing.',
   4990, cat_knitwear,
   array['https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=800'],
   array['S', 'M', 'L', 'XL'], array['Oatmeal'], 20, true,
   '80% Wool, 20% Alpaca', 'Hand wash, lay flat to dry');

  -- 12. Tailored Blazer
  insert into products (name, description, price, compare_at_price, category_id, images, sizes, colors, stock_quantity, is_featured, is_trending, material, care_instructions) values
  ('Tailored Blazer',
   'A single-breasted blazer with a notch lapel and a slightly relaxed fit. Half-lined in cupro for breathability. Works as well with denim as with dress trousers.',
   6990, 7990, cat_outerwear,
   array['https://images.unsplash.com/photo-1591047139829-d91aecb6caea?w=800', 'https://images.unsplash.com/photo-1544923246-77307dd270b0?w=800'],
   array['S', 'M', 'L', 'XL'], array['Navy', 'Sand'], 15, true, true,
   '100% Italian Wool', 'Dry clean only');

  -- 13. Pleated Midi Skirt
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_new_arrival, is_trending, material, care_instructions) values
  ('Pleated Midi Skirt',
   'Accordion-pleated midi skirt in a fluid satin-finish fabric. Elasticated waistband for comfort, dramatic movement when you walk. A statement of understated elegance.',
   3290, cat_bottoms,
   array['https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?w=800'],
   array['XS', 'S', 'M', 'L'], array['Bronze', 'Black'], 24, true, true,
   '100% Polyester Satin', 'Hand wash, do not wring');

  -- 14. Cashmere Scarf
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_featured, material, care_instructions) values
  ('Cashmere Scarf',
   'Generously sized pure cashmere scarf with raw-edge finish. Impossibly soft, featherweight, and warm — the accessory that transforms any outfit.',
   2990, cat_accessories,
   array['https://images.unsplash.com/photo-1601925260368-ae2f83cf8b7f?w=800'],
   array['One Size'], array['Grey', 'Camel', 'Black'], 30, true,
   '100% Mongolian Cashmere', 'Dry clean or gentle hand wash');

  -- 15. Ribbed Tank Top
  insert into products (name, description, price, category_id, images, sizes, colors, stock_quantity, is_new_arrival, material, care_instructions) values
  ('Ribbed Tank Top',
   'A slim-fit ribbed tank in organic cotton. Wide straps, scoop neck, and a slightly longer length for easy tucking. An everyday essential elevated.',
   1290, cat_tops,
   array['https://images.unsplash.com/photo-1564257631407-4deb1f99d992?w=800'],
   array['XS', 'S', 'M', 'L', 'XL'], array['White', 'Black', 'Olive'], 50, true,
   '100% Organic Cotton', 'Machine wash cold');

end $$;

-- -----------------------------------------------------------
-- 3. Editorial Collections (3)
-- -----------------------------------------------------------

insert into product_collections (name, slug, description, image_url, season, sort_order) values
  ('The Essentials',
   'the-essentials',
   'Foundational pieces for the considered wardrobe. Timeless silhouettes that transcend seasons.',
   'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800',
   'YEAR-ROUND',
   1),
  ('After Hours',
   'after-hours',
   'The evening edit. Refined pieces that transition seamlessly from day to night.',
   'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=800',
   'EVENING EDIT',
   2),
  ('Quiet Luxury',
   'quiet-luxury',
   'Understated excellence. Premium materials, impeccable construction, and a deliberate absence of logos.',
   'https://images.unsplash.com/photo-1441984904996-e0b6ba687e04?w=800',
   'AUTUMN / WINTER 2025',
   3)
on conflict (slug) do nothing;

-- Link products to collections
do $$
declare
  col_essentials uuid;
  col_afterhours uuid;
  col_quiet uuid;
begin
  select id into col_essentials from product_collections where slug = 'the-essentials';
  select id into col_afterhours from product_collections where slug = 'after-hours';
  select id into col_quiet      from product_collections where slug = 'quiet-luxury';

  -- The Essentials: everyday foundations
  insert into collection_products (collection_id, product_id, sort_order)
  select col_essentials, id, row_number() over (order by name)
  from products where name in (
    'Relaxed Linen Shirt', 'Slim Tapered Trousers', 'Minimal Leather Belt',
    'Cotton Poplin Dress Shirt', 'Ribbed Tank Top'
  )
  on conflict (collection_id, product_id) do nothing;

  -- After Hours: evening pieces
  insert into collection_products (collection_id, product_id, sort_order)
  select col_afterhours, id, row_number() over (order by name)
  from products where name in (
    'Silk Blend Camisole', 'Tailored Blazer', 'Pleated Midi Skirt',
    'Cashmere Scarf'
  )
  on conflict (collection_id, product_id) do nothing;

  -- Quiet Luxury: premium investment pieces
  insert into collection_products (collection_id, product_id, sort_order)
  select col_quiet, id, row_number() over (order by name)
  from products where name in (
    'Structured Wool Overcoat', 'Cashmere Blend Crew Knit', 'Draped Trench Coat',
    'Merino Turtleneck', 'Pleated Wide Leg Trousers'
  )
  on conflict (collection_id, product_id) do nothing;

end $$;
