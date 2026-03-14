CREATE TABLE supply_order (
    id SERIAL PRIMARY KEY,
    supplier_id INTEGER REFERENCES supplier(id) ON DELETE RESTRICT,
    branch_id INTEGER REFERENCES branch(id) ON DELETE CASCADE,
    order_date DATE NOT NULL,
    status VARCHAR(50) NOT NULL
);

CREATE TABLE supply_order_item (
    id SERIAL PRIMARY KEY,
    supply_order_id INTEGER REFERENCES supply_order(id) ON DELETE CASCADE,
    consumable_id INTEGER REFERENCES consumable(id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL,
    price_per_unit NUMERIC(10, 2) NOT NULL
);

CREATE TABLE inventory (
    branch_id INTEGER REFERENCES branch(id) ON DELETE CASCADE,
    consumable_id INTEGER REFERENCES consumable(id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (branch_id, consumable_id)
);