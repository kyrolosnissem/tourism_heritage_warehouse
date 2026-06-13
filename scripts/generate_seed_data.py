"""Generate postgres/init.sql and dbt/seeds/seasonal_patterns.csv."""
import csv
import os
import random
from datetime import datetime, timedelta

random.seed(42)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
csv_path = os.path.join(ROOT, "dbt", "seeds", "site.csv")

sites = []
site_names = {}
with open(csv_path, newline="", encoding="utf-8") as f:
    for row in csv.DictReader(f):
        sites.append(row["site_id"])
        site_names[row["site_id"]] = row["site_name"]

first_names = [
    "Ahmed", "Fatma", "Omar", "Nour", "Youssef", "Layla", "Hassan", "Mariam",
    "Karim", "Dina", "Samir", "Heba", "Tarek", "Salma", "Amr", "Nadia",
]
last_names = [
    "Hassan", "Ali", "Ibrahim", "Farouk", "Nasser", "Saad", "Mahmoud",
    "Khalil", "Rashad", "Mansour", "Zaki", "Fathy",
]
nationalities = [
    "Egyptian", "British", "German", "French", "American", "Chinese",
    "Japanese", "Italian", "Spanish", "Russian", "Saudi", "Emirati",
]
platforms = ["Google", "TripAdvisor", "Booking.com"]
statuses = ["CONFIRMED", "CANCELLED", "PENDING"]
event_types = [
    "Cultural Festival", "Night Tour", "Archaeology Lecture",
    "Sound & Light Show", "Heritage Walk", "Exhibition Opening",
]
review_snippets = [
    "Absolutely breathtaking heritage site with excellent guides.",
    "Crowded during peak hours but worth the early morning visit.",
    "Well organized ticketing and informative displays throughout.",
    "Stunning architecture and rich history at every corner.",
    "Facilities could be improved but the experience was memorable.",
    "One of the best cultural visits in Egypt highly recommended.",
    "Guide was knowledgeable and passionate about local history.",
    "Hot weather in summer plan your visit at sunrise.",
    "Perfect for families with engaging exhibits for children.",
    "Outstanding preservation efforts visible across the complex.",
]


def esc(s: str) -> str:
    return s.replace("'", "''")


def rand_ts(days_back: int = 365) -> str:
    base = datetime(2025, 5, 1)
    delta = timedelta(
        days=random.randint(0, days_back),
        hours=random.randint(8, 20),
        minutes=random.randint(0, 59),
    )
    return (base + delta).strftime("%Y-%m-%d %H:%M:%S")


def build_init_sql() -> str:
    lines = [
        "-- Heritage source database seed data",
        "-- Egyptian tourism OLTP tables for Debezium CDC",
        "",
        "CREATE TABLE bookings (",
        "  booking_id SERIAL PRIMARY KEY,",
        "  site_id VARCHAR,",
        "  visitor_name VARCHAR,",
        "  booking_date TIMESTAMP,",
        "  num_visitors INT,",
        "  total_amount_egp NUMERIC,",
        "  status VARCHAR CHECK (status IN ('CONFIRMED','CANCELLED','PENDING'))",
        ");",
        "",
    ]
    for i in range(50):
        sid = sites[i % len(sites)]
        name = f"{random.choice(first_names)} {random.choice(last_names)}"
        nv = random.randint(1, 6)
        price = round(random.uniform(150, 2500) * nv, 2)
        st = random.choices(statuses, weights=[70, 15, 15])[0]
        lines.append(
            f"INSERT INTO bookings (site_id, visitor_name, booking_date, num_visitors, "
            f"total_amount_egp, status) VALUES ('{sid}', '{esc(name)}', '{rand_ts()}', "
            f"{nv}, {price}, '{st}');"
        )

    lines.extend([
        "",
        "CREATE TABLE events (",
        "  event_id SERIAL PRIMARY KEY,",
        "  site_id VARCHAR,",
        "  event_name VARCHAR,",
        "  event_date TIMESTAMP,",
        "  capacity INT,",
        "  ticket_price_egp NUMERIC,",
        "  event_type VARCHAR",
        ");",
        "",
    ])
    event_names = [
        "Sunrise Heritage Tour", "Pharaoh Night Experience", "Nile Sunset Gala",
        "Temple Lights Festival", "Ancient Egypt Workshop", "UNESCO Heritage Day",
    ]
    for i in range(50):
        sid = sites[(i * 3) % len(sites)]
        site_label = site_names[sid].split("(")[0].strip()[:40]
        en = f"{random.choice(event_names)} at {site_label}"
        cap = random.choice([80, 120, 200, 350, 500, 800])
        price = round(random.uniform(200, 3500), 2)
        et = random.choice(event_types)
        future_days = random.randint(-30, 180)
        ts = (
            datetime(2025, 6, 1)
            + timedelta(days=future_days, hours=random.randint(10, 21))
        ).strftime("%Y-%m-%d %H:%M:%S")
        lines.append(
            f"INSERT INTO events (site_id, event_name, event_date, capacity, "
            f"ticket_price_egp, event_type) VALUES ('{sid}', '{esc(en)}', '{ts}', "
            f"{cap}, {price}, '{esc(et)}');"
        )

    lines.extend([
        "",
        "CREATE TABLE reviews (",
        "  review_id SERIAL PRIMARY KEY,",
        "  site_id VARCHAR,",
        "  rating INT CHECK (rating BETWEEN 1 AND 5),",
        "  review_text VARCHAR,",
        "  review_date TIMESTAMP,",
        "  platform VARCHAR CHECK (platform IN ('Google','TripAdvisor','Booking.com'))",
        ");",
        "",
    ])
    for i in range(50):
        sid = sites[(i * 5) % len(sites)]
        rating = random.choices([1, 2, 3, 4, 5], weights=[3, 7, 15, 35, 40])[0]
        text = esc(random.choice(review_snippets))
        plat = random.choice(platforms)
        lines.append(
            f"INSERT INTO reviews (site_id, rating, review_text, review_date, platform) "
            f"VALUES ('{sid}', {rating}, '{text}', '{rand_ts()}', '{plat}');"
        )

    lines.extend([
        "",
        "CREATE TABLE visitor_logs (",
        "  log_id SERIAL PRIMARY KEY,",
        "  site_id VARCHAR,",
        "  visitor_id VARCHAR,",
        "  visit_date TIMESTAMP,",
        "  nationality VARCHAR,",
        "  group_size INT",
        ");",
        "",
    ])
    for i in range(50):
        sid = sites[(i * 7) % len(sites)]
        vid = f"VIS-{random.randint(10000000, 99999999)}"
        nat = random.choice(nationalities)
        gs = random.randint(1, 8)
        lines.append(
            f"INSERT INTO visitor_logs (site_id, visitor_id, visit_date, nationality, "
            f"group_size) VALUES ('{sid}', '{vid}', '{rand_ts()}', '{nat}', {gs});"
        )

    return "\n".join(lines) + "\n"


def build_seasonal_csv() -> str:
    months = [
        (1, "January"), (2, "February"), (3, "March"), (4, "April"),
        (5, "May"), (6, "June"), (7, "July"), (8, "August"),
        (9, "September"), (10, "October"), (11, "November"), (12, "December"),
    ]
    peak_months = {10, 11, 12, 1, 2, 3, 4}
    rows = [
        "site_id,month_number,month_name,expected_visitors,peak_season_flag,avg_revenue_egp"
    ]
    for idx, sid in enumerate(sites):
        site_factor = 0.85 + (idx % 17) * 0.02
        for mnum, mname in months:
            peak = mnum in peak_months
            if peak:
                ev = int((800 + (idx * 7 + mnum * 11) % 700) * site_factor)
                rev = int((400000 + (idx * 1300 + mnum * 4200) % 350000) * site_factor)
                flag = "true"
            else:
                ev = int((200 + (idx * 5 + mnum * 9) % 300) * site_factor)
                rev = int((100000 + (idx * 900 + mnum * 3100) % 150000) * site_factor)
                flag = "false"
            rows.append(f"{sid},{mnum},{mname},{ev},{flag},{rev}")
    return "\n".join(rows) + "\n"


def main() -> None:
    init_path = os.path.join(ROOT, "postgres", "init.sql")
    seasonal_path = os.path.join(ROOT, "dbt", "seeds", "seasonal_patterns.csv")
    os.makedirs(os.path.dirname(init_path), exist_ok=True)
    with open(init_path, "w", encoding="utf-8") as f:
        f.write(build_init_sql())
    with open(seasonal_path, "w", encoding="utf-8") as f:
        f.write(build_seasonal_csv())
    print(f"Wrote {init_path}")
    print(f"Wrote {seasonal_path}")


if __name__ == "__main__":
    main()
