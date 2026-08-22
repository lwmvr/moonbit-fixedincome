$ErrorActionPreference = "Stop"
moon check --target all --deny-warn
moon test --target all --deny-warn
moon run cmd/fixedincome
moon run cmd/benchmark
