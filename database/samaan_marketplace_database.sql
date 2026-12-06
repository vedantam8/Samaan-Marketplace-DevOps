--
-- Samaan Marketplace - portable PostgreSQL database
-- Includes schema, constraints, indexes, and fictional demonstration data.
-- Generated from the schema details inspected from the project database.
--
-- Usage:
--   createdb samaan_db
--   psql -d samaan_db -f samaan_marketplace_database.sql
--
-- WARNING: This script creates objects in the current database.
-- Run it only against a NEW/EMPTY database. It does not contain live customer data.
--

BEGIN;

CREATE TABLE public.users (
    user_id bigint GENERATED ALWAYS AS IDENTITY,
    full_name varchar(100) NOT NULL,
    email varchar(150) NOT NULL,
    password_hash text NOT NULL,
    role varchar(20) NOT NULL,
    created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT users_role_check CHECK (role IN ('buyer', 'manufacturer', 'admin')),
    CONSTRAINT users_email_key UNIQUE (email),
    CONSTRAINT users_pkey PRIMARY KEY (user_id)
);

CREATE TABLE public.categories (
    category_id bigint GENERATED ALWAYS AS IDENTITY,
    category_name varchar(100) NOT NULL,
    description text,
    CONSTRAINT categories_category_name_key UNIQUE (category_name),
    CONSTRAINT categories_pkey PRIMARY KEY (category_id)
);

CREATE TABLE public.manufacturers (
    manufacturer_id bigint GENERATED ALWAYS AS IDENTITY,
    user_id bigint NOT NULL,
    business_name varchar(150) NOT NULL,
    business_description text,
    phone varchar(20),
    business_address text,
    verification_status varchar(20) DEFAULT 'pending',
    CONSTRAINT manufacturers_verification_status_check
        CHECK (verification_status IN ('pending', 'approved', 'rejected')),
    CONSTRAINT manufacturers_pkey PRIMARY KEY (manufacturer_id),
    CONSTRAINT manufacturers_user_id_key UNIQUE (user_id),
    CONSTRAINT manufacturers_user_id_fkey
        FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE
);

CREATE TABLE public.products (
    product_id bigint GENERATED ALWAYS AS IDENTITY,
    manufacturer_id bigint NOT NULL,
    category_id bigint NOT NULL,
    product_name varchar(150) NOT NULL,
    description text,
    price numeric(10,2) NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT products_price_check CHECK (price > 0),
    CONSTRAINT products_pkey PRIMARY KEY (product_id),
    CONSTRAINT uq_product_manufacturer UNIQUE (product_id, manufacturer_id),
    CONSTRAINT products_category_id_fkey
        FOREIGN KEY (category_id) REFERENCES public.categories(category_id),
    CONSTRAINT products_manufacturer_id_fkey
        FOREIGN KEY (manufacturer_id) REFERENCES public.manufacturers(manufacturer_id)
);

CREATE TABLE public.addresses (
    address_id bigint GENERATED ALWAYS AS IDENTITY,
    user_id bigint NOT NULL,
    recipient_name varchar(100) NOT NULL,
    phone varchar(20) NOT NULL,
    address_line text NOT NULL,
    city varchar(100) NOT NULL,
    state varchar(100) NOT NULL,
    postal_code varchar(15) NOT NULL,
    country varchar(100) DEFAULT 'India',
    address_type varchar(20) DEFAULT 'home',
    is_default boolean DEFAULT false,
    created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT addresses_address_type_check CHECK (address_type IN ('home', 'office', 'other')),
    CONSTRAINT addresses_pkey PRIMARY KEY (address_id),
    CONSTRAINT addresses_user_id_fkey
        FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE
);

CREATE TABLE public.carts (
    cart_id bigint GENERATED ALWAYS AS IDENTITY,
    user_id bigint NOT NULL,
    status varchar(20) DEFAULT 'active',
    created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamptz DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT carts_status_check CHECK (status IN ('active', 'converted', 'abandoned')),
    CONSTRAINT carts_pkey PRIMARY KEY (cart_id),
    CONSTRAINT carts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id)
);

CREATE TABLE public.cart_items (
    cart_item_id bigint GENERATED ALWAYS AS IDENTITY,
    cart_id bigint NOT NULL,
    product_id bigint NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    CONSTRAINT cart_items_quantity_check CHECK (quantity > 0),
    CONSTRAINT cart_items_pkey PRIMARY KEY (cart_item_id),
    CONSTRAINT cart_items_cart_id_product_id_key UNIQUE (cart_id, product_id),
    CONSTRAINT cart_items_cart_id_fkey
        FOREIGN KEY (cart_id) REFERENCES public.carts(cart_id) ON DELETE CASCADE,
    CONSTRAINT cart_items_product_id_fkey
        FOREIGN KEY (product_id) REFERENCES public.products(product_id)
);

CREATE TABLE public.inventory (
    inventory_id bigint GENERATED ALWAYS AS IDENTITY,
    product_id bigint NOT NULL,
    quantity_available integer DEFAULT 0 NOT NULL,
    updated_at timestamptz DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT inventory_quantity_available_check CHECK (quantity_available >= 0),
    CONSTRAINT inventory_pkey PRIMARY KEY (inventory_id),
    CONSTRAINT inventory_product_id_key UNIQUE (product_id),
    CONSTRAINT inventory_product_id_fkey
        FOREIGN KEY (product_id) REFERENCES public.products(product_id)
);

CREATE TABLE public.orders (
    order_id bigint GENERATED ALWAYS AS IDENTITY,
    buyer_id bigint NOT NULL,
    total_amount numeric(12,2) NOT NULL,
    status varchar(20) DEFAULT 'placed',
    created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT orders_status_check CHECK (status IN ('placed', 'confirmed', 'shipped', 'delivered', 'cancelled')),
    CONSTRAINT orders_total_amount_check CHECK (total_amount >= 0),
    CONSTRAINT orders_pkey PRIMARY KEY (order_id),
    CONSTRAINT orders_buyer_id_fkey FOREIGN KEY (buyer_id) REFERENCES public.users(user_id)
);

CREATE TABLE public.fulfillments (
    fulfillment_id bigint GENERATED ALWAYS AS IDENTITY,
    order_id bigint NOT NULL,
    manufacturer_id bigint NOT NULL,
    status varchar(20) DEFAULT 'processing',
    tracking_number varchar(100),
    created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fulfillments_status_check
        CHECK (status IN ('processing', 'packed', 'shipped', 'delivered', 'cancelled')),
    CONSTRAINT fulfillments_pkey PRIMARY KEY (fulfillment_id),
    CONSTRAINT fulfillments_order_id_manufacturer_id_key UNIQUE (order_id, manufacturer_id),
    CONSTRAINT uq_fulfillment_assignment UNIQUE (order_id, manufacturer_id, fulfillment_id),
    CONSTRAINT fulfillments_manufacturer_id_fkey
        FOREIGN KEY (manufacturer_id) REFERENCES public.manufacturers(manufacturer_id),
    CONSTRAINT fulfillments_order_id_fkey
        FOREIGN KEY (order_id) REFERENCES public.orders(order_id)
);

CREATE TABLE public.order_items (
    order_item_id bigint GENERATED ALWAYS AS IDENTITY,
    order_id bigint NOT NULL,
    product_id bigint NOT NULL,
    product_name varchar(150) NOT NULL,
    price_at_purchase numeric(10,2) NOT NULL,
    quantity integer NOT NULL,
    fulfillment_id bigint,
    manufacturer_id bigint NOT NULL,
    CONSTRAINT order_items_price_at_purchase_check CHECK (price_at_purchase > 0),
    CONSTRAINT order_items_quantity_check CHECK (quantity > 0),
    CONSTRAINT order_items_pkey PRIMARY KEY (order_item_id),
    CONSTRAINT order_items_order_id_product_id_key UNIQUE (order_id, product_id),
    CONSTRAINT order_items_order_id_fkey
        FOREIGN KEY (order_id) REFERENCES public.orders(order_id) ON DELETE CASCADE,
    CONSTRAINT order_items_product_id_fkey
        FOREIGN KEY (product_id) REFERENCES public.products(product_id),
    CONSTRAINT fk_order_item_product_manufacturer
        FOREIGN KEY (product_id, manufacturer_id)
        REFERENCES public.products(product_id, manufacturer_id),
    CONSTRAINT fk_order_items_fulfillment
        FOREIGN KEY (fulfillment_id) REFERENCES public.fulfillments(fulfillment_id),
    CONSTRAINT fk_order_item_fulfillment_assignment
        FOREIGN KEY (order_id, manufacturer_id, fulfillment_id)
        REFERENCES public.fulfillments(order_id, manufacturer_id, fulfillment_id)
);

CREATE TABLE public.order_delivery_addresses (
    order_id bigint NOT NULL,
    source_address_id bigint,
    recipient_name varchar(100) NOT NULL,
    phone varchar(20) NOT NULL,
    address_line text NOT NULL,
    city varchar(100) NOT NULL,
    state varchar(100) NOT NULL,
    postal_code varchar(15) NOT NULL,
    country varchar(100) NOT NULL,
    created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT order_delivery_addresses_pkey PRIMARY KEY (order_id),
    CONSTRAINT order_delivery_addresses_order_id_fkey
        FOREIGN KEY (order_id) REFERENCES public.orders(order_id) ON DELETE CASCADE,
    CONSTRAINT order_delivery_addresses_source_address_id_fkey
        FOREIGN KEY (source_address_id) REFERENCES public.addresses(address_id) ON DELETE SET NULL
);

CREATE TABLE public.payments (
    payment_id bigint GENERATED ALWAYS AS IDENTITY,
    order_id bigint NOT NULL,
    amount numeric(12,2) NOT NULL,
    payment_method varchar(30),
    payment_status varchar(20) DEFAULT 'pending',
    transaction_reference varchar(150),
    created_at timestamptz DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT payments_amount_check CHECK (amount > 0),
    CONSTRAINT payments_payment_status_check
        CHECK (payment_status IN ('pending', 'successful', 'failed', 'refunded')),
    CONSTRAINT payments_pkey PRIMARY KEY (payment_id),
    CONSTRAINT payments_order_id_key UNIQUE (order_id),
    CONSTRAINT payments_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(order_id)
);

-- Performance indexes from the inspected schema.
CREATE INDEX idx_cart_items_cart ON public.cart_items USING btree (cart_id);
CREATE INDEX idx_fulfillments_order ON public.fulfillments USING btree (order_id);
CREATE INDEX idx_order_items_order ON public.order_items USING btree (order_id);
CREATE INDEX idx_orders_buyer ON public.orders USING btree (buyer_id);
CREATE INDEX idx_products_category ON public.products USING btree (category_id);
CREATE INDEX idx_products_manufacturer ON public.products USING btree (manufacturer_id);
CREATE UNIQUE INDEX one_active_cart_per_buyer ON public.carts USING btree (user_id)
    WHERE status = 'active';
CREATE UNIQUE INDEX one_default_address_per_user ON public.addresses USING btree (user_id)
    WHERE is_default = true;

-- Fictional demonstration records only. Password hashes are intentionally unusable placeholders.
INSERT INTO public.users (user_id, full_name, email, password_hash, role)
OVERRIDING SYSTEM VALUE VALUES
    (1, 'Aarav Demo', 'aarav.buyer@example.test', 'NOT_A_REAL_PASSWORD_HASH', 'buyer'),
    (2, 'Diya Sample', 'diya.buyer@example.test', 'NOT_A_REAL_PASSWORD_HASH', 'buyer'),
    (3, 'Kiran Artisan', 'kiran.manufacturer@example.test', 'NOT_A_REAL_PASSWORD_HASH', 'manufacturer'),
    (4, 'Marketplace Admin', 'admin@example.test', 'NOT_A_REAL_PASSWORD_HASH', 'admin');

INSERT INTO public.categories (category_id, category_name, description)
OVERRIDING SYSTEM VALUE VALUES
    (1, 'Handicrafts', 'Fictional sample category for handmade products.'),
    (2, 'Home Decor', 'Fictional sample category for home decoration.'),
    (3, 'Textiles', 'Fictional sample category for textile products.'),
    (4, 'Accessories', 'Fictional sample category for accessories.'),
    (5, 'Art', 'Fictional sample category for artwork.');

INSERT INTO public.manufacturers
    (manufacturer_id, user_id, business_name, business_description, phone, business_address, verification_status)
OVERRIDING SYSTEM VALUE VALUES
    (1, 3, 'Kiran Demo Crafts', 'Fictional artisan business used for database demonstration.', '9000000001',
     'Demo Industrial Area, Pune, Maharashtra, India', 'approved');

INSERT INTO public.products
    (product_id, manufacturer_id, category_id, product_name, description, price, is_active)
OVERRIDING SYSTEM VALUE VALUES
    (1, 1, 1, 'Handcrafted Bamboo Basket', 'Fictional sample product.', 499.00, true),
    (2, 1, 2, 'Decorative Clay Vase', 'Fictional sample product.', 799.00, true),
    (3, 1, 3, 'Handwoven Cotton Runner', 'Fictional sample product.', 649.00, true);

INSERT INTO public.addresses
    (address_id, user_id, recipient_name, phone, address_line, city, state, postal_code, country, address_type, is_default)
OVERRIDING SYSTEM VALUE VALUES
    (1, 1, 'Aarav Demo', '9000000002', '101 Example Street', 'Pune', 'Maharashtra', '411001',
     'India', 'home', true);

INSERT INTO public.carts (cart_id, user_id, status)
OVERRIDING SYSTEM VALUE VALUES (1, 1, 'active');

INSERT INTO public.cart_items (cart_item_id, cart_id, product_id, quantity)
OVERRIDING SYSTEM VALUE VALUES
    (1, 1, 1, 2),
    (2, 1, 2, 1),
    (3, 1, 3, 1);

INSERT INTO public.inventory (inventory_id, product_id, quantity_available)
OVERRIDING SYSTEM VALUE VALUES
    (1, 1, 25),
    (2, 2, 18),
    (3, 3, 32);

INSERT INTO public.orders (order_id, buyer_id, total_amount, status)
OVERRIDING SYSTEM VALUE VALUES (1, 1, 2446.00, 'confirmed');

INSERT INTO public.fulfillments
    (fulfillment_id, order_id, manufacturer_id, status, tracking_number)
OVERRIDING SYSTEM VALUE VALUES
    (1, 1, 1, 'processing', 'DEMO-TRACK-0001');

INSERT INTO public.order_items
    (order_item_id, order_id, product_id, product_name, price_at_purchase, quantity, fulfillment_id, manufacturer_id)
OVERRIDING SYSTEM VALUE VALUES
    (1, 1, 1, 'Handcrafted Bamboo Basket', 499.00, 2, 1, 1),
    (2, 1, 2, 'Decorative Clay Vase', 799.00, 1, 1, 1),
    (3, 1, 3, 'Handwoven Cotton Runner', 649.00, 1, 1, 1);

INSERT INTO public.order_delivery_addresses
    (order_id, source_address_id, recipient_name, phone, address_line, city, state, postal_code, country)
VALUES
    (1, 1, 'Aarav Demo', '9000000002', '101 Example Street', 'Pune', 'Maharashtra', '411001', 'India');

INSERT INTO public.payments
    (payment_id, order_id, amount, payment_method, payment_status, transaction_reference)
OVERRIDING SYSTEM VALUE VALUES
    (1, 1, 2446.00, 'demo_upi', 'successful', 'DEMO-TXN-0001');

-- Keep identity sequences ready for future inserts after the explicit sample IDs.
SELECT setval(pg_get_serial_sequence('public.users', 'user_id'), COALESCE((SELECT MAX(user_id) FROM public.users), 1), true);
SELECT setval(pg_get_serial_sequence('public.categories', 'category_id'), COALESCE((SELECT MAX(category_id) FROM public.categories), 1), true);
SELECT setval(pg_get_serial_sequence('public.manufacturers', 'manufacturer_id'), COALESCE((SELECT MAX(manufacturer_id) FROM public.manufacturers), 1), true);
SELECT setval(pg_get_serial_sequence('public.products', 'product_id'), COALESCE((SELECT MAX(product_id) FROM public.products), 1), true);
SELECT setval(pg_get_serial_sequence('public.addresses', 'address_id'), COALESCE((SELECT MAX(address_id) FROM public.addresses), 1), true);
SELECT setval(pg_get_serial_sequence('public.carts', 'cart_id'), COALESCE((SELECT MAX(cart_id) FROM public.carts), 1), true);
SELECT setval(pg_get_serial_sequence('public.cart_items', 'cart_item_id'), COALESCE((SELECT MAX(cart_item_id) FROM public.cart_items), 1), true);
SELECT setval(pg_get_serial_sequence('public.inventory', 'inventory_id'), COALESCE((SELECT MAX(inventory_id) FROM public.inventory), 1), true);
SELECT setval(pg_get_serial_sequence('public.orders', 'order_id'), COALESCE((SELECT MAX(order_id) FROM public.orders), 1), true);
SELECT setval(pg_get_serial_sequence('public.fulfillments', 'fulfillment_id'), COALESCE((SELECT MAX(fulfillment_id) FROM public.fulfillments), 1), true);
SELECT setval(pg_get_serial_sequence('public.order_items', 'order_item_id'), COALESCE((SELECT MAX(order_item_id) FROM public.order_items), 1), true);
SELECT setval(pg_get_serial_sequence('public.payments', 'payment_id'), COALESCE((SELECT MAX(payment_id) FROM public.payments), 1), true);

COMMIT;
