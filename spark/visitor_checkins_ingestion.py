from config import get_spark_session
from pyspark.sql.functions import (
    col,
    current_timestamp,
    from_json,
    unix_timestamp,
    from_unixtime,
)
from pyspark.sql.types import (
    StructType,
    StructField,
    StringType,
    IntegerType,
)

spark = get_spark_session('HeritageLakehouse-VisitorCheckinsIngestion')

schema = StructType([
    StructField("checkin_id", StringType(), True),
    StructField("site_id", StringType(), True),
    StructField("visitor_id", StringType(), True),
    StructField("checkin_timestamp", StringType(), True),
    StructField("nationality", StringType(), True),
    StructField("group_size", IntegerType(), True),
    StructField("entry_type", StringType(), True),
])

kafka_df = spark \
    .readStream \
    .format("kafka") \
    .option("kafka.bootstrap.servers", "kafka:9092") \
    .option("subscribe", "tourism.visitor_checkins") \
    .option("failOnDataLoss", "false") \
    .option("startingOffsets", "earliest") \
    .option("maxOffsetsPerTrigger", "1000") \
    .load()

parsed_df = kafka_df.select(
    from_json(col("value").cast("string"), schema).alias("data")
).select("data.*")

with_ingestion_ts = parsed_df.withColumn("ingestion_timestamp", current_timestamp())

transformed_df = with_ingestion_ts.withColumn(
    "checkin_timestamp_parsed",
    from_unixtime(
        unix_timestamp(col("checkin_timestamp"), "yyyy-MM-dd HH:mm:ss")
    ).cast("timestamp"),
)

valid_df = transformed_df.filter(
    col("checkin_id").isNotNull()
    & col("site_id").isNotNull()
    & col("checkin_timestamp_parsed").isNotNull()
)

invalid_df = transformed_df.filter(
    col("checkin_id").isNull()
    | col("site_id").isNull()
    | col("checkin_timestamp_parsed").isNull()
)

valid_query = valid_df.writeStream \
    .format("delta") \
    .option("path", "s3a://core/fact_visitor_checkins") \
    .option("checkpointLocation", "s3a://checkpoints/fact_visitor_checkins") \
    .option("mergeSchema", "true") \
    .outputMode("append") \
    .trigger(processingTime="15 seconds") \
    .start()

invalid_query = invalid_df.writeStream \
    .format("delta") \
    .option("path", "s3a://quarantine/bad_checkins") \
    .option("checkpointLocation", "s3a://checkpoints/bad_checkins") \
    .option("mergeSchema", "true") \
    .outputMode("append") \
    .trigger(processingTime="15 seconds") \
    .start()

valid_query.awaitTermination()
invalid_query.awaitTermination()
