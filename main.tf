provider "aws" {
  region = "us-west-2" 
}

# 1. Lambda Function
resource "aws_lambda_function" "s3_processor" {
  filename         = "lambda_function.zip"
  function_name    = "terraform_currency_processor"
  role             = aws_iam_role.iam_for_lambda.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.9"
  source_code_hash = filebase64sha256("lambda_function.zip")
}

# 2. Permission for S3 to trigger Lambda
resource "aws_lambda_permission" "allow_bucket" {
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.s3_processor.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = "arn:aws:s3:::proj1-de-project-bucket"
}

# 3. S3 Notification
resource "aws_s3_bucket_notification" "bucket_notification" {
  bucket = "proj1-de-project-bucket"
  lambda_function {
    lambda_function_arn = aws_lambda_function.s3_processor.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "input/"
  }
  depends_on = [aws_lambda_permission.allow_bucket]
}

# 4. IAM Role & Combined Policy
resource "aws_iam_role" "iam_for_lambda" {
  name = "iam_for_lambda"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Action = "sts:AssumeRole", Effect = "Allow", Principal = { Service = "lambda.amazonaws.com" } }]
  })
}

# Attaching both Logging and S3 access in one go
resource "aws_iam_role_policy" "lambda_combined_policy" {
  name = "lambda_combined_policy"
  role = aws_iam_role.iam_for_lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:PutObject", "s3:ListBucket"]
        Resource = [
          "arn:aws:s3:::proj1-de-project-bucket",
          "arn:aws:s3:::proj1-de-project-bucket/*"
        ]
      }
    ]
  })
}