import boto3
import pandas as pd

# AWS credentials
ACCESS_KEY = "REDACTED"
SECRET_KEY = "REDACTED"
BUCKET_NAME = "harsini-etl-project"

# Read CSV
df = pd.read_csv("transactions.csv")
df = df.drop(columns=['description'])

# Convert to JSON
df.to_json("transactions.json", orient="records",lines=True)

# Upload to S3
s3 = boto3.client(
    's3',
    aws_access_key_id=ACCESS_KEY,
    aws_secret_access_key=SECRET_KEY,
    region_name='us-east-1'
)

s3.upload_file(
    'transactions.json',
    BUCKET_NAME,
    'bronze/transactions/BATCH_001/transactions.json'
)

print("BRONZE upload successful!")
