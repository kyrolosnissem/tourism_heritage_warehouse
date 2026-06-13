import json
import random
import time
import datetime
import string
import os
import csv
from kafka import KafkaProducer

KAFKA_BROKER = 'localhost:29092'
TOPIC = 'gate-scans'

# Read site IDs once
site_ids = []
script_dir = os.path.dirname(os.path.abspath(__file__))
csv_path = os.path.join(script_dir, '..', 'dbt', 'seeds', 'site.csv')
with open(csv_path, 'r') as f:
    for row in csv.DictReader(f):
        site_ids.append(row['site_id'])

def generate_random_barcode():
    return f"TKT-{''.join(random.choices(string.ascii_uppercase + string.digits, k=8))}"

def generate_message(site_id, scan_timestamp, scan_status="SUCCESS"):
    return {
        "ticket_barcode": generate_random_barcode(),
        "site_id": site_id,
        "scan_timestamp": scan_timestamp.strftime('%Y-%m-%d %H:%M:%S'),
        "scan_status": scan_status,
        "device_id": f"DEVICE_{random.randint(1, 20)}"
    }

def send_messages(producer, messages):
    for msg in messages:
        producer.send(TOPIC, value=msg)
        time.sleep(0.01)

def main():
    producer = KafkaProducer(
        bootstrap_servers=KAFKA_BROKER,
        value_serializer=lambda v: json.dumps(v).encode('utf-8')
    )
    print("Starting Heritage Lakehouse Demo Simulation (continuous)")
    print("=" * 50)
    try:
        while True:
            # Phase 1: Normal stream (30 seconds) – current timestamps
            print("Phase 1: Normal stream for 30 seconds")
            start_time = time.time()
            count = 0
            while time.time() - start_time < 30:
                current_time = datetime.datetime.now()
                site_id = random.choice(site_ids)
                scan_status = "SUCCESS" if random.random() < 0.95 else "FAILED"
                producer.send(TOPIC, value=generate_message(site_id, current_time, scan_status))
                count += 1
                time.sleep(random.uniform(0.1, 0.5))
            print(f"Sent {count} normal messages")

            # Phase 2: Outage (10 seconds silence)
            print("\nPhase 2: Outage - 10 seconds silence")
            time.sleep(10)

            # Phase 3: Backlog (500 messages from last 6 hours – rolling window)
            print("\nPhase 3: Flood 500 backlog messages (last 6 hours)")
            backlog = []
            now = datetime.datetime.now()
            backfill_start = now - datetime.timedelta(hours=6)
            for i in range(500):
                site_id = random.choice(site_ids)
                scan_status = "SUCCESS" if random.random() < 0.95 else "FAILED"
                # Random offset within last 6 hours
                offset_seconds = random.randint(0, 21600)
                ts = backfill_start + datetime.timedelta(seconds=offset_seconds)
                backlog.append(generate_message(site_id, ts, scan_status))
            send_messages(producer, backlog)
            print(f"Sent {len(backlog)} backlog messages")

            # Phase 4: Corrupt messages (null barcode)
            print("\nPhase 4: Sending 5 corrupt messages")
            corrupt = []
            for i in range(5):
                site_id = random.choice(site_ids)
                msg = generate_message(site_id, datetime.datetime.now(), "SUCCESS")
                msg["ticket_barcode"] = None
                corrupt.append(msg)
            send_messages(producer, corrupt)
            print(f"Sent {len(corrupt)} corrupt messages")

            producer.flush()
            print("\nCycle complete. Waiting 5 seconds...\n")
            time.sleep(5)
    except KeyboardInterrupt:
        print("\nStopping producer.")
    finally:
        producer.close()

if __name__ == "__main__":
    main()