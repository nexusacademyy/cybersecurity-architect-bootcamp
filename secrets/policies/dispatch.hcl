# dispatch: read its own secrets. Nothing else, and never write.
path "secret/data/dispatch/*" {
  capabilities = ["read"]
}
