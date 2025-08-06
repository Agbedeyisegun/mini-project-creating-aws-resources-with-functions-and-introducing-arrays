#!/bin/bash








# ========================
# Environment Variables
# ========================
AWS_REGION="us-east-2"
KEY_NAME="segun-peering"
SECURITY_GROUP="datawise-sg"
AMI_ID="ami-0d1b5a8c13042c939" # Ubuntu 20.04 LTS
IAM_ROLE_NAME="EC2AccessS3Role"
INSTANCE_PROFILE_NAME="EC2AccessS3Profile"
INSTANCE_NAME="Data-wise-app"
CIDR_BLOCK="10.0.0.0/16"
SUBNET_CIDR="10.0.1.0/24"
# ========================
# Error Handling Function
# ========================
check_error() {
  if [ $? -ne 0 ]; then
    echo "Error occurred: $1"
    exit 1
  fi
}
# ========================
# Input Arguments
# ========================
EC2_TYPE="$1"
BUCKET_NAME="$2-$(date +%s)-$RANDOM"

if [ -z "$EC2_TYPE" ] || [ -z "$BUCKET_NAME" ]; then
  echo "Usage: $0 <ec2-instance-type> <s3-bucket-name>"
  exit 1
fi

# ========================
# Arrays for resource tracking
# ========================
declare -a EC2_INSTANCES
declare -a BUCKETS

# ========================
# Create IAM Role & Profile
# ========================
setup_iam_role() {
  echo "Setting up IAM Role and Instance Profile..."

  # Check if Role exists
  aws iam get-role --role-name "$IAM_ROLE_NAME" > /dev/null 2>&1
  if [ $? -ne 0 ]; then
    echo "Creating IAM Role..."
    aws iam create-role \
      --role-name "$IAM_ROLE_NAME" \
      --assume-role-policy-document '{
        "Version": "2012-10-17",
        "Statement": [
          {
            "Effect": "Allow",
            "Principal": { "Service": "ec2.amazonaws.com" },
            "Action": "sts:AssumeRole"
          }
        ]
      }' > /dev/null
    check_error "Failed to create IAM Role"
    
    aws iam attach-role-policy \
      --role-name "$IAM_ROLE_NAME" \
      --policy-arn arn:aws:iam::aws:policy/AmazonS3FullAccess
    check_error "Failed to attach policy to role"
    echo "IAM Role created and policy attached."
  else
    echo "IAM Role already exists. Skipping creation."
  fi

  # Check if instance profile exists
  aws iam get-instance-profile --instance-profile-name "$INSTANCE_PROFILE_NAME" > /dev/null 2>&1
  if [ $? -ne 0 ]; then
    echo "Creating Instance Profile..."
    aws iam create-instance-profile \
      --instance-profile-name "$INSTANCE_PROFILE_NAME" > /dev/null
    check_error "Failed to create instance profile"
    
    aws iam add-role-to-instance-profile \
      --instance-profile-name "$INSTANCE_PROFILE_NAME" \
      --role-name "$IAM_ROLE_NAME"
    check_error "Failed to attach role to instance profile"

    echo "Instance Profile created and role attached."
  else
    echo "Instance Profile already exists. Skipping creation."
  fi
}
# ========================
# Create VPC
# ========================
create_vpc() {
  echo "Creating VPC..."
  VPC_ID=$(aws ec2 create-vpc \
    --cidr-block "$CIDR_BLOCK" \
    --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=datawise-vpc}]' \
    --instance-tenancy default \
    --region "$AWS_REGION" \
    --query "Vpc.VpcId" --output text)
  check_error "VPC creation failed"
  echo "VPC created: $VPC_ID"
}
# ========================
# Create Subnet
# ========================
create_subnet() {
  echo "Creating subnet..."
  SUBNET_ID=$(aws ec2 create-subnet \
    --vpc-id "$VPC_ID" \
    --cidr-block "$SUBNET_CIDR" \
    --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=datawise-subnet}]' \
    --region "$AWS_REGION" \
    --query "Subnet.SubnetId" --output text)
  check_error "Subnet creation failed"
  echo "Subnet created: $SUBNET_ID"
}
# ========================
# Get or Create Security Group
# ========================
setup_security_group() {
  echo "Setting up Security Group..."

  # Try to get existing security group ID
  SECURITY_GROUP_ID=$(aws ec2 describe-security-groups \
    --filters Name=group-name,Values="$SECURITY_GROUP" Name=vpc-id,Values="$VPC_ID" \
    --region "$AWS_REGION" \
    --query "SecurityGroups[0].GroupId" --output text 2>/dev/null)

  if [ "$SECURITY_GROUP_ID" == "None" ] || [ -z "$SECURITY_GROUP_ID" ]; then
    echo "Creating Security Group..."
    SECURITY_GROUP_ID=$(aws ec2 create-security-group \
      --group-name "$SECURITY_GROUP" \
      --description "Security group for EC2 access" \
      --vpc-id "$VPC_ID" \
      --region "$AWS_REGION" \
      --query "GroupId" --output text)
    check_error "Failed to create security group"

    # Add a basic rule: allow SSH
    aws ec2 authorize-security-group-ingress \
      --group-id "$SECURITY_GROUP_ID" \
      --protocol tcp --port 22 --cidr 0.0.0.0/0 \
      --region "$AWS_REGION"
    check_error "Failed to set security group rules"
    echo "Security Group created and rules applied."
  else
    echo "Security Group already exists: $SECURITY_GROUP_ID"
  fi
}

# In create_ec2_instances() function:
create_ec2_instances(){
    count=2  # Number of instances to create    
    
    # Create the EC2 instances
    INSTANCE_ID=$(aws ec2 run-instances\
		--image-id "$AMI_ID"\
		--instance-type "$EC2_TYPE"\
		--count $count\
		--key-name "$KEY_NAME"\
		--region "$AWS_REGION"\
		--tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=$INSTANCE_NAME}]"\
		--security-group-ids "$SECURITY_GROUP_ID"\
		--subnet-id "$SUBNET_ID"\
		--iam-instance-profile "Name=$INSTANCE_PROFILE_NAME"\
		--query "Instances[].InstanceId"\
		--output text)
    check_error "Failed to create EC2 instances"

    if [ -n "$INSTANCE_ID" ]; then
        EC2_INSTANCES=($INSTANCE_ID)
        echo "EC2 instances created successfully: ${EC2_INSTANCES[@]}"
    fi
}

# In create_s3_bucket() function:
create_s3_bucket(){
    local departments=('operation' 'hr' 'sales')
    local company="datalink"
    local timestamp=$(date +%s)
    
    for department in "${departments[@]}"; do
        bucket_name="${company}-${department}-${timestamp}"
        aws s3api create-bucket \
            --bucket "$bucket_name" \
            --region $AWS_REGION \
            --create-bucket-configuration LocationConstraint=$AWS_REGION
        check_error "Failed to create S3 bucket $bucket_name"
        
        BUCKETS+=("$bucket_name")
        echo "S3 bucket $bucket_name created successfully"
    done
}
main_function_call(){
	setup_iam_role
	create_vpc
	create_subnet
	setup_security_group
	create_s3_bucket
	create_ec2_instances
}
# At the end of the script:
main_function_call
if [ $? -eq 0 ]; then
    echo "All resources created successfully"
else
    echo "Error during resource creation"
    exit 1
fi

























































