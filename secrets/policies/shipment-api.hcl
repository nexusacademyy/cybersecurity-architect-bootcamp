# shipment-api: read its own secrets. Nothing else, and never write.
path "secret/data/shipment-api/*" {
  capabilities = ["read"]
}
