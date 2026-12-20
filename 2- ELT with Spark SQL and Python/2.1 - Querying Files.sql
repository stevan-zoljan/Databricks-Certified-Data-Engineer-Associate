-- Databricks notebook source
-- MAGIC %md-sandbox
-- MAGIC
-- MAGIC <div  style="text-align: center; line-height: 0; padding-top: 9px;">
-- MAGIC   <img src="https://raw.githubusercontent.com/derar-alhussein/Databricks-Certified-Data-Engineer-Associate/main/Includes/images/bookstore_schema.png" alt="Databricks Learning" style="width: 600">
-- MAGIC </div>

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Querying JSON 

-- COMMAND ----------

-- MAGIC %run ../Includes/Copy-Datasets

-- COMMAND ----------

-- MAGIC %python
-- MAGIC files = dbutils.fs.ls(f"{dataset_bookstore}/customers-json")
-- MAGIC display(files)

-- COMMAND ----------

SELECT * FROM json.`/Volumes/workspace/default/bookstore_dataset/customers-json/export_001.json`

-- COMMAND ----------

--All Json Files
SELECT * FROM json.`/Volumes/workspace/default/bookstore_dataset/customers-json/export_*.json`

-- COMMAND ----------

SELECT * FROM json.`/Volumes/workspace/default/bookstore_dataset/customers-json`

-- COMMAND ----------

SELECT count(*) FROM json.`/Volumes/workspace/default/bookstore_dataset/customers-json`

-- COMMAND ----------

 SELECT *,
    --input_file_name() source_file
    _metadata.file_path
  FROM json.`/Volumes/workspace/default/bookstore_dataset/customers-json`
  LIMIT 10;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## Querying text Format

-- COMMAND ----------

SELECT * FROM text.`/Volumes/workspace/default/bookstore_dataset/customers-json`
LIMIT 10

-- COMMAND ----------

-- MAGIC %md 
-- MAGIC ## Querying binaryFile Format

-- COMMAND ----------

SELECT * FROM binaryFile.`/Volumes/workspace/default/bookstore_dataset/customers-json`

-- COMMAND ----------

-- MAGIC %md
-- MAGIC
-- MAGIC ## Querying CSV 

-- COMMAND ----------

SELECT * FROM csv.`/Volumes/workspace/default/bookstore_dataset/books-csv`

-- COMMAND ----------

-- MAGIC %md
-- MAGIC To create the **books_csv** table as an external table, first retrieve the default external location:
-- MAGIC - Navigate to the Catalog explorer in the left sidebar.
-- MAGIC - At the top, click the **External Data** button.
-- MAGIC - Copy the URL and replace the `<EXTERNAL-URL>` placeholder in the below two cell.

-- COMMAND ----------

-- MAGIC %python
-- MAGIC dbutils.widgets.text("external_location", '<EXTERNAL-URL>/external_storage')
-- MAGIC
-- MAGIC external_location = dbutils.widgets.get("external_location")
-- MAGIC dbutils.fs.cp(f"/Volumes/workspace/default/bookstore_dataset/books-csv", f"{external_location}/books-csv", recurse=True)

-- COMMAND ----------

CREATE TABLE books_csv
  (book_id STRING, title STRING, author STRING, category STRING, price DOUBLE)
USING CSV
OPTIONS (
  header = "true",
  delimiter = ";"
)
LOCATION "/Volumes/workspace/default/bookstore_dataset/books-csv"

-- COMMAND ----------

SELECT * FROM books_csv

-- COMMAND ----------

-- MAGIC %md
-- MAGIC
-- MAGIC ## Limitations of Non-Delta Tables

-- COMMAND ----------

--DESCRIBE EXTENDED books_csv
--The external table stuff was being problmeatic 20261219

-- COMMAND ----------

-- MAGIC %python
-- MAGIC files = dbutils.fs.ls(f"{external_location}/books-csv")
-- MAGIC display(files)

-- COMMAND ----------

-- MAGIC %python
-- MAGIC (spark.read
-- MAGIC         .table("books_csv")
-- MAGIC       .write
-- MAGIC         .mode("append")
-- MAGIC         .format("csv")
-- MAGIC         .option('header', 'true')
-- MAGIC         .option('delimiter', ';')
-- MAGIC         .save(f"{external_location}/books-csv"))

-- COMMAND ----------

-- MAGIC %python
-- MAGIC files = dbutils.fs.ls(f"{external_location}/books-csv")
-- MAGIC display(files)

-- COMMAND ----------

SELECT COUNT(*) FROM books_csv

-- COMMAND ----------

REFRESH TABLE books_csv

-- COMMAND ----------

SELECT COUNT(*) FROM books_csv

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## CTAS Statements

-- COMMAND ----------

CREATE TABLE customers AS
SELECT * FROM json.`/Volumes/workspace/default/bookstore_dataset/customers-json`;

DESCRIBE EXTENDED customers;

-- COMMAND ----------

CREATE TABLE books_unparsed AS
SELECT * FROM csv.`/Volumes/workspace/default/bookstore_dataset/books-csv`;

SELECT * FROM books_unparsed;

-- COMMAND ----------

CREATE TEMP VIEW books_tmp_vw
   (book_id STRING, title STRING, author STRING, category STRING, price DOUBLE)
USING CSV
OPTIONS (
  path = "/Volumes/workspace/default/bookstore_dataset/books-csv/export_*.csv",
  header = "true",
  delimiter = ";"
);

CREATE TABLE books AS
  SELECT * FROM books_tmp_vw;
  
SELECT * FROM books

-- COMMAND ----------

DESCRIBE EXTENDED books

-- COMMAND ----------

SELECT * FROM read_files(
 '/Volumes/workspace/default/bookstore_dataset/books-csv/export_*.csv',
 format => 'csv',
 header => 'true',
 delimiter => ';'
);


-- COMMAND ----------


