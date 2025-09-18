# Creating the assets bucket
resource "aws_s3_bucket" "assestsdata" {
  bucket = "bigdata-youtube-assets-unique-bhavya"
}

# Enabling versioning on the assets bucket
resource "aws_s3_bucket_versioning" "bigdata_youtube_assets_versioning" {
  bucket = aws_s3_bucket.assestsdata.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Creating folder structure within the S3 bucket
resource "aws_s3_object" "aws_services_folder" {
  bucket  = aws_s3_bucket.assestsdata.bucket
  key     = "aws_services/"
  acl     = "private"
  content = ""
}

resource "aws_s3_object" "aws_glue_folder" {
  bucket  = aws_s3_bucket.assestsdata.bucket
  key     = "aws_services/aws_glue/"
  acl     = "private"
  content = ""
}

resource "aws_s3_object" "etl_jobs_folder" {
  bucket  = aws_s3_bucket.assestsdata.bucket
  key     = "aws_services/aws_glue/etl_jobs/"
  acl     = "private"
  content = ""
}

resource "aws_s3_object" "etl_jobs_folder1" {
  bucket  = aws_s3_bucket.assestsdata.bucket
  key     = "aws_services/aws_glue/etl_jobs1/"
  acl     = "private"
  content = ""
}

# Uploading the Glue script file to S3
resource "aws_s3_object" "glue_script" {
  bucket  = aws_s3_bucket.assestsdata.bucket
  key     = "aws_services/aws_glue/etl_jobs/bigdata-youtube-json-parquet.py"
  acl     = "private"

  content = <<EOF
# Your Python script content goes here
# Example content
import sys
import boto3
from awsglue.utils import getResolvedOptions

args = getResolvedOptions(sys.argv, ['JOB_NAME'])

# Add your script logic here
EOF
}

# Creating Glue job that uses the script file
resource "aws_glue_job" "bigdata_youtube_spark_convert_json_parquet" {
  name     = "bigdata-youtube-spark-convert-json-parquet"
  role_arn = aws_iam_role.bigdata_youtube_role.arn

  command {
    name            = "glueetl"
    script_location = "s3://bigdata-youtube-assets-unique-bhavya/aws_services/aws_glue/etl_jobs/bigdata-youtube-json-parquet.py"
    python_version  = "3"
  }

  default_arguments = {
    "--TempDir" = "s3://bigdata-youtube-assets-unique-bhavya/aws_services/aws_glue/etl_jobs/"
  }

  max_capacity = 10
  timeout      = 60

  tags = {
    Purpose = "youtube"
    Service = "glue"
  }
}
    