resource "aws_instance" "oneone" {
  count = 2
  ami           = "ami-0a716d3f3b16d290c"
  instance_type = "t3.micro"
  # Use element if you have just a few subnets and you made them manually
  #subnet_id     = element([aws_subnet.subnet1.id, aws_subnet.subnet2.id], count.index)
  subnet_id = var.subnets[count.index]
  
  # Use next if you have many subnets using count
  # subnet_id = aws_subnet.subnet[count.index].id

  vpc_security_group_ids = [var.target_asgsecurity_group_alb_id]

  tags = {
    Name = "First_Instance_TF_${count.index}"
  }
  #depends_on = [ aws_dynamodb_table.terraform_locks, aws_s3_bucket.terraform_state ]
  
}

