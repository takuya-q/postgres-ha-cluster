CREATE INDEX idx_appointment_patient_time ON appointment (patient_id, scheduled_time);
CREATE INDEX idx_appointment_employee_date ON appointment (employee_id, (scheduled_time::date));