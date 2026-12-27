CREATE TABLE users (
    id          BIGINT PRIMARY KEY,
    first_name  VARCHAR(100) NOT NULL,
    last_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(255),
    state       VARCHAR(100),   -- used later for regional access control
    city        VARCHAR(100),
    country     VARCHAR(100),
    created_at  TIMESTAMPTZ
);

CREATE TABLE products (
    id            BIGINT PRIMARY KEY,
    name          VARCHAR(300) NOT NULL,
    category      VARCHAR(100) NOT NULL,
    brand         VARCHAR(100),
    department    VARCHAR(20),
    retail_price  NUMERIC(10,2),
    cost          NUMERIC(10,2) NOT NULL
);

CREATE TABLE orders (
    id          BIGINT PRIMARY KEY,
    user_id     BIGINT NOT NULL REFERENCES users(id),
    status      VARCHAR(20) NOT NULL
                CHECK (status IN ('Processing', 'Shipped', 'Complete', 'Cancelled', 'Returned')),
    created_at  TIMESTAMPTZ
);

CREATE TABLE order_items (
    id          BIGINT PRIMARY KEY,
    order_id    BIGINT NOT NULL REFERENCES orders(id),
    product_id  BIGINT NOT NULL REFERENCES products(id),
    status      VARCHAR(20) NOT NULL
                CHECK (status IN ('Processing', 'Shipped', 'Complete', 'Cancelled', 'Returned')),
    sale_price  NUMERIC(10,2) NOT NULL,
    returned_at TIMESTAMPTZ            -- NULL means not returned
);

-- Indexes on foreign keys and filter columns speed up joins and region checks
CREATE INDEX idx_orders_user_id       ON orders(user_id);
CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_product  ON order_items(product_id);
CREATE INDEX idx_users_state          ON users(state);