resource "aws_vpc" "my-vpc" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"

  tags = {
    Name = "vpc-${var.environment}"
  }
}
resource "aws_subnet" "publicSubnet" {
  count             = var.publicSubnetCount
  vpc_id            = aws_vpc.my-vpc.id
  cidr_block        = element(var.publicSubnetCidrList, count.index)
  availability_zone = element(var.availabilityZones, count.index)
  tags = {
    Name = "publicsubnet-${var.environment}"
  }
}
resource "aws_subnet" "privateSubnet" {
  count             = var.privateSubnetCount
  vpc_id            = aws_vpc.my-vpc.id
  cidr_block        = element(var.privateSubnetCidrList, count.index)
  availability_zone = element(var.availabilityZones, count.index)

  tags = {
    Name = "private subnet-${var.environment}"
  }
}
resource "aws_internet_gateway" "my-igw" {
  vpc_id = aws_vpc.my-vpc.id
}


resource "aws_route_table" "publicRouteTable" {
  vpc_id = aws_vpc.my-vpc.id
  tags = {
    Name = "publicSubnetRouteTable"
  }
}

resource "aws_route_table_association" "publicRouteTableAssociation" {
  count          = var.publicSubnetCount
  subnet_id      = aws_subnet.publicSubnet[count.index].id
  route_table_id = aws_route_table.publicRouteTable.id
}

resource "aws_route" "pubs-route" {
  route_table_id         = aws_route_table.publicRouteTable.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.my-igw.id
}

resource "aws_route_table" "privateRouteTable" {
  count  = var.privateSubnetCount
  vpc_id = aws_vpc.my-vpc.id
  tags = {
    Name = "publicSubnetRouteTable"
  }
}
resource "aws_route_table_association" "privateRouteTableAssociation" {
  count          = var.privateSubnetCount
  subnet_id      = aws_subnet.privateSubnet[count.index].id
  route_table_id = aws_route_table.privateRouteTable[count.index].id
}
resource "aws_route" "privs-route" {
  count                  = var.privateSubnetCount
  route_table_id         = aws_route_table.privateRouteTable[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.my-nat-gw[count.index].id
}

resource "aws_nat_gateway" "my-nat-gw" {
  count         = var.privateSubnetCount
  allocation_id = aws_eip.main[count.index].id
  subnet_id     = aws_subnet.publicSubnet[count.index].id
  tags = {
    Name = "gw NAT"
  }
  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.my-igw]
}

resource "aws_eip" "main" {
  count  = var.privateSubnetCount
  domain = "vpc"

  tags = {
    Name = "eip for nat gateway"
  }

  depends_on = [aws_internet_gateway.my-igw]
}