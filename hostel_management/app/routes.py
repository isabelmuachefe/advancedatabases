# Hostel Management System Flask Routes
# Handles all web routes and API endpoints

from flask import Blueprint, render_template, request, redirect, url_for, flash, jsonify
from app.models import student_model, hostel_model, room_model, booking_model, graph_model, manager_model, db_manager
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Create blueprint
main = Blueprint('main', __name__)

@main.route('/')
def index():
    """Home page with system overview"""
    try:
        # Get stats directly from the database for accuracy
        counts = db_manager.execute_query(
            """
            SELECT
                (SELECT COUNT(*) FROM hostels) AS total_hostels,
                (SELECT COUNT(*) FROM rooms) AS total_rooms,
                (SELECT COUNT(*) FROM rooms WHERE available_beds > 0) AS available_rooms,
                (SELECT COUNT(*) FROM bookings) AS total_bookings
            """
        )
        stats_row = counts[0] if counts else {
            'total_hostels': 0,
            'total_rooms': 0,
            'available_rooms': 0,
            'total_bookings': 0,
        }

        # Fetch top lists for display
        hostels = hostel_model.get_all_hostels()
        available_rooms_list = room_model.get_available_rooms()
        recent_bookings = booking_model.get_all_bookings()[:5]

        stats = {
            'total_hostels': stats_row['total_hostels'],
            'total_rooms': stats_row['total_rooms'],
            'available_rooms': stats_row['available_rooms'],
            'recent_bookings': len(recent_bookings)
        }

        return render_template('index.html', 
                             hostels=hostels, 
                             available_rooms=available_rooms_list,
                             recent_bookings=recent_bookings,
                             stats=stats)
    except Exception as e:
        logger.error(f"Error in index route: {e}")
        flash('Error loading home page', 'error')
        return render_template('index.html', 
                             hostels=[], 
                             available_rooms=[],
                             recent_bookings=[],
                             stats={})

@main.route('/register', methods=['GET', 'POST'])
def register():
    """Student registration page"""
    if request.method == 'POST':
        try:
            name = request.form.get('name')
            student_no = request.form.get('student_no')
            gender = request.form.get('gender')
            contact = request.form.get('contact')
            
            # Validate form data
            if not all([name, student_no, gender, contact]):
                flash('All fields are required', 'error')
                return render_template('register.html')
            
            # Register student using stored procedure
            student_id = student_model.register_student(name, student_no, gender, contact)
            
            if student_id:
                flash(f'Student registered successfully with ID: {student_id}', 'success')
                return redirect(url_for('main.index'))
            else:
                flash('Failed to register student', 'error')
                
        except Exception as e:
            logger.error(f"Error registering student: {e}")
            flash(f'Error registering student: {str(e)}', 'error')
    
    return render_template('register.html')

@main.route('/students')
def students():
    """Students listing page"""
    try:
        students_list = student_model.get_all_students()
        return render_template('students.html', students=students_list)
    except Exception as e:
        logger.error(f"Error loading students: {e}")
        flash('Error loading students', 'error')
        return render_template('students.html', students=[])

@main.route('/hostels')
def hostels():
    """Hostels listing page"""
    try:
        hostels_list = hostel_model.get_all_hostels()
        return render_template('hostels.html', hostels=hostels_list)
    except Exception as e:
        logger.error(f"Error loading hostels: {e}")
        flash('Error loading hostels', 'error')
        return render_template('hostels.html', hostels=[])

@main.route('/rooms')
def rooms():
    """Rooms listing page"""
    try:
        hostel_id = request.args.get('hostel_id', type=int)
        available_rooms = room_model.get_available_rooms(hostel_id)
        hostels_list = hostel_model.get_all_hostels()
        
        return render_template('rooms.html', 
                             rooms=available_rooms, 
                             hostels=hostels_list,
                             selected_hostel=hostel_id)
    except Exception as e:
        logger.error(f"Error loading rooms: {e}")
        flash('Error loading rooms', 'error')
        return render_template('rooms.html', rooms=[], hostels=[])

@main.route('/hostels/create', methods=['GET', 'POST'])
def create_hostel():
    """Create a new hostel"""
    if request.method == 'POST':
        try:
            name = request.form.get('name')
            location = request.form.get('location')
            if not name or not location:
                flash('Name and location are required', 'error')
                return redirect(url_for('main.create_hostel'))
            hostel_id = hostel_model.create_hostel(name, location)
            if hostel_id:
                flash('Hostel created successfully', 'success')
                return redirect(url_for('main.hostels'))
            flash('Failed to create hostel', 'error')
        except Exception as e:
            logger.error(f"Error creating hostel: {e}")
            flash(str(e), 'error')
    return render_template('create_hostel.html')

@main.route('/rooms/create', methods=['GET', 'POST'])
def create_room():
    """Create a new room"""
    if request.method == 'POST':
        try:
            hostel_id = request.form.get('hostel_id', type=int)
            room_number = request.form.get('room_number')
            capacity = request.form.get('capacity', type=int)
            if not hostel_id or not room_number or not capacity:
                flash('Hostel, room number, and capacity are required', 'error')
                return redirect(url_for('main.create_room'))
            room_id = room_model.create_room(hostel_id, room_number, capacity)
            if room_id:
                flash('Room created successfully', 'success')
                return redirect(url_for('main.rooms', hostel_id=hostel_id))
            flash('Failed to create room', 'error')
        except Exception as e:
            logger.error(f"Error creating room: {e}")
            flash(str(e), 'error')
    try:
        hostels_list = hostel_model.get_all_hostels()
    except Exception:
        hostels_list = []
    return render_template('create_room.html', hostels=hostels_list)

@main.route('/managers', methods=['GET', 'POST'])
def managers():
    """Managers page with create form and list"""
    if request.method == 'POST':
        try:
            name = request.form.get('name')
            username = request.form.get('username')
            password = request.form.get('password')
            if not name or not username or not password:
                flash('Name, username, and password are required', 'error')
            else:
                manager_id = manager_model.create_manager(name, username, password)
                if manager_id:
                    flash('Manager created successfully', 'success')
                else:
                    flash('Failed to create manager', 'error')
        except Exception as e:
            logger.error(f"Error creating manager: {e}")
            flash(str(e), 'error')
    try:
        managers_list = manager_model.get_all_managers()
    except Exception:
        managers_list = []
    return render_template('managers.html', managers=managers_list)

@main.route('/book', methods=['GET', 'POST'])
def book():
    """Room booking page"""
    if request.method == 'POST':
        try:
            student_id = request.form.get('student_id', type=int)
            room_id = request.form.get('room_id', type=int)
            
            if not student_id or not room_id:
                flash('Student and room selection required', 'error')
                return redirect(url_for('main.book'))
            
            # Create booking using stored procedure
            booking_id = booking_model.create_booking(student_id, room_id)
            
            if booking_id:
                flash(f'Room booked successfully! Booking ID: {booking_id}', 'success')
                return redirect(url_for('main.bookings'))
            else:
                flash('Failed to create booking', 'error')
                
        except Exception as e:
            logger.error(f"Error creating booking: {e}")
            flash(f'Error creating booking: {str(e)}', 'error')
    
    try:
        # Get data for form
        students = student_model.get_all_students()
        available_rooms = room_model.get_available_rooms()
        hostels = hostel_model.get_all_hostels()
        
        return render_template('booking.html', 
                             students=students, 
                             rooms=available_rooms,
                             hostels=hostels)
    except Exception as e:
        logger.error(f"Error loading booking page: {e}")
        flash('Error loading booking page', 'error')
        return render_template('booking.html', students=[], rooms=[], hostels=[])

@main.route('/bookings')
def bookings():
    """Bookings listing page"""
    try:
        bookings_list = booking_model.get_all_bookings()
        return render_template('bookings.html', bookings=bookings_list)
    except Exception as e:
        logger.error(f"Error loading bookings: {e}")
        flash('Error loading bookings', 'error')
        return render_template('bookings.html', bookings=[])

@main.route('/cancel_booking/<int:booking_id>', methods=['POST'])
def cancel_booking(booking_id):
    """Cancel a booking"""
    try:
        success = booking_model.release_room(booking_id)
        if success:
            flash('Booking cancelled successfully', 'success')
        else:
            flash('Failed to cancel booking', 'error')
    except Exception as e:
        logger.error(f"Error cancelling booking: {e}")
        flash(f'Error cancelling booking: {str(e)}', 'error')
    
    return redirect(url_for('main.bookings'))

@main.route('/graph')
def graph():
    """Graph theory demonstration page"""
    try:
        hostels = hostel_model.get_all_hostels()
        links = graph_model.get_all_hostel_links()
        connectivity = graph_model.get_hostel_connectivity()
        clusters = graph_model.get_hostel_clusters()
        central_hostels = graph_model.get_central_hostels()
        
        return render_template('graph.html',
                             hostels=hostels,
                             links=links,
                             connectivity=connectivity,
                             clusters=clusters,
                             central_hostels=central_hostels)
    except Exception as e:
        logger.error(f"Error loading graph page: {e}")
        flash('Error loading graph analysis', 'error')
        return render_template('graph.html',
                             hostels=[],
                             links=[],
                             connectivity=[],
                             clusters=[],
                             central_hostels=[])

@main.route('/api/shortest_path', methods=['POST'])
def api_shortest_path():
    """API endpoint for shortest path calculation"""
    try:
        data = request.get_json()
        start_hostel_id = data.get('start_hostel_id')
        end_hostel_id = data.get('end_hostel_id')
        
        if not start_hostel_id or not end_hostel_id:
            return jsonify({'error': 'Start and end hostel IDs required'}), 400
        
        path = graph_model.shortest_path(start_hostel_id, end_hostel_id)
        return jsonify({'path': path})
        
    except Exception as e:
        logger.error(f"Error calculating shortest path: {e}")
        return jsonify({'error': str(e)}), 500

@main.route('/api/room_availability/<int:hostel_id>')
def api_room_availability(hostel_id):
    """API endpoint for room availability by hostel"""
    try:
        rooms = room_model.get_rooms_by_hostel(hostel_id)
        return jsonify({'rooms': rooms})
    except Exception as e:
        logger.error(f"Error getting room availability: {e}")
        return jsonify({'error': str(e)}), 500

@main.route('/api/booking_stats')
def api_booking_stats():
    """API endpoint for booking statistics"""
    try:
        bookings = booking_model.get_all_bookings()
        
        # Calculate statistics
        total_bookings = len(bookings)
        active_bookings = len([b for b in bookings if b['status'] == 'active'])
        cancelled_bookings = len([b for b in bookings if b['status'] == 'cancelled'])
        
        stats = {
            'total_bookings': total_bookings,
            'active_bookings': active_bookings,
            'cancelled_bookings': cancelled_bookings,
            'completion_rate': round((active_bookings / total_bookings * 100) if total_bookings > 0 else 0, 2)
        }
        
        return jsonify(stats)
    except Exception as e:
        logger.error(f"Error getting booking stats: {e}")
        return jsonify({'error': str(e)}), 500

# Error handlers
@main.errorhandler(404)
def not_found(error):
    return render_template('404.html'), 404

@main.errorhandler(500)
def internal_error(error):
    return render_template('500.html'), 500
