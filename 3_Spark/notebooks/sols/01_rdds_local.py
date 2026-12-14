# Solutions for notebook 01. Try first.
from pyspark.sql import SparkSession

spark = SparkSession.builder.getOrCreate()

sc = spark.sparkContext
nums = sc.parallelize([1, 2, 3, 4, 5, 6], 2)
lines = sc.parallelize(["spark is fast", "spark is lazy"])

# 1
print(nums.filter(lambda x: x % 2 == 1).map(lambda x: x * 10).sum())  # 90

# 2
words = lines.flatMap(lambda s: s.split())
print(words.distinct().count())  # 4

# 3: only reduceByKey and sortByKey need a shuffle
counts = words.map(lambda w: (w, 1)).reduceByKey(lambda a, b: a + b)
print(counts.sortByKey().collect())

# 4: print(broken.collect()) raises ZeroDivisionError (x = 3).
# Defining `broken` is lazy, so nothing is computed there.