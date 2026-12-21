Data Quality Validation Framework

Project Overview

This project implements a data quality validation framework using Snowflake, SQL, and Python.

The Brazilian E-Commerce Olist dataset is loaded into Snowflake, where SQL validation checks are performed to identify data quality issues.

The validation results are stored in a centralized results table and retrieved using Python to generate an Excel report.

Technologies Used

Snowflake

SQL

Python 3.10

Pandas

Snowflake Python Connector

Excel

Dataset

Brazilian E-Commerce Public Dataset by Olist.

Tables used:

Customers

Orders

Order Items

Data Quality Validations

A total of 17 validation checks are implemented.

The checks include:

NULL value validation

Duplicate record validation

Row count validation

ZIP code format validation

Referential integrity validation

Date validation

Price and freight value range validation

Composite key validation

Project Workflow

Loaded the Olist dataset into Snowflake tables.

Created SQL queries to perform data quality validations.

Developed a Snowflake stored procedure to execute all validation checks.

Stored validation results in a centralized results table.

Connected Python to Snowflake using the Snowflake Connector.

Executed the stored procedure through Python.

Retrieved validation results and generated an Excel report containing PASS/FAIL status and failure counts.

Project Output

The project generates an Excel report containing:

Test name

Table name

Execution date

Test status

Failure count

Comments

How to Run

Install the required Python packages:

pip install snowflake-connector-python pandas openpyxl

Configure your Snowflake connection details securely.

Run the Python script to connect to Snowflake.

Execute the stored procedure.

Retrieve the validation results and generate the Excel report.

Note

Snowflake credentials are not included in this repository.

Users must configure their own Snowflake account details before running the project.

The Snowflake stored procedure must be created in the database before executing the Python script.

The Excel report is generated after successfully executing the validation procedure.
