mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]
    }
  }

  mock_data "aws_outposts_outpost" {
    defaults = {
      arn               = "arn:aws:outposts:eu-west-1:123456789012:outpost/op-0123456789abcdef0"
      availability_zone = "eu-west-1a"
    }
  }

  mock_resource "aws_vpc" {
    override_during = plan
    defaults = {
      ipv6_cidr_block = "2001:db8::/56"
    }
  }
}

run "dual_stack_outpost_subnets" {
  command = plan

  assert {
    condition     = output.outpost_subnets_cidr_blocks == tolist(["10.0.50.0/24", "10.0.51.0/24"])
    error_message = "The example should create the two configured Outpost subnets."
  }

  assert {
    condition     = output.outpost_subnets_ipv6_cidr_blocks == tolist(["2001:db8:0:2::/64", "2001:db8:0:3::/64"])
    error_message = "Each Outpost subnet should have its own IPv6 /64."
  }
}
