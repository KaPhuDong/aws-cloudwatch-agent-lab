variable "aws_region" {
  description = "AWS region used for the lab."
  type        = string
  default     = "ap-southeast-1"
}

variable "name_prefix" {
  description = "Prefix used for AWS resource names."
  type        = string
  default     = "xbrain"
}

variable "instance_type" {
  description = "EC2 instance type for the lab server."
  type        = string
  default     = "t3.micro"
}

variable "ssh_cidr" {
  description = "CIDR block allowed to SSH into the instance. For production, replace the default with your public IP /32."
  type        = string
  default     = "0.0.0.0/0"
}

variable "private_key_path" {
  description = "Local path where Terraform writes the generated SSH private key."
  type        = string
  default     = "./xbrain-lab-key.pem"
}
