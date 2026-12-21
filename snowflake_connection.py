import snowflake.connector
import pandas as pd
from getpass import getpass

conn=snowflake.connector.connect(
    user=input("Enter Snowflake username: "),
    password=getpass("Enter Snowflake password: "),
    account="nq19108.ap-southeast-7.aws",
    warehouse="COMPUTE_WH",
    database="OLIST_DW",
    schema="RAW"
)
print("connected to snowflake succesfully")
cursor=conn.cursor()

cursor.execute("call OLIST_DW.RAW.RUN_DATA_QUALITY_CHECKS()")
print("Data quality checks executed successfully")

cursor.execute(""" select test_name ,table_name,execution_date,
test_status,failure_count,comments 
from olist_dw.raw.dq_validation_result order by execution_date desc""")
result=cursor.fetchall()

# Step 3: Convert results into a DataFrame
columns = [column[0] for column in cursor.description]
df = pd.DataFrame(result, columns=columns)

# Step 4: Generate Excel report
df.to_excel("Data_Quality_Report.xlsx", index=False)

print("Excel report generated successfully!")
print("Total validation results:", len(df))

cursor.close()
conn.close()