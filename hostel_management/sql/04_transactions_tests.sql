-- Hostel Management System Indexing Strategy
-- Comprehensive indexing for query optimization

-- Note: Basic indexes are already created in schema.sql
-- This file contains additional specialized indexes for optimization


-- ============================================================
-- Composite indexes for common query patterns
-- ============================================================

-- Index for student lookups by name and contact
CREATE INDEX IF NOT EXISTS idx_students_name_contact ON students(name, contact);

-- Index for room availability queries (most common query)
CREATE INDEX IF NOT EXISTS idx_rooms_availability ON rooms(hostel_id, available_beds)
WHERE available_beds > 0;

-- Index for booking history by student
CREATE INDEX IF NOT EXISTS idx_bookings_student_date ON bookings(student_id, date_booked DESC);

-- Index for active bookings by room
CREATE INDEX IF NOT EXISTS idx_bookings_room_active ON bookings(room_id, status)
WHERE status = 'active';

-- Index for booking statistics by date range
CREATE INDEX IF NOT EXISTS idx_bookings_date_status ON bookings(date_booked, status);


-- ============================================================
-- Partial indexes for specific use cases
-- ============================================================

-- Rooms with available beds
CREATE INDEX IF NOT EXISTS idx_rooms_has_beds ON rooms(hostel_id, room_number)
WHERE available_beds > 0;

-- Full rooms (capacity reached)
CREATE INDEX IF NOT EXISTS idx_rooms_full ON rooms(hostel_id, room_number)
WHERE available_beds = 0;

-- Cancelled bookings (analytics)
CREATE INDEX IF NOT EXISTS idx_bookings_cancelled ON bookings(date_booked, student_id)
WHERE status = 'cancelled';


-- ============================================================
-- Functional indexes for text search optimization
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_students_name_lower ON students(LOWER(name));
CREATE INDEX IF NOT EXISTS idx_students_no_pattern ON students(student_no text_pattern_ops);
CREATE INDEX IF NOT EXISTS idx_hostels_name_lower ON hostels(LOWER(name));
CREATE INDEX IF NOT EXISTS idx_hostels_location_lower ON hostels(LOWER(location));


-- ============================================================
-- Specialized indexes for graph operations
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_hostel_links_bidirectional ON hostel_links(hostel_a, hostel_b, distance);
CREATE INDEX IF NOT EXISTS idx_hostel_links_distance ON hostel_links(distance);
CREATE INDEX IF NOT EXISTS idx_hostel_links_from ON hostel_links(hostel_a, distance);
CREATE INDEX IF NOT EXISTS idx_hostel_links_to ON hostel_links(hostel_b, distance);


-- ============================================================
-- Indexes for reporting and analytics
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_bookings_monthly ON bookings(DATE_TRUNC('month', date_booked), status);
CREATE INDEX IF NOT EXISTS idx_rooms_utilization ON rooms(hostel_id, capacity, available_beds);
CREATE INDEX IF NOT EXISTS idx_student_booking_frequency ON bookings(student_id, date_booked);


-- ============================================================
-- Indexes for manager operations
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_managers_username ON managers(username);
CREATE INDEX IF NOT EXISTS idx_managers_created ON managers(created_at);


-- ============================================================
-- Indexes for data integrity and uniqueness
-- ============================================================

CREATE UNIQUE INDEX IF NOT EXISTS idx_students_no_unique ON students(student_no);
CREATE UNIQUE INDEX IF NOT EXISTS idx_managers_username_unique ON managers(username);
CREATE UNIQUE INDEX IF NOT EXISTS idx_rooms_hostel_number_unique ON rooms(hostel_id, room_number);
CREATE UNIQUE INDEX IF NOT EXISTS idx_hostel_links_unique ON hostel_links(hostel_a, hostel_b);


-- ============================================================
-- Performance monitoring indexes
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_bookings_complex ON bookings(student_id, room_id, status, date_booked);
CREATE INDEX IF NOT EXISTS idx_rooms_capacity_analysis ON rooms(hostel_id, capacity, available_beds, room_number);


-- ============================================================
-- Comments explaining optimization purpose
-- ============================================================

COMMENT ON INDEX idx_rooms_availability IS 'Optimizes queries for finding available rooms in specific hostels';
COMMENT ON INDEX idx_bookings_student_date IS 'Optimizes student booking history queries with chronological ordering';
COMMENT ON INDEX idx_rooms_has_beds IS 'Partial index for rooms with available beds - optimizes availability searches';
COMMENT ON INDEX idx_students_name_lower IS 'Case-insensitive student name search optimization';
COMMENT ON INDEX idx_hostel_links_bidirectional IS 'Optimizes bidirectional pathfinding between hostels';
COMMENT ON INDEX idx_bookings_monthly IS 'Optimizes monthly booking trend analysis and reporting';


-- ============================================================
-- Analyze tables to update statistics for query planner
-- ============================================================

ANALYZE students;
ANALYZE hostels;
ANALYZE rooms;
ANALYZE bookings;
ANALYZE hostel_links;
ANALYZE managers;


-- ============================================================
-- Example 2: Transaction using exception handling (error-safe)
-- ============================================================

DO $$
DECLARE
    savepoint_hostel_id INT;
BEGIN
    -- Create a hostel
    INSERT INTO hostels (name, location)
    VALUES ('Savepoint Hostel', 'Savepoint Location')
    RETURNING hostel_id INTO savepoint_hostel_id;

    -- Create a valid room
    INSERT INTO rooms (hostel_id, room_number, capacity, available_beds)
    VALUES (savepoint_hostel_id, '101', 2, 2);

    -- Try an invalid insert (will trigger exception)
    BEGIN
        INSERT INTO rooms (hostel_id, room_number, capacity, available_beds)
        VALUES (savepoint_hostel_id, '102', -1, 2); -- invalid capacity
    EXCEPTION WHEN OTHERS THEN
        RAISE NOTICE 'Invalid room data skipped.';
    END;

    -- Continue with valid data
    INSERT INTO rooms (hostel_id, room_number, capacity, available_beds)
    VALUES (savepoint_hostel_id, '102', 3, 3);

    RAISE NOTICE 'Savepoint Hostel created successfully with valid data only.';
END $$;


-- ============================================================
-- Display index information (optional verification)
-- ============================================================

SELECT 
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes 
WHERE schemaname = 'public'
  AND tablename IN ('students', 'hostels', 'rooms', 'bookings', 'hostel_links', 'managers')
ORDER BY tablename, indexname;
