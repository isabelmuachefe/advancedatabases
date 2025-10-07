-- ================================================================
-- UNAM Hostel Management System - Namibia Based Seed Data
-- Seed Data for testing and demonstration
-- ================================================================

-- Insert managers (UNAM hostel supervisors/managers)
INSERT INTO managers (name, username, password) VALUES
('Petrus Amadhila', 'p_amadhila', 'manager123'),
('Selma Nghidimbwa', 's_ghidimbwa', 'secure456'),
('Josefina Nakashole', 'j_nakashole', 'admin789');

-- Insert students (Namibian names, with student numbers)
INSERT INTO students (student_no, name, gender, contact) VALUES
('UNAM001', 'Nangula Paulus', 'F', '+264811234001'),
('UNAM002', 'Simeon Nghilumbwa', 'M', '+264812345002'),
('UNAM003', 'Ndapewa Iiyambo', 'F', '+264811234003'),
('UNAM004', 'Petrus Nambala', 'M', '+264812345004'),
('UNAM005', 'Helvi Shilongo', 'F', '+264811234005'),
('UNAM006', 'Tjiueza Katjimune', 'M', '+264812345006'),
('UNAM007', 'Selma Amutenya', 'F', '+264811234007'),
('UNAM008', 'Erastus Nangolo', 'M', '+264812345008'),
('UNAM009', 'Johanna Uugwanga', 'F', '+264811234009'),
('UNAM010', 'Kaundja Tjitombo', 'M', '+264812345010');

-- Insert hostels (based on UNAM campuses)
INSERT INTO hostels (name, location) VALUES
('Main Campus Hostel', '340 Mandume Ndemufayo Ave, Windhoek'),
('Rundu Campus Hostel', 'UNAM Rundu Campus, Rundu'),
('Katima Mulilo Campus Hostel', 'UNAM Katima Mulilo Campus, Katima Mulilo'),
('Ongwediva Campus Hostel', 'UNAM Hifikepunye Pohamba Campus, Ongwediva'),
('Khomasdal Campus Hostel', 'UNAM Khomasdal Campus, Windhoek'),
('Hifikepunye Pohamba Hostel', 'Ongwediva, Oshana Region'),
('Neudamm Campus Hostel', 'UNAM Neudamm Farm, Windhoek Rural'),
('Sam Nujoma Campus Hostel', 'Henties Bay, Erongo Region');

-- Insert rooms for each hostel
-- Main Campus Hostel (hostel_id = 1)
INSERT INTO rooms (hostel_id, room_number, capacity, available_beds) VALUES
(1, 'A101', 2, 2),
(1, 'A102', 2, 1),
(1, 'A103', 4, 4),
(1, 'A104', 2, 0),
(1, 'A105', 3, 2),
(1, 'B201', 2, 2),
(1, 'B202', 4, 3),
(1, 'B203', 2, 1);

-- Rundu Campus Hostel (hostel_id = 2)
INSERT INTO rooms (hostel_id, room_number, capacity, available_beds) VALUES
(2, 'R101', 2, 1),
(2, 'R102', 3, 3),
(2, 'R103', 2, 0),
(2, 'R104', 4, 4),
(2, 'R105', 2, 2),
(2, 'R201', 3, 1),
(2, 'R202', 2, 2),
(2, 'R203', 4, 2);

-- Katima Mulilo Campus Hostel (hostel_id = 3)
INSERT INTO rooms (hostel_id, room_number, capacity, available_beds) VALUES
(3, 'K101', 2, 2),
(3, 'K102', 2, 1),
(3, 'K103', 3, 3),
(3, 'K104', 2, 0),
(3, 'K105', 4, 4),
(3, 'K201', 2, 2),
(3, 'K202', 3, 1);

-- Ongwediva Campus Hostel (hostel_id = 4)
INSERT INTO rooms (hostel_id, room_number, capacity, available_beds) VALUES
(4, 'O101', 2, 1),
(4, 'O102', 4, 4),
(4, 'O103', 2, 2),
(4, 'O104', 3, 0),
(4, 'O105', 2, 2),
(4, 'O201', 4, 3),
(4, 'O202', 2, 1);

-- Khomasdal Campus Hostel (hostel_id = 5)
INSERT INTO rooms (hostel_id, room_number, capacity, available_beds) VALUES
(5, 'K101', 2, 2),
(5, 'K102', 2, 1),
(5, 'K103', 3, 3),
(5, 'K104', 2, 0),
(5, 'K105', 4, 4),
(5, 'K201', 2, 2),
(5, 'K202', 3, 2);

-- Hifikepunye Pohamba Hostel (hostel_id = 6)
INSERT INTO rooms (hostel_id, room_number, capacity, available_beds) VALUES
(6, 'H101', 2, 1),
(6, 'H102', 3, 3),
(6, 'H103', 2, 2),
(6, 'H104', 4, 4),
(6, 'H105', 2, 0);

-- Neudamm Campus Hostel (hostel_id = 7)
INSERT INTO rooms (hostel_id, room_number, capacity, available_beds) VALUES
(7, 'N101', 2, 2),
(7, 'N102', 2, 1),
(7, 'N103', 3, 3),
(7, 'N104', 2, 2),
(7, 'N105', 4, 2);

-- Sam Nujoma Campus Hostel (hostel_id = 8)
INSERT INTO rooms (hostel_id, room_number, capacity, available_beds) VALUES
(8, 'S101', 2, 1),
(8, 'S102', 3, 3),
(8, 'S103', 2, 2),
(8, 'S104', 2, 0),
(8, 'S105', 4, 4);

-- Insert sample bookings (Namibian students assigned to rooms)
INSERT INTO bookings (student_id, room_id, date_booked, status) VALUES
(1, 1, '2024-02-10 09:15:00', 'active'),
(2, 2, '2024-02-11 11:45:00', 'active'),
(3, 3, '2024-02-12 08:30:00', 'active'),
(4, 4, '2024-02-13 15:00:00', 'active'),
(5, 5, '2024-02-14 13:10:00', 'active'),
(6, 6, '2024-02-15 10:20:00', 'active'),
(7, 7, '2024-02-16 12:50:00', 'active'),
(8, 8, '2024-02-17 14:30:00', 'active'),
(9, 9, '2024-02-18 16:40:00', 'active'),
(10, 10, '2024-02-19 18:25:00', 'active');

-- Insert hostel links (distances between UNAM campuses)
INSERT INTO hostel_links (hostel_a, hostel_b, distance) VALUES
(1, 2, 707.0),  -- Windhoek to Rundu
(1, 3, 1185.0), -- Windhoek to Katima Mulilo
(1, 4, 540.0),  -- Windhoek to Ongwediva
(1, 5, 12.0),   -- Main to Khomasdal
(2, 3, 470.0),  -- Rundu to Katima Mulilo
(2, 4, 470.0),  -- Rundu to Ongwediva
(3, 4, 950.0),  -- Katima to Ongwediva
(4, 5, 540.0),  -- Ongwediva to Khomasdal
(5, 7, 25.0),   -- Khomasdal to Neudamm
(5, 8, 380.0),  -- Khomasdal to Sam Nujoma Campus (Henties Bay)
(6, 4, 0.5),    -- Hifikepunye Hostel near Ongwediva (same area, minimal distance)
(6, 5, 540.0),  -- Ongwediva to Khomasdal
(7, 8, 410.0);  -- Neudamm to Sam Nujoma Campus

-- Update available beds based on active bookings
UPDATE rooms
SET available_beds = capacity - (
    SELECT COUNT(*)
    FROM bookings
    WHERE bookings.room_id = rooms.room_id
    AND bookings.status = 'active'
);

-- Verification queries
SELECT 'UNAM Namibia Seed Data Inserted Successfully' AS status;
SELECT COUNT(*) AS total_managers FROM managers;
SELECT COUNT(*) AS total_students FROM students;
SELECT COUNT(*) AS total_hostels FROM hostels;
SELECT COUNT(*) AS total_rooms FROM rooms;
SELECT COUNT(*) AS total_bookings FROM bookings;
SELECT COUNT(*) AS total_links FROM hostel_links;
