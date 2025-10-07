# Hostel Management System

A complete, advanced database management system built with **Python Flask** and **PostgreSQL**, demonstrating advanced database concepts including stored procedures, triggers, indexing, query optimization, transaction control, and graph theory integration.

## 🎯 Learning Objectives

This project demonstrates mastery of:
- **Database Normalization** (3NF+)
- **Stored Procedures & Triggers**
- **Query Optimization & Indexing**
- **Transaction & Concurrency Control**
- **Graph Theory Algorithms**
- **Web Application Development**

## 🏗️ System Architecture

### Database Schema
- **Normalized to 3NF+** with proper relationships
- **6 main entities**: students, managers, hostels, rooms, bookings, hostel_links
- **Advanced constraints** and data integrity
- **Comprehensive indexing** for performance

### Web Application
- **Flask** backend with PostgreSQL
- **Bootstrap** frontend for modern UI
- **RESTful API** endpoints
- **Real-time** data validation

## 📁 Project Structure

```
hostel_management/
│
├── app/
│   ├── __init__.py              # Flask application factory
│   ├── routes.py                # Web routes and API endpoints
│   ├── models.py                # Database models and operations
│   ├── templates/               # Jinja2 HTML templates
│   │   ├── base.html           # Base template with navigation
│   │   ├── index.html          # Home page with statistics
│   │   ├── register.html       # Student registration form
│   │   ├── hostels.html        # Hostels listing
│   │   ├── rooms.html          # Rooms listing with filters
│   │   ├── booking.html        # Room booking form
│   │   ├── bookings.html       # Bookings management
│   │   └── graph.html          # Graph theory analysis
│   └── static/                 # Static assets (CSS, JS, images)
│
├── sql/                        # Database scripts
│   ├── 00_schema.sql           # Database schema (3NF+)
│   ├── 01_seed.sql             # Sample data
│   ├── 02_indexes.sql          # Performance indexes
│   ├── 03_triggers_procs.sql   # Stored procedures & triggers
│   ├── 04_transactions_tests.sql # Transaction examples
│   ├── 05_optimization_examples.sql # Query optimization
│   └── 06_graph.sql            # Graph theory implementation
│
├── run.py                      # Flask application entry point
├── requirements.txt             # Python dependencies
├── .env.example                # Environment variables template
└── README.md                   # This file
```

## 🚀 Quick Start (Very Simple)

### Prerequisites
- **Python 3.8+**
- **PostgreSQL 12+**
- **pip** (Python package manager)

### 1) Install (Flask + PostgreSQL driver)
```bash
python -m venv venv
venv\Scripts\activate
pip install Flask psycopg2-binary python-dotenv
```

### 2) Configure
```bash
copy env.example .env
# Option A (recommended):
#   Set DATABASE_URL in .env, e.g.
#   DATABASE_URL=postgresql://postgres:YOUR_PASSWORD@localhost:5432/hostel_db
# Option B:
#   Set DB_HOST, DB_NAME, DB_USER, DB_PASSWORD, DB_PORT
```

### 3) Initialize Database (minimum needed)
```bash
psql -U postgres -c "CREATE DATABASE hostel_db;"
psql -U postgres -d hostel_db -f sql/00_schema.sql
psql -U postgres -d hostel_db -f sql/01_seed.sql
```

### 4) Run
```bash
venv\Scripts\activate
python run.py
```

### 5) Access

Open your browser and navigate to:
- **Home**: http://localhost:5000
- **Student Registration**: http://localhost:5000/register
- **Hostels**: http://localhost:5000/hostels
- **Rooms**: http://localhost:5000/rooms
- **Book Room**: http://localhost:5000/book
- **Bookings**: http://localhost:5000/bookings
- **Graph Analysis**: http://localhost:5000/graph

## 🗄️ Database Features

### 1. Normalized Schema (3NF+)

**Entities and Relationships:**
- `students` - Student information with unique student numbers
- `managers` - Hostel managers with authentication
- `hostels` - Hostel information with locations
- `rooms` - Room details with capacity and availability
- `bookings` - Student-room bookings with status tracking
- `hostel_links` - Graph connections between hostels

**Key Constraints:**
- Primary keys on all entities
- Foreign key relationships
- Check constraints for data validation
- Unique constraints for business rules

### 2. Stored Procedures

**Core Procedures:**
- `register_student(name, student_no, gender, contact)` - Student registration
- `create_hostel(name, location)` - Hostel creation
- `create_room(hostel_id, room_number, capacity)` - Room creation
- `create_booking(student_id, room_id)` - Booking creation with validation
- `release_room(booking_id)` - Booking cancellation
- `shortest_path(start_id, end_id)` - Graph pathfinding

**Features:**
- Input validation and error handling
- Business logic enforcement
- Atomic operations
- Return values for success/failure

### 3. Triggers & Automation

**Automatic Updates:**
- **Bed Availability**: Auto-update when bookings are created/cancelled
- **Student Codes**: Auto-generate if not provided
- **Audit Logging**: Track booking status changes
- **Capacity Validation**: Ensure room capacity constraints

**Trigger Functions:**
- `update_available_beds_on_booking()` - Decrease beds on booking
- `restore_available_beds_on_cancellation()` - Restore beds on cancellation
- `generate_student_code()` - Auto-generate student numbers
- `validate_room_capacity()` - Ensure capacity constraints
- `log_booking_changes()` - Audit trail maintenance

### 4. Advanced Indexing

**Performance Indexes:**
- **Primary indexes** on all primary keys
- **Foreign key indexes** for join optimization
- **Composite indexes** for common query patterns
- **Partial indexes** for specific use cases
- **Functional indexes** for text search optimization

**Specialized Indexes:**
- `idx_rooms_availability` - Available rooms queries
- `idx_bookings_student_date` - Student booking history
- `idx_hostel_links_bidirectional` - Graph operations
- `idx_students_name_lower` - Case-insensitive search

### 5. Transaction & Concurrency Control

**ACID Properties:**
- **Atomicity**: All operations succeed or all fail
- **Consistency**: Database remains in valid state
- **Isolation**: Concurrent transactions don't interfere
- **Durability**: Committed changes persist

**Concurrency Features:**
- **Serializable isolation** for strict consistency
- **Advisory locks** for critical sections
- **Row-level locking** with `SELECT FOR UPDATE`
- **Deadlock prevention** with consistent lock ordering
- **Timeout handling** for lock management

**Transaction Examples:**
- Complex booking transactions
- Savepoint and rollback scenarios
- Concurrent booking simulation
- Lock timeout handling

### 6. Query Optimization

**Optimization Techniques:**
- **EXPLAIN ANALYZE** for query planning
- **Index usage analysis** and monitoring
- **Query plan comparison** before/after optimization
- **Materialized views** for complex aggregations
- **Caching strategies** for performance

**Performance Monitoring:**
- Slow query identification
- Index usage statistics
- Table statistics and maintenance
- Query performance analysis

### 7. Graph Theory Implementation

**Algorithms Implemented:**
- **Dijkstra's Algorithm** for shortest path finding
- **Connected Components** analysis
- **Betweenness Centrality** calculation
- **Network Density** analysis
- **Distance Matrix** computation

**Graph Features:**
- Adjacency list storage in `hostel_links`
- Bidirectional pathfinding
- Centrality measures for hostel importance
- Network connectivity analysis
- Path optimization algorithms

## 🔧 System Features

### Student Management
- **Registration** with validation and auto-generated codes
- **Profile management** with contact information
- **Booking history** tracking
- **Data integrity** with constraints

### Hostel Management
- **Hostel creation** and information management
- **Location tracking** and mapping
- **Capacity management** across hostels
- **Network analysis** for connectivity

### Room Management
- **Room creation** with capacity settings
- **Availability tracking** with real-time updates
- **Occupancy analysis** and reporting
- **Filtering and search** capabilities

### Booking System
- **Room booking** with availability checking
- **Booking cancellation** with bed restoration
- **Status tracking** (active, cancelled, completed)
- **Transaction safety** with rollback on errors

### Graph Analysis
- **Shortest path** calculation between hostels
- **Network connectivity** analysis
- **Centrality measures** for important hostels
- **Distance matrix** for all hostel pairs
- **Interactive visualization** (conceptual)

## 📊 Database Performance

### Indexing Strategy
- **15+ specialized indexes** for optimal performance
- **Composite indexes** for common query patterns
- **Partial indexes** for specific use cases
- **Functional indexes** for text operations

### Query Optimization
- **Query plan analysis** with EXPLAIN ANALYZE
- **Index usage monitoring** and statistics
- **Performance benchmarking** before/after optimization
- **Materialized views** for complex aggregations

### Transaction Performance
- **Concurrent booking** handling
- **Lock timeout** management
- **Deadlock prevention** strategies
- **Performance monitoring** and analysis

## 🧪 Testing & Validation

### Database Testing
- **Transaction rollback** scenarios
- **Concurrent access** simulation
- **Data integrity** validation
- **Performance benchmarking**

### Application Testing
- **Form validation** and error handling
- **API endpoint** testing
- **User interface** functionality
- **Integration testing**

## 📈 Performance Metrics

### Database Performance
- **Query execution time** optimization
- **Index usage** efficiency
- **Concurrent transaction** handling
- **Memory usage** optimization

### Application Performance
- **Page load times** optimization
- **API response times** monitoring
- **User experience** improvements
- **Scalability** considerations

## 🔍 Advanced Features

### Graph Theory Integration
- **Dijkstra's algorithm** implementation
- **Network analysis** tools
- **Centrality measures** calculation
- **Path optimization** algorithms

### Real-time Updates
- **Automatic bed availability** updates
- **Booking status** synchronization
- **Audit trail** maintenance
- **Data consistency** enforcement

### Security Features
- **Input validation** and sanitization
- **SQL injection** prevention
- **Data integrity** constraints
- **Error handling** and logging

## 🚀 Deployment Considerations

### Production Setup
- **Environment variables** configuration
- **Database connection** pooling
- **Error logging** and monitoring
- **Performance optimization**

### Scalability
- **Database indexing** optimization
- **Query performance** tuning
- **Caching strategies** implementation
- **Load balancing** considerations

## 📚 Educational Value

This project demonstrates:
- **Advanced database design** principles
- **Performance optimization** techniques
- **Transaction management** best practices
- **Graph theory** applications
- **Web development** with Flask
- **Full-stack** application architecture

## 🤝 Contributing

This is an educational project demonstrating advanced database concepts. Feel free to:
- Study the code and database design
- Experiment with the system
- Extend functionality
- Learn from the implementation

## 📄 License

This project is for educational purposes and demonstrates advanced database management concepts.

---

**Built with ❤️ using Flask, PostgreSQL, and advanced database techniques**
