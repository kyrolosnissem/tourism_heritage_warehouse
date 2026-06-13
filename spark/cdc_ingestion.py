from pyspark.sql import SparkSession
from pyspark.sql.functions import col, current_timestamp, from_json, when, from_unixtime
from pyspark.sql.types import (
    StructType,
    StructField,
    StringType,
    IntegerType,
    LongType,
    DoubleType,
)

spark = SparkSession.builder \
    .appName("HeritageLakehouse-CDCIngestion") \
    .config("spark.jars.packages", "org.apache.spark:spark-sql-kafka-0-10_2.12:3.5.4,io.delta:delta-spark_2.12:3.1.0,org.apache.hadoop:hadoop-aws:3.3.4") \
    .config("spark.sql.extensions", "io.delta.sql.DeltaSparkSessionExtension") \
    .config("spark.sql.catalog.spark_catalog", "org.apache.spark.sql.delta.catalog.DeltaCatalog") \
    .config("spark.hadoop.fs.s3a.endpoint", "http://minio:9000") \
    .config("spark.hadoop.fs.s3a.access.key", "minioadmin") \
    .config("spark.hadoop.fs.s3a.secret.key", "minioadmin") \
    .config("spark.hadoop.fs.s3a.path.style.access", "true") \
    .getOrCreate()

TOPICS = [
    "heritage.public.bookings",
    "heritage.public.events",
    "heritage.public.reviews",
    "heritage.public.visitor_logs",
]

bookings_after = StructType([
    StructField("booking_id", LongType(), True),
    StructField("site_id", StringType(), True),
    StructField("visitor_name", StringType(), True),
    StructField("booking_date", LongType(), True),
    StructField("num_visitors", IntegerType(), True),
    StructField("total_amount_egp", DoubleType(), True),
    StructField("status", StringType(), True),
])

events_after = StructType([
    StructField("event_id", LongType(), True),
    StructField("site_id", StringType(), True),
    StructField("event_name", StringType(), True),
    StructField("event_date", LongType(), True),
    StructField("capacity", IntegerType(), True),
    StructField("ticket_price_egp", DoubleType(), True),
    StructField("event_type", StringType(), True),
])

reviews_after = StructType([
    StructField("review_id", LongType(), True),
    StructField("site_id", StringType(), True),
    StructField("rating", IntegerType(), True),
    StructField("review_text", StringType(), True),
    StructField("review_date", LongType(), True),
    StructField("platform", StringType(), True),
])

visitor_logs_after = StructType([
    StructField("log_id", LongType(), True),
    StructField("site_id", StringType(), True),
    StructField("visitor_id", StringType(), True),
    StructField("visit_date", LongType(), True),
    StructField("nationality", StringType(), True),
    StructField("group_size", IntegerType(), True),
])

TIMESTAMP_COLUMNS = {
    "heritage.public.bookings": ["booking_date"],
    "heritage.public.events": ["event_date"],
    "heritage.public.reviews": ["review_date"],
    "heritage.public.visitor_logs": ["visit_date"],
}


def micros_to_timestamp(df, column_name: str):
    return df.withColumn(
        column_name,
        when(
            col(column_name).isNotNull(),
            from_unixtime(col(column_name) / 1_000_000).cast("timestamp"),
        ),
    )

STREAMS = [
    {
        "topic": "heritage.public.bookings",
        "after_schema": bookings_after,
        "path": "s3a://core/fact_bookings",
        "checkpoint": "s3a://checkpoints/fact_bookings",
    },
    {
        "topic": "heritage.public.events",
        "after_schema": events_after,
        "path": "s3a://core/dim_events",
        "checkpoint": "s3a://checkpoints/dim_events",
    },
    {
        "topic": "heritage.public.reviews",
        "after_schema": reviews_after,
        "path": "s3a://core/fact_reviews",
        "checkpoint": "s3a://checkpoints/fact_reviews",
    },
    {
        "topic": "heritage.public.visitor_logs",
        "after_schema": visitor_logs_after,
        "path": "s3a://core/fact_visitor_logs",
        "checkpoint": "s3a://checkpoints/fact_visitor_logs",
    },
]


def envelope_schema(after_schema: StructType) -> StructType:
    return StructType([
        StructField("payload", StructType([
            StructField("after", after_schema, True),
        ]), True),
    ])


kafka_df = spark \
    .readStream \
    .format("kafka") \
    .option("kafka.bootstrap.servers", "kafka:9092") \
    .option("subscribe", ",".join(TOPICS)) \
    .option("failOnDataLoss", "false") \
    .option("startingOffsets", "earliest") \
    .option("maxOffsetsPerTrigger", "1000") \
    .load()

queries = []

for stream in STREAMS:
    topic_df = kafka_df.filter(col("topic") == stream["topic"])
    parsed = topic_df.select(
        from_json(
            col("value").cast("string"),
            envelope_schema(stream["after_schema"]),
        ).alias("envelope")
    ).select("envelope.payload.after.*")

    # Validate that all required fields are non-null
required_fields = list(stream["after_schema"].fieldNames())
if required_fields:
    condition = col(required_fields[0]).isNotNull()
    for field in required_fields[1:]:
        condition = condition & col(field).isNotNull()
    output_df = parsed.filter(condition)
else:
    output_df = parsed

    for ts_col in TIMESTAMP_COLUMNS[stream["topic"]]:
        output_df = micros_to_timestamp(output_df, ts_col)

    output_df = output_df.withColumn("ingestion_timestamp", current_timestamp())

    query = output_df.writeStream \
        .format("delta") \
        .option("path", stream["path"]) \
        .option("checkpointLocation", stream["checkpoint"]) \
        .option("mergeSchema", "true") \
        .outputMode("append") \
        .trigger(processingTime="30 seconds") \
        .start()

    queries.append(query)

for query in queries:
    query.awaitTermination()
