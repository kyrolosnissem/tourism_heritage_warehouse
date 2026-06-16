import psycopg2
import time
import random
import signal
import sys
from datetime import datetime, timedelta
from faker import Faker

from constants import NATIONALITIES

fake = Faker()

DB_CONFIG = {
    "host": "localhost",
    "port": 5433,
    "database": "heritage_source",
    "user": "heritage",
    "password": "heritage"
}

SITE_IDS = [f"SITE_{i:03d}" for i in range(1, 69)]

PLATFORMS = ['Google', 'TripAdvisor', 'Booking.com']
EVENT_NAMES = [
    "Sound and Light Show", "Pharaoh's Festival", "Nile River Concert",
    "Ancient Wonders Exhibition", "Desert Safari Gala", "Heritage Symposium",
    "Mediterranean Food Festival", "Pyramid Lights Night"
]
EVENT_TYPES = ['Festival', 'Exhibition', 'Conference', 'Concert']

def get_db_connection():
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        return conn
    except Exception as e:
        print(f"Error connecting to database: {e}")
        sys.exit(1)

def signal_handler(sig, frame):
    print("\nStopping CDC inserter...")
    sys.exit(0)

signal.signal(signal.SIGINT, signal_handler)

def insert_data():
    conn = get_db_connection()
    cur = conn.cursor()

    print(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] Starting CDC Inserter loop...")

    try:
        while True:
            now = datetime.now()
            timestamp_str = now.strftime('%Y-%m-%d %H:%M:%S')

            site_id = random.choice(SITE_IDS)
            visitor_name = fake.name()
            num_visitors = random.randint(1, 10)
            total_amount = float(random.randint(500, 50000))
            cur.execute(
                "INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, total_amount_egp, status) VALUES (%s, %s, %s, %s, %s, %s)",
                (site_id, visitor_name, now, num_visitors, total_amount, 'CONFIRMED')
            )
            print(f"[{timestamp_str}] Inserted Booking: {visitor_name} at {site_id}")

            site_id = random.choice(SITE_IDS)
            rating = random.randint(1, 5)
            review_text = fake.sentence(nb_words=10)
            platform = random.choice(PLATFORMS)
            cur.execute(
                "INSERT INTO reviews (site_id, rating, review_text, review_date, platform) VALUES (%s, %s, %s, %s, %s)",
                (site_id, rating, review_text, now, platform)
            )
            print(f"[{timestamp_str}] Inserted Review: {rating} stars on {platform} for {site_id}")

            site_id = random.choice(SITE_IDS)
            event_name = random.choice(EVENT_NAMES)
            event_date = now + timedelta(days=random.randint(1, 30))
            capacity = random.randint(100, 5000)
            price = random.randint(50, 2000)
            event_type = random.choice(EVENT_TYPES)
            cur.execute(
                "INSERT INTO events (site_id, event_name, event_date, capacity, ticket_price_egp, event_type) VALUES (%s, %s, %s, %s, %s, %s)",
                (site_id, event_name, event_date, capacity, price, event_type)
            )
            print(f"[{timestamp_str}] Inserted Event: {event_name} ({event_type}) at {site_id}")

            conn.commit()

            sleep_time = random.uniform(5, 10)
            time.sleep(sleep_time)

    except Exception as e:
        print(f"An error occurred: {e}")
        conn.rollback()
    finally:
        cur.close()
        conn.close()

if __name__ == "__main__":
    insert_data()
