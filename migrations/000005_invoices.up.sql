CREATE TABLE invoice (
    id SERIAL PRIMARY KEY,
    appointment_id INTEGER REFERENCES appointment(id) ON DELETE RESTRICT UNIQUE,
    issue_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount NUMERIC(10, 2) NOT NULL,
    is_paid BOOLEAN DEFAULT FALSE
);

CREATE TABLE invoice_item (
    id SERIAL PRIMARY KEY,
    invoice_id INTEGER REFERENCES invoice(id) ON DELETE CASCADE,
    service_id INTEGER REFERENCES service(id) ON DELETE RESTRICT,
    fixed_price NUMERIC(10, 2) NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1
);