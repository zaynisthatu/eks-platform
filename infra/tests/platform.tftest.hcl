mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }
  mock_resource "aws_iam_role" {
    defaults = { arn = "arn:aws:iam::111122223333:role/mock" }
  }
  mock_resource "aws_iam_openid_connect_provider" {
    defaults = { arn = "arn:aws:iam::111122223333:oidc-provider/mock" }
  }
  mock_resource "aws_eks_cluster" {
    defaults = { identity = [{ oidc = [{ issuer = "https://oidc.eks.us-east-1.amazonaws.com/id/MOCK" }] }] }
  }
}

run "two_zones_private_nodes" {
  command = apply
  assert {
    condition     = length(module.network.private_subnet_ids) == 2 && length(module.network.public_subnet_ids) == 2
    error_message = "expected 2 public and 2 private subnets"
  }
  assert {
    condition     = length(module.registry.urls) == 2
    error_message = "expected api and web repositories"
  }
}

run "rejects_single_node" {
  command = plan
  variables {
    node_count = 1
  }
  expect_failures = [var.node_count]
}
