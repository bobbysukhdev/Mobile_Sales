CREATE TABLE Mobile_Shop_India (
    shop_id SERIAL PRIMARY KEY,
    shop_name VARCHAR(150) NOT NULL,
    city VARCHAR(100),
    address TEXT,
    phone VARCHAR(20),
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    manager_name VARCHAR(100),
    opening_hours VARCHAR(50)
);


CREATE OR REPLACE FUNCTION add_mobile_shop_india(
    p_shop_name VARCHAR,
    p_city VARCHAR,
    p_address TEXT,
    p_phone VARCHAR,
    p_manager_name VARCHAR,
    p_opening_hours VARCHAR
)
RETURNS TEXT AS $$
BEGIN
    -- 1. Check if shop_name is provided (NOT NULL constraint check)
    IF p_shop_name IS NULL OR p_shop_name = '' THEN
        RETURN 'Error: Shop name cannot be empty.';
    END IF;

    -- 2. Check if phone number is of reasonable length (e.g., 10 digits plus country code prefix)
    IF LENGTH(p_phone) < 10 OR LENGTH(p_phone) > 15 THEN
        RETURN 'Error: Phone number is invalid. Must be between 10 and 15 characters.';
    END IF;

    -- 3. Check if the manager_name is provided (Mandatory field check)
    IF p_manager_name IS NULL OR p_manager_name = '' THEN
        RETURN 'Error: Manager name must be provided.';
    END IF;

    -- 4. Check if the shop already exists in the same city (Prevent duplicates)
    IF EXISTS (
        SELECT 1 FROM Mobile_Shop_India
        WHERE shop_name = p_shop_name AND city = p_city
    ) THEN
        RETURN 'Error: A shop with the same name already exists in this city.';
    END IF;

    -- 5. Check if the city name is a recognized Indian city (Simple example check)
    -- This uses a simplified list; in a real app, you'd use a reference table.
    IF p_city NOT IN ('Mumbai', 'Delhi', 'Bengaluru', 'Kolkata', 'Chennai', 'Hyderabad') THEN
        RETURN 'Warning: City not recognized. Data added but verify city name.';
    END IF;
    
    -- 6. Check for a minimum length for the address to ensure it is descriptive
    IF LENGTH(p_address) < 15 THEN
        RETURN 'Error: Address too short. Please provide a detailed address.';
    END IF;

    -- If all checks pass, insert the data.
    INSERT INTO Mobile_Shop_India (
        shop_name, city, address, phone, manager_name, opening_hours
    )
    VALUES (
        p_shop_name, p_city, p_address, p_phone, p_manager_name, p_opening_hours
    );

    RETURN 'Success: New mobile shop added successfully.';

END;
$$ LANGUAGE plpgsql;

select * from Mobile_Shop_India


select add_mobile_shop_india
('Cellular Hub', 'Bengaluru', '4th Block, Jayanagar, Opp. to BDA Complex', '+918041556677', 'Priya Menon', '9:30 AM - 7:00 PM'),
('FastPhone Repairs & Sales', 'Kolkata', '12A, Park Street, near Flury''s', '+919007008009', 'Alok Banerjee', '10:30 AM - 8:00 PM'),
('Digital World', 'Chennai', 'G-10, Express Avenue Mall, Royapettah', '+919444455555', 'Suresh Kumar', '10:00 AM - 9:30 PM'),
('The Phone Palace', 'Pune', 'Ground Floor, Amanora Mall, Hadapsar, Near Food Court', '+917766554433', 'Dinesh Patil', '11:00 AM - 9:00 PM'),
('Pocket Gadgets', 'Hyderabad', 'Shop G-1, Inorbit Mall, Mindspace, Hitech City', '+918877665544', 'Sandeep Reddy', '10:30 AM - 9:30 PM'),
('Nagpur Tech Zone', 'Nagpur', 'Nandanvan Road, Beside HDFC Bank, Near RTC Bus Stand', '+918772233445', 'Ramesh Bnarjee', '9:30 AM - 6:30 PM');



CREATE TABLE Mobile_Products (
    product_id SERIAL PRIMARY KEY,
    shop_id INT NOT NULL,
    model VARCHAR(150) NOT NULL,
    brand VARCHAR(100),
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    stock INT NOT NULL DEFAULT 0,
    added_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);



CREATE OR REPLACE FUNCTION add_mobile_product(
    p_shop_id INT,
    p_model VARCHAR,
    p_brand VARCHAR,
    p_price DECIMAL,
    p_stock INT
)
RETURNS TEXT AS $$
BEGIN
    -- 1. Check if the shop_id is valid (must exist in Mobile_Shop_India)
    IF NOT EXISTS (SELECT 1 FROM Mobile_Shop_India WHERE shop_id = p_shop_id) THEN
        RETURN 'Error: shop_id ' || p_shop_id || ' does not exist in the Mobile_Shop_India table.';
    END IF;

    -- 2. Check if model name is provided (NOT NULL constraint check)
    IF p_model IS NULL OR p_model = '' THEN
        RETURN 'Error: Model name cannot be empty.';
    END IF;

    -- 3. Check if price is positive (Price must be valid)
    IF p_price <= 0.00 THEN
        RETURN 'Error: Product price must be greater than zero.';
    END IF;

    -- 4. Check if stock is non-negative (Stock count validity)
    IF p_stock < 0 THEN
        RETURN 'Error: Stock cannot be negative.';
    END IF;

    -- 5. Check for duplicate product (Same model and brand in the same shop)
    IF EXISTS (
        SELECT 1 FROM Mobile_Products
        WHERE shop_id = p_shop_id 
          AND model = p_model 
          AND brand = p_brand
    ) THEN
        RETURN 'Error: This exact product (Model/Brand) already exists in shop ' || p_shop_id || '. Use an UPDATE query to modify stock/price.';
    END IF;

    -- 6. Check for brand name length (Ensure brand is specific, not generic)
    IF p_brand IS NULL OR LENGTH(p_brand) < 2 THEN
        RETURN 'Error: Brand name must be provided and must be at least 2 characters long.';
    END IF;

    -- If all checks pass, insert the data.
    INSERT INTO Mobile_Products (
        shop_id, model, brand, price, stock
    )
    VALUES (
        p_shop_id, p_model, p_brand, p_price, p_stock
    );

    RETURN 'Success: New mobile product added successfully for shop ' || p_shop_id || '.';

END;
$$ LANGUAGE plpgsql;


select * from mobile_products


select add_mobile_product
(1, 'Galaxy Z Fold 5', 'Samsung', 154999.00, 3),
(2, 'OnePlus 12', 'OnePlus', 64999.00, 12),
(3, 'iPhone 15 Pro Max', 'Apple', 159900.00, 7),
(4, 'Redmi Note 13 Pro', 'Xiaomi', 25999.00, 25),
(5, 'Vivo V29e', 'Vivo', 28999.00, 15),
(6, 'Oppo Reno10', 'Oppo', 32999.00, 8),
(7, 'Moto Edge 40 Neo', 'Motorola', 29999.00, 10);






