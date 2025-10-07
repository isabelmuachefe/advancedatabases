-- ======================================================
-- Hostel Management System Query Optimization Examples
-- ======================================================

-- ======================================================
-- QUERY OPTIMIZATION EXAMPLES
-- ======================================================

-- Example 1: Room Availability Query Optimization
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT 
    h.name AS hostel_name,
    r.room_number,
    r.capacity,
    r.available_beds
FROM hostels h
JOIN rooms r ON h.hostel_id = r.hostel_id
WHERE r.available_beds > 0
ORDER BY h.name, r.room_number;

-- Example 2: Student Booking History Optimization
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT 
    s.name AS student_name,
    s.student_no,
    b.date_booked,
    h.name AS hostel_name,
    r.room_number,
    b.status
FROM students s
JOIN bookings b ON s.student_id = b.student_id
JOIN rooms r ON b.room_id = r.room_id
JOIN hostels h ON r.hostel_id = h.hostel_id
WHERE s.student_no = 'STU001'
ORDER BY b.date_booked DESC;

-- Example 3: Hostel Capacity Analysis Optimization
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT 
    h.name AS hostel_name,
    h.location,
    COUNT(r.room_id) AS total_rooms,
    SUM(r.capacity) AS total_capacity,
    SUM(r.available_beds) AS total_available_beds,
    SUM(r.capacity - r.available_beds) AS total_occupied_beds,
    ROUND((SUM(r.capacity - r.available_beds)::DECIMAL / NULLIF(SUM(r.capacity),0)) * 100, 2) AS occupancy_percentage
FROM hostels h
JOIN rooms r ON h.hostel_id = r.hostel_id
GROUP BY h.hostel_id, h.name, h.location
ORDER BY occupancy_percentage DESC;

-- Example 4: Booking Statistics with Date Range
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT 
    DATE_TRUNC('month', b.date_booked) AS booking_month,
    COUNT(*) AS total_bookings,
    COUNT(CASE WHEN b.status = 'active' THEN 1 END) AS active_bookings,
    COUNT(CASE WHEN b.status = 'cancelled' THEN 1 END) AS cancelled_bookings,
    ROUND(AVG(r.capacity)::numeric, 2) AS avg_room_capacity
FROM bookings b
JOIN rooms r ON b.room_id = r.room_id
WHERE b.date_booked >= '2024-01-01'
GROUP BY DATE_TRUNC('month', b.date_booked)
ORDER BY booking_month;

-- ======================================================
-- INDEX USAGE ANALYSIS
-- ======================================================

-- Example 5: Analyze Index Usage
SELECT 
    schemaname,
    relname AS tablename,
    indexrelname AS indexname,
    idx_scan,
    idx_tup_read,
    idx_tup_fetch
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
ORDER BY idx_scan DESC;

-- Example 6: Identify Unused Indexes
SELECT 
    schemaname,
    relname AS tablename,
    indexrelname AS indexname,
    idx_scan,
    pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
  AND idx_scan = 0
ORDER BY pg_relation_size(indexrelid) DESC;

-- ======================================================
-- QUERY PLAN ANALYSIS
-- ======================================================

-- Example 7: Compare Query Plans
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT 
    h.name,
    (SELECT COUNT(*) FROM rooms r WHERE r.hostel_id = h.hostel_id) AS room_count,
    (SELECT SUM(r.available_beds) FROM rooms r WHERE r.hostel_id = h.hostel_id) AS total_available_beds
FROM hostels h;

EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT 
    h.name,
    COUNT(r.room_id) AS room_count,
    SUM(r.available_beds) AS total_available_beds
FROM hostels h
LEFT JOIN rooms r ON h.hostel_id = r.hostel_id
GROUP BY h.hostel_id, h.name;

-- Example 8: Optimize Complex Joins
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT 
    s.name AS student_name,
    h.name AS hostel_name,
    r.room_number,
    b.date_booked,
    b.status
FROM students s
INNER JOIN bookings b ON s.student_id = b.student_id
INNER JOIN rooms r ON b.room_id = r.room_id
INNER JOIN hostels h ON r.hostel_id = h.hostel_id
WHERE b.status = 'active';

-- ======================================================
-- PERFORMANCE MONITORING (optional, skips if pg_stat_statements not installed)
-- ======================================================

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_stat_statements') THEN
        EXECUTE '
            SELECT query, calls, total_time,
                   ROUND(total_time / NULLIF(calls,0), 3) AS mean_time_ms, rows
            FROM pg_stat_statements
            WHERE query ILIKE ''%bookings%'' OR query ILIKE ''%rooms%'' OR query ILIKE ''%hostels%''
            ORDER BY total_time DESC
            LIMIT 10;
        ';
    END IF;
END $$;

-- Example 10: Table Statistics
SELECT 
    schemaname,
    relname AS tablename,
    n_tup_ins AS inserts,
    n_tup_upd AS updates,
    n_tup_del AS deletes,
    n_live_tup AS live_rows,
    n_dead_tup AS dead_rows,
    last_vacuum,
    last_autovacuum,
    last_analyze,
    last_autoanalyze
FROM pg_stat_user_tables
WHERE schemaname = 'public'
ORDER BY n_live_tup DESC;

-- ======================================================
-- OPTIMIZATION TECHNIQUES
-- ======================================================

-- Example 11: Use LIMIT for Large Result Sets
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT 
    s.name,
    s.student_no,
    b.date_booked
FROM students s
JOIN bookings b ON s.student_id = b.student_id
ORDER BY b.date_booked DESC
LIMIT 100;

-- Example 12: Use EXISTS instead of IN
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT h.name, h.location
FROM hostels h
WHERE EXISTS (
    SELECT 1
    FROM rooms r
    WHERE r.hostel_id = h.hostel_id
      AND r.available_beds > 0
);

-- Example 13: Optimize String Operations
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT 
    student_id,
    name,
    student_no
FROM students
WHERE LOWER(name) LIKE '%john%';

-- ======================================================
-- PARTITIONING CONSIDERATIONS (conceptual example)
-- ======================================================
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT 
    DATE_TRUNC('month', date_booked) AS month,
    COUNT(*) AS booking_count
FROM bookings
WHERE date_booked >= '2024-01-01'
  AND date_booked < '2024-12-31'
GROUP BY DATE_TRUNC('month', date_booked)
ORDER BY month;

-- ======================================================
-- CACHING STRATEGIES
-- ======================================================

CREATE MATERIALIZED VIEW IF NOT EXISTS hostel_statistics AS
SELECT 
    h.hostel_id,
    h.name AS hostel_name,
    h.location,
    COUNT(r.room_id) AS total_rooms,
    SUM(r.capacity) AS total_capacity,
    SUM(r.available_beds) AS total_available_beds,
    SUM(r.capacity - r.available_beds) AS total_occupied_beds,
    ROUND((SUM(r.capacity - r.available_beds)::DECIMAL / NULLIF(SUM(r.capacity),0)) * 100, 2) AS occupancy_percentage
FROM hostels h
LEFT JOIN rooms r ON h.hostel_id = r.hostel_id
GROUP BY h.hostel_id, h.name, h.location;

CREATE INDEX IF NOT EXISTS idx_hostel_stats_occupancy 
ON hostel_statistics(occupancy_percentage);

REFRESH MATERIALIZED VIEW hostel_statistics;

EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT * FROM hostel_statistics
ORDER BY occupancy_percentage DESC;

-- ======================================================
-- QUERY OPTIMIZATION SUMMARY
-- ======================================================

-- Database & Index Statistics
SELECT 
    'Database Statistics' AS metric,
    'Total Tables: ' || COUNT(*) AS value
FROM information_schema.tables 
WHERE table_schema = 'public'

UNION ALL

SELECT 
    'Index Statistics',
    'Total Indexes: ' || COUNT(*)
FROM pg_indexes 
WHERE schemaname = 'public';

-- Optimization Recommendations
SELECT 
    'Optimization Recommendations' AS category,
    'Use proper indexes for frequently queried columns' AS recommendation
UNION ALL
SELECT 
    'Optimization Recommendations',
    'Use JOINs instead of correlated subqueries when appropriate'
UNION ALL
SELECT 
    'Optimization Recommendations',
    'Consider materialized views for complex aggregations'
UNION ALL
SELECT 
    'Optimization Recommendations',
    'Use LIMIT clauses for large result sets when appropriate'
UNION ALL
SELECT 
    'Optimization Recommendations',
    'Regular VACUUM and ANALYZE for optimal performance';

-- Final confirmation
SELECT 'Query optimization examples completed successfully' AS result;
