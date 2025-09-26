module "network" {
  source = "./network"
  vpc_cidr = "10.0.0.0/16"
  public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
}

#module "backend" {
 # source = "./backend"
  #vpc_id = module.network.vpc_id
  #subnets = module.network.subnet_ids
#}

module "two_instances" {
  source = "./two_instances"
  subnets = module.network.subnets
  vpc_id     = module.network.vpc_id
  target_asgsecurity_group_alb_id = module.network.security_group_alb_id
}

module "asg_alb" {
  source = "./asg_alb"
  vpc_id     = module.network.vpc_id
  subnets = module.network.subnets
  target_asgsecurity_group_alb_id = module.network.security_group_alb_id
  target_asgsecurity_group_asg_id = module.network.security_group_asg_id
}

module "cloudwatch_and_SNS" {
  source         = "./cloudwatch_and_SNS"
  #name           = "myapp"
  sns_topic_name = "asg-events-topic"
  email          = "abdelrahmanayman000@gmail.com"
}

