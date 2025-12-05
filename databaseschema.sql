DROP TABLE IF EXISTS "public"."migrations";
-- Sequence and defined type
CREATE SEQUENCE IF NOT EXISTS migrations_id_seq;

-- Table Definition
CREATE TABLE "public"."migrations" (
    "id" int4 NOT NULL DEFAULT nextval('migrations_id_seq'::regclass),
    "migration" varchar(255) NOT NULL,
    "batch" int4 NOT NULL,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."brands";
-- Table Definition
CREATE TABLE "public"."brands" (
    "id" uuid NOT NULL,
    "name" varchar(255) NOT NULL,
    "country" varchar(255) NOT NULL,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."roles";
-- Table Definition
CREATE TABLE "public"."roles" (
    "id" uuid NOT NULL,
    "name" varchar(255) NOT NULL,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."users";
-- Table Definition
CREATE TABLE "public"."users" (
    "id" uuid NOT NULL,
    "role_id" uuid NOT NULL,
    "name" varchar(255) NOT NULL,
    "email" varchar(255) NOT NULL,
    "email_verified_at" timestamp(0),
    "password" varchar(255) NOT NULL,
    "remember_token" varchar(100),
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "users_role_id_foreign" FOREIGN KEY ("role_id") REFERENCES "public"."roles"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);


-- Indices
CREATE UNIQUE INDEX users_email_unique ON public.users USING btree (email);

DROP TABLE IF EXISTS "public"."user_profiles";
-- Table Definition
CREATE TABLE "public"."user_profiles" (
    "id" uuid NOT NULL,
    "user_id" uuid NOT NULL,
    "phone" varchar(255),
    "gender" varchar(255),
    "birth_date" date,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "user_profiles_user_id_foreign" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."addresses";
-- Table Definition
CREATE TABLE "public"."addresses" (
    "id" uuid NOT NULL,
    "user_id" uuid NOT NULL,
    "recipient_name" varchar(255) NOT NULL,
    "address_line" varchar(255) NOT NULL,
    "city" varchar(255) NOT NULL,
    "postal_code" varchar(255) NOT NULL,
    "is_primary" bool NOT NULL DEFAULT false,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "addresses_user_id_foreign" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."categories";
-- Table Definition
CREATE TABLE "public"."categories" (
    "id" uuid NOT NULL,
    "parent_id" uuid,
    "name" varchar(255) NOT NULL,
    "slug" varchar(255) NOT NULL,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "categories_parent_id_foreign" FOREIGN KEY ("parent_id") REFERENCES "public"."categories"("id") ON DELETE SET NULL,
    PRIMARY KEY ("id")
);


-- Indices
CREATE UNIQUE INDEX categories_slug_unique ON public.categories USING btree (slug);

DROP TABLE IF EXISTS "public"."attributes";
-- Table Definition
CREATE TABLE "public"."attributes" (
    "id" uuid NOT NULL,
    "name" varchar(255) NOT NULL,
    "type" varchar(255) NOT NULL,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."attribute_values";
-- Table Definition
CREATE TABLE "public"."attribute_values" (
    "id" uuid NOT NULL,
    "attribute_id" uuid NOT NULL,
    "value" varchar(255) NOT NULL,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "attribute_values_attribute_id_foreign" FOREIGN KEY ("attribute_id") REFERENCES "public"."attributes"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."discounts";
-- Table Definition
CREATE TABLE "public"."discounts" (
    "id" uuid NOT NULL,
    "code" varchar(255) NOT NULL,
    "type" varchar(255) NOT NULL,
    "amount" int4 NOT NULL,
    "min_purchase" int4 NOT NULL DEFAULT 0,
    "start_date" timestamp(0) NOT NULL,
    "end_date" timestamp(0),
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    PRIMARY KEY ("id")
);


-- Indices
CREATE UNIQUE INDEX discounts_code_unique ON public.discounts USING btree (code);

DROP TABLE IF EXISTS "public"."products";
-- Table Definition
CREATE TABLE "public"."products" (
    "id" uuid NOT NULL,
    "brand_id" uuid NOT NULL,
    "category_id" uuid NOT NULL,
    "name" varchar(255) NOT NULL,
    "slug" varchar(255) NOT NULL,
    "description" text,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "products_brand_id_foreign" FOREIGN KEY ("brand_id") REFERENCES "public"."brands"("id") ON DELETE CASCADE,
    CONSTRAINT "products_category_id_foreign" FOREIGN KEY ("category_id") REFERENCES "public"."categories"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);


-- Indices
CREATE UNIQUE INDEX products_slug_unique ON public.products USING btree (slug);

DROP TABLE IF EXISTS "public"."product_images";
-- Table Definition
CREATE TABLE "public"."product_images" (
    "id" uuid NOT NULL,
    "product_id" uuid NOT NULL,
    "image_url" varchar(255) NOT NULL,
    "is_thumbnail" bool NOT NULL DEFAULT false,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "product_images_product_id_foreign" FOREIGN KEY ("product_id") REFERENCES "public"."products"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."product_variants";
-- Table Definition
CREATE TABLE "public"."product_variants" (
    "id" uuid NOT NULL,
    "product_id" uuid NOT NULL,
    "sku" varchar(255) NOT NULL,
    "price_adjustment" int4 NOT NULL DEFAULT 0,
    "stock" int4 NOT NULL DEFAULT 0,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "product_variants_product_id_foreign" FOREIGN KEY ("product_id") REFERENCES "public"."products"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);


-- Indices
CREATE UNIQUE INDEX product_variants_sku_unique ON public.product_variants USING btree (sku);

DROP TABLE IF EXISTS "public"."variant_attribute_values";
-- Table Definition
CREATE TABLE "public"."variant_attribute_values" (
    "id" uuid NOT NULL,
    "variant_id" uuid NOT NULL,
    "attribute_value_id" uuid NOT NULL,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "variant_attribute_values_variant_id_foreign" FOREIGN KEY ("variant_id") REFERENCES "public"."product_variants"("id") ON DELETE CASCADE,
    CONSTRAINT "variant_attribute_values_attribute_value_id_foreign" FOREIGN KEY ("attribute_value_id") REFERENCES "public"."attribute_values"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."reviews";
-- Table Definition
CREATE TABLE "public"."reviews" (
    "id" uuid NOT NULL,
    "user_id" uuid NOT NULL,
    "product_id" uuid NOT NULL,
    "rating" int4 NOT NULL,
    "comment" text,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "reviews_user_id_foreign" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE CASCADE,
    CONSTRAINT "reviews_product_id_foreign" FOREIGN KEY ("product_id") REFERENCES "public"."products"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."carts";
-- Table Definition
CREATE TABLE "public"."carts" (
    "id" uuid NOT NULL,
    "user_id" uuid NOT NULL,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "carts_user_id_foreign" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."cart_items";
-- Table Definition
CREATE TABLE "public"."cart_items" (
    "id" uuid NOT NULL,
    "cart_id" uuid NOT NULL,
    "variant_id" uuid NOT NULL,
    "quantity" int4 NOT NULL DEFAULT 1,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "cart_items_cart_id_foreign" FOREIGN KEY ("cart_id") REFERENCES "public"."carts"("id") ON DELETE CASCADE,
    CONSTRAINT "cart_items_variant_id_foreign" FOREIGN KEY ("variant_id") REFERENCES "public"."product_variants"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."orders";
-- Table Definition
CREATE TABLE "public"."orders" (
    "id" uuid NOT NULL,
    "user_id" uuid NOT NULL,
    "address_id" uuid NOT NULL,
    "total_price" int4 NOT NULL,
    "status" varchar(255) NOT NULL DEFAULT 'pending'::character varying,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "orders_user_id_foreign" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE CASCADE,
    CONSTRAINT "orders_address_id_foreign" FOREIGN KEY ("address_id") REFERENCES "public"."addresses"("id"),
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."order_items";
-- Table Definition
CREATE TABLE "public"."order_items" (
    "id" uuid NOT NULL,
    "order_id" uuid NOT NULL,
    "variant_id" uuid NOT NULL,
    "quantity" int4 NOT NULL,
    "price_per_unit" int4 NOT NULL,
    "subtotal" int4 NOT NULL,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "order_items_order_id_foreign" FOREIGN KEY ("order_id") REFERENCES "public"."orders"("id") ON DELETE CASCADE,
    CONSTRAINT "order_items_variant_id_foreign" FOREIGN KEY ("variant_id") REFERENCES "public"."product_variants"("id"),
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."payments";
-- Table Definition
CREATE TABLE "public"."payments" (
    "id" uuid NOT NULL,
    "order_id" uuid NOT NULL,
    "method" varchar(255) NOT NULL,
    "status" varchar(255) NOT NULL,
    "transaction_time" timestamp(0) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "payments_order_id_foreign" FOREIGN KEY ("order_id") REFERENCES "public"."orders"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."shippings";
-- Table Definition
CREATE TABLE "public"."shippings" (
    "id" uuid NOT NULL,
    "order_id" uuid NOT NULL,
    "courier" varchar(255) NOT NULL,
    "tracking_number" varchar(255),
    "cost" int4 NOT NULL DEFAULT 0,
    "created_at" timestamp(0),
    "updated_at" timestamp(0),
    CONSTRAINT "shippings_order_id_foreign" FOREIGN KEY ("order_id") REFERENCES "public"."orders"("id") ON DELETE CASCADE,
    PRIMARY KEY ("id")
);

DROP TABLE IF EXISTS "public"."sessions";
-- Table Definition
CREATE TABLE "public"."sessions" (
    "id" varchar(255) NOT NULL,
    "user_id" int8,
    "ip_address" varchar(45),
    "user_agent" text,
    "payload" text NOT NULL,
    "last_activity" int4 NOT NULL,
    PRIMARY KEY ("id")
);


-- Indices
CREATE INDEX sessions_user_id_index ON public.sessions USING btree (user_id);
CREATE INDEX sessions_last_activity_index ON public.sessions USING btree (last_activity);

DROP VIEW IF EXISTS "public"."Product Inventory View";
 SELECT p.name AS product_name,
    b.name AS brand_name,
    c.name AS category_name,
    count(pv.id) AS variant_count,
    COALESCE(sum(pv.stock), (0)::bigint) AS total_stock
   FROM (((products p
     JOIN brands b ON ((p.brand_id = b.id)))
     JOIN categories c ON ((p.category_id = c.id)))
     LEFT JOIN product_variants pv ON ((p.id = pv.product_id)))
  GROUP BY p.id, p.name, b.name, c.name
  ORDER BY COALESCE(sum(pv.stock), (0)::bigint) DESC
 LIMIT 5;

DROP VIEW IF EXISTS "public"."Monthly Sales Report";
 SELECT to_char(created_at, 'YYYY-MM'::text) AS month,
    count(id) AS total_orders,
    sum(total_price) AS total_revenue,
    count(
        CASE
            WHEN ((status)::text = 'completed'::text) THEN 1
            ELSE NULL::integer
        END) AS completed_orders,
    count(
        CASE
            WHEN ((status)::text = 'cancelled'::text) THEN 1
            ELSE NULL::integer
        END) AS cancelled_orders
   FROM orders
  GROUP BY (to_char(created_at, 'YYYY-MM'::text))
  ORDER BY (to_char(created_at, 'YYYY-MM'::text)) DESC;

DROP VIEW IF EXISTS "public"."Customer Lifetime Value";
 SELECT u.name AS customer_name,
    u.email,
    up.phone,
    count(o.id) AS total_transaction_count,
    sum(o.total_price) AS total_spent,
    max(o.created_at) AS last_order_date
   FROM ((users u
     JOIN user_profiles up ON ((u.id = up.user_id)))
     JOIN orders o ON ((u.id = o.user_id)))
  WHERE ((o.status)::text <> 'cancelled'::text)
  GROUP BY u.id, u.name, u.email, up.phone
  ORDER BY (sum(o.total_price)) DESC
 LIMIT 5;

INSERT INTO "public"."migrations" ("id", "migration", "batch") VALUES
(1, '2025_12_04_112857_create_master_data_tables', 1),
(2, '2025_12_04_112857_create_products_tables', 1),
(3, '2025_12_04_112859_create_orders_tables', 1),
(4, '2025_12_04_115138_create_sessions_table', 1);
INSERT INTO "public"."brands" ("id", "name", "country", "created_at", "updated_at") VALUES
('019aec79-1b19-71bb-bb4b-b1abbeba95f8', 'Apple', 'USA', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', 'Samsung', 'South Korea', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b1b-72e5-8c7e-2cdfb38cfd5c', 'Sony', 'Japan', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b1c-71a8-b522-b41cc9cbcd06', 'Logitech', 'Swiss', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b1d-73d8-8168-9f255086d642', 'Asus', 'Taiwan', '2025-12-05 03:05:51', '2025-12-05 03:05:51');
INSERT INTO "public"."roles" ("id", "name", "created_at", "updated_at") VALUES
('019aec79-180b-7136-935a-4b523f3453ee', 'Administrator', '2025-12-05 03:05:50', '2025-12-05 03:05:50'),
('019aec79-1831-7194-b865-6a3ee80671d7', 'Customer', '2025-12-05 03:05:50', '2025-12-05 03:05:50');
INSERT INTO "public"."users" ("id", "role_id", "name", "email", "email_verified_at", "password", "remember_token", "created_at", "updated_at") VALUES
('019aec79-1986-73f3-ab4e-689d2a3871d8', '019aec79-180b-7136-935a-4b523f3453ee', 'System Administrator', 'admin@store.test', '2025-12-05 03:05:50', '$2y$12$vbv5umvb034.daWLZKHw4.1NCHWNwmyXH/9ACC.3KmOxXiASmFBjq', NULL, '2025-12-05 03:05:50', '2025-12-05 03:05:50'),
('019aec79-1af1-7051-a11b-e64ac31ff82b', '019aec79-1831-7194-b865-6a3ee80671d7', 'John Doe', 'john@example.com', '2025-12-05 03:05:51', '$2y$12$z14.ksTUFCDJJxlnQyFaZeZxRNDcpx6LFv8dBFj1741If8utoQQvG', NULL, '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-29af-711a-9323-186af04cd112', '019aec79-1831-7194-b865-6a3ee80671d7', 'Garth Feest', 'gerhard.mraz@example.net', '2025-12-05 03:05:54', '$2y$12$Vi67MPkS/lw/6DjVZyoeYui5WlUVP38uWuFihvYZv8GOkcoCXN0EO', 'WEVrv6xALB', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29cf-7223-936b-cb8c8d6d62dd', '019aec79-1831-7194-b865-6a3ee80671d7', 'Dr. Robbie Zemlak', 'clemens91@example.com', '2025-12-05 03:05:54', '$2y$12$Vi67MPkS/lw/6DjVZyoeYui5WlUVP38uWuFihvYZv8GOkcoCXN0EO', 'hL0AA6BIVo', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29d1-7270-9c8f-d2c6bf64c93f', '019aec79-1831-7194-b865-6a3ee80671d7', 'Eulalia Lueilwitz', 'kelli.runolfsson@example.com', '2025-12-05 03:05:54', '$2y$12$Vi67MPkS/lw/6DjVZyoeYui5WlUVP38uWuFihvYZv8GOkcoCXN0EO', 'qtwVBhjbsK', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29d2-721c-b26e-8dfd6cdca2c5', '019aec79-1831-7194-b865-6a3ee80671d7', 'Rico Gislason', 'hbechtelar@example.net', '2025-12-05 03:05:54', '$2y$12$Vi67MPkS/lw/6DjVZyoeYui5WlUVP38uWuFihvYZv8GOkcoCXN0EO', 'MJlOYInA2l', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29d3-7350-89fb-b43a8483be22', '019aec79-1831-7194-b865-6a3ee80671d7', 'Dr. Randi Beahan Sr.', 'hyatt.paige@example.com', '2025-12-05 03:05:54', '$2y$12$Vi67MPkS/lw/6DjVZyoeYui5WlUVP38uWuFihvYZv8GOkcoCXN0EO', 'TPrXaXYQ7k', '2025-12-05 03:05:54', '2025-12-05 03:05:54');
INSERT INTO "public"."user_profiles" ("id", "user_id", "phone", "gender", "birth_date", "created_at", "updated_at") VALUES
('019aec79-1b13-726c-a3c4-16b00f585707', '019aec79-1af1-7051-a11b-e64ac31ff82b', '+1-555-0199', 'Male', '1995-07-15', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-29d4-722f-b742-1a6b695e3abc', '019aec79-29af-711a-9323-186af04cd112', '08123456789', 'Male', NULL, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29d5-7265-9c9f-dc6204f899d8', '019aec79-29cf-7223-936b-cb8c8d6d62dd', '08123456789', 'Male', NULL, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29d7-705e-b947-f93c92f3c80d', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '08123456789', 'Male', NULL, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29d8-7133-a5f4-516727ba4ae9', '019aec79-29d2-721c-b26e-8dfd6cdca2c5', '08123456789', 'Male', NULL, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29d9-71c0-a302-0aceacf26466', '019aec79-29d3-7350-89fb-b43a8483be22', '08123456789', 'Male', NULL, '2025-12-05 03:05:54', '2025-12-05 03:05:54');
INSERT INTO "public"."addresses" ("id", "user_id", "recipient_name", "address_line", "city", "postal_code", "is_primary", "created_at", "updated_at") VALUES
('1b23fbc7-34d9-4bc7-9c9a-90046d712049', '019aec79-29af-711a-9323-186af04cd112', 'Garth Feest', 'Random St.', 'Jakarta', '12345', 't', NULL, NULL),
('3ac3e9fc-8131-4cda-b56b-1649810c07de', '019aec79-29d2-721c-b26e-8dfd6cdca2c5', 'Rico Gislason', 'Random St.', 'Jakarta', '12345', 't', NULL, NULL),
('4f0fec5f-9350-419c-aa62-8ed30f92dcb1', '019aec79-1af1-7051-a11b-e64ac31ff82b', 'John Doe (Home)', '123 Broadway Ave', 'New York', '10012', 't', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('7b118ead-b1f0-4ba5-a21e-15fe15c801e3', '019aec79-29d3-7350-89fb-b43a8483be22', 'Dr. Randi Beahan Sr.', 'Random St.', 'Jakarta', '12345', 't', NULL, NULL),
('7f39de0b-5546-472c-8d7d-26852ef6d4e9', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', 'Eulalia Lueilwitz', 'Random St.', 'Jakarta', '12345', 't', NULL, NULL),
('8f0f08e4-923b-4d65-a082-ec1f65f2518c', '019aec79-29cf-7223-936b-cb8c8d6d62dd', 'Dr. Robbie Zemlak', 'Random St.', 'Jakarta', '12345', 't', NULL, NULL);
INSERT INTO "public"."categories" ("id", "parent_id", "name", "slug", "created_at", "updated_at") VALUES
('019aec79-1b1f-70f6-a95f-833d11ed947f', NULL, 'Electronics', 'electronics', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b20-70ce-8b39-c98e924856ab', '019aec79-1b1f-70f6-a95f-833d11ed947f', 'Smartphones', 'smartphones', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b21-731c-bf02-5bff39ea6553', '019aec79-1b1f-70f6-a95f-833d11ed947f', 'Laptops', 'laptops', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b22-7328-b24d-b47e56939f37', '019aec79-1b1f-70f6-a95f-833d11ed947f', 'Accessories', 'accessories', '2025-12-05 03:05:51', '2025-12-05 03:05:51');
INSERT INTO "public"."attributes" ("id", "name", "type", "created_at", "updated_at") VALUES
('019aec79-1b24-71d4-8ff2-f453c9b33c84', 'Color', 'text', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b26-70f8-bd0b-b256a1755fda', 'Storage', 'text', '2025-12-05 03:05:51', '2025-12-05 03:05:51');
INSERT INTO "public"."attribute_values" ("id", "attribute_id", "value", "created_at", "updated_at") VALUES
('019aec79-1b28-73d5-b1d5-f708f079f3d4', '019aec79-1b24-71d4-8ff2-f453c9b33c84', 'Titanium Natural', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b29-7121-9fa1-b8fe0e07ff0b', '019aec79-1b24-71d4-8ff2-f453c9b33c84', 'Phantom Black', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b2a-71d1-b872-5ad8300b49ac', '019aec79-1b26-70f8-bd0b-b256a1755fda', '256GB', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-1b2b-71ef-af61-4578dac87d11', '019aec79-1b26-70f8-bd0b-b256a1755fda', '512GB', '2025-12-05 03:05:51', '2025-12-05 03:05:51');

INSERT INTO "public"."products" ("id", "brand_id", "category_id", "name", "slug", "description", "created_at", "updated_at") VALUES
('019aec79-1b2d-7358-a7b6-37f793a47c75', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b20-70ce-8b39-c98e924856ab', 'iPhone 15 Pro', 'iphone-15-pro', 'The first iPhone to feature an aerospace-grade titanium design.', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-25f0-7357-9c18-25c3f6573d24', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Consequatur Ratione Dolores', 'consequatur-ratione-dolores', 'Voluptatem qui aut numquam ipsum ut veritatis. In ut expedita quis dolorum quaerat aut. Sunt est facilis eos et.', '2025-12-05 03:05:53', '2025-12-05 03:05:53'),
('019aec79-26cf-73a1-9e52-b8a8e52bb2ab', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Asperiores Enim Impedit', 'asperiores-enim-impedit', 'Explicabo laboriosam tempora nisi in vitae. Voluptatem dolores sed enim veniam fugiat voluptatem. Qui commodi perferendis est ratione.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26d9-737b-8e2c-6ed741c70875', '019aec79-1b1c-71a8-b522-b41cc9cbcd06', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Est Quasi Dolorem', 'est-quasi-dolorem', 'Sequi nostrum nobis reprehenderit voluptatem perferendis reiciendis aspernatur. Voluptate similique in esse non ut est nostrum. Quia architecto fuga iure dolorum voluptatum. Ut harum nemo et quo.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26dd-7085-b3e3-e3f38702f4e9', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b22-7328-b24d-b47e56939f37', 'A A Laboriosam', 'a-a-laboriosam', 'Sit similique in vel recusandae. Deserunt ut facilis dolorem nesciunt tempora. Aut earum commodi saepe autem at quasi voluptatem.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26e0-73f2-af79-5820d139b334', '019aec79-1b1c-71a8-b522-b41cc9cbcd06', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Quae Eaque Quod', 'quae-eaque-quod', 'Deleniti dolorum hic consequuntur. Autem minima non sit ad. Necessitatibus reiciendis sed dicta. Eos ipsa assumenda possimus quo sint.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26e4-70a2-9e1a-7b3c90ebd2c9', '019aec79-1b1b-72e5-8c7e-2cdfb38cfd5c', '019aec79-1b22-7328-b24d-b47e56939f37', 'Aut Quibusdam Reprehenderit', 'aut-quibusdam-reprehenderit', 'Deserunt et error voluptatem. Adipisci saepe quos aut eaque pariatur consequatur voluptas. Necessitatibus sint vel aut temporibus omnis. Repellendus nam est qui ipsa.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26e9-7223-9a43-6881edb43520', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b22-7328-b24d-b47e56939f37', 'Voluptas Et Iure', 'voluptas-et-iure', 'Quos consequatur laboriosam enim eveniet. Optio molestiae voluptas mollitia. Aut nisi distinctio non vitae nobis. Eius eaque voluptatem voluptatum dolore enim dolorem blanditiis.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26ed-72a0-ab0d-03cd59e60d4f', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b21-731c-bf02-5bff39ea6553', 'At Quia Cumque', 'at-quia-cumque', 'Odit ut provident omnis. Quo vitae ut necessitatibus nihil ad cumque quia. Et repellendus reprehenderit iusto est molestiae enim. Asperiores iste sapiente illo eos itaque.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26f5-71b4-b752-8e217ac4e6ca', '019aec79-1b1c-71a8-b522-b41cc9cbcd06', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Explicabo Illo Et', 'explicabo-illo-et', 'Itaque in labore incidunt aliquid nemo dolor est. Unde fugiat qui veritatis corporis debitis ut ducimus. Veniam et porro omnis harum laborum repellendus necessitatibus. Nobis sunt accusamus corrupti alias.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26fb-7044-981c-610859f2ca0b', '019aec79-1b1c-71a8-b522-b41cc9cbcd06', '019aec79-1b22-7328-b24d-b47e56939f37', 'Consequatur Corporis Esse', 'consequatur-corporis-esse', 'Nihil doloribus eaque facere impedit nihil. Provident ullam ducimus incidunt expedita nemo fugit. Voluptates et alias illo voluptas quis.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2703-72bb-a306-143365dae812', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Aliquam Facilis Rem', 'aliquam-facilis-rem', 'Minima modi non accusamus reprehenderit vitae laborum. Quis natus et occaecati doloremque enim. Ut a illum cum tempora eos. Est maxime sit ut.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-270b-73b3-a8ef-d74240d0779c', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Molestias Id Pariatur', 'molestias-id-pariatur', 'Non aliquam voluptate dicta minima. Voluptatum quibusdam qui vel natus ut in ut. Eum consequuntur eveniet odit voluptas optio architecto dolore. Et quas facilis necessitatibus illo eos molestiae culpa.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2713-704a-ac66-4a24d97fef64', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Ipsa Neque Facere', 'ipsa-neque-facere', 'Voluptatem saepe voluptas accusamus sint. Minima rerum voluptatibus modi fugiat. Nemo hic corrupti libero. Accusantium vero sit aut quae sit et quia.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2717-733b-9434-e9f5ce6a2ffb', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b22-7328-b24d-b47e56939f37', 'Quibusdam Rerum In', 'quibusdam-rerum-in', 'Minus voluptatum dolores enim aut. Libero debitis ipsam laborum praesentium veniam. Fugiat explicabo ipsa et dolorem.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2720-705a-b070-a925f67ee5d7', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b22-7328-b24d-b47e56939f37', 'Voluptatem Sed Facere', 'voluptatem-sed-facere', 'Eum iusto tempora quia aut officiis. Consequatur impedit mollitia velit maxime et. Quisquam est tenetur perspiciatis tempore praesentium. Sint eos sit sit non et natus quia quibusdam.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2726-70b6-bc75-10fb0858cb49', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Maiores Adipisci Aut', 'maiores-adipisci-aut', 'Fuga odit tenetur autem labore facere consequatur est. Voluptas eos quia nulla quaerat. Ad nostrum ratione eum et dignissimos enim. Vel quam cum voluptas voluptatem debitis.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-272e-73c5-902d-248ab4ae2852', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b22-7328-b24d-b47e56939f37', 'Mollitia Eligendi Doloremque', 'mollitia-eligendi-doloremque', 'Et et illum nihil corporis. Quam tempora commodi occaecati consequuntur totam possimus temporibus nostrum. Cupiditate vero illo numquam consequuntur.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2737-7331-a55d-d589c07c202d', '019aec79-1b1b-72e5-8c7e-2cdfb38cfd5c', '019aec79-1b22-7328-b24d-b47e56939f37', 'Eaque In Est', 'eaque-in-est', 'Quidem et soluta voluptas. Provident est magni est quo et minus optio velit. Sed est doloremque earum quasi est dolores voluptate.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-273b-7010-a861-e34459dba134', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b22-7328-b24d-b47e56939f37', 'Vel Qui Sunt', 'vel-qui-sunt', 'Laborum quo earum nam expedita. Eum quos exercitationem modi et tenetur eos.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2741-7003-95fb-4eef834d4bb3', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b22-7328-b24d-b47e56939f37', 'Id Maxime Ad', 'id-maxime-ad', 'Dicta dignissimos commodi exercitationem ut amet enim culpa. Autem voluptatem consequatur ut. Molestiae tenetur voluptatem dicta dolorum sit libero. Veniam animi iste magni nemo quidem. Hic itaque ut qui voluptatem recusandae in.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2748-73ed-8c42-f563b17624d7', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Exercitationem Similique Error', 'exercitationem-similique-error', 'Earum in quia adipisci ratione. Iure sint distinctio sit nobis harum veniam qui. Vel at quisquam laboriosam et suscipit officiis.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2750-73cb-b87d-9163235a203d', '019aec79-1b1c-71a8-b522-b41cc9cbcd06', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Dolor Pariatur In', 'dolor-pariatur-in', 'Molestiae et ipsa natus ex deserunt. Nisi quia ratione aliquam. Veritatis voluptate aspernatur et nesciunt est.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2758-730b-b951-d3f25e16115c', '019aec79-1b1c-71a8-b522-b41cc9cbcd06', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Corporis Autem Impedit', 'corporis-autem-impedit', 'Et omnis rem aut exercitationem qui et doloribus quisquam. Non aut et odio ab nemo. Sit praesentium ipsum unde praesentium vel. Quasi atque quo voluptate quisquam rerum.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-275e-7236-a659-f781a05689ba', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Laudantium Neque Reprehenderit', 'laudantium-neque-reprehenderit', 'Dolorum aliquam ullam doloremque vero accusantium doloremque sed. Corrupti ut molestias debitis. Assumenda ex inventore cumque. Delectus et commodi odit quia sed veritatis eveniet.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2766-7269-a497-57b2a6a30593', '019aec79-1b1c-71a8-b522-b41cc9cbcd06', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Excepturi Natus Tenetur', 'excepturi-natus-tenetur', 'Corrupti dolores animi illo. Amet voluptates perferendis minus omnis. Distinctio necessitatibus consequatur temporibus quam ut sunt. Velit sit quas assumenda et sapiente rem expedita voluptas. Similique minima qui consequatur atque.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-276b-7094-8876-6e6eab26a8f0', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Non Totam Nihil', 'non-totam-nihil', 'A aliquam mollitia sed accusamus. Voluptatem velit illo totam hic. Voluptatum amet eum quaerat tempora porro in. Aperiam hic amet non neque sequi.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2775-7041-ae08-9bc67afd6af5', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Magnam Sequi Vel', 'magnam-sequi-vel', 'Sint reiciendis consequatur molestiae voluptatem ab. Eligendi magnam quam aperiam sint hic nostrum. Voluptatibus eaque aut voluptatem numquam ipsum ipsum quia quae.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-277f-7336-9c1c-db6b35deb1fc', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b22-7328-b24d-b47e56939f37', 'Vitae Optio Qui', 'vitae-optio-qui', 'Molestiae laudantium velit explicabo magnam ut necessitatibus occaecati. Sit modi vel voluptas ut ratione itaque vero voluptas.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2788-70bf-b94e-6002847e3136', '019aec79-1b1c-71a8-b522-b41cc9cbcd06', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Est Qui Quis', 'est-qui-quis', 'Voluptas id consectetur voluptatum nemo impedit cum. Omnis optio doloribus vel nostrum qui voluptas est. Et sed velit impedit et nulla.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-278b-726e-95e6-fbd3bc55e605', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Quidem Omnis Ut', 'quidem-omnis-ut', 'Qui voluptatum aliquid temporibus et in libero. Quae pariatur perferendis inventore numquam. Voluptatem fuga accusantium dolorem aut totam.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-278f-73c7-9725-bba8f2b4395a', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Earum Vitae Ipsum', 'earum-vitae-ipsum', 'Et ex consequatur voluptas eveniet repudiandae voluptatem. Culpa dolorem cum et sint voluptatibus velit amet. Dolores maiores laborum eveniet nihil suscipit tempora tempora.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2798-705b-a003-77dbd466c6c6', '019aec79-1b1b-72e5-8c7e-2cdfb38cfd5c', '019aec79-1b22-7328-b24d-b47e56939f37', 'Officia Repellendus Laboriosam', 'officia-repellendus-laboriosam', 'Sit soluta repellendus facere aspernatur totam aliquid. Accusantium id laudantium est quisquam quia. Ut ipsam corrupti veniam rem dolore rerum iste aperiam. Vitae ducimus rerum aliquid dolorem molestiae fugiat laboriosam.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27a1-723a-a8d9-3b5a17e3766d', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Autem Quis Magni', 'autem-quis-magni', 'Deleniti unde velit quasi omnis blanditiis eaque. Velit laudantium assumenda cumque provident. Aut laboriosam nesciunt tempore et et. Voluptatum animi nihil voluptas eum voluptatem aut.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27a6-714a-893b-b4366dbc38c0', '019aec79-1b1b-72e5-8c7e-2cdfb38cfd5c', '019aec79-1b22-7328-b24d-b47e56939f37', 'Aliquid Eius Sit', 'aliquid-eius-sit', 'Blanditiis ea aut iure dicta neque repellat dignissimos tempore. Aliquam et est dolor perspiciatis sed aut. Itaque deserunt ipsam ad perspiciatis voluptatem velit suscipit.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27ad-708f-866f-a4e0aa94268f', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b22-7328-b24d-b47e56939f37', 'Omnis Quia Eius', 'omnis-quia-eius', 'Id ut deserunt doloribus dolor ipsum nemo. Numquam voluptatem numquam qui voluptate est sunt. Ad facere earum esse repudiandae.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27b3-7254-870c-8c69acfb2df3', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b22-7328-b24d-b47e56939f37', 'Non Deserunt Perspiciatis', 'non-deserunt-perspiciatis', 'Quos ipsam animi omnis esse nihil. Et ex qui voluptatem possimus. Itaque et consequuntur occaecati quo illo. Minima quae porro vel voluptas excepturi illum.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27bb-7336-bc63-e4bbc6e13967', '019aec79-1b1c-71a8-b522-b41cc9cbcd06', '019aec79-1b22-7328-b24d-b47e56939f37', 'Est Nihil Aut', 'est-nihil-aut', 'Quod quo et consequuntur et. Accusamus ducimus ad ut repellat pariatur quis. Sit vel ipsam soluta corrupti hic.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27c4-70c2-8849-5ddc1f6cea38', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Occaecati Ad Expedita', 'occaecati-ad-expedita', 'Id molestiae quo est qui. Quia aliquid nostrum inventore aperiam nisi omnis. Beatae et est ex quis optio. Provident aliquam at nihil sit distinctio magni praesentium.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27c8-71a6-926f-36d4493cb5a2', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Eaque Quia Aperiam', 'eaque-quia-aperiam', 'Eveniet quidem dicta asperiores unde. Expedita aut iste voluptatum est perspiciatis distinctio. Qui inventore id pariatur. Ipsam et ipsam adipisci quia praesentium deserunt doloremque harum.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27cb-7399-8a29-f916ca7060a9', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Est Tempora Aut', 'est-tempora-aut', 'Sed mollitia suscipit repudiandae et et. Fugiat ratione dicta eos illum impedit. Quidem alias optio error incidunt animi.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27ce-7200-9854-51b32d563cad', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b22-7328-b24d-b47e56939f37', 'Ad Distinctio Libero', 'ad-distinctio-libero', 'Voluptas nihil est et. Ea odit deleniti aut. Quod ut quis aut. Tenetur rem et dolor qui in temporibus.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27d5-7115-943c-83df6b923d7c', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Voluptatum Nemo Quia', 'voluptatum-nemo-quia', 'Adipisci fugiat voluptatum voluptas minima. Eos doloremque et itaque impedit excepturi molestiae quibusdam. Quos autem beatae hic et est fuga consequuntur. Et omnis voluptatem corporis earum.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27dd-7259-9175-07a83f2866fd', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Voluptates Ut Labore', 'voluptates-ut-labore', 'In laboriosam sit porro exercitationem eum dignissimos voluptas tempora. Vel laboriosam aut omnis praesentium cum a ut. Qui quas qui quos nisi ut.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27e0-70b2-8fd3-12409a00a078', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Alias Est Voluptates', 'alias-est-voluptates', 'Quis unde corrupti rerum dolor rerum ut. Beatae vitae voluptas dignissimos et ipsum voluptate magnam. Sunt et reiciendis ipsa et rerum.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27e8-73e4-bee5-d8c32495d838', '019aec79-1b1b-72e5-8c7e-2cdfb38cfd5c', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Assumenda Voluptas Sint', 'assumenda-voluptas-sint', 'Et repellat sed et et. Beatae omnis explicabo nobis autem et assumenda. Consequuntur error in accusantium.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27ec-7077-ae60-aed1c433e9e0', '019aec79-1b1b-72e5-8c7e-2cdfb38cfd5c', '019aec79-1b22-7328-b24d-b47e56939f37', 'Non Provident Voluptas', 'non-provident-voluptas', 'Aut unde ut et blanditiis ut sit magni. Esse qui autem amet omnis omnis quas. Est dolor voluptatibus dolore et aliquam quos voluptas dolor.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27f1-719a-864d-835f50b0b0c6', '019aec79-1b1c-71a8-b522-b41cc9cbcd06', '019aec79-1b22-7328-b24d-b47e56939f37', 'Suscipit Consequatur Provident', 'suscipit-consequatur-provident', 'Voluptas voluptatem delectus sapiente officiis enim qui. Corrupti aliquid ut cum sunt voluptatum. Accusamus nostrum quibusdam nemo quidem. Tempora sed minima optio ut vel id.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27f7-73ba-aef8-0c12fd12a208', '019aec79-1b19-71bb-bb4b-b1abbeba95f8', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Voluptatem Provident Illum', 'voluptatem-provident-illum', 'Nobis et ut et rerum enim possimus. Amet facere culpa a numquam recusandae nesciunt. Et excepturi voluptate repellat repellat soluta est illum. Aut sit voluptate corporis quia voluptatem.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27fc-7041-8ef8-33b69a4e3e1d', '019aec79-1b1b-72e5-8c7e-2cdfb2d3ae33', '019aec79-1b20-70ce-8b39-c98e924856ab', 'Minima Et Officia', 'minima-et-officia', 'Est eveniet in consectetur et necessitatibus nam itaque. Ut incidunt voluptates dolor distinctio ab. Doloribus possimus quia consequuntur et voluptatem. At qui ad facere omnis rerum.', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2804-7152-af7a-a73ca1b40fc1', '019aec79-1b1d-73d8-8168-9f255086d642', '019aec79-1b21-731c-bf02-5bff39ea6553', 'Autem Eaque Laudantium', 'autem-eaque-laudantium', 'Iste voluptatibus laboriosam consequatur. Ex est debitis sint qui. Ut omnis porro nostrum.', '2025-12-05 03:05:54', '2025-12-05 03:05:54');
INSERT INTO "public"."product_images" ("id", "product_id", "image_url", "is_thumbnail", "created_at", "updated_at") VALUES
('019aec79-1b31-715b-a8f5-c77226f3d034', '019aec79-1b2d-7358-a7b6-37f793a47c75', 'uploads/products/iphone15pro.jpg', 't', '2025-12-05 03:05:51', '2025-12-05 03:05:51');
INSERT INTO "public"."product_variants" ("id", "product_id", "sku", "price_adjustment", "stock", "created_at", "updated_at") VALUES
('019aec79-1b34-73c6-baa0-c8982d0a31b3', '019aec79-1b2d-7358-a7b6-37f793a47c75', 'IP15P-NAT-256', 999, 50, '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-26c3-71d1-a928-9a54f8bd4cf3', '019aec79-25f0-7357-9c18-25c3f6573d24', 'SKU-2672-BUPV', 709528, 73, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26d0-7359-9fe6-816f7247d168', '019aec79-26cf-73a1-9e52-b8a8e52bb2ab', 'SKU-7349-SUTA', 4360147, 83, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26d1-711c-ac59-accca5385db9', '019aec79-26cf-73a1-9e52-b8a8e52bb2ab', 'SKU-1497-XDVP', 1767487, 55, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26d2-71aa-8f7b-31f5dca0d817', '019aec79-26cf-73a1-9e52-b8a8e52bb2ab', 'SKU-9259-MZWO', 2775859, 49, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26da-7298-9444-90880dbaa11d', '019aec79-26d9-737b-8e2c-6ed741c70875', 'SKU-5456-LENK', 2481730, 72, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26de-7260-99c1-d914431eb5b1', '019aec79-26dd-7085-b3e3-e3f38702f4e9', 'SKU-3434-DBIP', 2602572, 87, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26e1-72ac-9f57-8dd8c8325b5c', '019aec79-26e0-73f2-af79-5820d139b334', 'SKU-7429-ROMI', 763630, 19, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26e5-7282-8958-f8cbdd127e99', '019aec79-26e4-70a2-9e1a-7b3c90ebd2c9', 'SKU-6055-BVVM', 600339, 63, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26e6-72b1-82b4-5d24e388beb7', '019aec79-26e4-70a2-9e1a-7b3c90ebd2c9', 'SKU-2050-HBPT', 4072222, 0, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26ea-7342-930a-eeac4b04aafe', '019aec79-26e9-7223-9a43-6881edb43520', 'SKU-6663-AREN', 264868, 8, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26ee-709b-b185-587e19cc9ef6', '019aec79-26ed-72a0-ab0d-03cd59e60d4f', 'SKU-0149-RFKP', 4555400, 96, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26ef-7065-bc8e-e0899020966b', '019aec79-26ed-72a0-ab0d-03cd59e60d4f', 'SKU-3659-VJMV', 2142617, 68, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26f0-72f1-9660-f038eafca5d8', '019aec79-26ed-72a0-ab0d-03cd59e60d4f', 'SKU-7715-TKBL', 1591080, 51, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26f6-7232-a57b-2ae80a28dec9', '019aec79-26f5-71b4-b752-8e217ac4e6ca', 'SKU-3133-UPPF', 4773508, 58, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26f7-70ca-8db6-d9ff9aa0fb1e', '019aec79-26f5-71b4-b752-8e217ac4e6ca', 'SKU-8341-SSTJ', 4749075, 52, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26fc-7294-b8b8-d19a20069d97', '019aec79-26fb-7044-981c-610859f2ca0b', 'SKU-9275-OXSZ', 2230220, 57, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26fd-7003-a0d5-1608540bb3eb', '019aec79-26fb-7044-981c-610859f2ca0b', 'SKU-3676-EIDP', 1764174, 88, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-26fe-735a-bd92-73e2f355dfa1', '019aec79-26fb-7044-981c-610859f2ca0b', 'SKU-5034-VLFZ', 305050, 7, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2704-7344-ab69-4bf916ec82d6', '019aec79-2703-72bb-a306-143365dae812', 'SKU-5360-FAHU', 1960828, 60, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2705-71a8-9620-7929cb18df0f', '019aec79-2703-72bb-a306-143365dae812', 'SKU-5500-GGCT', 4622164, 60, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2706-72b6-8177-1c534ea77e84', '019aec79-2703-72bb-a306-143365dae812', 'SKU-5065-HJWG', 2776820, 11, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-270d-7028-8702-f44862e6f6e5', '019aec79-270b-73b3-a8ef-d74240d0779c', 'SKU-0767-FJFD', 717605, 17, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-270d-7028-8702-f4486398f6cb', '019aec79-270b-73b3-a8ef-d74240d0779c', 'SKU-3272-DMFC', 136956, 69, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-270e-73ae-a0c4-3bc49afb9866', '019aec79-270b-73b3-a8ef-d74240d0779c', 'SKU-7502-DMTR', 3503211, 10, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2714-70d7-8f46-24a9158255ad', '019aec79-2713-704a-ac66-4a24d97fef64', 'SKU-5400-KUSC', 869203, 43, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2718-71c1-aabc-7e61ad669274', '019aec79-2717-733b-9434-e9f5ce6a2ffb', 'SKU-3893-JKRO', 3421633, 8, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2719-7029-987d-fb92e5197ce2', '019aec79-2717-733b-9434-e9f5ce6a2ffb', 'SKU-9181-TTLO', 2098714, 93, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-271a-72c2-a528-b49c0e27203d', '019aec79-2717-733b-9434-e9f5ce6a2ffb', 'SKU-9605-VVWP', 4013049, 64, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2721-70b6-be8c-f24c98db3ef2', '019aec79-2720-705a-b070-a925f67ee5d7', 'SKU-1515-TZTC', 3600502, 38, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2722-70fb-96f1-aadfa331359b', '019aec79-2720-705a-b070-a925f67ee5d7', 'SKU-6762-DOGK', 2118684, 61, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2727-720d-aac7-0cde71d24016', '019aec79-2726-70b6-bc75-10fb0858cb49', 'SKU-0596-NMIQ', 1242105, 78, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2728-72ac-af7b-3482e5a52176', '019aec79-2726-70b6-bc75-10fb0858cb49', 'SKU-5899-DNKY', 1193676, 18, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2729-70ce-bae0-9b5618de9eee', '019aec79-2726-70b6-bc75-10fb0858cb49', 'SKU-2521-WKUJ', 4151720, 29, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-272f-7334-9bce-c143b5689a7c', '019aec79-272e-73c5-902d-248ab4ae2852', 'SKU-5342-ZQLP', 2138186, 15, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2730-727c-92f5-3e7bedeb651b', '019aec79-272e-73c5-902d-248ab4ae2852', 'SKU-8209-CHHA', 202229, 99, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2731-72dd-bf2c-74f07e56c8a8', '019aec79-272e-73c5-902d-248ab4ae2852', 'SKU-9686-UPDO', 3626789, 41, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2738-738a-aa66-d1e3345559e3', '019aec79-2737-7331-a55d-d589c07c202d', 'SKU-5306-CATD', 4221162, 59, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-273c-71dc-ae01-a3752350d025', '019aec79-273b-7010-a861-e34459dba134', 'SKU-7320-FXFB', 3490585, 52, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-273d-7020-b55b-800eda16a1fc', '019aec79-273b-7010-a861-e34459dba134', 'SKU-8600-YJXC', 2766616, 60, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2743-723f-84fd-185fa412a424', '019aec79-2741-7003-95fb-4eef834d4bb3', 'SKU-3481-VYQX', 2747570, 35, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2744-709b-a02f-9f2cfea40f77', '019aec79-2741-7003-95fb-4eef834d4bb3', 'SKU-9114-NTXH', 1025272, 12, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2749-7085-9c7e-0a7e6cd2187b', '019aec79-2748-73ed-8c42-f563b17624d7', 'SKU-2529-MXRO', 1490098, 16, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-274a-7026-bc30-580afc991565', '019aec79-2748-73ed-8c42-f563b17624d7', 'SKU-8711-MWEW', 1011411, 79, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-274b-7113-ac28-72b6f36f7265', '019aec79-2748-73ed-8c42-f563b17624d7', 'SKU-3795-EUJU', 874166, 38, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2751-70ba-a621-afc550e7af49', '019aec79-2750-73cb-b87d-9163235a203d', 'SKU-5503-NLHL', 4239580, 78, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2751-70ba-a621-afc55152138c', '019aec79-2750-73cb-b87d-9163235a203d', 'SKU-2182-ZDMY', 3104500, 13, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2753-73f6-bb6e-192644132ac1', '019aec79-2750-73cb-b87d-9163235a203d', 'SKU-7268-YEFW', 3289573, 41, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2759-7005-9f3a-8d95d297714d', '019aec79-2758-730b-b951-d3f25e16115c', 'SKU-8162-AOPK', 4078153, 18, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-275a-708d-ae84-57e974eb7c07', '019aec79-2758-730b-b951-d3f25e16115c', 'SKU-9018-OBUC', 2111969, 32, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-275f-7311-8808-5dff874fd9c9', '019aec79-275e-7236-a659-f781a05689ba', 'SKU-9924-ZGBA', 2263873, 9, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2760-735e-b7d6-fd41e733d313', '019aec79-275e-7236-a659-f781a05689ba', 'SKU-9887-AJND', 4985265, 3, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2761-703f-ad0b-69ed258d01c4', '019aec79-275e-7236-a659-f781a05689ba', 'SKU-8281-PFWD', 1371417, 36, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2767-727b-895e-f5834f0f6c44', '019aec79-2766-7269-a497-57b2a6a30593', 'SKU-9687-REQP', 2368542, 69, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-276d-70bf-9869-2a01bc34963d', '019aec79-276b-7094-8876-6e6eab26a8f0', 'SKU-5582-XNJJ', 3604494, 56, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-276e-73f4-b27d-36165581ecae', '019aec79-276b-7094-8876-6e6eab26a8f0', 'SKU-2846-RZEJ', 2527474, 14, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-276e-73f4-b27d-361656749c17', '019aec79-276b-7094-8876-6e6eab26a8f0', 'SKU-7767-BVDS', 2888529, 15, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2778-7137-b0d5-88fa924b8970', '019aec79-2775-7041-ae08-9bc67afd6af5', 'SKU-9222-BOTF', 779437, 89, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2779-70eb-9f70-7f140dc0c047', '019aec79-2775-7041-ae08-9bc67afd6af5', 'SKU-0937-NDCS', 4667082, 8, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2781-702e-8344-3282fd093594', '019aec79-277f-7336-9c1c-db6b35deb1fc', 'SKU-3741-OUHF', 263668, 97, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2782-71dc-ad07-07cdf56cecb6', '019aec79-277f-7336-9c1c-db6b35deb1fc', 'SKU-6304-YFNA', 1638021, 89, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2789-7089-9e7e-bd10663af313', '019aec79-2788-70bf-b94e-6002847e3136', 'SKU-7730-GGUN', 2482231, 43, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-278c-70de-a8a1-3a338311ab6e', '019aec79-278b-726e-95e6-fbd3bc55e605', 'SKU-3594-DGWR', 484199, 64, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2790-7215-bcee-02fce2502e0e', '019aec79-278f-73c7-9725-bba8f2b4395a', 'SKU-0478-KPSS', 3743979, 12, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2791-7291-a96f-d65ea4b1e12e', '019aec79-278f-73c7-9725-bba8f2b4395a', 'SKU-1797-XOSH', 1108054, 56, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2792-717d-b32d-47ece5f4370b', '019aec79-278f-73c7-9725-bba8f2b4395a', 'SKU-1388-UKBE', 2324054, 75, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-279a-7062-920b-d209e8c4c154', '019aec79-2798-705b-a003-77dbd466c6c6', 'SKU-0654-SCAJ', 1430595, 6, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-279b-7314-8fea-8686bc66a86c', '019aec79-2798-705b-a003-77dbd466c6c6', 'SKU-9005-DNTQ', 3933833, 4, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-279b-7314-8fea-8686bcb55046', '019aec79-2798-705b-a003-77dbd466c6c6', 'SKU-7255-GTTC', 1931311, 15, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27a2-7058-a5b9-07e92467344e', '019aec79-27a1-723a-a8d9-3b5a17e3766d', 'SKU-1729-AUUY', 1895528, 100, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27a2-7058-a5b9-07e924a23363', '019aec79-27a1-723a-a8d9-3b5a17e3766d', 'SKU-1278-WCTI', 1070669, 92, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27a7-722e-b299-25270ccf89b7', '019aec79-27a6-714a-893b-b4366dbc38c0', 'SKU-7813-GEIP', 263455, 2, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27a8-7291-ab81-d86e2e0a4ec5', '019aec79-27a6-714a-893b-b4366dbc38c0', 'SKU-4572-GICM', 3512026, 41, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27a9-71bd-9778-3944e387e090', '019aec79-27a6-714a-893b-b4366dbc38c0', 'SKU-1397-RQDH', 866342, 46, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27af-721f-aeed-1b83d4d98944', '019aec79-27ad-708f-866f-a4e0aa94268f', 'SKU-0082-AAWF', 1236887, 0, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27af-721f-aeed-1b83d5be95f1', '019aec79-27ad-708f-866f-a4e0aa94268f', 'SKU-6614-SWOZ', 2521522, 70, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27b4-700a-a12a-9cd68dc1bce8', '019aec79-27b3-7254-870c-8c69acfb2df3', 'SKU-4826-CPJN', 4476416, 1, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27b5-7032-b44e-4017e7ab729b', '019aec79-27b3-7254-870c-8c69acfb2df3', 'SKU-3196-VBLZ', 1013937, 93, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27b5-7032-b44e-4017e7ad6309', '019aec79-27b3-7254-870c-8c69acfb2df3', 'SKU-2379-FEXW', 3056308, 69, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27bc-7014-bda2-6c0bc21e540c', '019aec79-27bb-7336-bc63-e4bbc6e13967', 'SKU-0604-DOHE', 2574954, 72, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27bc-7014-bda2-6c0bc2238455', '019aec79-27bb-7336-bc63-e4bbc6e13967', 'SKU-4725-PSSQ', 4679805, 8, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27bd-7317-bb86-282349a945e8', '019aec79-27bb-7336-bc63-e4bbc6e13967', 'SKU-0820-SNTM', 1708096, 4, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27c5-7204-8ef2-5356a3f6e9db', '019aec79-27c4-70c2-8849-5ddc1f6cea38', 'SKU-2274-NITM', 2464854, 80, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27c9-72b1-a47c-8e700a33f35e', '019aec79-27c8-71a6-926f-36d4493cb5a2', 'SKU-3271-RGIC', 1772644, 63, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27cc-7229-8c1f-fc2cd9428047', '019aec79-27cb-7399-8a29-f916ca7060a9', 'SKU-8462-RXPG', 2799536, 38, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27cf-73e3-919c-39c89d534947', '019aec79-27ce-7200-9854-51b32d563cad', 'SKU-7020-TWTK', 3478630, 44, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27d0-7297-ae45-c243523903d5', '019aec79-27ce-7200-9854-51b32d563cad', 'SKU-1941-BKWJ', 4791199, 47, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27d1-7033-8065-4be9e07fa0cc', '019aec79-27ce-7200-9854-51b32d563cad', 'SKU-4306-JNHQ', 585556, 20, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27d7-71f7-8c08-de917dd9a12f', '019aec79-27d5-7115-943c-83df6b923d7c', 'SKU-5872-TTWB', 2369732, 88, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27d7-71f7-8c08-de917e0c77b3', '019aec79-27d5-7115-943c-83df6b923d7c', 'SKU-5805-BSWG', 844020, 66, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27d8-711c-967d-75b180087261', '019aec79-27d5-7115-943c-83df6b923d7c', 'SKU-4786-ZYZC', 2465484, 26, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27de-72c0-9600-21d00f641c69', '019aec79-27dd-7259-9175-07a83f2866fd', 'SKU-2727-FAFP', 3479869, 9, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27e1-713f-b5c4-06ce52e0b508', '019aec79-27e0-70b2-8fd3-12409a00a078', 'SKU-8676-OXED', 1236540, 41, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27e2-7238-816d-19f8d1d984f3', '019aec79-27e0-70b2-8fd3-12409a00a078', 'SKU-6517-OUTT', 2591739, 60, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27e3-71f1-9e4a-c7c539850ab4', '019aec79-27e0-70b2-8fd3-12409a00a078', 'SKU-5679-DIBX', 2067037, 36, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27e9-712e-824f-faab32be6153', '019aec79-27e8-73e4-bee5-d8c32495d838', 'SKU-1357-TXLC', 326941, 52, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27ed-7031-9581-f5a75a976b5e', '019aec79-27ec-7077-ae60-aed1c433e9e0', 'SKU-1476-IKYB', 348919, 89, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27ed-7031-9581-f5a75b21fc68', '019aec79-27ec-7077-ae60-aed1c433e9e0', 'SKU-4596-MRQM', 4495277, 72, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27f2-73c6-943d-6111614a6407', '019aec79-27f1-719a-864d-835f50b0b0c6', 'SKU-5517-DYEP', 1394914, 93, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27f3-71fd-a3f5-d21a655d1f40', '019aec79-27f1-719a-864d-835f50b0b0c6', 'SKU-9455-IPRX', 3491865, 81, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27f8-707e-b6ac-086124af2513', '019aec79-27f7-73ba-aef8-0c12fd12a208', 'SKU-2961-IZRU', 2482047, 13, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27f8-707e-b6ac-086124fb3751', '019aec79-27f7-73ba-aef8-0c12fd12a208', 'SKU-1080-CHFP', 1895387, 87, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27fd-7059-abf0-48188893b1f9', '019aec79-27fc-7041-8ef8-33b69a4e3e1d', 'SKU-8890-FJLN', 3454102, 62, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27fe-7136-bd7a-181ab1eb62d9', '019aec79-27fc-7041-8ef8-33b69a4e3e1d', 'SKU-6041-UVBI', 1008840, 29, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-27fe-7136-bd7a-181ab2a15c06', '019aec79-27fc-7041-8ef8-33b69a4e3e1d', 'SKU-5646-TWXW', 1902550, 4, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2805-73fe-97b3-c3e7f79d281b', '019aec79-2804-7152-af7a-a73ca1b40fc1', 'SKU-3234-QQZZ', 1412269, 23, '2025-12-05 03:05:54', '2025-12-05 03:05:54');
INSERT INTO "public"."variant_attribute_values" ("id", "variant_id", "attribute_value_id", "created_at", "updated_at") VALUES
('00fd0f77-7ee1-4e4b-bf40-731ca666ca34', '019aec79-26da-7298-9444-90880dbaa11d', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('03c26ab0-c60c-4025-b303-cb0910e94a89', '019aec79-271a-72c2-a528-b49c0e27203d', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('0451e342-9b04-4712-9100-61fd43496682', '019aec79-274a-7026-bc30-580afc991565', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('05a43802-6a28-4102-b30f-a87a15f6b7a1', '019aec79-2729-70ce-bae0-9b5618de9eee', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('07463e43-734b-49db-9b57-cb332894d358', '019aec79-273c-71dc-ae01-a3752350d025', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('09ab3445-35e6-4c91-9383-17f06ac198aa', '019aec79-27b5-7032-b44e-4017e7ad6309', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('09f57081-c077-4b58-9a41-5e1e33b68064', '019aec79-27d1-7033-8065-4be9e07fa0cc', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('0a15d6df-c6c5-4fbc-9c09-1912163f7620', '019aec79-2781-702e-8344-3282fd093594', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('0adc22dc-a4e3-4551-8237-cb318050a56a', '019aec79-27de-72c0-9600-21d00f641c69', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('0b929d83-fcfe-427f-9a90-5b18853f8c7b', '019aec79-2718-71c1-aabc-7e61ad669274', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('0d33a67c-0bf9-43bb-9729-b09bda1d3502', '019aec79-2719-7029-987d-fb92e5197ce2', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('0f08aaf2-517c-4a2c-9b78-4f43452594f7', '019aec79-27cf-73e3-919c-39c89d534947', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('0f4645c4-e066-40bd-b5bd-5904c1dbaba8', '019aec79-27af-721f-aeed-1b83d5be95f1', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('0f46c5f8-c9a6-43c8-a89f-6dffb840f62d', '019aec79-2790-7215-bcee-02fce2502e0e', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('10560d5d-9054-4192-8395-bd8664469618', '019aec79-2738-738a-aa66-d1e3345559e3', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('10a45c56-ccd4-4b3a-9adb-d0bbb7ce2da2', '019aec79-279b-7314-8fea-8686bcb55046', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('1208083b-d80f-4b63-a482-8503fde02ffb', '019aec79-270d-7028-8702-f4486398f6cb', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('1408b2ed-d006-46ea-99b2-e6b850fd50ee', '019aec79-2792-717d-b32d-47ece5f4370b', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('1502f205-6329-46c3-88fe-0dbe1ca56949', '019aec79-27e2-7238-816d-19f8d1d984f3', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('1627c70e-4d84-4568-b2e0-55f459161624', '019aec79-2751-70ba-a621-afc550e7af49', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('163c4070-e12a-4f8e-b27e-a7eb09659eb0', '019aec79-27a8-7291-ab81-d86e2e0a4ec5', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('190cebbf-d49f-4814-92ed-74f0ec997dd7', '019aec79-2731-72dd-bf2c-74f07e56c8a8', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('1958793e-9536-48fd-9743-229f254a3607', '019aec79-27f2-73c6-943d-6111614a6407', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('1add09b2-d632-477e-a08d-e1b8243ee282', '019aec79-27bd-7317-bb86-282349a945e8', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('1b1dbec9-a9f4-4aaf-b721-03f96a354d03', '019aec79-2721-70b6-be8c-f24c98db3ef2', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('1bdf73bf-2ef7-4124-ba5d-e3374e32d09b', '019aec79-27bc-7014-bda2-6c0bc2238455', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('1df0341e-77fc-41b6-868f-4f1b1b386de8', '019aec79-27af-721f-aeed-1b83d5be95f1', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('1e78f3b9-7347-408d-a1aa-89c782cbc14c', '019aec79-27af-721f-aeed-1b83d4d98944', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('1f3e9f57-409b-4a2e-864c-98aac6da8119', '019aec79-26fd-7003-a0d5-1608540bb3eb', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('21d232db-8f46-4604-8cf2-935f7cf87494', '019aec79-27a9-71bd-9778-3944e387e090', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('24b72109-7ccb-447e-97c8-79aaba6206b6', '019aec79-2805-73fe-97b3-c3e7f79d281b', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('24c679b7-7453-4b5c-9e2f-a6bcc80d79f0', '019aec79-272f-7334-9bce-c143b5689a7c', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('26b7b7d0-a0cf-47ae-8492-d3d727f10f0b', '019aec79-2730-727c-92f5-3e7bedeb651b', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('2703cff1-86be-4475-91c6-96db1eec8ea5', '019aec79-278c-70de-a8a1-3a338311ab6e', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('297b5905-3c82-464f-86ff-0de06ad60646', '019aec79-270d-7028-8702-f44862e6f6e5', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('2a3bacdd-86e3-46b6-b4ca-161481afbf8b', '019aec79-26ee-709b-b185-587e19cc9ef6', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('2c2bc1f3-4666-4d3f-bd39-0966a2b0e1d0', '019aec79-275a-708d-ae84-57e974eb7c07', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('300bbc04-33e4-421a-a663-1dc41e3a89bc', '019aec79-27f2-73c6-943d-6111614a6407', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('3186f378-cae4-4997-8669-2a8e71838dae', '019aec79-27d8-711c-967d-75b180087261', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('328abb81-ebb7-4f78-a175-28c26b060349', '019aec79-2728-72ac-af7b-3482e5a52176', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('33490146-5f48-49ca-8c2a-08349afb3c24', '019aec79-27ed-7031-9581-f5a75b21fc68', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('35ace1da-8688-4ccb-b6b5-1b90d089810f', '019aec79-27c5-7204-8ef2-5356a3f6e9db', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('38357807-922c-4cfc-ab64-73ec5b85aa49', '019aec79-27e1-713f-b5c4-06ce52e0b508', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('39507e44-372a-4189-a03f-275c3c24b2ac', '019aec79-26d1-711c-ac59-accca5385db9', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('3ad93d08-4eda-4e30-8636-cb457cdb48b5', '019aec79-27c5-7204-8ef2-5356a3f6e9db', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('3b9b56a3-cf09-44f8-9ae1-8cdafefb9280', '019aec79-26d2-71aa-8f7b-31f5dca0d817', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('3c4f7ad8-40c2-4db0-a5c0-7f8303bfaaac', '019aec79-26d0-7359-9fe6-816f7247d168', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('3d26ec19-0f48-40b3-9514-dd07c6e67208', '019aec79-26f7-70ca-8db6-d9ff9aa0fb1e', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('3d94701b-d13f-443e-929f-c2b0ce5ba1d8', '019aec79-2805-73fe-97b3-c3e7f79d281b', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('3e8af71f-710a-44af-8d6b-4658fe127441', '019aec79-27a2-7058-a5b9-07e924a23363', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('3ed586dd-141b-4695-8355-6db6f375d87c', '019aec79-27a7-722e-b299-25270ccf89b7', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('3f0fc37f-c135-46b9-8ec7-87c8f3f21d1e', '019aec79-27b4-700a-a12a-9cd68dc1bce8', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('43af76ec-752b-4c37-8503-d264dd5b20b2', '019aec79-26ef-7065-bc8e-e0899020966b', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('4514d777-20b8-4cd9-973d-0e23aff7ca79', '019aec79-2761-703f-ad0b-69ed258d01c4', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('45507cac-b23b-4392-90c9-abed41e32b2b', '019aec79-279b-7314-8fea-8686bc66a86c', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('4587b3fc-c3a6-4e82-b27b-402cfe3b8b84', '019aec79-27f3-71fd-a3f5-d21a655d1f40', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('46223c7e-5f30-4c2e-a2b4-a2373148ad0a', '019aec79-27f8-707e-b6ac-086124af2513', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('46a27801-dfd2-4ff6-8cc7-4465c8e44f17', '019aec79-27e9-712e-824f-faab32be6153', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('477383bf-112f-418d-85af-c26c97ffb95c', '019aec79-27a2-7058-a5b9-07e92467344e', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('4843427f-71d2-4fe2-9063-acaf96ba235e', '019aec79-27d1-7033-8065-4be9e07fa0cc', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('5210a5b1-83a0-4359-9168-5901b2241b16', '019aec79-26f0-72f1-9660-f038eafca5d8', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('54083724-a5b9-4d16-a16e-d749afa15643', '019aec79-27fe-7136-bd7a-181ab1eb62d9', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('543194d3-2b2a-46c0-af32-d5fdaf261efe', '019aec79-26e6-72b1-82b4-5d24e388beb7', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('55dfbde0-17a8-49cc-8ad3-3c36ce4fae9f', '019aec79-27f8-707e-b6ac-086124af2513', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('5a2a208a-6801-41bb-b473-747158f1826a', '019aec79-2749-7085-9c7e-0a7e6cd2187b', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('5a342776-d9c4-4283-aaa7-b323b4b7901f', '019aec79-27d7-71f7-8c08-de917e0c77b3', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('5a6c59a1-8643-4882-94fd-9909932936f4', '019aec79-2719-7029-987d-fb92e5197ce2', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('5bdf7617-4b54-4d5a-83a2-d84cee12c66a', '019aec79-271a-72c2-a528-b49c0e27203d', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('5d0dceff-9bd5-4ffa-af56-625f96794688', '019aec79-26e5-7282-8958-f8cbdd127e99', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('5d7404e2-aedb-42ff-88ba-b487e64def4c', '019aec79-27a9-71bd-9778-3944e387e090', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('5dac0d3e-9887-44b5-866f-a586c90f3a65', '019aec79-2743-723f-84fd-185fa412a424', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('5f7a5514-4d9c-4805-a4f5-672f34e8a000', '019aec79-26ee-709b-b185-587e19cc9ef6', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('5fcb3b30-9ae1-49d9-a442-fb6eebe8ff85', '019aec79-27ed-7031-9581-f5a75b21fc68', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('602e9244-a710-4b51-88c7-f8ddb53de216', '019aec79-27cc-7229-8c1f-fc2cd9428047', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('610919b1-726b-4a48-9edf-f0ed72547dbf', '019aec79-1b34-73c6-baa0-c8982d0a31b3', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('6569523b-66ac-49fc-a444-4c8d6eaa299b', '019aec79-26fd-7003-a0d5-1608540bb3eb', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('65cbbeea-af0e-4aeb-a57b-caef32824db7', '019aec79-26e1-72ac-9f57-8dd8c8325b5c', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('68cd6792-6a8a-49d7-8bdf-bc974fa6fa63', '019aec79-27e9-712e-824f-faab32be6153', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('6a2311ac-29c7-429e-9925-7e406541bdd4', '019aec79-2706-72b6-8177-1c534ea77e84', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('6a25d51b-6e42-4edd-9683-724b01b8d1f8', '019aec79-27d8-711c-967d-75b180087261', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('6b5e1725-1578-458f-bc36-160eb1af67f0', '019aec79-2778-7137-b0d5-88fa924b8970', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('6c83b6ad-7805-4de1-8c24-46939a58bda1', '019aec79-2751-70ba-a621-afc55152138c', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('6cd43744-4695-48da-9f70-3d8ea6d1ad3f', '019aec79-270d-7028-8702-f44862e6f6e5', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('6e260335-e6c0-4962-a7ed-bf6b2ff6a40c', '019aec79-276d-70bf-9869-2a01bc34963d', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('70bc9acb-20cb-478e-8f50-66a835f9030c', '019aec79-276e-73f4-b27d-361656749c17', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('7145b064-ee79-4085-804a-2f66f26f321e', '019aec79-27d7-71f7-8c08-de917e0c77b3', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('726ba472-29fd-43cf-abba-38f41c8beba2', '019aec79-2759-7005-9f3a-8d95d297714d', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('736bf0ce-59b2-4942-8d7f-db0927e51b6e', '019aec79-270e-73ae-a0c4-3bc49afb9866', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('74b5b438-d4ac-4dfc-af4a-4a8dd1574626', '019aec79-275a-708d-ae84-57e974eb7c07', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('7657e147-b304-4787-b76b-8617ba0c2b20', '019aec79-26de-7260-99c1-d914431eb5b1', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('77d149eb-a273-422c-84b8-7a78528174e2', '019aec79-2705-71a8-9620-7929cb18df0f', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('790e5638-1213-4b9e-acd5-c01623e6e478', '019aec79-27d7-71f7-8c08-de917dd9a12f', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('7abe5256-145b-4cae-82ad-05b6451e432d', '019aec79-2718-71c1-aabc-7e61ad669274', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('7af45086-03d3-482a-ad27-7b532dfd07ca', '019aec79-273c-71dc-ae01-a3752350d025', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('7b946965-d2a4-487f-b6fa-fe0d75a71234', '019aec79-26e6-72b1-82b4-5d24e388beb7', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('7b9d9f41-7aac-4017-9d1a-bba9cbdc5099', '019aec79-2791-7291-a96f-d65ea4b1e12e', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('7ee54be6-f536-424c-89af-03cf7b7fe074', '019aec79-27b4-700a-a12a-9cd68dc1bce8', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('81076122-916c-42a2-9eb9-60bd9104a4a9', '019aec79-274b-7113-ac28-72b6f36f7265', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('81657498-295e-4b73-98af-4f85291ff696', '019aec79-2782-71dc-ad07-07cdf56cecb6', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('8266cfb4-d779-485f-893c-328ee5815896', '019aec79-2792-717d-b32d-47ece5f4370b', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('833e9ed8-a9ee-470c-b70b-c099184d266e', '019aec79-27f8-707e-b6ac-086124fb3751', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('85610baa-c839-4883-8f86-598a2c051817', '019aec79-27bd-7317-bb86-282349a945e8', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('85c1e6d7-ae62-45c6-9b01-9f77888a380c', '019aec79-279b-7314-8fea-8686bcb55046', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('86a92524-2f9a-4e41-bb76-d7e0a6c95725', '019aec79-27bc-7014-bda2-6c0bc21e540c', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('87a92ca1-8e5b-480c-acfa-50d332b89424', '019aec79-2760-735e-b7d6-fd41e733d313', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('885d22fc-9d75-47aa-8238-d2ea2b2491f0', '019aec79-26f0-72f1-9660-f038eafca5d8', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('8afcf3a3-f627-42ee-ac8d-f8f3068523cc', '019aec79-270d-7028-8702-f4486398f6cb', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('8c003752-4a75-41de-80a3-ccf470acbaeb', '019aec79-26e1-72ac-9f57-8dd8c8325b5c', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('8e707c54-7670-46d2-a9af-aceabddaeac3', '019aec79-2721-70b6-be8c-f24c98db3ef2', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('8f315ada-fa30-4acd-a946-18e5e2d1f8cd', '019aec79-278c-70de-a8a1-3a338311ab6e', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('8f59512d-18e2-46e3-bacd-5bca02d40a5a', '019aec79-279a-7062-920b-d209e8c4c154', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('90078700-9e47-4360-9fa6-12fae076520f', '019aec79-2704-7344-ab69-4bf916ec82d6', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('90eec3d7-a782-4969-bf8e-881b35debd96', '019aec79-27d0-7297-ae45-c243523903d5', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('90f735e8-19f5-402b-bce0-7383979a611e', '019aec79-27bc-7014-bda2-6c0bc2238455', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('91fc26f6-1d3e-497b-8ddd-60e29fb396f1', '019aec79-2751-70ba-a621-afc550e7af49', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('9295cf4e-f4f2-44dc-ab27-a3e82f3ec031', '019aec79-2722-70fb-96f1-aadfa331359b', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('9427e618-c8fc-498c-8d98-afe7800ada61', '019aec79-2789-7089-9e7e-bd10663af313', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('95ab8526-f689-425a-9efc-7436e990dd11', '019aec79-2790-7215-bcee-02fce2502e0e', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('991074c9-5b85-4d5b-a876-4e208202fa61', '019aec79-27fe-7136-bd7a-181ab2a15c06', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('9aea67bc-2f0d-4f76-8300-725d160094aa', '019aec79-273d-7020-b55b-800eda16a1fc', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('9d290ba9-393f-4898-9ecf-c1a7db69342d', '019aec79-27e2-7238-816d-19f8d1d984f3', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('9e6eb397-fe05-458b-98fa-7a35e8901419', '019aec79-279a-7062-920b-d209e8c4c154', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('a00b10b4-4e3c-4696-a5ac-83eff053ff1c', '019aec79-27bc-7014-bda2-6c0bc21e540c', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('a0f7738f-59c5-4b99-b3e9-f2a635af1f8b', '019aec79-2722-70fb-96f1-aadfa331359b', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('a1ac6ca6-387b-473b-963d-5b31b88a3788', '019aec79-27fe-7136-bd7a-181ab1eb62d9', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('a3cf4ef5-a586-4e01-9c0f-57250a63c0b3', '019aec79-26fc-7294-b8b8-d19a20069d97', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('a3f1550a-a67b-4ee5-9ea0-69c2588dc8f4', '019aec79-26c3-71d1-a928-9a54f8bd4cf3', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('a431f382-afe9-4c04-98aa-a4e454b8a74b', '019aec79-2738-738a-aa66-d1e3345559e3', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('a7cdeb1a-b3f0-4c18-86a1-40ee016cc534', '019aec79-26de-7260-99c1-d914431eb5b1', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('a99c808d-7118-43d9-a1b3-662ab570d327', '019aec79-270e-73ae-a0c4-3bc49afb9866', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('a9dfb671-834f-4718-b36f-ca28e94a0379', '019aec79-273d-7020-b55b-800eda16a1fc', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('aa7b408c-32be-4296-b838-024ad9907b75', '019aec79-27cf-73e3-919c-39c89d534947', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('abe8bbd5-da62-4644-a730-63d81257b1c9', '019aec79-27d0-7297-ae45-c243523903d5', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('acc8a1f3-a174-466e-a345-997cbd3b7e7a', '019aec79-26d0-7359-9fe6-816f7247d168', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('ad46ea79-7093-4337-bb73-61254f6ed81f', '019aec79-27cc-7229-8c1f-fc2cd9428047', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('ad9a7f67-9ef5-4e04-b7f0-4e098dc90ea9', '019aec79-275f-7311-8808-5dff874fd9c9', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('ae61618c-8743-4c03-b5ec-bf766c5bc70d', '019aec79-27a2-7058-a5b9-07e92467344e', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('b155ed08-141e-4d0d-980e-30c3abd82bd9', '019aec79-276e-73f4-b27d-36165581ecae', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('b1902a86-a267-4640-8d10-ec1bf79ac413', '019aec79-2791-7291-a96f-d65ea4b1e12e', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('b1c2c4e5-9509-4cf9-8abc-a2f3e07445cc', '019aec79-27f3-71fd-a3f5-d21a655d1f40', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('b20d5c5e-1dd4-4280-bfb4-fb3ff4e027de', '019aec79-2779-70eb-9f70-7f140dc0c047', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('b4aae1ea-81e6-4051-a11b-26d7b6e1c813', '019aec79-2727-720d-aac7-0cde71d24016', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('b4d7c752-b42e-45be-a415-65e68dd2a3cb', '019aec79-2753-73f6-bb6e-192644132ac1', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('b5195d30-dc5b-4084-a373-57016c7c3372', '019aec79-274b-7113-ac28-72b6f36f7265', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('b6908f81-8520-4dd4-baa2-743e2fb8495b', '019aec79-27a7-722e-b299-25270ccf89b7', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('b80afa4a-9957-4e4c-9a08-428ee7fa8362', '019aec79-27e3-71f1-9e4a-c7c539850ab4', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('b90d9550-818f-4ed5-8543-02a19d1bb826', '019aec79-26c3-71d1-a928-9a54f8bd4cf3', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('bdabe13c-31e0-458b-9288-539415ed89c7', '019aec79-27c9-72b1-a47c-8e700a33f35e', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('bf0202e8-e86f-4bf4-827a-bef3136931c0', '019aec79-2730-727c-92f5-3e7bedeb651b', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('bf8d14d8-81f0-48b7-9812-4282e86fdd4e', '019aec79-27c9-72b1-a47c-8e700a33f35e', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('c179556d-9439-49b3-b389-5e6a5396c19f', '019aec79-2759-7005-9f3a-8d95d297714d', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('c2959e36-6b2c-4de4-ade9-224ae4bbe83a', '019aec79-26d2-71aa-8f7b-31f5dca0d817', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('c36f3771-67d4-4d04-84d8-6cc70322e332', '019aec79-27a2-7058-a5b9-07e924a23363', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('c5568357-e9c0-40bb-b6c9-75c637b2348f', '019aec79-2704-7344-ab69-4bf916ec82d6', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('c6306719-4443-4196-ad5c-adedfc25da91', '019aec79-27a8-7291-ab81-d86e2e0a4ec5', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('c7174c20-b412-4734-8de5-956908a9bc26', '019aec79-27fe-7136-bd7a-181ab2a15c06', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('c7cf8cb8-1d4a-448a-ad66-07026ebac466', '019aec79-2744-709b-a02f-9f2cfea40f77', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('c7f67094-9887-4847-bcef-377e9feace66', '019aec79-26ea-7342-930a-eeac4b04aafe', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('cc15485e-09e7-4fdb-a8ce-7424776eb751', '019aec79-2753-73f6-bb6e-192644132ac1', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('cc52c065-69b9-41bc-be00-7461abba524d', '019aec79-2749-7085-9c7e-0a7e6cd2187b', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('cdc8b2bf-46c2-454d-81a3-c82d4f290d02', '019aec79-2714-70d7-8f46-24a9158255ad', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('cde6a642-aff8-4740-ae51-836ca0ba0be1', '019aec79-27ed-7031-9581-f5a75a976b5e', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('cf92254e-906e-4553-8d7c-d15a89d94c58', '019aec79-2743-723f-84fd-185fa412a424', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('cfb557fd-53e7-4119-b046-8786969586df', '019aec79-2767-727b-895e-f5834f0f6c44', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('d0aa044f-7f32-47bb-8943-f7cfd22bff86', '019aec79-26f6-7232-a57b-2ae80a28dec9', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('d26007b8-7adc-40b7-a439-9de6779f95df', '019aec79-26f6-7232-a57b-2ae80a28dec9', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('d2af67ee-76ca-4745-ba7b-8d2537e9a385', '019aec79-2789-7089-9e7e-bd10663af313', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('d419b125-cc0e-4480-9516-a1ac822f7c9c', '019aec79-2731-72dd-bf2c-74f07e56c8a8', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('d42f2d8a-682a-483c-9bf0-2888279f12c8', '019aec79-26ea-7342-930a-eeac4b04aafe', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('d67912d7-e1b1-456c-86f5-5f110505cc7c', '019aec79-26f7-70ca-8db6-d9ff9aa0fb1e', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('d6ff90c9-1ab0-46d6-bdc3-f3a8484cf8f5', '019aec79-2744-709b-a02f-9f2cfea40f77', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('d70bcfba-591c-415e-94e2-223ba7dd1e34', '019aec79-26fc-7294-b8b8-d19a20069d97', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('d81bf97e-d390-42fe-aa0e-1bcc05787c56', '019aec79-2714-70d7-8f46-24a9158255ad', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('d99d9807-ccbe-476e-a734-abc6e4a9ac2d', '019aec79-272f-7334-9bce-c143b5689a7c', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('db18ae14-6f47-4544-bdd5-113aa191c9c1', '019aec79-27af-721f-aeed-1b83d4d98944', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('ddc1c972-a0d2-4f80-a7d3-1b05111e3b13', '019aec79-27ed-7031-9581-f5a75a976b5e', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('ded29b3a-6cea-4ad4-945a-cba6f4875872', '019aec79-27e1-713f-b5c4-06ce52e0b508', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('e10cd593-5a92-4ad1-a619-498ba7a989d4', '019aec79-27b5-7032-b44e-4017e7ab729b', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('e1bc8fcb-d8aa-4bbc-b07b-864555d24da0', '019aec79-26fe-735a-bd92-73e2f355dfa1', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('e1daa2fe-fd8f-4dc4-862a-827aea5a2cc8', '019aec79-2760-735e-b7d6-fd41e733d313', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('e242477c-4683-4e0d-9ed9-8afa1fad2265', '019aec79-27f8-707e-b6ac-086124fb3751', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('e42bd380-0701-44bf-a259-f45208e1adbd', '019aec79-26d1-711c-ac59-accca5385db9', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('e5cc47aa-206d-4b5d-8214-7f9a4672d4fc', '019aec79-27de-72c0-9600-21d00f641c69', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('e6861449-0612-4909-bdcb-3a31c7715c8f', '019aec79-1b34-73c6-baa0-c8982d0a31b3', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('e710eb9d-9e5c-471c-b8cb-6d8122222856', '019aec79-2705-71a8-9620-7929cb18df0f', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('e79662c0-9ad4-4d59-836b-8e8032e133b4', '019aec79-2706-72b6-8177-1c534ea77e84', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('e79f5e46-5ef4-4f40-b80d-ba2a5bb70479', '019aec79-27e3-71f1-9e4a-c7c539850ab4', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('e8ec5960-4e18-48a8-ac8a-28e33d9739fc', '019aec79-2729-70ce-bae0-9b5618de9eee', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('ea601c18-92d6-4ae8-9bd0-cbbefc56e88c', '019aec79-2781-702e-8344-3282fd093594', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('ea73eddf-6869-4e11-bc8c-4fbbc5403aef', '019aec79-279b-7314-8fea-8686bc66a86c', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('eaba8822-6e9e-49c6-b007-15335e240dfb', '019aec79-26da-7298-9444-90880dbaa11d', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('eac2059e-c1c0-4ebd-be41-6709ba91cba0', '019aec79-2751-70ba-a621-afc55152138c', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('eb35b2b2-f666-4813-acd2-552693df7cc8', '019aec79-275f-7311-8808-5dff874fd9c9', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('eb71cf14-0c29-45a5-81f7-5e7e46c7707a', '019aec79-27d7-71f7-8c08-de917dd9a12f', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('ef50d642-34cc-4121-893d-e752c22d7f23', '019aec79-2727-720d-aac7-0cde71d24016', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('ef7e359e-1f61-46b8-8392-3772961307bc', '019aec79-26ef-7065-bc8e-e0899020966b', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('f08ee34d-4b58-4aea-8681-653d422556e0', '019aec79-26e5-7282-8958-f8cbdd127e99', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('f2edde51-6852-473b-bbc6-43954a311551', '019aec79-2728-72ac-af7b-3482e5a52176', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('f7598850-f8f3-410f-94a6-9484570d4b65', '019aec79-2767-727b-895e-f5834f0f6c44', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('f803a50d-3e82-4a10-b053-6e69b544f7d0', '019aec79-27fd-7059-abf0-48188893b1f9', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('f83b3476-84e4-4ca5-bc27-6b00b13ebbb1', '019aec79-276d-70bf-9869-2a01bc34963d', '019aec79-1b29-7121-9fa1-b8fe0e07ff0b', NULL, NULL),
('f8ed864d-7e65-49af-88d3-db4c69645471', '019aec79-274a-7026-bc30-580afc991565', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('fa512af5-d8a5-486e-a543-84105f8c43aa', '019aec79-2761-703f-ad0b-69ed258d01c4', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('fa7f3126-468f-4e83-9764-4371c5aec162', '019aec79-2779-70eb-9f70-7f140dc0c047', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('fba80a60-eb20-4c8e-aa4e-4863ff1fbf4d', '019aec79-27fd-7059-abf0-48188893b1f9', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('fc78f0c6-53d6-459a-b72f-5f43830d3eda', '019aec79-26fe-735a-bd92-73e2f355dfa1', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('fe446e5a-0504-4913-b178-0c61a8701658', '019aec79-276e-73f4-b27d-361656749c17', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('fe5f84f3-ac8d-4f65-88fb-658bf88b2fda', '019aec79-2782-71dc-ad07-07cdf56cecb6', '019aec79-1b2b-71ef-af61-4578dac87d11', NULL, NULL),
('fe7f6f1f-05cd-460b-8293-59e2d4cbb7e5', '019aec79-2778-7137-b0d5-88fa924b8970', '019aec79-1b2a-71d1-b872-5ad8300b49ac', NULL, NULL),
('fe8d937f-faa5-435e-8e74-c61f72e37456', '019aec79-27b5-7032-b44e-4017e7ad6309', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('ff574732-ceb6-405b-941e-5bb90284a3cb', '019aec79-276e-73f4-b27d-36165581ecae', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL),
('ff9b754c-acd6-49d8-bcbf-e12812fd24f9', '019aec79-27b5-7032-b44e-4017e7ab729b', '019aec79-1b28-73d5-b1d5-f708f079f3d4', NULL, NULL);
INSERT INTO "public"."reviews" ("id", "user_id", "product_id", "rating", "comment", "created_at", "updated_at") VALUES
('019aec79-1b48-7337-9046-878c43946d6d', '019aec79-1af1-7051-a11b-e64ac31ff82b', '019aec79-1b2d-7358-a7b6-37f793a47c75', 5, 'Amazing phone!', '2025-12-05 03:05:51', '2025-12-05 03:05:51');


INSERT INTO "public"."orders" ("id", "user_id", "address_id", "total_price", "status", "created_at", "updated_at") VALUES
('019aec79-1b3b-701e-967c-ed3b888bec51', '019aec79-1af1-7051-a11b-e64ac31ff82b', '4f0fec5f-9350-419c-aa62-8ed30f92dcb1', 1019, 'processing', '2025-12-03 03:05:51', '2025-12-05 03:05:51'),
('019aec79-29dd-72c5-9294-f5730f9ef9b5', '019aec79-29cf-7223-936b-cb8c8d6d62dd', '8f0f08e4-923b-4d65-a082-ec1f65f2518c', 4239630, 'shipped', '2025-11-09 13:10:28', '2025-12-05 03:05:54'),
('019aec79-29e3-7121-8814-12b123f103d7', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 717655, 'completed', '2025-11-18 17:53:58', '2025-12-05 03:05:54'),
('019aec79-29e9-72e6-9cd8-b824a5e31d4f', '019aec79-29d3-7350-89fb-b43a8483be22', '7b118ead-b1f0-4ba5-a21e-15fe15c801e3', 1764224, 'shipped', '2025-12-03 02:27:56', '2025-12-05 03:05:54'),
('019aec79-29ed-717c-bc34-f087b5c71053', '019aec79-29d2-721c-b26e-8dfd6cdca2c5', '3ac3e9fc-8131-4cda-b56b-1649810c07de', 4013099, 'completed', '2025-09-08 21:12:14', '2025-12-05 03:05:54'),
('019aec79-29f2-7353-9bd6-5ab4cef362af', '019aec79-29d3-7350-89fb-b43a8483be22', '7b118ead-b1f0-4ba5-a21e-15fe15c801e3', 2776870, 'completed', '2025-11-26 14:02:15', '2025-12-05 03:05:54'),
('019aec79-29f7-731f-9aed-8b2c298ca8f4', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 2482281, 'cancelled', '2025-11-17 16:44:51', '2025-12-05 03:05:54'),
('019aec79-29fb-7076-be01-045a392d7765', '019aec79-29d3-7350-89fb-b43a8483be22', '7b118ead-b1f0-4ba5-a21e-15fe15c801e3', 1011461, 'cancelled', '2025-09-20 22:48:07', '2025-12-05 03:05:54'),
('019aec79-2a00-730a-aa36-2af136feb082', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 2112019, 'cancelled', '2025-10-10 08:48:04', '2025-12-05 03:05:54'),
('019aec79-2a04-70bf-9365-6d598dd5314f', '019aec79-29cf-7223-936b-cb8c8d6d62dd', '8f0f08e4-923b-4d65-a082-ec1f65f2518c', 2324104, 'cancelled', '2025-10-31 13:07:11', '2025-12-05 03:05:54'),
('019aec79-2a08-7366-97e3-9cd07fbe9bd4', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 763680, 'cancelled', '2025-09-16 06:51:23', '2025-12-05 03:05:54'),
('019aec79-2a0d-712e-af7d-ee70de96136f', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 1236937, 'cancelled', '2025-11-14 16:24:19', '2025-12-05 03:05:54'),
('019aec79-2a12-71ea-a465-cfe3e9e3cf01', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 4221212, 'shipped', '2025-11-23 00:05:46', '2025-12-05 03:05:54'),
('019aec79-2a16-71a0-a4ab-4b6ccf3daab5', '019aec79-29cf-7223-936b-cb8c8d6d62dd', '8f0f08e4-923b-4d65-a082-ec1f65f2518c', 1011461, 'cancelled', '2025-10-17 16:01:16', '2025-12-05 03:05:54'),
('019aec79-2a1a-70a5-a6c7-fb249409ae77', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 2112019, 'cancelled', '2025-10-13 23:06:56', '2025-12-05 03:05:54'),
('019aec79-2a21-72c4-8958-8ebcc8d8d3b1', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 484249, 'cancelled', '2025-10-21 15:40:49', '2025-12-05 03:05:54'),
('019aec79-2a28-7041-85c6-4d278b8840e7', '019aec79-29d2-721c-b26e-8dfd6cdca2c5', '3ac3e9fc-8131-4cda-b56b-1649810c07de', 3289623, 'completed', '2025-11-11 03:46:34', '2025-12-05 03:05:54'),
('019aec79-2a2e-711f-ac28-b3e78e3d0de4', '019aec79-29d3-7350-89fb-b43a8483be22', '7b118ead-b1f0-4ba5-a21e-15fe15c801e3', 4239630, 'completed', '2025-10-24 16:34:27', '2025-12-05 03:05:54'),
('019aec79-2a33-722c-b122-c87abb5d4214', '019aec79-29d3-7350-89fb-b43a8483be22', '7b118ead-b1f0-4ba5-a21e-15fe15c801e3', 2521572, 'shipped', '2025-09-22 04:31:09', '2025-12-05 03:05:54'),
('019aec79-2a38-73dd-a465-77c2c1c01a4f', '019aec79-29d2-721c-b26e-8dfd6cdca2c5', '3ac3e9fc-8131-4cda-b56b-1649810c07de', 1025322, 'cancelled', '2025-10-05 04:53:23', '2025-12-05 03:05:55'),
('019aec79-2a3c-72c4-8d62-9f552f2bafd7', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 2775909, 'cancelled', '2025-12-02 13:00:56', '2025-12-05 03:05:55'),
('019aec79-2a41-7264-b287-9058a426792c', '019aec79-29d2-721c-b26e-8dfd6cdca2c5', '3ac3e9fc-8131-4cda-b56b-1649810c07de', 2888579, 'shipped', '2025-11-05 15:05:11', '2025-12-05 03:05:55'),
('019aec79-2a45-725d-b4af-59dcc83011b4', '019aec79-29d2-721c-b26e-8dfd6cdca2c5', '3ac3e9fc-8131-4cda-b56b-1649810c07de', 484249, 'cancelled', '2025-11-29 11:32:37', '2025-12-05 03:05:55'),
('019aec79-2a4a-72fe-ab06-bd2ceabe23db', '019aec79-29af-711a-9323-186af04cd112', '1b23fbc7-34d9-4bc7-9c9a-90046d712049', 4013099, 'completed', '2025-09-13 11:54:11', '2025-12-05 03:05:55'),
('019aec79-2a4f-7337-8c94-313ddd5a6cb2', '019aec79-29d3-7350-89fb-b43a8483be22', '7b118ead-b1f0-4ba5-a21e-15fe15c801e3', 1960878, 'cancelled', '2025-09-19 19:22:49', '2025-12-05 03:05:55'),
('019aec79-2a53-711f-902b-4b52daca04e7', '019aec79-29d2-721c-b26e-8dfd6cdca2c5', '3ac3e9fc-8131-4cda-b56b-1649810c07de', 600389, 'completed', '2025-11-23 00:53:57', '2025-12-05 03:05:55'),
('019aec79-2a57-70e3-98e5-7e9054885156', '019aec79-29af-711a-9323-186af04cd112', '1b23fbc7-34d9-4bc7-9c9a-90046d712049', 4667132, 'completed', '2025-10-30 08:29:57', '2025-12-05 03:05:55'),
('019aec79-2a5c-7394-b343-e7d1490d8200', '019aec79-29d3-7350-89fb-b43a8483be22', '7b118ead-b1f0-4ba5-a21e-15fe15c801e3', 2067087, 'cancelled', '2025-09-21 14:23:40', '2025-12-05 03:05:55'),
('019aec79-2a60-720a-851f-f02a07be3653', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 2481780, 'cancelled', '2025-11-11 16:43:44', '2025-12-05 03:05:55'),
('019aec79-2a64-702d-a5cb-797bdcf119e5', '019aec79-29d1-7270-9c8f-d2c6bf64c93f', '7f39de0b-5546-472c-8d7d-26852ef6d4e9', 3478680, 'cancelled', '2025-10-25 21:21:34', '2025-12-05 03:05:55'),
('019aec79-2a68-7120-b4f4-6ddf4f5e246e', '019aec79-29af-711a-9323-186af04cd112', '1b23fbc7-34d9-4bc7-9c9a-90046d712049', 844070, 'cancelled', '2025-10-06 04:26:06', '2025-12-05 03:05:55');
INSERT INTO "public"."order_items" ("id", "order_id", "variant_id", "quantity", "price_per_unit", "subtotal", "created_at", "updated_at") VALUES
('019aec79-1b3f-715d-bca2-83e6f1bc07ec', '019aec79-1b3b-701e-967c-ed3b888bec51', '019aec79-1b34-73c6-baa0-c8982d0a31b3', 1, 999, 999, '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-29de-73ab-9045-8f56ce5c42be', '019aec79-29dd-72c5-9294-f5730f9ef9b5', '019aec79-2751-70ba-a621-afc550e7af49', 1, 4239580, 4239580, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29e4-7320-9996-18a8097d401e', '019aec79-29e3-7121-8814-12b123f103d7', '019aec79-270d-7028-8702-f44862e6f6e5', 1, 717605, 717605, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29ea-7078-aed4-d885ad895466', '019aec79-29e9-72e6-9cd8-b824a5e31d4f', '019aec79-26fd-7003-a0d5-1608540bb3eb', 1, 1764174, 1764174, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29ee-7365-9a85-61e9e27718b3', '019aec79-29ed-717c-bc34-f087b5c71053', '019aec79-271a-72c2-a528-b49c0e27203d', 1, 4013049, 4013049, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29f3-73e6-9240-8d471e99fba4', '019aec79-29f2-7353-9bd6-5ab4cef362af', '019aec79-2706-72b6-8177-1c534ea77e84', 1, 2776820, 2776820, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29f8-73ea-959e-4597b2341e48', '019aec79-29f7-731f-9aed-8b2c298ca8f4', '019aec79-2789-7089-9e7e-bd10663af313', 1, 2482231, 2482231, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29fc-7032-933b-9f5bd1926838', '019aec79-29fb-7076-be01-045a392d7765', '019aec79-274a-7026-bc30-580afc991565', 1, 1011411, 1011411, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a00-730a-aa36-2af13782cf7b', '019aec79-2a00-730a-aa36-2af136feb082', '019aec79-275a-708d-ae84-57e974eb7c07', 1, 2111969, 2111969, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a05-70de-ad61-1ea9f52f4885', '019aec79-2a04-70bf-9365-6d598dd5314f', '019aec79-2792-717d-b32d-47ece5f4370b', 1, 2324054, 2324054, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a09-70e3-8c1b-d9248007c7d7', '019aec79-2a08-7366-97e3-9cd07fbe9bd4', '019aec79-26e1-72ac-9f57-8dd8c8325b5c', 1, 763630, 763630, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a0e-71c9-86e0-36ac362f5fb2', '019aec79-2a0d-712e-af7d-ee70de96136f', '019aec79-27af-721f-aeed-1b83d4d98944', 1, 1236887, 1236887, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a13-73b2-ab82-c3bfc178f369', '019aec79-2a12-71ea-a465-cfe3e9e3cf01', '019aec79-2738-738a-aa66-d1e3345559e3', 1, 4221162, 4221162, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a17-7183-ae80-a245a6b5256f', '019aec79-2a16-71a0-a4ab-4b6ccf3daab5', '019aec79-274a-7026-bc30-580afc991565', 1, 1011411, 1011411, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a1d-70d9-b1e6-e8daf8b15910', '019aec79-2a1a-70a5-a6c7-fb249409ae77', '019aec79-275a-708d-ae84-57e974eb7c07', 1, 2111969, 2111969, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a22-73c4-8be8-44b7e5c3ef91', '019aec79-2a21-72c4-8958-8ebcc8d8d3b1', '019aec79-278c-70de-a8a1-3a338311ab6e', 1, 484199, 484199, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a2a-73ca-99f2-852e1130ea5d', '019aec79-2a28-7041-85c6-4d278b8840e7', '019aec79-2753-73f6-bb6e-192644132ac1', 1, 3289573, 3289573, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a2e-711f-ac28-b3e78e47b9df', '019aec79-2a2e-711f-ac28-b3e78e3d0de4', '019aec79-2751-70ba-a621-afc550e7af49', 1, 4239580, 4239580, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a34-73b9-8a60-4587edc1934b', '019aec79-2a33-722c-b122-c87abb5d4214', '019aec79-27af-721f-aeed-1b83d5be95f1', 1, 2521522, 2521522, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a38-73dd-a465-77c2c28839a9', '019aec79-2a38-73dd-a465-77c2c1c01a4f', '019aec79-2744-709b-a02f-9f2cfea40f77', 1, 1025272, 1025272, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a3d-7203-9fdb-ea87e9352fce', '019aec79-2a3c-72c4-8d62-9f552f2bafd7', '019aec79-26d2-71aa-8f7b-31f5dca0d817', 1, 2775859, 2775859, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a42-739b-93e9-06fdd9eb917f', '019aec79-2a41-7264-b287-9058a426792c', '019aec79-276e-73f4-b27d-361656749c17', 1, 2888529, 2888529, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a46-720c-9126-e25a51b4faa5', '019aec79-2a45-725d-b4af-59dcc83011b4', '019aec79-278c-70de-a8a1-3a338311ab6e', 1, 484199, 484199, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a4b-7244-a5b3-4f6a3ca747ff', '019aec79-2a4a-72fe-ab06-bd2ceabe23db', '019aec79-271a-72c2-a528-b49c0e27203d', 1, 4013049, 4013049, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a4f-7337-8c94-313dde206455', '019aec79-2a4f-7337-8c94-313ddd5a6cb2', '019aec79-2704-7344-ab69-4bf916ec82d6', 1, 1960828, 1960828, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a54-703a-8c9b-acdec1ee088c', '019aec79-2a53-711f-902b-4b52daca04e7', '019aec79-26e5-7282-8958-f8cbdd127e99', 1, 600339, 600339, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a58-738b-afe4-82f66822bdfe', '019aec79-2a57-70e3-98e5-7e9054885156', '019aec79-2779-70eb-9f70-7f140dc0c047', 1, 4667082, 4667082, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a5d-7334-a135-886b8bfccf7c', '019aec79-2a5c-7394-b343-e7d1490d8200', '019aec79-27e3-71f1-9e4a-c7c539850ab4', 1, 2067037, 2067037, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a61-729f-923b-05ed0eebfad3', '019aec79-2a60-720a-851f-f02a07be3653', '019aec79-26da-7298-9444-90880dbaa11d', 1, 2481730, 2481730, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a65-7337-b5d0-dd86fcc602f3', '019aec79-2a64-702d-a5cb-797bdcf119e5', '019aec79-27cf-73e3-919c-39c89d534947', 1, 3478630, 3478630, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a69-7391-9b41-ff56ae8b0b9f', '019aec79-2a68-7120-b4f4-6ddf4f5e246e', '019aec79-27d7-71f7-8c08-de917e0c77b3', 1, 844020, 844020, '2025-12-05 03:05:55', '2025-12-05 03:05:55');
INSERT INTO "public"."payments" ("id", "order_id", "method", "status", "transaction_time", "created_at", "updated_at") VALUES
('019aec79-1b42-7170-a916-0e90c4ca1c74', '019aec79-1b3b-701e-967c-ed3b888bec51', 'credit_card', 'completed', '2025-12-05 10:05:51', '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-29e0-7079-abdb-4c712aa9aee5', '019aec79-29dd-72c5-9294-f5730f9ef9b5', 'bank_transfer', 'success', '2025-11-09 13:10:28', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29e6-73e7-b177-915e39616e0f', '019aec79-29e3-7121-8814-12b123f103d7', 'bank_transfer', 'success', '2025-11-18 17:53:58', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29ea-7078-aed4-d885adfd7ef4', '019aec79-29e9-72e6-9cd8-b824a5e31d4f', 'bank_transfer', 'success', '2025-12-03 02:27:56', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29ef-7255-a8d0-b8d6118b1ac9', '019aec79-29ed-717c-bc34-f087b5c71053', 'bank_transfer', 'success', '2025-09-08 21:12:14', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29f4-71b5-924c-c39ffda4144e', '019aec79-29f2-7353-9bd6-5ab4cef362af', 'bank_transfer', 'success', '2025-11-26 14:02:15', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29f9-7087-bd2f-bcba166628e5', '019aec79-29f7-731f-9aed-8b2c298ca8f4', 'bank_transfer', 'success', '2025-11-17 16:44:51', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29fd-7213-b182-54ddc4197d15', '019aec79-29fb-7076-be01-045a392d7765', 'bank_transfer', 'success', '2025-09-20 22:48:07', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a01-70f4-aa79-3e6dc3f1a4e5', '019aec79-2a00-730a-aa36-2af136feb082', 'bank_transfer', 'success', '2025-10-10 08:48:04', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a06-7357-9418-d2b7300186eb', '019aec79-2a04-70bf-9365-6d598dd5314f', 'bank_transfer', 'success', '2025-10-31 13:07:11', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a0a-71e3-bbea-fcb24a5118e1', '019aec79-2a08-7366-97e3-9cd07fbe9bd4', 'bank_transfer', 'success', '2025-09-16 06:51:23', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a0f-713d-b9ca-3d6fc06e6f35', '019aec79-2a0d-712e-af7d-ee70de96136f', 'bank_transfer', 'success', '2025-11-14 16:24:19', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a14-7243-ba69-20a573b0d185', '019aec79-2a12-71ea-a465-cfe3e9e3cf01', 'bank_transfer', 'success', '2025-11-23 00:05:46', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a18-70dc-b4b8-c6527fb3d441', '019aec79-2a16-71a0-a4ab-4b6ccf3daab5', 'bank_transfer', 'success', '2025-10-17 16:01:16', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a1e-7395-8874-e1c96badfec8', '019aec79-2a1a-70a5-a6c7-fb249409ae77', 'bank_transfer', 'success', '2025-10-13 23:06:56', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a24-714d-8c88-4750871c4b02', '019aec79-2a21-72c4-8958-8ebcc8d8d3b1', 'bank_transfer', 'success', '2025-10-21 15:40:49', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a2b-70e1-ab9a-bb52eb946350', '019aec79-2a28-7041-85c6-4d278b8840e7', 'bank_transfer', 'success', '2025-11-11 03:46:34', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a30-70c0-9919-31cd9b11b411', '019aec79-2a2e-711f-ac28-b3e78e3d0de4', 'bank_transfer', 'success', '2025-10-24 16:34:27', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a35-7312-b73b-cb4c3cd07c64', '019aec79-2a33-722c-b122-c87abb5d4214', 'bank_transfer', 'success', '2025-09-22 04:31:09', '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a39-7104-bfcd-847a8b359839', '019aec79-2a38-73dd-a465-77c2c1c01a4f', 'bank_transfer', 'success', '2025-10-05 04:53:23', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a3e-7145-b4f9-96757fec7baa', '019aec79-2a3c-72c4-8d62-9f552f2bafd7', 'bank_transfer', 'success', '2025-12-02 13:00:56', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a43-712d-9bb5-e6bab1dfd22f', '019aec79-2a41-7264-b287-9058a426792c', 'bank_transfer', 'success', '2025-11-05 15:05:11', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a47-72bc-b41c-9ac60a5f9aaf', '019aec79-2a45-725d-b4af-59dcc83011b4', 'bank_transfer', 'success', '2025-11-29 11:32:37', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a4c-72ce-9c54-bac73de2ea76', '019aec79-2a4a-72fe-ab06-bd2ceabe23db', 'bank_transfer', 'success', '2025-09-13 11:54:11', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a51-71f7-81e2-63af658ab8ea', '019aec79-2a4f-7337-8c94-313ddd5a6cb2', 'bank_transfer', 'success', '2025-09-19 19:22:49', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a55-7337-b276-63d5a92d565c', '019aec79-2a53-711f-902b-4b52daca04e7', 'bank_transfer', 'success', '2025-11-23 00:53:57', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a59-736f-a3e2-bc262d33fb01', '019aec79-2a57-70e3-98e5-7e9054885156', 'bank_transfer', 'success', '2025-10-30 08:29:57', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a5e-7085-9614-56691ba78d4d', '019aec79-2a5c-7394-b343-e7d1490d8200', 'bank_transfer', 'success', '2025-09-21 14:23:40', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a61-729f-923b-05ed0fae6de2', '019aec79-2a60-720a-851f-f02a07be3653', 'bank_transfer', 'success', '2025-11-11 16:43:44', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a66-70ba-ac99-a50c64d46d5b', '019aec79-2a64-702d-a5cb-797bdcf119e5', 'bank_transfer', 'success', '2025-10-25 21:21:34', '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a6a-70a6-b0ee-1c3dd61d64a6', '019aec79-2a68-7120-b4f4-6ddf4f5e246e', 'bank_transfer', 'success', '2025-10-06 04:26:06', '2025-12-05 03:05:55', '2025-12-05 03:05:55');
INSERT INTO "public"."shippings" ("id", "order_id", "courier", "tracking_number", "cost", "created_at", "updated_at") VALUES
('019aec79-1b45-7268-9d88-de6c310313d3', '019aec79-1b3b-701e-967c-ed3b888bec51', 'DHL Express', 'DHL999', 20, '2025-12-05 03:05:51', '2025-12-05 03:05:51'),
('019aec79-29e1-726a-9091-011d81db6c35', '019aec79-29dd-72c5-9294-f5730f9ef9b5', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29e7-7207-9748-4f660226a20e', '019aec79-29e3-7121-8814-12b123f103d7', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29eb-7002-975b-0d97318de853', '019aec79-29e9-72e6-9cd8-b824a5e31d4f', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29f0-7234-bb2d-ecf5dad027f4', '019aec79-29ed-717c-bc34-f087b5c71053', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29f5-72c6-88a9-33fc85a45dfe', '019aec79-29f2-7353-9bd6-5ab4cef362af', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29f9-7087-bd2f-bcba174b4b21', '019aec79-29f7-731f-9aed-8b2c298ca8f4', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-29fe-700b-8439-04ac2910d915', '019aec79-29fb-7076-be01-045a392d7765', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a02-739d-aa04-d69cf2f878ea', '019aec79-2a00-730a-aa36-2af136feb082', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a07-7378-82e7-2ab299ceaa29', '019aec79-2a04-70bf-9365-6d598dd5314f', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a0b-703a-877d-58ed5a0ffb2f', '019aec79-2a08-7366-97e3-9cd07fbe9bd4', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a10-70be-b9b7-44f1357aec01', '019aec79-2a0d-712e-af7d-ee70de96136f', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a14-7243-ba69-20a573e1e742', '019aec79-2a12-71ea-a465-cfe3e9e3cf01', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a19-70b4-83d1-33b14d0578bf', '019aec79-2a16-71a0-a4ab-4b6ccf3daab5', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a1f-732f-afa7-25187e689e7c', '019aec79-2a1a-70a5-a6c7-fb249409ae77', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a25-72e0-9db4-0749c44ab2d8', '019aec79-2a21-72c4-8958-8ebcc8d8d3b1', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a2c-70c1-8496-f85d8603b3d6', '019aec79-2a28-7041-85c6-4d278b8840e7', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a31-72e8-ac3e-35c7e3a733f9', '019aec79-2a2e-711f-ac28-b3e78e3d0de4', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a36-7034-ab9c-87462c466d2a', '019aec79-2a33-722c-b122-c87abb5d4214', 'JNE', NULL, 50, '2025-12-05 03:05:54', '2025-12-05 03:05:54'),
('019aec79-2a3a-73cc-9e52-8085500a8760', '019aec79-2a38-73dd-a465-77c2c1c01a4f', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a3f-71c3-af9b-f3c0a0409d14', '019aec79-2a3c-72c4-8d62-9f552f2bafd7', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a44-71be-97b1-b9bc8c2ffc1e', '019aec79-2a41-7264-b287-9058a426792c', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a48-70a6-a3ce-9bd154f1863c', '019aec79-2a45-725d-b4af-59dcc83011b4', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a4d-72ae-9291-bb7e5f767851', '019aec79-2a4a-72fe-ab06-bd2ceabe23db', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a52-71e1-a47c-271bdc0e2916', '019aec79-2a4f-7337-8c94-313ddd5a6cb2', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a56-721d-8582-e8a166f7bcf9', '019aec79-2a53-711f-902b-4b52daca04e7', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a5a-720b-9bbd-8408681beece', '019aec79-2a57-70e3-98e5-7e9054885156', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a5e-7085-9614-56691bf07dc1', '019aec79-2a5c-7394-b343-e7d1490d8200', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a62-70c0-978a-619a96180267', '019aec79-2a60-720a-851f-f02a07be3653', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a66-70ba-ac99-a50c65a3ed93', '019aec79-2a64-702d-a5cb-797bdcf119e5', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55'),
('019aec79-2a6b-70db-ae7b-eb04b10e25cf', '019aec79-2a68-7120-b4f4-6ddf4f5e246e', 'JNE', NULL, 50, '2025-12-05 03:05:55', '2025-12-05 03:05:55');
INSERT INTO "public"."sessions" ("id", "user_id", "ip_address", "user_agent", "payload", "last_activity") VALUES
('1gWa2kgIUtSidJisjZN8MLmTzIhbKMhoi7fSlyXy', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiWks2QjlSV1MyYlE5ZW5CRUVhYWVyRG8wSXY0T3prSGNlcUlJOEduWCI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6Mzc6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMC9wcm9kdWN0cz9wYWdlPTUiO3M6NToicm91dGUiO3M6MTQ6InByb2R1Y3RzLmluZGV4Ijt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==', 1764903978);



