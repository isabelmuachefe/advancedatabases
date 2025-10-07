-- Hostel Management System Database Schema
-- Normalized to 3NF+ with proper relationships and constraints

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS hostel_links CASCADE;
DROP TABLE IF EXISTS bookings CASCADE;
DROP TABLE IF EXISTS rooms CASCADE;
DROP TABLE IF EXISTS hostels CASCADE;
DROP TABLE IF EXISTS students CASCADE;
DROP TABLE IF EXISTS managers CASCADE;

-- Create managers table (1NF - atomic values)
CREATE TABLE managers (
    manager_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create students table (1NF - atomic values)
CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    student_no VARCHAR(20) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    gender CHAR(1) CHECK (gender IN ('M', 'F', 'O')),
    contact VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create hostels table (1NF - atomic values)
CREATE TABLE hostels (
    hostel_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(200) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create rooms table (2NF - depends on hostel_id, not on any subset)
CREATE TABLE rooms (
    room_id SERIAL PRIMARY KEY,
    hostel_id INTEGER NOT NULL REFERENCES hostels(hostel_id) ON DELETE CASCADE,
    room_number VARCHAR(10) NOT NULL,
    capacity INTEGER NOT NULL CHECK (capacity > 0),
    available_beds INTEGER NOT NULL CHECK (available_beds >= 0 AND available_beds <= capacity),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(hostel_id, room_number)
);

-- Create bookings table (3NF - no transitive dependencies)
CREATE TABLE bookings (
    booking_id SERIAL PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
    room_id INTEGER NOT NULL REFERENCES rooms(room_id) ON DELETE CASCADE,
    date_booked TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'cancelled', 'completed')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create hostel_links table for graph operations (adjacency list)
CREATE TABLE hostel_links (
    link_id SERIAL PRIMARY KEY,
    hostel_a INTEGER NOT NULL REFERENCES hostels(hostel_id) ON DELETE CASCADE,
    hostel_b INTEGER NOT NULL REFERENCES hostels(hostel_id) ON DELETE CASCADE,
    distance DECIMAL(10,2) NOT NULL CHECK (distance > 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(hostel_a, hostel_b),
    CHECK (hostel_a != hostel_b)
);

CREATE TABLE booking_audit_log (
    log_id SERIAL PRIMARY KEY,
    booking_id INTEGER NOT NULL REFERENCES bookings(booking_id) ON DELETE CASCADE,
    old_status VARCHAR(20) CHECK (old_status IN ('active', 'cancelled', 'completed')),
    new_status VARCHAR(20) CHECK (new_status IN ('active', 'cancelled', 'completed')),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Index for faster lookup by booking_id
CREATE INDEX idx_booking_audit_booking_id ON booking_audit_log(booking_id);

-- Add documentation comments
COMMENT ON TABLE booking_audit_log IS 'Logs all status changes for bookings for audit tracking';
COMMENT ON COLUMN booking_audit_log.old_status IS 'Previous booking status before change';
COMMENT ON COLUMN booking_audit_log.new_status IS 'New booking status after change';
COMMENT ON COLUMN booking_audit_log.changed_at IS 'Timestamp when the status change occurred';

-- Create indexes for performance optimization
CREATE INDEX idx_students_student_no ON students(student_no);
CREATE INDEX idx_students_name ON students(name);
CREATE INDEX idx_rooms_hostel_id ON rooms(hostel_id);
CREATE INDEX idx_rooms_available_beds ON rooms(available_beds);
CREATE INDEX idx_bookings_student_id ON bookings(student_id);
CREATE INDEX idx_bookings_room_id ON bookings(room_id);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_date_booked ON bookings(date_booked);
CREATE INDEX idx_hostel_links_hostel_a ON hostel_links(hostel_a);
CREATE INDEX idx_hostel_links_hostel_b ON hostel_links(hostel_b);

-- Add comments for documentation
COMMENT ON TABLE managers IS 'Stores hostel managers information';
COMMENT ON TABLE students IS 'Stores student information with unique student numbers';
COMMENT ON TABLE hostels IS 'Stores hostel information including location';
COMMENT ON TABLE rooms IS 'Stores room information with capacity and availability tracking';
COMMENT ON TABLE bookings IS 'Stores booking information linking students to rooms';
COMMENT ON TABLE hostel_links IS 'Stores graph relationships between hostels for pathfinding';

COMMENT ON COLUMN students.student_no IS 'Unique student identification number';
COMMENT ON COLUMN students.gender IS 'Student gender: M=Male, F=Female, O=Other';
COMMENT ON COLUMN rooms.capacity IS 'Maximum number of beds in the room';
COMMENT ON COLUMN rooms.available_beds IS 'Current number of available beds';
COMMENT ON COLUMN bookings.status IS 'Booking status: active, cancelled, or completed';
COMMENT ON COLUMN hostel_links.distance IS 'Distance between two hostels in kilometers';
