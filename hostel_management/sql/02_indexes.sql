-- Hostel Management System Indexing Strategy
-- Comprehensive indexing for query optimization

-- Note: Basic indexes are already created in schema.sql
-- This file contains additional specialized indexes for optimization

-- Composite indexes for common query patterns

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

-- Partial indexes for specific use cases

-- Index for rooms with available beds (optimizes availability queries)
CREATE INDEX IF NOT EXISTS idx_rooms_has_beds ON rooms(hostel_id, room_number) 
WHERE available_beds > 0;

-- Index for full rooms (optimizes capacity queries)
CREATE INDEX IF NOT EXISTS idx_rooms_full ON rooms(hostel_id, room_number) 
WHERE available_beds = 0;

-- Index for cancelled bookings (for analytics)
CREATE INDEX IF NOT EXISTS idx_bookings_cancelled ON bookings(date_booked, student_id) 
WHERE status = 'cancelled';

-- Functional indexes for text search optimization

-- Index for case-insensitive student name search
CREATE INDEX IF NOT EXISTS idx_students_name_lower ON students(LOWER(name));

-- Index for student number pattern matching
CREATE INDEX IF NOT EXISTS idx_students_no_pattern ON students(student_no text_pattern_ops);

-- Index for hostel name search
CREATE INDEX IF NOT EXISTS idx_hostels_name_lower ON hostels(LOWER(name));

-- Index for location-based hostel search
CREATE INDEX IF NOT EXISTS idx_hostels_location_lower ON hostels(LOWER(location));

-- Specialized indexes for graph operations

-- Index for bidirectional hostel links (optimizes pathfinding)
CREATE INDEX IF NOT EXISTS idx_hostel_links_bidirectional ON hostel_links(hostel_a, hostel_b, distance);

-- Index for distance-based queries
CREATE INDEX IF NOT EXISTS idx_hostel_links_distance ON hostel_links(distance);

-- Index for finding all connections from a hostel
CREATE INDEX IF NOT EXISTS idx_hostel_links_from ON hostel_links(hostel_a, distance);

-- Index for finding all connections to a hostel
CREATE INDEX IF NOT EXISTS idx_hostel_links_to ON hostel_links(hostel_b, distance);

-- Indexes for reporting and analytics

-- Index for booking trends by month
CREATE INDEX IF NOT EXISTS idx_bookings_monthly ON bookings(DATE_TRUNC('month', date_booked), status);

-- Index for room utilization analysis
CREATE INDEX IF NOT EXISTS idx_rooms_utilization ON rooms(hostel_id, capacity, available_beds);

-- Index for student booking frequency
CREATE INDEX IF NOT EXISTS idx_student_booking_frequency ON bookings(student_id, date_booked);

-- Indexes for manager operations

-- Index for manager authentication
CREATE INDEX IF NOT EXISTS idx_managers_username ON managers(username);

-- Index for manager activity tracking
CREATE INDEX IF NOT EXISTS idx_managers_created ON managers(created_at);

-- Indexes for data integrity and constraints

-- Index for unique constraint optimization on student_no
CREATE UNIQUE INDEX IF NOT EXISTS idx_students_no_unique ON students(student_no);

-- Index for unique constraint optimization on manager username
CREATE UNIQUE INDEX IF NOT EXISTS idx_managers_username_unique ON managers(username);

-- Index for room uniqueness within hostel
CREATE UNIQUE INDEX IF NOT EXISTS idx_rooms_hostel_number_unique ON rooms(hostel_id, room_number);

-- Index for bidirectional hostel link uniqueness
CREATE UNIQUE INDEX IF NOT EXISTS idx_hostel_links_unique ON hostel_links(hostel_a, hostel_b);

-- Performance monitoring indexes

-- Index for slow query identification
CREATE INDEX IF NOT EXISTS idx_bookings_complex ON bookings(student_id, room_id, status, date_booked);

-- Index for room capacity analysis
CREATE INDEX IF NOT EXISTS idx_rooms_capacity_analysis ON rooms(hostel_id, capacity, available_beds, room_number);

-- Comments explaining optimization purpose
COMMENT ON INDEX idx_rooms_availability IS 'Optimizes queries for finding available rooms in specific hostels';
COMMENT ON INDEX idx_bookings_student_date IS 'Optimizes student booking history queries with chronological ordering';
COMMENT ON INDEX idx_rooms_has_beds IS 'Partial index for rooms with available beds - optimizes availability searches';
COMMENT ON INDEX idx_students_name_lower IS 'Case-insensitive student name search optimization';
COMMENT ON INDEX idx_hostel_links_bidirectional IS 'Optimizes bidirectional pathfinding between hostels';
COMMENT ON INDEX idx_bookings_monthly IS 'Optimizes monthly booking trend analysis and reporting';

-- Analyze tables to update statistics for query planner
ANALYZE students;
ANALYZE hostels;
ANALYZE rooms;
ANALYZE bookings;
ANALYZE hostel_links;
ANALYZE managers;

-- Display index information
SELECT 
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes 
WHERE schemaname = 'public' 
AND tablename IN ('students', 'hostels', 'rooms', 'bookings', 'hostel_links', 'managers')
ORDER BY tablename, indexname;
