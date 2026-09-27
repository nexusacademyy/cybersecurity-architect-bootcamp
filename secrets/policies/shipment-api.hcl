# shipment-api: read its own secrets, and ask for a short-lived database credential.
# Nothing else, and never write.
path "secret/data/shipment-api/*" {
  capabilities = ["read"]
}
path "database/creds/shipment-reader" {
  capabilities = ["read"]
}
