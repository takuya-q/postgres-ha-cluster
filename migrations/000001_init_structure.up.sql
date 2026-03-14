CREATE TABLE branch (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    phone VARCHAR(20)
);

CREATE TABLE position (
    id SERIAL PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    base_salary NUMERIC(10, 2) NOT NULL
);

CREATE TABLE employee (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20),
    position_id INTEGER REFERENCES position(id) ON DELETE RESTRICT
);

CREATE TABLE employee_branch (
    employee_id INTEGER REFERENCES employee(id) ON DELETE CASCADE,
    branch_id INTEGER REFERENCES branch(id) ON DELETE CASCADE,
    PRIMARY KEY (employee_id, branch_id)
);