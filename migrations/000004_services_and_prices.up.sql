CREATE TABLE service_category (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL
);

CREATE TABLE service (
    id SERIAL PRIMARY KEY,
    category_id INTEGER REFERENCES service_category(id) ON DELETE RESTRICT,
    name VARCHAR(150) NOT NULL,
    description TEXT
);

CREATE TABLE service_price_history 
(
    id SERIAL PRIMARY KEY,
    service_id INTEGER REFERENCES service(id) ON DELETE CASCADE,
    price NUMERIC(10,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE
);