#!/usr/bin/env python3
import json
import time
import random
from datetime import datetime
from kafka import KafkaProducer
from faker import Faker

fake = Faker()
KAFKA_BROKER = 'localhost:29092'
TOPIC = 'tourism.visitor_checkins'

def produce_checkins(producer: KafkaProducer) -> None:
    site_id = f"SITE_{random.randint(1, 68):03d}"
    checkin = {
        'checkin_id': fake.uuid4(),
        'site_id': site_id,
        'visitor_id': fake.uuid4(),
        'checkin_timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
        'nationality': fake.country(),
        'group_size': random.randint(1, 10),
        'entry_type': random.choice(['ticket', 'pass', 'group'])
    }
    producer.send(TOPIC, json.dumps(checkin).encode('utf-8'))
    print(f"Sent check-in to {checkin['site_id']}")

def main():
    producer = KafkaProducer(bootstrap_servers=KAFKA_BROKER)
    print("Tourism Producer started. Sending visitor check-ins every 2 seconds...")
    try:
        while True:
            produce_checkins(producer)
            time.sleep(2)
    except KeyboardInterrupt:
        print("Stopping producer.")
    finally:
        producer.close()

if __name__ == '__main__':
    main()
