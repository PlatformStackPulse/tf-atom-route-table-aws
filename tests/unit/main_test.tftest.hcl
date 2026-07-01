# Unit Tests for tf-atom-route-table-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:         terraform test -test-directory=tests/unit
# Run verbose:      terraform test -test-directory=tests/unit -verbose
# Run specific:     terraform test -test-directory=tests/unit -run "creates_when_enabled"
#
# Assertions target plan-KNOWN values only (the tf-label id string, resource
# count, and input pass-throughs). Computed values such as the route table's
# arn/id are unknown under a mock provider and must NOT be asserted on.

mock_provider "aws" {}

variables {
  # tf-label identity inputs
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module-specific required inputs
  vpc_id = "vpc-0123456789abcdef0"
}

# ---------------------------------------------------------------------------
# Test: module provisions the route table when enabled (default)
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = module.this.id == "eg-test-thing"
    error_message = "tf-label id should be 'eg-test-thing' for namespace=eg, stage=test, name=thing"
  }

  assert {
    condition     = length(aws_route_table.this) == 1
    error_message = "Exactly one aws_route_table should be planned when the module is enabled"
  }

  assert {
    condition     = aws_route_table.this[0].vpc_id == "vpc-0123456789abcdef0"
    error_message = "route table vpc_id should pass through the provided vpc_id input"
  }

  assert {
    condition     = output.enabled == true
    error_message = "enabled output should be true by default"
  }
}

# ---------------------------------------------------------------------------
# Test: module creates nothing when disabled
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_route_table.this) == 0
    error_message = "No aws_route_table should be planned when enabled = false"
  }

  assert {
    condition     = output.id == null
    error_message = "id output should be null when the module is disabled"
  }

  assert {
    condition     = output.arn == null
    error_message = "arn output should be null when the module is disabled"
  }
}
