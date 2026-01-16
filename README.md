\# Currency Pipeline Infrastructure (IaC)



This repository contains the \*\*Terraform\*\* configuration for the currency data pipeline.



\## 🚀 Resources Managed

\* \*\*S3 Bucket\*\*: Data Lake storage for raw and processed JSON.

\* \*\*Lambda\*\*: Event-driven Python processor for file transformation.

\* \*\*IAM\*\*: Least-privilege roles and policies for service communication.

\* \*\*CloudWatch\*\*: Log groups with 7-day retention for cost optimization.



\## 🛠️ How to Deploy

1\. Ensure AWS CLI is configured with correct credentials.

2\. Zip the lambda code: `powershell Compress-Archive -Path lambda\_function.py -DestinationPath lambda\_function.zip`

3\. Run `terraform init`

4\. Run `terraform apply`

