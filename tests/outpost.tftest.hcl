provider "aws" {
  region                      = "eu-west-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
}

variables {
  name            = "outpost"
  azs             = ["eu-west-1a"]
  private_subnets = ["10.0.1.0/24"]
  outpost_subnets = ["10.0.50.0/24"]
  outpost_arn     = "arn:aws:outposts:eu-west-1:123456789012:outpost/op-0123456789abcdef0"
  outpost_az      = "eu-west-1a"
}

run "without_customer_owned_pool" {
  command = plan

  assert {
    condition     = aws_subnet.outpost[0].outpost_arn == var.outpost_arn && aws_subnet.outpost[0].customer_owned_ipv4_pool == null
    error_message = "An Outpost subnet should not require a customer-owned IPv4 pool."
  }
}

run "with_customer_owned_pool" {
  command = plan

  variables {
    customer_owned_ipv4_pool        = "ipv4pool-coip-0123456789abcdef0"
    map_customer_owned_ip_on_launch = true
  }

  assert {
    condition     = aws_subnet.outpost[0].customer_owned_ipv4_pool == var.customer_owned_ipv4_pool && aws_subnet.outpost[0].map_customer_owned_ip_on_launch
    error_message = "The subnet should map customer-owned IPs from the specified pool."
  }
}

run "with_customer_owned_pool_and_mapping_disabled" {
  command = plan

  variables {
    customer_owned_ipv4_pool        = "ipv4pool-coip-0123456789abcdef0"
    map_customer_owned_ip_on_launch = false
  }

  assert {
    condition     = aws_subnet.outpost[0].customer_owned_ipv4_pool == var.customer_owned_ipv4_pool && aws_subnet.outpost[0].map_customer_owned_ip_on_launch == false
    error_message = "An explicit false must be preserved when a pool is configured."
  }
}
