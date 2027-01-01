# Test output

```
$ tofu test   # infra
tests/platform.tftest.hcl... pass
  run "two_zones_private_nodes"... pass
  run "rejects_single_node"... pass

Success! 2 passed, 0 failed.
$ tofu validate   # addons
Success! The configuration is valid.
```
