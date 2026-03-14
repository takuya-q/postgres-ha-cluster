CREATE TABLE appointment (
    id SERIAL PRIMARY KEY,
    patient_id INTEGER REFERENCES patient(id) ON DELETE CASCADE,
    employee_id INTEGER REFERENCES employee(id) ON DELETE RESTRICT,
    branch_id INTEGER REFERENCES branch(id) ON DELETE RESTRICT,
    status_id INTEGER REFERENCES appointment_status(id) ON DELETE RESTRICT,
    scheduled_time TIMESTAMP NOT NULL
);

CREATE TABLE medical_record (
    id SERIAL PRIMARY KEY,
    appointment_id INTEGER REFERENCES appointment(id) ON DELETE CASCADE UNIQUE,
    complaints TEXT,
    diagnosis TEXT,
    treatment_notes TEXT
);