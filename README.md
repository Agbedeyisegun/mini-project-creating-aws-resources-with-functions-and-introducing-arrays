# AWS Resource Automation - mini-project-creating-aws-resources-with-functions-and-introducing-arrays


## Readme URL Below: 

https://github.com/Agbedeyisegun/3mtt-project/blob/main/darey.io/mini-project-creating-aws-resources-with-functions-and-introducing-arrays/README.md


## Project Overview
This project demonstrates automating the creation of AWS resources using Bash scripting and AWS CLI. The goal was to provision essential AWS infrastructure components like IAM roles, VPCs, subnets, security groups, S3 buckets, and EC2 instances, all through a single script with functions and arrays for better organization and reusability.

## Key Learnings
- Automated creation of **IAM Roles and Instance Profiles**.
- Setup of **VPC**, **Subnets**, and **Security Groups** with dynamic IDs.
- Created multiple **S3 Buckets** using arrays and looping.
- Provisioned multiple **EC2 Instances** with tagging and IAM profile attachment.
- Implemented **error handling** to ensure script reliability.
- Used **resource tracking arrays** to monitor created resources.
- Understood the importance of **AWS CLI parameters**, **region-specific configurations**, and **resource dependencies**.

## Outcome
The script successfully automated the deployment of a basic AWS infrastructure environment, reinforcing my skills in **cloud automation**, **shell scripting**, and **AWS resource management**. This mini project bridged the gap between theoretical AWS concepts and practical implementation using the command line.

## Screenshot



### Script Execution Output

Screenshot of the successful running of the script 
![output of the script](img/step1-script-run-successfully.jpg)


### EC2 Instances Created

Screenshot of the instances created on the aws console after running the script.
![instances created after running the script](img/step2-instance-runnning-successfully.jpg)


### S3 Buckets Created

Screenshot of all the buckets created for all the various department sales, hr and operations on the aws console after running the script.
![all buckets created after running the script](img/step3-bucket-created-successfully.jpg)

## Code Snippets


###  Subnet Creation Block

Screenshot of the subnet creation code block from the script.
![subnet creation code block from the script](img/step4-subnet-creation-block-script.jpg)



### 📝 EC2 Instance Creation Block

Screenshot of the instances creation code block from the script.
![instances creation code block from the script](img/step5-instance-creation-block.jpg)


### S3 Bucket Creation Block

Screenshot of the buckets creation code block from the script.
![instances bucket code block from the script](img/step6-buckets-creation-block-script.jpg)



###  Main Function Block

Screenshot of the main function for all the function code block from the script.
![main function code block from the script](img/step7-main-function-call-block-script.jpg)



###  VPC Creation Block

Screenshot of the vpc creation code block from the script.
![vpc code block from the script](img/step8-vpc-creation-block-script.jpg)



## How to Run the Script

"bash ec2-creation-script.sh t3.micro bucket_name"
