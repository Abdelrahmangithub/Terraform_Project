# IaC

## Overview

This Project contains the materials and solution for **Iac using Terraform** and this project focuses on applying all concepts of terraform as Iac.

## Contents

- `backend` — backend module
- `asg_alb` — asg_alb module
- `cloudwatch_and_SNS` — cloudwatch_and_SNS module
- `network` — network module
- `screenshots` — Results
- `two_instance` — two_instances module
- `main.tf` — Root module
- `outputs.tf` — outputs of root module
- `provider.tf` — provider of root module
- `Important.txt` — Important Summary
- `testSNS.txt` — Text file to test SNS
- `README.md` — Assignment documentation

## Requirements
- AWS accounnt
- WSL
- Terraform


## First of all

Create a User and put it in a group 
Attach IAM Policies to this User
IAm policies:

![IAM](<IAM policies.png>)

configure This user to your WSL.

## Pre information

If you will use modules so each module should have three files
- main.tf      ==> contains all resources
- variables.tf ==> contains the variables may be from another module and you need it.
- outputs.tf   ==> contains the outputs of this module and may be used by another module.

## Setup of the backend 

In this module I made S3 bucket also dynamoDB table to just avoid conflict if more than one work on the infrastructure as I save the state file there and I made locked to edit it from more than one at the same time. 

Also I enabled versioning to enable us to restore the data if error ocured as we will have all versions.

The provider is aws.

This module you run it once at first of the structure and don't call it at the root module.

After the backend setup you will see:
1) S3 bucket:

![My bucket](<S3 bucket.png>)

2) dynamoDB table

![My Table](<DynamoDB table.png>)


## Setup of the network

In this module I made:
- VPC
- subnet in eu-north-1a AZ.
- subnet in eu-north-1b AZ.
- Routing Table for subnet1.
- Routing Table for subnet2. 
- Internet Gateway (IGW).
- Security Group alb_sg
- Security Group asg_sg

This module give me all the network outlines and where to put the instances.
This module output should have VPC_id, subnets_id and SGs_id.

Run it Using:
```bash
terraform init -reconfigure
terraform plan
terraform apply
```

After runnig all the project you will see: 

1) VPC & Subnets

![Map](<VPC Map.png>)

2) Security Groups

![SG](<Added SG.png>)


## setup of two_instance

In this module I made one EC2 instance in each subnet its os is ubuntu and type of t3.micro

Variables of This module take the outputs of the network module.

outputs of this module is The instances IP.


## setup of asg_alb

In this module I focused to make Auto scaling group. 
Also I made application load balancer to make high-availability.
Also LB listner to get the traffic from outside by its DNS name.

Variables of This module take the outputs of the network module.

After runnig all the project you will see: 

1) scalled Instances

![Instances](<My instances.png>)


## setup of cloudwatch_and_SNS

In this module I made an Eventbridge (cloudwatch) resource and connected it to SNS resource and its Job to send me an email if ASG Terminate/Launch Events.

After runnig all the project you will see:

1) SNS Topic

![SNS](<My SNS Topic.png>)


2) EventBridge

![Rule](<EventBridge rule.png>)


3) recieved emails

![Emails](<All Emails.png>)


You can test this module by:

```bash
aws sns publish \
  --region eu-north-1 \
  --topic-arn arn:aws:sns:eu-north-1:715227882478:asg-events-topic \
  --message "Test message from Terraform"
```

It will send you an email and its content:

![Test](<Test Message.png>)


## setup of root module

- main.tf contains all module and the variables that I will give them to each module.

- provide.tf contains my provider and its backend.

- outputs.tf contains outputs of all project.

Run it Using:
```bash
terraform init -reconfigure
terraform plan
terraform apply
```


## Final stage And full infra
The final output you will get:

![Full Infra](<My first infra.png>)


## Author

- [Abdelrahman Ayman]

