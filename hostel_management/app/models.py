# Hostel Management System Database Models
# Handles database connections and query execution

import psycopg2
import psycopg2.extras
from contextlib import contextmanager
import os
from typing import List, Dict, Any, Optional

class DatabaseManager:
    """Database connection and query management"""
    
    def __init__(self):
        # Always use explicit connection parameters from environment variables
        self.connection_params = {
            'host': os.environ.get('DB_HOST', 'localhost'),
            'database': os.environ.get('DB_NAME', 'hostel_db'),
            'user': os.environ.get('DB_USER', 'postgres'),
            'password': os.environ.get('DB_PASSWORD', 'password'),
            'port': os.environ.get('DB_PORT', '5432')
        }
    
    @contextmanager
    def get_connection(self):
        """Context manager for database connections"""
        conn = None
        try:
            conn = psycopg2.connect(**self.connection_params)
            yield conn
        except Exception as e:
            if conn:
                conn.rollback()
            raise e
        finally:
            if conn:
                conn.close()
    
    def execute_query(self, query: str, params: tuple = None, fetch: bool = True) -> List[Dict[str, Any]]:
        """Execute a query and return results"""
        with self.get_connection() as conn:
            with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cursor:
                cursor.execute(query, params)
                lower_q = query.lstrip().lower() if isinstance(query, str) else ""
                is_select = lower_q.startswith('select')
                has_returning = 'returning' in lower_q
                if fetch:
                    results = cursor.fetchall()
                    # Commit if this was a modifying statement using RETURNING
                    if not is_select and has_returning:
                        conn.commit()
                    return results
                else:
                    conn.commit()
                    return cursor.rowcount

    def execute_script(self, sql_text: str) -> None:
        """Execute a multi-statement SQL script (schema/procedures/seed)."""
        with self.get_connection() as conn:
            with conn.cursor() as cursor:
                cursor.execute(sql_text)
                conn.commit()
    
    def execute_procedure(self, procedure_name: str, params: tuple = None) -> Any:
        """Execute a stored procedure"""
        with self.get_connection() as conn:
            with conn.cursor() as cursor:
                if params:
                    cursor.execute(f"CALL {procedure_name}({','.join(['%s'] * len(params))})", params)
                else:
                    cursor.execute(f"CALL {procedure_name}()")
                conn.commit()
                return cursor.fetchone()

class StudentModel:
    """Student-related database operations"""
    
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
    
    def register_student(self, name: str, student_no: str, gender: str, contact: str) -> int:
        """Register a new student (direct insert, no stored procedures)."""
        query = (
            "INSERT INTO students (name, student_no, gender, contact) "
            "VALUES (%s, %s, %s, %s) RETURNING student_id"
        )
        result = self.db.execute_query(query, (name, student_no, gender, contact))
        return result[0]['student_id'] if result else None
    
    def get_all_students(self) -> List[Dict[str, Any]]:
        """Get all students"""
        query = "SELECT * FROM students ORDER BY name"
        return self.db.execute_query(query)
    
    def get_student_by_id(self, student_id: int) -> Optional[Dict[str, Any]]:
        """Get student by ID"""
        query = "SELECT * FROM students WHERE student_id = %s"
        result = self.db.execute_query(query, (student_id,))
        return result[0] if result else None

class HostelModel:
    """Hostel-related database operations"""
    
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
    
    def create_hostel(self, name: str, location: str) -> int:
        """Create a new hostel (direct insert)."""
        query = (
            "INSERT INTO hostels (name, location) "
            "VALUES (%s, %s) RETURNING hostel_id"
        )
        result = self.db.execute_query(query, (name, location))
        return result[0]['hostel_id'] if result else None
    
    def get_all_hostels(self) -> List[Dict[str, Any]]:
        """Get all hostels"""
        query = "SELECT * FROM hostels ORDER BY name"
        return self.db.execute_query(query)
    
    def get_hostel_by_id(self, hostel_id: int) -> Optional[Dict[str, Any]]:
        """Get hostel by ID"""
        query = "SELECT * FROM hostels WHERE hostel_id = %s"
        result = self.db.execute_query(query, (hostel_id,))
        return result[0] if result else None

class RoomModel:
    """Room-related database operations"""
    
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
    
    def create_room(self, hostel_id: int, room_number: str, capacity: int) -> int:
        """Create a new room (direct insert)."""
        query = (
            "INSERT INTO rooms (hostel_id, room_number, capacity, available_beds) "
            "VALUES (%s, %s, %s, %s) RETURNING room_id"
        )
        result = self.db.execute_query(query, (hostel_id, room_number, capacity, capacity))
        return result[0]['room_id'] if result else None
    
    def get_rooms_by_hostel(self, hostel_id: int) -> List[Dict[str, Any]]:
        """Get all rooms for a specific hostel"""
        query = """
            SELECT r.*, h.name as hostel_name 
            FROM rooms r 
            JOIN hostels h ON r.hostel_id = h.hostel_id 
            WHERE r.hostel_id = %s 
            ORDER BY r.room_number
        """
        return self.db.execute_query(query, (hostel_id,))
    
    def get_available_rooms(self, hostel_id: int = None) -> List[Dict[str, Any]]:
        """Get available rooms (with available beds)"""
        if hostel_id:
            query = """
                SELECT r.*, h.name as hostel_name, h.location
                FROM rooms r 
                JOIN hostels h ON r.hostel_id = h.hostel_id 
                WHERE r.available_beds > 0 AND r.hostel_id = %s
                ORDER BY h.name, r.room_number
            """
            return self.db.execute_query(query, (hostel_id,))
        else:
            query = """
                SELECT r.*, h.name as hostel_name, h.location
                FROM rooms r 
                JOIN hostels h ON r.hostel_id = h.hostel_id 
                WHERE r.available_beds > 0
                ORDER BY h.name, r.room_number
            """
            return self.db.execute_query(query)

class BookingModel:
    """Booking-related database operations"""
    
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
    
    def create_booking(self, student_id: int, room_id: int) -> int:
        """Create a new booking (direct insert)."""
        query = (
            "INSERT INTO bookings (student_id, room_id) "
            "VALUES (%s, %s) RETURNING booking_id"
        )
        result = self.db.execute_query(query, (student_id, room_id))
        return result[0]['booking_id'] if result else None
    
    def release_room(self, booking_id: int) -> bool:
        """Release/cancel a booking (direct update)."""
        query = (
            "UPDATE bookings SET status = 'cancelled' "
            "WHERE booking_id = %s RETURNING booking_id"
        )
        result = self.db.execute_query(query, (booking_id,))
        return bool(result)

class ManagerModel:
    """Manager-related database operations"""
    
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
    
    def create_manager(self, name: str, username: str, password: str) -> int:
        """Create a new manager (direct insert)."""
        query = (
            "INSERT INTO managers (name, username, password) "
            "VALUES (%s, %s, %s) RETURNING manager_id"
        )
        result = self.db.execute_query(query, (name, username, password))
        return result[0]['manager_id'] if result else None
    
    def get_all_managers(self) -> List[Dict[str, Any]]:
        """Get all managers"""
        query = "SELECT manager_id, name, username, created_at FROM managers ORDER BY name"
        return self.db.execute_query(query)
    
    def get_all_bookings(self) -> List[Dict[str, Any]]:
        """Get all bookings with student and room information"""
        query = """
            SELECT 
                b.booking_id,
                b.student_id,
                b.room_id,
                b.status,
                b.created_at,
                b.date_booked,
                to_char(b.date_booked, 'YYYY-MM-DD HH24:MI') as date_booked_str,
                s.name as student_name,
                s.student_no,
                r.room_number,
                h.name as hostel_name
            FROM bookings b
            JOIN students s ON b.student_id = s.student_id
            JOIN rooms r ON b.room_id = r.room_id
            JOIN hostels h ON r.hostel_id = h.hostel_id
            ORDER BY b.date_booked DESC
        """
        return self.db.execute_query(query)
    
    def get_bookings_by_student(self, student_id: int) -> List[Dict[str, Any]]:
        """Get bookings for a specific student"""
        query = """
            SELECT 
                b.booking_id,
                b.student_id,
                b.room_id,
                b.status,
                b.created_at,
                b.date_booked,
                to_char(b.date_booked, 'YYYY-MM-DD HH24:MI') as date_booked_str,
                s.name as student_name,
                s.student_no,
                r.room_number,
                h.name as hostel_name
            FROM bookings b
            JOIN students s ON b.student_id = s.student_id
            JOIN rooms r ON b.room_id = r.room_id
            JOIN hostels h ON r.hostel_id = h.hostel_id
            WHERE b.student_id = %s
            ORDER BY b.date_booked DESC
        """
        return self.db.execute_query(query, (student_id,))

class GraphModel:
    """Graph theory operations for hostel network analysis"""
    
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
    
    def shortest_path(self, start_hostel_id: int, end_hostel_id: int) -> List[Dict[str, Any]]:
        """Find shortest path using a recursive CTE over hostel_links (Dijkstra-like)."""
        query = """
        WITH RECURSIVE paths AS (
            SELECT 
                h.hostel_id,
                h.name AS hostel_name,
                0::numeric AS distance_from_start,
                ARRAY[h.hostel_id] AS path
            FROM hostels h
            WHERE h.hostel_id = %s
            
            UNION ALL
            
            SELECT 
                hl.hostel_b AS hostel_id,
                h2.name AS hostel_name,
                p.distance_from_start + hl.distance AS distance_from_start,
                p.path || hl.hostel_b AS path
            FROM paths p
            JOIN hostel_links hl ON hl.hostel_a = p.hostel_id
            JOIN hostels h2 ON h2.hostel_id = hl.hostel_b
            WHERE NOT hl.hostel_b = ANY(p.path)
        ), ranked AS (
            SELECT *,
                   row_number() OVER (ORDER BY distance_from_start) AS rn
            FROM paths
            WHERE hostel_id = %s
        )
        SELECT 
            row_number() OVER (ORDER BY seq.idx) AS path_sequence,
            seq.hostel_id,
            seq.hostel_name,
            seq.distance_from_start,
            (SELECT distance_from_start FROM ranked WHERE rn = 1) AS total_distance
        FROM (
            SELECT unnest(path) WITH ORDINALITY AS (hostel_id, idx), distance_from_start
            FROM ranked WHERE rn = 1
        ) x
        JOIN hostels h ON h.hostel_id = x.hostel_id
        JOIN LATERAL (
            SELECT x.hostel_id, h.name AS hostel_name, x.distance_from_start, x.idx
        ) seq ON true
        ORDER BY seq.idx;
        """
        return self.db.execute_query(query, (start_hostel_id, end_hostel_id))
    
    def get_hostel_connectivity(self) -> List[Dict[str, Any]]:
        """Get connectivity as degree counts and normalized score."""
        query = """
            WITH deg AS (
                SELECT h.hostel_id, h.name AS hostel_name, COUNT(hl.hostel_b) AS connection_count
                FROM hostels h
                LEFT JOIN hostel_links hl ON hl.hostel_a = h.hostel_id
                GROUP BY h.hostel_id, h.name
            ), mx AS (
                SELECT MAX(connection_count) AS max_deg FROM deg
            )
            SELECT d.hostel_name, d.connection_count,
                   CASE WHEN mx.max_deg > 0 THEN ROUND(d.connection_count::numeric / mx.max_deg * 100, 2) ELSE 0 END AS connectivity_score
            FROM deg d, mx
            ORDER BY d.connection_count DESC, d.hostel_name;
        """
        return self.db.execute_query(query)
    
    def get_hostel_clusters(self) -> List[Dict[str, Any]]:
        """Compute connected components using recursive expansion."""
        query = """
            WITH RECURSIVE
            seeds AS (
                SELECT hostel_id FROM hostels
            ),
            cc(hostel_id, component_id) AS (
                SELECT h.hostel_id, h.hostel_id FROM hostels h
                UNION ALL
                SELECT hl.hostel_b, cc.component_id
                FROM cc
                JOIN hostel_links hl ON hl.hostel_a = cc.hostel_id
            ),
            comp AS (
                SELECT DISTINCT hostel_id, MIN(component_id) OVER (PARTITION BY hostel_id) AS component_id
                FROM cc
            )
            SELECT c.component_id, COUNT(*) AS cluster_size
            FROM comp c
            GROUP BY c.component_id
            ORDER BY cluster_size DESC;
        """
        return self.db.execute_query(query)
    
    def get_central_hostels(self) -> List[Dict[str, Any]]:
        """Approximate centrality using degree centrality as a proxy."""
        query = """
            SELECT 
                h.hostel_id,
                h.name AS hostel_name,
                COUNT(hl.hostel_b) AS betweenness_score,
                DENSE_RANK() OVER (ORDER BY COUNT(hl.hostel_b) DESC) AS centrality_rank
            FROM hostels h
            LEFT JOIN hostel_links hl ON hl.hostel_a = h.hostel_id
            GROUP BY h.hostel_id, h.name
            ORDER BY betweenness_score DESC, h.name
        """
        return self.db.execute_query(query)
    
    def get_all_hostel_links(self) -> List[Dict[str, Any]]:
        """Get all hostel connections"""
        query = """
            SELECT 
                hl.*,
                h1.name as hostel_a_name,
                h2.name as hostel_b_name
            FROM hostel_links hl
            JOIN hostels h1 ON hl.hostel_a = h1.hostel_id
            JOIN hostels h2 ON hl.hostel_b = h2.hostel_id
            ORDER BY hl.distance
        """
        return self.db.execute_query(query)

# Initialize database manager
db_manager = DatabaseManager()

# Initialize models
student_model = StudentModel(db_manager)
hostel_model = HostelModel(db_manager)
room_model = RoomModel(db_manager)
booking_model = BookingModel(db_manager)
graph_model = GraphModel(db_manager)
manager_model = ManagerModel(db_manager)
