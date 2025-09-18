provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "youtubedata" {
  bucket = "projectyoutubedata-bhavya"
  acl    = "private"

  tags = {
    Name = "youtube_data"
  }

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }
}

# Upload JSON files
resource "aws_s3_bucket_object" "json_object" {
  for_each = fileset(abspath("C:/Users/owner/project-5/terraform/Data"), "*.json")

  bucket                 = aws_s3_bucket.youtubedata.bucket
  key                    = "raw_statistics_reference_data/region=${substr(each.value, 0, 2)}/${each.value}"
  source                 = "${abspath("C:/Users/owner/project-5/terraform/Data")}/${each.value}"
  acl                    = "private"
  server_side_encryption = "AES256"
}

# Upload CSV files
resource "aws_s3_bucket_object" "csv_object" {
  for_each = fileset(abspath("C:/Users/owner/project-5/terraform/Data"), "*.csv")

  bucket                 = aws_s3_bucket.youtubedata.bucket
  key                    = "raw_statistics/region=${substr(each.value, 0, 2)}/${each.value}"
  source                 = "${abspath("C:/Users/owner/project-5/terraform/Data")}/${each.value}"
  acl                    = "private"
  server_side_encryption = "AES256"
}
