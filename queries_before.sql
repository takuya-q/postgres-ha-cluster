-- name: get_doctor_daily_schedule
SELECT a.id, a.scheduled_time, p.first_name, p.last_name, s.name as status
FROM appointment a
JOIN patient p ON a.patient_id = p.id
JOIN appointment_status s ON a.status_id = s.id
WHERE a.employee_id = 1 AND a.scheduled_time::date = '2026-05-15'
ORDER BY a.scheduled_time ASC;

-- name: get_patient_upcoming_appointments
SELECT a.scheduled_time, e.first_name as doc_first_name, e.last_name as doc_last_name, b.name as branch_name
FROM appointment a
JOIN employee e ON a.employee_id = e.id
JOIN branch b ON a.branch_id = b.id
WHERE a.patient_id = 15 AND a.scheduled_time > NOW()
ORDER BY a.scheduled_time ASC;

-- name: branch_revenue_by_category
SELECT b.name as branch_name, sc.name as category_name, SUM(ii.fixed_price * ii.quantity) as total_revenue
FROM invoice_item ii
JOIN invoice i ON ii.invoice_id = i.id
JOIN appointment a ON i.appointment_id = a.id
JOIN branch b ON a.branch_id = b.id
JOIN service s ON ii.service_id = s.id
JOIN service_category sc ON s.category_id = sc.id
WHERE i.is_paid = true
GROUP BY b.name, sc.name
ORDER BY total_revenue DESC;

-- name: top_doctors_revenue_rank
SELECT b.name as branch_name, e.last_name, SUM(ii.fixed_price * ii.quantity) as doc_revenue, RANK() OVER (PARTITION BY b.id ORDER BY SUM(ii.fixed_price * ii.quantity) DESC) as revenue_rank
FROM invoice_item ii
JOIN invoice i ON ii.invoice_id = i.id
JOIN appointment a ON i.appointment_id = a.id
JOIN employee e ON a.employee_id = e.id
JOIN branch b ON a.branch_id = b.id
WHERE i.is_paid = true
GROUP BY b.id, b.name, e.id, e.last_name;

-- name: get_overdue_invoices_with_contacts
SELECT i.id as invoice_id, i.issue_date, i.total_amount, p.first_name, p.last_name, p.phone
FROM invoice i
JOIN appointment a ON i.appointment_id = a.id
JOIN patient p ON a.patient_id = p.id
WHERE i.is_paid = false AND i.issue_date < NOW() - INTERVAL '30 days'
ORDER BY i.issue_date ASC;

-- name: search_medical_records_by_diagnosis
SELECT mr.id, p.last_name, p.first_name, mr.diagnosis, a.scheduled_time
FROM medical_record mr
JOIN appointment a ON mr.appointment_id = a.id
JOIN patient p ON a.patient_id = p.id
WHERE mr.diagnosis ILIKE '%кариес%'
ORDER BY a.scheduled_time DESC
LIMIT 100;