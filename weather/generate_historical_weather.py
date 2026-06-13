import csv
import random
import os
import time
from datetime import datetime, timedelta
import pandas as pd
from deltalake import write_deltalake
from deltalake import DeltaTable

# Configure MinIO connection for deltalake (local stack)
os.environ['AWS_ACCESS_KEY_ID'] = 'minioadmin'
os.environ['AWS_SECRET_ACCESS_KEY'] = 'minioadmin'
os.environ['AWS_ENDPOINT_URL'] = 'http://localhost:9000'
os.environ['AWS_S3_ALLOW_HTTP'] = 'true'
os.environ['AWS_S3_FORCE_PATH_STYLE'] = 'true'

# Climate profiles (same as generate_weather_seed.py)
climate_profiles = {
    "Cairo & Giza": {"avg_temp": 32, "rain_chance": 0.02, "wind": 15},
    "Luxor": {"avg_temp": 41, "rain_chance": 0.00, "wind": 10},
    "Aswan & Abu Simbel": {"avg_temp": 43, "rain_chance": 0.00, "wind": 12},
    "Nile Valley": {"avg_temp": 38, "rain_chance": 0.00, "wind": 11},
    "Alexandria": {"avg_temp": 26, "rain_chance": 0.15, "wind": 25},
    "Red Sea Coast": {"avg_temp": 35, "rain_chance": 0.01, "wind": 22},
    "Sinai Peninsula": {"avg_temp": 34, "rain_chance": 0.03, "wind": 18},
    "Western Desert": {"avg_temp": 39, "rain_chance": 0.00, "wind": 20},
    "Mediterranean Coast & Delta": {"avg_temp": 27, "rain_chance": 0.10, "wind": 24},
    "Fayoum Oasis": {"avg_temp": 33, "rain_chance": 0.01, "wind": 14}
}

script_dir = os.path.dirname(os.path.abspath(__file__))
site_csv = os.path.join(script_dir, '..', 'dbt', 'seeds', 'site.csv')
sites = []
with open(site_csv, 'r') as f:
    for row in csv.DictReader(f):
        sites.append({'site_id': row['site_id'], 'region': row['region']})

start_date = datetime(2016, 1, 1)
end_date = datetime(2026, 6, 9)
delta_path = "s3a://core/fact_weather_history"
storage_options = {
    'AWS_ACCESS_KEY_ID': 'minioadmin',
    'AWS_SECRET_ACCESS_KEY': 'minioadmin',
    'AWS_ENDPOINT_URL': 'http://localhost:9000',
    'AWS_S3_ALLOW_HTTP': 'true',
    'AWS_S3_FORCE_PATH_STYLE': 'true'
}
try:
    DeltaTable(delta_path, storage_options=storage_options)
except Exception:
    pass # Table doesn't exist, will be created on first write

batch_size_days = 30
current_date = start_date
batch_data = []
total_rows = 0

print(f"Starting generation from {start_date.date()} to {end_date.date()}")
start_time = time.time()

while current_date <= end_date:
    day_start = current_date
    for site in sites:
        region = site['region']
        climate = climate_profiles.get(region, {"avg_temp": 30, "rain_chance": 0.05, "wind": 15})
        for hour in range(24):
            weather_hour = current_date.replace(hour=hour, minute=0, second=0, microsecond=0)
            weather_id = f"{site['site_id']}_{weather_hour.strftime('%Y%m%d%H')}"
            temp = climate['avg_temp'] + random.uniform(-5, 5)
            precip = 0.0
            if random.random() < climate['rain_chance']:
                precip = random.uniform(0.1, 10.0)
            wind = max(0, climate['wind'] + random.uniform(-5, 5))
            humidity = random.uniform(20, 90)
            batch_data.append({
                'weather_id': weather_id,
                'site_id': site['site_id'],
                'weather_hour': weather_hour.strftime('%Y-%m-%d %H:%M:%S'),
                'temperature_celsius': round(temp, 1),
                'precipitation_mm': round(precip, 2),
                'wind_speed_kmh': round(wind, 1),
                'humidity_percent': round(humidity, 0)
            })

    current_date += timedelta(days=1)
    total_rows += len(sites) * 24

    if (current_date - day_start).days >= batch_size_days or current_date > end_date:
        df = pd.DataFrame(batch_data)
        mode = 'append' if (current_date - start_date).days > batch_size_days else 'overwrite'
        import pyarrow as pa
        table = pa.Table.from_pandas(df)
        write_deltalake(delta_path, table, mode=mode, storage_options=storage_options)
        print(f"Written {len(batch_data)} rows for days up to {current_date - timedelta(days=1)}")
        batch_data = []
        elapsed = time.time() - start_time
        rate = total_rows / elapsed if elapsed > 0 else 0
        print(f"Total rows so far: {total_rows}, avg rows/sec: {rate:.0f}")

print(f"Generation complete. Total rows: {total_rows}")
