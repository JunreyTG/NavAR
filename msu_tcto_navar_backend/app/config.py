import os
from pathlib import Path
from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parent.parent
load_dotenv(ROOT / '.env')
DATABASE_URL = os.getenv('DATABASE_URL', f"sqlite:///{ROOT / 'campus_data.db'}")
APP_NAME = os.getenv('APP_NAME', 'MSU-TCTO NavAR Backend API')
CORS_ORIGINS = [s.strip() for s in os.getenv('CORS_ORIGINS', '*').split(',') if s.strip()]
