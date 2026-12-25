-- ============================================================
-- NovaCart Search Analytics | Step 1: Create database and tables
-- Load the CSV files from the data/ folder into these tables
-- (MySQL Workbench: right-click table > Table Data Import Wizard)
-- ============================================================

CREATE DATABASE IF NOT EXISTS nova_cart_project;
USE nova_cart_project;

CREATE TABLE product_master (
    product_id    VARCHAR(10) PRIMARY KEY,
    product_name  VARCHAR(100),
    category      VARCHAR(50),
    brand         VARCHAR(50),
    product_price DECIMAL(10,2)
);

CREATE TABLE search_events (
    search_id              VARCHAR(10) PRIMARY KEY,
    visit_id               VARCHAR(10),
    customer_id            VARCHAR(20),
    search_date            DATE,
    search_keyword         VARCHAR(100),
    device_type            VARCHAR(50),
    country                VARCHAR(50),
    search_result_count    INT,
    average_search_position DECIMAL(10,2)
);

CREATE TABLE search_product_performance (
    search_id       VARCHAR(10),
    product_id      VARCHAR(10),
    product_name    VARCHAR(100),
    category        VARCHAR(50),
    brand           VARCHAR(50),
    search_position INT,
    impressions     INT,
    clicks          INT,
    add_to_carts    INT,
    orders          INT,
    revenue         DECIMAL(12,2),
    order_code      VARCHAR(15),
    INDEX idx_search (search_id),
    INDEX idx_product (product_id)
);

CREATE TABLE orders (
    order_id       VARCHAR(50) PRIMARY KEY,
    customer_id    VARCHAR(30),
    search_id      VARCHAR(10),
    product_id     VARCHAR(10),
    order_date     DATE,
    order_quantity INT,
    selling_price  DECIMAL(10,2),
    revenue        DECIMAL(12,2),
    order_status   VARCHAR(20)
);

CREATE TABLE dim_calendar (
    calendar_date DATE PRIMARY KEY,
    month_name    VARCHAR(10),
    month_number  INT,
    quarter       VARCHAR(5),
    calendar_year INT,
    week_number   INT,
    month_year    VARCHAR(15)
);

-- Row count check after loading (expected: 181, 230, 160, 25000, 100000)
SELECT COUNT(*) AS calendar_rows FROM dim_calendar;
SELECT COUNT(*) AS order_rows    FROM orders;
SELECT COUNT(*) AS product_rows  FROM product_master;
SELECT COUNT(*) AS search_rows   FROM search_events;
SELECT COUNT(*) AS perf_rows     FROM search_product_performance;
