provider "aws" {
  //region = "ap-south-1"  - it's already configured in my local, so commenting these lines
  //  access_key = "my-access-key"
  // secret_key = "my-secret-key"
}

variable "vpc_cidr_block" {}
variable "env-prefix" {}
variable "availability_zone" {}
variable "subnet_cidr_block" {}
variable "route_cidr_block" {}
variable "ami-id" {}
variable "instance_type" {}
variable "ingress_ports" {
  type = list(number)
  default = [ 22,443,80 ]  
}
//variable "instances" {
//  type = map(string)
//  
//}

resource "aws_vpc" "terraform-vpc" {
  cidr_block = var.vpc_cidr_block
  tags = {
    Name = "${var.env-prefix}-vpc"
  }
}

resource "aws_subnet" "terraform-subnet" {
  vpc_id            = aws_vpc.terraform-vpc.id
  availability_zone = var.availability_zone
  cidr_block        = var.subnet_cidr_block
  tags = {
    Name = "${var.env-prefix}-subnet"
  }
}

resource "aws_route_table" "terraform-route" {
  vpc_id = aws_vpc.terraform-vpc.id

  route {
    cidr_block = var.route_cidr_block
    gateway_id = aws_internet_gateway.terraform-igw.id
  }

  tags = {
    Name = "${var.env-prefix}-route-table"
  }
}

resource "aws_internet_gateway" "terraform-igw" {
  vpc_id = aws_vpc.terraform-vpc.id
  tags = {
    Name = "${var.env-prefix}-igw"
  }
}

resource "aws_route_table_association" "subnet-association-1" {
  subnet_id      = aws_subnet.terraform-subnet.id
  route_table_id = aws_route_table.terraform-route.id

}

resource "aws_security_group" "terraform-sg" {
  name   = "${var.env-prefix}-sg"
  vpc_id = aws_vpc.terraform-vpc.id

/*
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 8081
    to_port     = 8081
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 27017
    to_port     = 27017
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  } 
  */
  dynamic "ingress" {
    for_each = var.ingress_ports
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
  ingress {
        from_port = "-1"
        to_port = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        protocol = "icmp"
  }
  egress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    cidr_blocks     = ["0.0.0.0/0"]
    prefix_list_ids = []
  }

  tags = {
    Name = "${var.env-prefix}-sg"
  }

}

/* I already have an AMI created, so commenting this data source 
data "aws_ami" "latest-ami-linux-image" {
    most_recent = true
    owners      = ["amazon"]
    filter {
      name = "name"
      values = [ "amzn2-ami-hvm-*-x86_64-gp2" ]
    }
    filter {
      name = "virtualization-type"
      values = ["hvm"]
    }
}


output "aws_ami_id" {
  value = data.aws_ami.latest-ami-linux-image.id
}
*/
resource "aws_instance" "terraform-ec2-instance" {
// count                       = 3
 //for_each = var.instances
 
  ami                         = var.ami-id
  instance_type               = var.instance_type
  //instance_type = each.key
  subnet_id                   = aws_subnet.terraform-subnet.id
  vpc_security_group_ids      = [aws_security_group.terraform-sg.id]
  associate_public_ip_address = true
  user_data = file("entry-script.sh")
  tags = {  
//    Name = "${var.env-prefix}-ec2-instance-${count.index + 1}"
      Name = "${var.env-prefix}-ec2-instance"
  }
  
}
# TO create EBS volume
resource "aws_ebs_volume" "my-ebs-volume" {
  availability_zone = var.availability_zone
  size              = 20
  tags = {
    Name = "${var.env-prefix}-ebs-volume"
  }
}

# TO attach EBS volume to EC2 instance
resource "aws_volume_attachment" "ebs-volume-attachment" {
  device_name = "/dev/xvdf"
  volume_id   = aws_ebs_volume.my-ebs-volume.id
  instance_id = aws_instance.terraform-ec2-instance.id
} 

output "ec2_public_ip" {
//    value = aws_instance.terraform-ec2-instance[*].public_ip  
    value = aws_instance.terraform-ec2-instance.public_ip 
}