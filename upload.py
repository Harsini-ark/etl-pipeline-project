import boto3

# 🔹 Your AWS credentials
ACCESS_KEY = "REDACTED"
SECRET_KEY = "REDACTED"

# 🔹 Your bucket name
BUCKET_NAME = "harsini-etl-project"

# 🔹 Create S3 connection
s3 = boto3.client(
    's3',
    aws_access_key_id=ACCESS_KEY,
    aws_secret_access_key=SECRET_KEY,
    region_name='us-east-1'   # change if needed
)

# 🔹 Upload CSV to RAW layer
s3.upload_file(
    'loan_payments.csv',   # your local file
    BUCKET_NAME,
    'raw/loan_payments/BATCH_001/loan_payments.csv'
)

print("RAW upload successful!")
