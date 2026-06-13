CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY ,
    product_id INT REFERENCES products(product_id),
    quantity INT,
    total_amount NUMERIC(10, 2)
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price > 0)
);

INSERT INTO products (product_name, price) VALUES
    ('Áo sơ mi', 300000),
    ('Quần jeans', 500000),
    ('Giày thể thao', 800000),
    ('Balo học sinh', 250000);

CREATE OR REPLACE FUNCTION calculate_total_amount()
RETURNS TRIGGER
AS $$
DECLARE
    v_price NUMERIC(10, 2);
BEGIN

    SELECT price INTO v_price
    FROM products
    WHERE product_id = NEW.product_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'San pham khong ton tai';
    end if;

    NEW.total_amount := NEW.quantity * v_price;

    RETURN NEW;
end;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_calculate_total_amount
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION calculate_total_amount();

INSERT INTO orders (product_id, quantity)
VALUES (1, 2), (2, 1);

SELECT * FROM orders;
SELECT * FROM products;