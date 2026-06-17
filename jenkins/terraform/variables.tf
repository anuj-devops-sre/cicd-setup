variable "aws_region" {}
variable "vpc_id" {}
variable "subnet_id" {}
variable "ami_id" {}
variable "instance_type" {
  default = "t3.medium"
}
variable "key_name" {}
