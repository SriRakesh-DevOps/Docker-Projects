vpc_cidr_block    = "10.0.0.0/16"
env-prefix        = "dev"
availability_zone = "us-east-1a"
subnet_cidr_block = "10.0.1.0/24"
route_cidr_block  = "0.0.0.0/0"
ami-id            = "ami-0220d79f3f480ecf5"
instance_type     = "t3.micro"
ingress_ports    = [22, 80, 443, 8080, 8081, 27017, 3000]

/*instances = {
  "app1" = "t3.micro"
  "app2" = "t3.small"
  "app3" = "t3.medium"
}*/