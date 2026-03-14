DO $$
DECLARE
    v_seed INTEGER := current_setting('app.seed_count', true)::int;
BEGIN
    IF v_seed IS NULL THEN v_seed := 1; END IF;
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'branch') THEN
        IF (SELECT count(*) FROM branch) = 0 THEN
            INSERT INTO branch (name, address, phone)
            SELECT 'Филиал ' || i, 'Улица ' || i, '555-000' || i
            FROM generate_series(1, 3) AS i;
        END IF;
    END IF;
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'position') THEN
        IF (SELECT count(*) FROM position) = 0 THEN
            INSERT INTO position (title, base_salary) VALUES
            ('Врач-терапевт', 80000), ('Хирург', 120000), ('Медсестра', 50000);
        END IF;
    END IF;
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'employee') THEN
        IF (SELECT count(*) FROM employee) = 0 THEN
            INSERT INTO employee (first_name, last_name, position_id)
            SELECT 'Иван_' || i, 'Врачев_' || i, (i % 3) + 1
            FROM generate_series(1, 10 * v_seed) AS i;
        END IF;
    END IF;
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'patient') THEN
        IF (SELECT count(*) FROM patient) = 0 THEN
            INSERT INTO patient (first_name, last_name, phone)
            SELECT 'Пациент_' || i, 'Больной_' || i, '+7900' || lpad(i::text, 7, '0')
            FROM generate_series(1, 50 * v_seed) AS i;
        END IF;
    END IF;
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'appointment_status') THEN
        IF (SELECT count(*) FROM appointment_status) = 0 THEN
            INSERT INTO appointment_status (name) VALUES ('Запланирован'), ('Завершен'), ('Отменен');
        END IF;
    END IF;
    IF EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'appointment') THEN
        IF (SELECT count(*) FROM appointment) = 0 THEN
            INSERT INTO appointment (patient_id, employee_id, branch_id, status_id, scheduled_time)
            SELECT
                (i % (50 * v_seed)) + 1, (i % (10 * v_seed)) + 1, (i % 3) + 1, (i % 3) + 1,
                CURRENT_TIMESTAMP + (i || ' hours')::interval
            FROM generate_series(1, 100 * v_seed) AS i;
        END IF;
    END IF;
END $$;