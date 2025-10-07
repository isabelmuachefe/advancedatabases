-- Hostel Management System Stored Procedures and Triggers
-- Implements business logic and data integrity

-- ==============================================
-- STORED PROCEDURES
-- ==============================================

-- Procedure to register a new student
CREATE OR REPLACE FUNCTION register_student(
    p_name VARCHAR(100),
    p_student_no VARCHAR(20),
    p_gender CHAR(1),
    p_contact VARCHAR(20)
) RETURNS INTEGER AS $$
DECLARE
    new_student_id INTEGER;
BEGIN
    -- Validate input parameters
    IF p_name IS NULL OR p_name = '' THEN
        RAISE EXCEPTION 'Student name cannot be empty';
    END IF;
    
    IF p_student_no IS NULL OR p_student_no = '' THEN
        RAISE EXCEPTION 'Student number cannot be empty';
    END IF;
    
    IF p_gender NOT IN ('M', 'F', 'O') THEN
        RAISE EXCEPTION 'Gender must be M, F, or O';
    END IF;
    
    IF p_contact IS NULL OR p_contact = '' THEN
        RAISE EXCEPTION 'Contact information cannot be empty';
    END IF;
    
    -- Check if student number already exists
    IF EXISTS (SELECT 1 FROM students WHERE student_no = p_student_no) THEN
        RAISE EXCEPTION 'Student number % already exists', p_student_no;
    END IF;
    
    -- Insert new student
    INSERT INTO students (name, student_no, gender, contact)
    VALUES (p_name, p_student_no, p_gender, p_contact)
    RETURNING student_id INTO new_student_id;
    
    RETURN new_student_id;
END;
$$ LANGUAGE plpgsql;

-- Procedure to create a new hostel
CREATE OR REPLACE FUNCTION create_hostel(
    p_name VARCHAR(100),
    p_location VARCHAR(200)
) RETURNS INTEGER AS $$
DECLARE
    new_hostel_id INTEGER;
BEGIN
    -- Validate input parameters
    IF p_name IS NULL OR p_name = '' THEN
        RAISE EXCEPTION 'Hostel name cannot be empty';
    END IF;
    
    IF p_location IS NULL OR p_location = '' THEN
        RAISE EXCEPTION 'Hostel location cannot be empty';
    END IF;
    
    -- Check if hostel name already exists
    IF EXISTS (SELECT 1 FROM hostels WHERE LOWER(name) = LOWER(p_name)) THEN
        RAISE EXCEPTION 'Hostel name % already exists', p_name;
    END IF;
    
    -- Insert new hostel
    INSERT INTO hostels (name, location)
    VALUES (p_name, p_location)
    RETURNING hostel_id INTO new_hostel_id;
    
    RETURN new_hostel_id;
END;
$$ LANGUAGE plpgsql;

-- Procedure to create a new room
CREATE OR REPLACE FUNCTION create_room(
    p_hostel_id INTEGER,
    p_room_number VARCHAR(10),
    p_capacity INTEGER
) RETURNS INTEGER AS $$
DECLARE
    new_room_id INTEGER;
BEGIN
    -- Validate input parameters
    IF p_hostel_id IS NULL OR p_hostel_id <= 0 THEN
        RAISE EXCEPTION 'Invalid hostel ID';
    END IF;
    
    IF p_room_number IS NULL OR p_room_number = '' THEN
        RAISE EXCEPTION 'Room number cannot be empty';
    END IF;
    
    IF p_capacity IS NULL OR p_capacity <= 0 THEN
        RAISE EXCEPTION 'Room capacity must be greater than 0';
    END IF;
    
    -- Check if hostel exists
    IF NOT EXISTS (SELECT 1 FROM hostels WHERE hostel_id = p_hostel_id) THEN
        RAISE EXCEPTION 'Hostel with ID % does not exist', p_hostel_id;
    END IF;
    
    -- Check if room number already exists in this hostel
    IF EXISTS (SELECT 1 FROM rooms WHERE hostel_id = p_hostel_id AND room_number = p_room_number) THEN
        RAISE EXCEPTION 'Room number % already exists in hostel %', p_room_number, p_hostel_id;
    END IF;
    
    -- Insert new room
    INSERT INTO rooms (hostel_id, room_number, capacity, available_beds)
    VALUES (p_hostel_id, p_room_number, p_capacity, p_capacity)
    RETURNING room_id INTO new_room_id;
    
    RETURN new_room_id;
END;
$$ LANGUAGE plpgsql;

-- Procedure to create a booking
CREATE OR REPLACE FUNCTION create_booking(
    p_student_id INTEGER,
    p_room_id INTEGER
) RETURNS INTEGER AS $$
DECLARE
    new_booking_id INTEGER;
    room_available_beds INTEGER;
BEGIN
    -- Validate input parameters
    IF p_student_id IS NULL OR p_student_id <= 0 THEN
        RAISE EXCEPTION 'Invalid student ID';
    END IF;
    
    IF p_room_id IS NULL OR p_room_id <= 0 THEN
        RAISE EXCEPTION 'Invalid room ID';
    END IF;
    
    -- Check if student exists
    IF NOT EXISTS (SELECT 1 FROM students WHERE student_id = p_student_id) THEN
        RAISE EXCEPTION 'Student with ID % does not exist', p_student_id;
    END IF;
    
    -- Check if room exists
    IF NOT EXISTS (SELECT 1 FROM rooms WHERE room_id = p_room_id) THEN
        RAISE EXCEPTION 'Room with ID % does not exist', p_room_id;
    END IF;
    
    -- Check if student already has an active booking
    IF EXISTS (SELECT 1 FROM bookings WHERE student_id = p_student_id AND status = 'active') THEN
        RAISE EXCEPTION 'Student already has an active booking';
    END IF;
    
    -- Get current available beds
    SELECT available_beds INTO room_available_beds
    FROM rooms WHERE room_id = p_room_id;
    
    -- Check if room has available beds
    IF room_available_beds <= 0 THEN
        RAISE EXCEPTION 'Room is fully occupied';
    END IF;
    
    -- Create booking
    INSERT INTO bookings (student_id, room_id)
    VALUES (p_student_id, p_room_id)
    RETURNING booking_id INTO new_booking_id;
    
    RETURN new_booking_id;
END;
$$ LANGUAGE plpgsql;

-- Procedure to release/cancel a booking
CREATE OR REPLACE FUNCTION release_room(
    p_booking_id INTEGER
) RETURNS BOOLEAN AS $$
DECLARE
    booking_exists BOOLEAN;
    current_status VARCHAR(20);
BEGIN
    -- Validate input parameters
    IF p_booking_id IS NULL OR p_booking_id <= 0 THEN
        RAISE EXCEPTION 'Invalid booking ID';
    END IF;
    
    -- Check if booking exists and get current status
    SELECT status INTO current_status
    FROM bookings WHERE booking_id = p_booking_id;
    
    IF current_status IS NULL THEN
        RAISE EXCEPTION 'Booking with ID % does not exist', p_booking_id;
    END IF;
    
    -- Check if booking is already cancelled
    IF current_status = 'cancelled' THEN
        RAISE EXCEPTION 'Booking is already cancelled';
    END IF;
    
    -- Update booking status to cancelled
    UPDATE bookings 
    SET status = 'cancelled'
    WHERE booking_id = p_booking_id;
    
    RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

-- Procedure to find shortest path between hostels (Dijkstra algorithm)
CREATE OR REPLACE FUNCTION shortest_path(
    p_start_hostel_id INTEGER,
    p_end_hostel_id INTEGER
) RETURNS TABLE(
    path_sequence INTEGER,
    hostel_id INTEGER,
    hostel_name VARCHAR(100),
    distance_from_start DECIMAL(10,2)
) AS $$
DECLARE
    current_hostel INTEGER;
    min_distance DECIMAL(10,2);
    next_hostel INTEGER;
    total_distance DECIMAL(10,2) := 0;
    path_count INTEGER := 0;
BEGIN
    -- Validate input parameters
    IF p_start_hostel_id IS NULL OR p_start_hostel_id <= 0 THEN
        RAISE EXCEPTION 'Invalid start hostel ID';
    END IF;
    
    IF p_end_hostel_id IS NULL OR p_end_hostel_id <= 0 THEN
        RAISE EXCEPTION 'Invalid end hostel ID';
    END IF;
    
    -- Check if hostels exist
    IF NOT EXISTS (SELECT 1 FROM hostels WHERE hostel_id = p_start_hostel_id) THEN
        RAISE EXCEPTION 'Start hostel with ID % does not exist', p_start_hostel_id;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM hostels WHERE hostel_id = p_end_hostel_id) THEN
        RAISE EXCEPTION 'End hostel with ID % does not exist', p_end_hostel_id;
    END IF;
    
    -- If start and end are the same
    IF p_start_hostel_id = p_end_hostel_id THEN
        RETURN QUERY
        SELECT 
            1 as path_sequence,
            h.hostel_id,
            h.name,
            0.0 as distance_from_start
        FROM hostels h
        WHERE h.hostel_id = p_start_hostel_id;
        RETURN;
    END IF;
    
    -- Simple pathfinding using recursive CTE (Dijkstra-like)
    WITH RECURSIVE path_search AS (
        -- Base case: start hostel
        SELECT 
            p_start_hostel_id as current_hostel,
            p_start_hostel_id as target_hostel,
            0.0 as total_distance,
            ARRAY[p_start_hostel_id] as path,
            1 as depth
        WHERE p_start_hostel_id != p_end_hostel_id
        
        UNION ALL
        
        -- Recursive case: find next hostel in path
        SELECT 
            hl.hostel_b as current_hostel,
            ps.target_hostel,
            ps.total_distance + hl.distance as total_distance,
            ps.path || hl.hostel_b as path,
            ps.depth + 1 as depth
        FROM path_search ps
        JOIN hostel_links hl ON hl.hostel_a = ps.current_hostel
        WHERE ps.depth < 10  -- Prevent infinite recursion
        AND hl.hostel_b != ALL(ps.path)  -- Avoid cycles
        AND ps.current_hostel != p_end_hostel_id
    )
    SELECT 
        row_number() OVER (ORDER BY total_distance) as path_sequence,
        h.hostel_id,
        h.name,
        ps.total_distance as distance_from_start
    FROM path_search ps
    JOIN hostels h ON h.hostel_id = ps.current_hostel
    WHERE ps.current_hostel = p_end_hostel_id
    ORDER BY total_distance
    LIMIT 1;
    
    -- If no path found, return empty result
    IF NOT FOUND THEN
        RAISE NOTICE 'No path found between hostels % and %', p_start_hostel_id, p_end_hostel_id;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- ==============================================
-- TRIGGERS
-- ==============================================

-- Function to update available beds when booking is created
CREATE OR REPLACE FUNCTION update_available_beds_on_booking()
RETURNS TRIGGER AS $$
BEGIN
    -- Decrease available beds when booking is created
    UPDATE rooms 
    SET available_beds = available_beds - 1
    WHERE room_id = NEW.room_id;
    
    -- Check if room is now full
    IF (SELECT available_beds FROM rooms WHERE room_id = NEW.room_id) < 0 THEN
        RAISE EXCEPTION 'Room is overbooked - available beds cannot be negative';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to update available beds on booking creation
CREATE TRIGGER trigger_update_beds_on_booking
    AFTER INSERT ON bookings
    FOR EACH ROW
    EXECUTE FUNCTION update_available_beds_on_booking();

-- Function to restore available beds when booking is cancelled
CREATE OR REPLACE FUNCTION restore_available_beds_on_cancellation()
RETURNS TRIGGER AS $$
BEGIN
    -- Only restore beds if booking was active and is now cancelled
    IF OLD.status = 'active' AND NEW.status = 'cancelled' THEN
        UPDATE rooms 
        SET available_beds = available_beds + 1
        WHERE room_id = OLD.room_id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to restore available beds on booking cancellation
CREATE TRIGGER trigger_restore_beds_on_cancellation
    AFTER UPDATE ON bookings
    FOR EACH ROW
    EXECUTE FUNCTION restore_available_beds_on_cancellation();

-- Function to auto-generate student code on student creation
CREATE OR REPLACE FUNCTION generate_student_code()
RETURNS TRIGGER AS $$
DECLARE
    next_code INTEGER;
BEGIN
    -- Generate next student code if not provided
    IF NEW.student_no IS NULL OR NEW.student_no = '' THEN
        SELECT COALESCE(MAX(CAST(SUBSTRING(student_no FROM 4) AS INTEGER)), 0) + 1
        INTO next_code
        FROM students 
        WHERE student_no LIKE 'STU%';
        
        NEW.student_no := 'STU' || LPAD(next_code::TEXT, 3, '0');
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-generate student code
CREATE TRIGGER trigger_generate_student_code
    BEFORE INSERT ON students
    FOR EACH ROW
    EXECUTE FUNCTION generate_student_code();

-- Function to validate room capacity constraints
CREATE OR REPLACE FUNCTION validate_room_capacity()
RETURNS TRIGGER AS $$
BEGIN
    -- Ensure available_beds cannot exceed capacity
    IF NEW.available_beds > NEW.capacity THEN
        RAISE EXCEPTION 'Available beds cannot exceed room capacity';
    END IF;
    
    -- Ensure available_beds cannot be negative
    IF NEW.available_beds < 0 THEN
        RAISE EXCEPTION 'Available beds cannot be negative';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger to validate room capacity
CREATE TRIGGER trigger_validate_room_capacity
    BEFORE INSERT OR UPDATE ON rooms
    FOR EACH ROW
    EXECUTE FUNCTION validate_room_capacity();

-- Function to log booking changes for audit trail
CREATE OR REPLACE FUNCTION log_booking_changes()
RETURNS TRIGGER AS $$
BEGIN
    -- Log booking status changes
    IF TG_OP = 'UPDATE' AND OLD.status != NEW.status THEN
        INSERT INTO booking_audit_log (booking_id, old_status, new_status, changed_at)
        VALUES (OLD.booking_id, OLD.status, NEW.status, CURRENT_TIMESTAMP);
    END IF;
    
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- Create audit log table for booking changes
CREATE TABLE IF NOT EXISTS booking_audit_log (
    log_id SERIAL PRIMARY KEY,
    booking_id INTEGER NOT NULL,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Trigger to log booking changes
CREATE TRIGGER trigger_log_booking_changes
    AFTER UPDATE ON bookings
    FOR EACH ROW
    EXECUTE FUNCTION log_booking_changes();

-- Comments for documentation
COMMENT ON FUNCTION register_student IS 'Registers a new student with validation';
COMMENT ON FUNCTION create_hostel IS 'Creates a new hostel with validation';
COMMENT ON FUNCTION create_room IS 'Creates a new room in a hostel with validation';
COMMENT ON FUNCTION create_booking IS 'Creates a booking with availability check';
COMMENT ON FUNCTION release_room IS 'Cancels a booking and restores room availability';
COMMENT ON FUNCTION shortest_path IS 'Finds shortest path between two hostels using graph theory';
COMMENT ON FUNCTION update_available_beds_on_booking IS 'Decreases available beds when booking is created';
COMMENT ON FUNCTION restore_available_beds_on_cancellation IS 'Restores available beds when booking is cancelled';
COMMENT ON FUNCTION generate_student_code IS 'Auto-generates student code if not provided';
COMMENT ON FUNCTION validate_room_capacity IS 'Validates room capacity constraints';
COMMENT ON FUNCTION log_booking_changes IS 'Logs booking status changes for audit trail';
