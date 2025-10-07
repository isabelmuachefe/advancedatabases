# Hostel Management System Flask Application
# Main application factory

from flask import Flask
import click
from pathlib import Path
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

def create_app():
    """Application factory pattern"""
    app = Flask(__name__)
    
    # Configuration
    # SECRET_KEY optional: auto-generate a temporary one if not provided (suitable for dev only)
    app.config['SECRET_KEY'] = os.environ.get('SECRET_KEY') or os.urandom(24).hex()
    # Prefer single DATABASE_URL; fallback to a sane default
    app.config['DATABASE_URL'] = os.environ.get('DATABASE_URL', 'postgresql://localhost/hostel_db')
    
    # Register blueprints
    from app.routes import main
    app.register_blueprint(main)
    
    # CLI command to initialize database
    @app.cli.command("init-db")
    @click.option("--with-seed", is_flag=True, default=False, help="Also load seed data")
    def init_db(with_seed: bool):
        """Initialize the PostgreSQL database schema, procedures, and optional seed data."""
        try:
            from app.models import db_manager

            project_root = Path(__file__).resolve().parents[1]
            sql_dir = project_root / "sql"

            schema_file = sql_dir / "00_schema.sql"
            procs_file = sql_dir / "03_triggers_procs.sql"
            seed_file = sql_dir / "01_seed.sql"

            for sql_path in [schema_file, procs_file]:
                if sql_path.exists():
                    click.echo(f"Applying {sql_path.name}...")
                    db_manager.execute_script(sql_path.read_text(encoding="utf-8"))
                else:
                    click.echo(f"Warning: {sql_path} not found")

            if with_seed and seed_file.exists():
                click.echo(f"Loading seed data from {seed_file.name}...")
                db_manager.execute_script(seed_file.read_text(encoding="utf-8"))

            click.echo("Database initialization complete.")
        except Exception as e:
            click.echo(f"Error initializing database: {e}")
            raise SystemExit(1)

    return app
