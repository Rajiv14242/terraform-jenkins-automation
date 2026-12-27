variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "publicSubnetCount" {
  type    = number
  default = 2
}
variable "privateSubnetCount" {
  type    = number
  default = 2
}
# variable "publicSubnetCidr" {
#   type = string
#   default = "10.0.1.0/24"
# }
variable "publicSubnetCidrList" { # yo
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "privateSubnetCidrList" {
  type    = list(string)
  default = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "availabilityZones" {
  type    = list(string)
  default = ["ap-south-2a", "ap-south-2b"]
}
#below here are the variables for the multi environment setup
variable "environment" {
  type    = string
  default = "default"
}
variable "instance_type" { #launchtemplate
  type    = string
  default = "t3.micro"
}
variable "desired_capacity" { #asg
  type    = number
  default = 2
}
variable "min_size" { #asg
  type    = number
  default = 1
}
variable "max_size" { #asg
  type    = number
  default = 3
}
# variable "public_subnet_cidrs" {
#     type = list(string)
# }
# variable "private_subnet_cidrs" {
#     type = list(string)
# }

