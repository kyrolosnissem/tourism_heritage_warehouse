from config import get_spark_session
from pyspark.sql.functions import col, current_timestamp, from_unixtime, hour, to_date, unix_timestamp, from_json
from pyspark.sql.types import StructType, StructField, StringType, IntegerType, DoubleType, TimestampType
import time

# Initialize Spark Session with Delta Lake support
spark = get_spark_session('HeritageLakehouse-TurnstileIngestion')

# Define Kafka schema - scan_timestamp comes as STRING, cast after parsing
schema = StructType([
    StructField("ticket_barcode", StringType(), True),
    StructField("site_id", StringType(), True),
    StructField("scan_timestamp", StringType(), True),
    StructField("scan_status", StringType(), True),
    StructField("device_id", StringType(), True)
])

# Read from Kafka with micro-batch processing
kafka_df = spark \
    .readStream \
    .format("kafka") \
    .option("kafka.bootstrap.servers", "kafka:9092") \
    .option("subscribe", "gate-scans") \
    .option("failOnDataLoss", "false") \
    .option("startingOffsets", "earliest") \
    .option("maxOffsetsPerTrigger", "1000") \
    .load()

# Parse JSON from Kafka value
parsed_df = kafka_df.select(from_json(col("value").cast("string"), schema).alias("data")) \
    .select("data.*")

# Add ingestion timestamp
with_ingestion_ts = parsed_df.withColumn("ingestion_timestamp", current_timestamp())

# Transform scan_timestamp from string to timestamp
transformed_df = with_ingestion_ts.withColumn(
    "scan_timestamp_parsed", 
    from_unixtime(unix_timestamp(col("scan_timestamp"), "yyyy-MM-dd HH:mm:ss")).cast("timestamp")
)

# Filter valid and invalid rows
valid_df = transformed_df.filter(
    (col("ticket_barcode").isNotNull()) & 
    (col("site_id").isNotNull()) &
    (col("scan_timestamp_parsed").isNotNull())
)

invalid_df = transformed_df.filter(
    (col("ticket_barcode").isNull()) | 
    (col("site_id").isNull()) |
    (col("scan_timestamp_parsed").isNull())
)

# Write valid data to Delta Lake in core bucket
valid_query = valid_df.writeStream \
    .format("delta") \
    .option("path", "s3a://core/fact_gate_scans") \
    .option("checkpointLocation", "s3a://checkpoints/fact_gate_scans") \
    .option("mergeSchema", "true") \
    .outputMode("append") \
    .trigger(processingTime="15 seconds") \
    .start()

# Write invalid data to quarantine bucket
invalid_query = invalid_df.writeStream \
    .format("delta") \
    .option("path", "s3a://quarantine/bad_scans") \
    .option("checkpointLocation", "s3a://checkpoints/bad_scans") \
    .option("mergeSchema", "true") \
    .outputMode("append") \
    .trigger(processingTime="15 seconds") \
    .start()

# Wait for termination
valid_query.awaitTermination()
invalid_query.awaitTermination()