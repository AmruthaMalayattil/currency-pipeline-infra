import json
import boto3
import urllib.parse
from datetime import datetime

s3 = boto3.client('s3')

def lambda_handler(event, context):
    # 1. Get the bucket and file name from the event
    bucket = event['Records'][0]['s3']['bucket']['name']
    key = urllib.parse.unquote_plus(event['Records'][0]['s3']['object']['key'], encoding='utf-8')
    
    try:
        # 2. Read the file
        response = s3.get_object(Bucket=bucket, Key=key)
        data = json.loads(response['Body'].read().decode('utf-8'))
        
        # 3. Process (Add a metadata field)
        data['processed_at'] = str(datetime.now())
        
        # 4. Write back to /output
        output_key = key.replace('input/', 'output/')
        s3.put_object(Bucket=bucket, Key=output_key, Body=json.dumps(data))
        
        print(f"Successfully processed {key} and moved to {output_key}")
        
    except Exception as e:
        print(f"Error processing object {key} from bucket {bucket}: {e}")
        raise e