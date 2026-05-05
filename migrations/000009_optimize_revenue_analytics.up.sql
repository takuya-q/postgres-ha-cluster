CREATE MATERIALIZED VIEW mv_branch_revenue AS
SELECT b.name as branch_name, sc.name as category_name, SUM(ii.fixed_price * ii.quantity) as total_revenue
FROM invoice_item ii
JOIN invoice i ON ii.invoice_id = i.id
JOIN appointment a ON i.appointment_id = a.id
JOIN branch b ON a.branch_id = b.id
JOIN service s ON ii.service_id = s.id
JOIN service_category sc ON s.category_id = sc.id
WHERE i.is_paid = true
GROUP BY b.name, sc.name;