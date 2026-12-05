DROP DATABASE IF EXISTS clothing_store1;
CREATE DATABASE clothing_store1
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE clothing_store1;

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    last_name   VARCHAR(50)  NOT NULL,
    first_name  VARCHAR(50)  NOT NULL,
    phone       VARCHAR(15)  NOT NULL UNIQUE,
    email       VARCHAR(100),
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    NAME        VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id  INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT           NOT NULL,
    NAME        VARCHAR(100)  NOT NULL,
    brand       VARCHAR(50),
    price       DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id)
        REFERENCES categories (category_id),
    CONSTRAINT chk_products_price CHECK (price > 0)
);

CREATE TABLE product_variants (
    variant_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT         NOT NULL,
    size       VARCHAR(5)  NOT NULL,
    color      VARCHAR(30) NOT NULL,
    stock_qty  INT         NOT NULL DEFAULT 0,
    CONSTRAINT fk_variants_product FOREIGN KEY (product_id)
        REFERENCES products (product_id),
    CONSTRAINT chk_variants_size CHECK (size IN ('XS','S','M','L','XL','XXL')),
    CONSTRAINT chk_variants_stock CHECK (stock_qty >= 0),
    CONSTRAINT uq_variant UNIQUE (product_id, size, color)
);

CREATE TABLE orders (
    order_id    INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT         NOT NULL,
    order_date  DATE        NOT NULL DEFAULT (CURRENT_DATE),
    STATUS      VARCHAR(15) NOT NULL DEFAULT 'new',
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id),
    CONSTRAINT chk_orders_status CHECK (STATUS IN ('new','paid','shipped','cancelled'))
);

CREATE TABLE order_items (
    item_id    INT AUTO_INCREMENT PRIMARY KEY,
    order_id   INT           NOT NULL,
    variant_id INT           NOT NULL,
    quantity   INT           NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_items_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT fk_items_variant FOREIGN KEY (variant_id)
        REFERENCES product_variants (variant_id),
    CONSTRAINT chk_items_qty CHECK (quantity > 0),
    CONSTRAINT chk_items_price CHECK (unit_price >= 0)
);

INSERT INTO categories (NAME) VALUES ('Цамц'), ('Өмд'), ('Гадуур хувцас');

INSERT INTO products (category_id, NAME, brand, price) VALUES
 (1, 'Эрэгтэй хөвөн цамц', 'Nomad', 45000),
 (2, 'Эмэгтэй жинсэн өмд', 'Urban', 89000),
 (3, 'Өвлийн пуховик',      'Altai', 260000);

INSERT INTO product_variants (product_id, size, color, stock_qty) VALUES
 (1, 'M', 'Цагаан', 20),
 (1, 'L', 'Цагаан', 15),
 (2, 'S', 'Хөх',    10),
 (3, 'L', 'Хар',     5);

INSERT INTO customers (last_name, first_name, phone, email) VALUES
 ('Бат',    'Болд',     '99112233', 'bold@mail.mn'),
 ('Дорж',   'Сараа',    '88114455', 'saraa@mail.mn'),
 ('Эрдэнэ', 'Тэмүүлэн', '95116677', NULL);

INSERT INTO orders (customer_id, STATUS) VALUES (1, 'paid'), (2, 'new');

INSERT INTO order_items (order_id, variant_id, quantity, unit_price) VALUES
 (1, 1, 2, 45000),
 (1, 3, 1, 89000),
 (2, 4, 1, 260000);
 
SELECT * FROM categories;
SELECT * FROM products;
SELECT * FROM product_variants;
SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM order_items;

SELECT o.order_id, c.last_name, SUM(i.quantity * i.unit_price) AS total_amount
FROM orders o
JOIN customers c   ON c.customer_id = o.customer_id
JOIN order_items i ON i.order_id = o.order_id
GROUP BY o.order_id, c.last_name
ORDER BY o.order_id;
-- 1 | Бат  | 179000.00
-- 2 | Дорж | 260000.00

INSERT INTO products (category_id, NAME, price) VALUES (99, 'Тест', 10000);