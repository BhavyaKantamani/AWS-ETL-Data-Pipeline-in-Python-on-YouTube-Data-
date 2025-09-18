# 1. Create the cleansed bucket
resource "aws_s3_bucket" "bigdata_youtube_cleansed" {
  bucket = "bigdata-youtube-cleansed-bhavya"

  tags = {
    "youtube" = "true"
  }

  versioning {
    enabled = true
  }
}

# 2. IAM Policy for Read/Write on relevant buckets
resource "aws_iam_policy" "bigdata_youtube_read_write_s3_policy" {
  name        = "bigdata-youtube-read-write-s3iampolicy"
  description = "IAM policy for read and write access to specific S3 buckets with tag youtube"

  policy = jsonencode({
    Version   = "2012-10-17",
    Statement = [
      # Read & List
      {
        Effect   = "Allow",
        Action   = [
          "s3:ListBucket",
          "s3:GetObject"
        ],
        Resource = [
          "arn:aws:s3:::bigdata-youtube-cleansed-bhavya",
          "arn:aws:s3:::bigdata-youtube-cleansed-bhavya/*",
          "arn:aws:s3:::projectyoutubedata-bhavya",
          "arn:aws:s3:::projectyoutubedata-bhavya/*",
          "arn:aws:s3:::projectyoutubedataanalytics-bhavya",
          "arn:aws:s3:::projectyoutubedataanalytics-bhavya/*"
        ]
      },
      # Write permissions
      {
        Effect   = "Allow",
        Action   = [
          "s3:PutObject",
          "s3:DeleteObject"
        ],
        Resource = [
          "arn:aws:s3:::bigdata-youtube-cleansed-bhavya/*",
          "arn:aws:s3:::projectyoutubedata/*"
        ]
      }
    ]
  })
}

# 3. Create an object to simulate folder structure (raw_statistics)
resource "aws_s3_object" "raw_statistics_folder" {
  bucket  = "bigdata-youtube-cleansed-bhavya"
  key     = "projectyoutubedata-bhavya/raw_statistics/.keep"  # Creates folder path
  acl     = "private"
  depends_on = [aws_s3_bucket.bigdata_youtube_cleansed]
}
