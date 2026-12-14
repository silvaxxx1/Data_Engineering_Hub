# Solutions for notebook 03, lesson 7. Try first.
# Run from the notebooks/ folder, or change DATA and OUT.
from pyspark.sql import SparkSession

spark = SparkSession.builder.getOrCreate()

DATA = "../data"
OUT = "output"

# 1
books = spark.read.csv(f"{DATA}/books.csv", header=True, inferSchema=True, escape='"')
books.printSchema()
print(books.count())  # 25

# 2
books.write.mode("overwrite").parquet(f"{OUT}/books_parquet")
spark.read.parquet(f"{OUT}/books_parquet").printSchema()

# 3: append adds the same rows again, so the count doubles to 50
books.write.mode("overwrite").saveAsTable("books_practice")
books.write.mode("append").saveAsTable("books_practice")
print(spark.table("books_practice").count())