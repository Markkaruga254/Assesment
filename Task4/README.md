cat > Task4/README.md <<'EOF'
# Task 4 - Cloud Storage (AWS S3)

## Overview

Created an Amazon S3 bucket and used the AWS CLI to upload and retrieve a test file.

## Configuration

- Cloud provider: AWS
- Service: Amazon S3
- Region: us-east-1
- Bucket: markkaruga-assessment-task4-291706265130
- Object: storage-test.txt
- Access: Private
- Server-side encryption: AES-256 (SSE-S3)

## Security

All four S3 Block Public Access settings are enabled:

- BlockPublicAcls
- IgnorePublicAcls
- BlockPublicPolicy
- RestrictPublicBuckets

Default bucket encryption uses AES-256. The object is not configured for public access.

## Implementation and verification

Authenticated with the AWS CLI, then created the bucket and configured its security settings.

Uploaded the test file:

    aws s3 cp Task4/storage-test.txt s3://markkaruga-assessment-task4-291706265130/storage-test.txt

Listed the bucket contents:

    aws s3 ls s3://markkaruga-assessment-task4-291706265130/

Verified the stored object's metadata and encryption:

    aws s3api head-object --bucket markkaruga-assessment-task4-291706265130 --key storage-test.txt

Downloaded the object:

    aws s3 cp s3://markkaruga-assessment-task4-291706265130/storage-test.txt Task4/downloaded/storage-test.txt

Compared the downloaded file with the original:

    cmp Task4/storage-test.txt Task4/downloaded/storage-test.txt

The comparison succeeded and printed:

    MATCH: uploaded and downloaded files are identical

## Result

The S3 upload, private-access configuration, encryption, and CLI retrieval were successfully verified.
EOF
