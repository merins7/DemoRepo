-- BRONZE: raw files → streaming table (Auto Loader underneath)
CREATE OR REFRESH STREAMING TABLE bronze_orders
AS SELECT * FROM STREAM read_files('/Volumes/workspace/de_prep/landing/pipe_orders/', format => 'csv', header => true);


-- SILVER: clean bronze, with an expectation
CREATE OR REFRESH STREAMING TABLE silver_orders (
  CONSTRAINT positive_amount EXPECT (amount > 0) ON VIOLATION DROP ROW
)
AS SELECT CAST(order_id AS INT) AS order_id,
          initcap(trim(customer)) AS customer,
          CAST(amount AS DOUBLE) AS amount
FROM STREAM(bronze_orders);


-- GOLD: business summary
CREATE OR REFRESH MATERIALIZED VIEW gold_customer_sales
AS SELECT customer, SUM(amount) AS total_amount, COUNT(*) AS orders
FROM silver_orders
GROUP BY customer;