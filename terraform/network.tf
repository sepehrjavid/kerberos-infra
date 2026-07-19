locals {
  availability_zones = [
    "eu-north-1a",
    "eu-north-1b",
  ]
}

resource "aws_vpc" "main" {
  count = var.save_cost ? 0 : 1

  cidr_block           = var.vpc_cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "kerberos-${var.environment}-vpc"
  }
}

resource "aws_internet_gateway" "main" {
  count = var.save_cost ? 0 : 1

  vpc_id = aws_vpc.main[0].id

  tags = {
    Name = "kerberos-${var.environment}-igw"
  }
}

resource "aws_subnet" "public" {
  for_each = var.save_cost ? {} : {
    for index, availability_zone in local.availability_zones : availability_zone => index
  }

  vpc_id                  = aws_vpc.main[0].id
  availability_zone       = each.key
  cidr_block              = cidrsubnet(var.vpc_cidr_block, 8, each.value)
  map_public_ip_on_launch = true

  tags = {
    Name = "kerberos-${var.environment}-public-${each.key}"
  }
}

resource "aws_subnet" "private" {
  for_each = var.save_cost ? {} : {
    for index, availability_zone in local.availability_zones : availability_zone => index
  }

  vpc_id            = aws_vpc.main[0].id
  availability_zone = each.key
  cidr_block        = cidrsubnet(var.vpc_cidr_block, 8, each.value + 10)

  tags = {
    Name = "kerberos-${var.environment}-private-${each.key}"
  }
}

resource "aws_route_table" "public" {
  count = var.save_cost ? 0 : 1

  vpc_id = aws_vpc.main[0].id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main[0].id
  }

  tags = {
    Name = "kerberos-${var.environment}-public"
  }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public[0].id
}

resource "aws_eip" "nat" {
  count = var.save_cost ? 0 : 1

  domain = "vpc"

  tags = {
    Name = "kerberos-${var.environment}-nat"
  }
}

resource "aws_nat_gateway" "main" {
  count = var.save_cost ? 0 : 1

  allocation_id = aws_eip.nat[0].id
  subnet_id     = values(aws_subnet.public)[0].id

  tags = {
    Name = "kerberos-${var.environment}-nat"
  }

  depends_on = [aws_internet_gateway.main]
}

resource "aws_route_table" "private" {
  count = var.save_cost ? 0 : 1

  vpc_id = aws_vpc.main[0].id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[0].id
  }

  tags = {
    Name = "kerberos-${var.environment}-private"
  }
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[0].id
}
