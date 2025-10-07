# Hostel Management System - Complete Setup Guide

This guide will walk you through setting up and running the Hostel Management System from scratch.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Environment Setup](#environment-setup)
3. [Database Setup](#database-setup)
4. [Application Setup](#application-setup)
5. [Running the Application](#running-the-application)
6. [Troubleshooting](#troubleshooting)

## Prerequisites

Before starting, ensure you have the following installed:

### Required Software
- **Python 3.8+** - Download from [python.org](https://www.python.org/downloads/)
- **PostgreSQL 12+** - Download from [postgresql.org](https://www.postgresql.org/download/)
- **Git** (optional) - For version control

### Verify Installation
```bash
# Check Python version
python --version

# Check PostgreSQL version
psql --version
```

## Environment Setup

### Step 1: Clone/Download the Project
```bash
# If using Git
git clone <repository-url>
cd hostel_management

# Or extract the project files to a directory
```

### Step 2: Create Virtual Environment
```bash
# Create virtual environment
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate

# On macOS/Linux:
source venv/bin/activate
```

### Step 3: Install Dependencies
```bash
# Install required packages
pip install -r requirements.txt
```

### Step 4: Configure Environment Variables
The project includes an `env.example` file. Copy it to create your `.env` file:

```bash
# Copy the example environment file
copy env.example .env
```

**Important:** Edit the `.env` file with your actual database credentials:

```env
# Database Configuration
DB_HOST=localhost
DB_NAME=hostel_db
DB_USER=postgres
DB_PASSWORD=your_actual_password_here
DB_PORT=5432

# Security (change this!)
SECRET_KEY=your-secret-key-here-change-in-production
```

## Database Setup

### Step 1: Create PostgreSQL Database
```bash
# Connect to PostgreSQL as superuser
psql -U postgres

# Create database
CREATE DATABASE hostel_db;

# Create user (optional, if you want a dedicated user)
CREATE USER hostel_user WITH PASSWORD 'your_password';
GRANT ALL PRIVILEGES ON DATABASE hostel_db TO hostel_user;

# Exit PostgreSQL
\q
```

### Step 2: Execute SQL Files in Order

The SQL files must be executed in the correct order. Here's the sequence:

#### 2.1: Schema Creation
```bash
# Execute the main schema
psql -U postgres -d hostel_db -f sql/00_schema.sql
```

#### 2.2: Seed Data
```bash
# Insert initial data
psql -U postgres -d hostel_db -f sql/01_seed.sql
```

#### 2.3: Indexes
```bash
# Create database indexes for performance
psql -U postgres -d hostel_db -f sql/02_indexes.sql
```

#### 2.4: Triggers and Procedures
```bash
# Create triggers and stored procedures
psql -U postgres -d hostel_db -f sql/03_triggers_procs.sql
```

#### 2.5: Transaction Tests (Optional)
```bash
# Run transaction tests (optional)
psql -U postgres -d hostel_db -f sql/04_transactions_tests.sql
```

#### 2.6: Optimization Examples (Optional)
```bash
# Run optimization examples (optional)
psql -U postgres -d hostel_db -f sql/05_optimization_examples.sql
```

#### 2.7: Graph Data (Optional)
```bash
# Create graph relationships (optional)
psql -U postgres -d hostel_db -f sql/06_graph.sql
```

### Step 3: Verify Database Setup
```bash
# Connect to database and verify tables
psql -U postgres -d hostel_db

# List all tables
\dt

# Check if data was inserted
SELECT COUNT(*) FROM students;
SELECT COUNT(*) FROM hostels;
SELECT COUNT(*) FROM rooms;

# Exit
\q
```

## Application Setup

### Step 1: Verify Environment
```bash
# Make sure virtual environment is activated
# You should see (venv) in your command prompt

# Check if all dependencies are installed
pip list
```

### Step 2: Test Database Connection
```bash
# Test the database connection
python -c "from app.models import DatabaseManager; db = DatabaseManager(); print('Database connection successful!')"
```

## Running the Application

### Step 1: Start the Flask Application
```bash
# Make sure you're in the project root directory
# And virtual environment is activated

# Run the application
python run.py
```

### Step 2: Access the Application
Open your web browser and navigate to:
```
http://127.0.0.1:5000
```

### Step 3: Default Login Credentials
The system comes with pre-configured test data. You can use these credentials:

**Manager Login:**
- Username: `admin`
- Password: `admin123`

**Student Login:**
- Username: `student1`
- Password: `password123`

## Application Features

Once running, you can:

1. **View Hostels** - Browse available hostels
2. **View Rooms** - See room details and availability
3. **Make Bookings** - Reserve rooms (student login required)
4. **View Bookings** - Check booking history
5. **Analytics** - View occupancy graphs and statistics

## Troubleshooting

### Common Issues and Solutions

#### 1. Database Connection Error
```
Error: could not connect to server
```
**Solution:**
- Ensure PostgreSQL is running
- Check database credentials in `.env` file
- Verify database exists: `psql -U postgres -l`

#### 2. Module Not Found Error
```
ModuleNotFoundError: No module named 'flask'
```
**Solution:**
- Activate virtual environment: `venv\Scripts\activate`
- Install dependencies: `pip install -r requirements.txt`

#### 3. Port Already in Use
```
Address already in use
```
**Solution:**
- Change port in `.env` file: `FLASK_PORT=5001`
- Or kill process using port 5000

#### 4. SQL File Execution Error
```
ERROR: relation "table_name" does not exist
```
**Solution:**
- Execute SQL files in correct order
- Check if previous files executed successfully

#### 5. Permission Denied
```
Permission denied for table
```
**Solution:**
- Ensure database user has proper permissions
- Grant privileges: `GRANT ALL PRIVILEGES ON DATABASE hostel_db TO your_user;`

### Debug Mode
To enable debug mode for development:
```env
FLASK_DEBUG=True
FLASK_ENV=development
```

### Logs and Monitoring
- Check console output for error messages
- Enable Flask logging for detailed debugging
- Monitor PostgreSQL logs for database issues

## Production Deployment

For production deployment:

1. **Change Secret Key:**
   ```env
   SECRET_KEY=your-very-long-random-secret-key-here
   ```

2. **Disable Debug Mode:**
   ```env
   FLASK_DEBUG=False
   FLASK_ENV=production
   ```

3. **Use Production Database:**
   - Set up proper PostgreSQL configuration
   - Use connection pooling
   - Enable SSL connections

4. **Use Production WSGI Server:**
   ```bash
   pip install gunicorn
   gunicorn -w 4 -b 0.0.0.0:5000 run:app
   ```

## File Structure

```
hostel_management/
├── app/                    # Flask application
│   ├── __init__.py        # App factory
│   ├── models.py          # Database models
│   ├── routes.py          # URL routes
│   ├── static/            # CSS, JS, images
│   └── templates/         # HTML templates
├── sql/                   # Database scripts
│   ├── 00_schema.sql      # Database schema
│   ├── 01_seed.sql        # Initial data
│   ├── 02_indexes.sql     # Database indexes
│   ├── 03_triggers_procs.sql # Triggers & procedures
│   ├── 04_transactions_tests.sql # Transaction tests
│   ├── 05_optimization_examples.sql # Optimization
│   └── 06_graph.sql       # Graph relationships
├── venv/                  # Virtual environment
├── .env                   # Environment variables
├── env.example            # Environment template
├── requirements.txt       # Python dependencies
├── run.py                 # Application entry point
└── README.md              # Project documentation
```

## Support

If you encounter issues:

1. Check this guide first
2. Verify all prerequisites are installed
3. Check database connection
4. Review error messages in console
5. Ensure SQL files executed in correct order

## Next Steps

After successful setup:

1. Explore the application features
2. Customize the database schema if needed
3. Add your own hostels and rooms
4. Configure user authentication
5. Deploy to production server

---

**Note:** This is a development setup. For production deployment, additional security measures and configurations are required.

