# Solutions for notebook 02. Try first.
from pyspark.sql import Row
from pyspark.sql.types import StructType, StructField, StringType, DoubleType
from pyspark.sql import SparkSession

spark = SparkSession.builder.getOrCreate()

# Lesson 5
people = [
    Row(name="Amna", city="Atbara", salary=900),
    Row(name="Omer", city="Khartoum", salary=750),
    Row(name="Sara", city="Atbara", salary=1100),
]
df = spark.createDataFrame(people)

# 1
spark.createDataFrame(people + [Row(name="Ali", city="Atbara", salary=800)]).show()
# 2
print(sum(r.salary for r in df.collect()))  # 2750
# 3: collect brings every row to the driver, which fails at large scale
print([r.name for r in df.collect() if r.city == "Atbara"])

# Lesson 6
books = [("Emma", 9.5), ("Dune", 12.0), ("Holes", 7.25)]
# 1
spark.createDataFrame(books, "title STRING, price DOUBLE").printSchema()
# 2
schema = StructType([
    StructField("title", StringType(), False),
    StructField("price", DoubleType(), True),
])
spark.createDataFrame(books, schema).printSchema()
# 3: FAILFAST raises an error on "abc". Use it when bad data must stop the job.
with open("people.csv", "w") as f:
    f.write("name,salary\nAmna,900\nOmer,abc\n")
try:
    spark.read.csv("people.csv", header=True, schema="name STRING, salary INT",
                   mode="FAILFAST").show()
except Exception as e:
    print("Failed as expected:", type(e).__name__)