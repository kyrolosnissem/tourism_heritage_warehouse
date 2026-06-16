import csv
import random
import argparse
import os
from datetime import datetime

FIELDNAMES = [
    'weather_id', 'site_id', 'weather_hour', 'temperature_celsius',
    'precipitation_mm', 'wind_speed_kmh', 'humidity_percent',
]


def load_existing_rows(output_file: str) -> list[dict]:
    if not os.path.exists(output_file):
        return []
    with open(output_file, 'r', newline='') as f:
        return list(csv.DictReader(f))


def main():
    parser = argparse.ArgumentParser(description="Generate weather seed data for a specific date.")
    parser.add_argument("--date", type=str, default=datetime.now().strftime("%Y-%m-%d"),
                        help="Target date in YYYY-MM-DD format (default: today)")
    parser.add_argument("--check-existing", action="store_true",
                        help="Skip generation if data for the date already exists in the CSV")
    args = parser.parse_args()

    try:
        target_date = datetime.strptime(args.date, "%Y-%m-%d")
    except ValueError:
        print(f"Error: Invalid date format '{args.date}'. Use YYYY-MM-DD.")
        return

    script_dir = os.path.dirname(os.path.abspath(__file__))
    output_file = os.path.normpath(os.path.join(script_dir, '..', 'dbt', 'seeds', 'fact_weather_history.csv'))
    site_csv = os.path.normpath(os.path.join(script_dir, '..', 'dbt', 'seeds', 'site.csv'))

    existing_rows = load_existing_rows(output_file)
    if args.check_existing:
        for row in existing_rows:
            if row.get('weather_hour', '').startswith(target_date.strftime("%Y-%m-%d")):
                print(f"Weather data for {args.date} already exists in {output_file}. Skipping.")
                return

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

    sites = []
    if not os.path.exists(site_csv):
        print(f"Error: site.csv not found at {site_csv}")
        return

    with open(site_csv, 'r') as f:
        reader = csv.DictReader(f)
        for row in reader:
            sites.append({'site_id': row['site_id'], 'region': row['region']})

    new_ids = set()
    weather_data = []
    for site in sites:
        region = site['region']
        climate = climate_profiles.get(region, {"avg_temp": 30, "rain_chance": 0.05, "wind": 15})

        for hour in range(24):
            current_time = target_date.replace(hour=hour, minute=0, second=0, microsecond=0)
            weather_id = f"{site['site_id']}_{current_time.strftime('%Y%m%d%H')}"
            new_ids.add(weather_id)

            temp_variation = random.uniform(-5, 5)
            temperature_celsius = climate['avg_temp'] + temp_variation

            precipitation_mm = 0.0
            if random.random() < climate['rain_chance']:
                precipitation_mm = random.uniform(0.1, 10.0)

            wind_speed_kmh = max(0, climate['wind'] + random.uniform(-5, 5))
            humidity_percent = random.uniform(20, 90)

            weather_data.append({
                'weather_id': weather_id,
                'site_id': site['site_id'],
                'weather_hour': current_time.strftime('%Y-%m-%d %H:%M:%S'),
                'temperature_celsius': round(temperature_celsius, 1),
                'precipitation_mm': round(precipitation_mm, 2),
                'wind_speed_kmh': round(wind_speed_kmh, 1),
                'humidity_percent': round(humidity_percent, 0)
            })

    retained_rows = [row for row in existing_rows if row.get('weather_id') not in new_ids]
    combined_rows = retained_rows + weather_data

    with open(output_file, 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=FIELDNAMES)
        writer.writeheader()
        writer.writerows(combined_rows)

    print(
        f"Generated {len(weather_data)} weather records for {args.date} "
        f"across {len(sites)} sites ({len(combined_rows)} total rows in seed)."
    )


if __name__ == "__main__":
    main()
