# pii-app: the Shipment API encrypts and decrypts consignee details BY KEY NAME.
# It can never read, export, rotate or configure the key.
path "transit/encrypt/shipment-pii" {
  capabilities = ["update"]
}
path "transit/decrypt/shipment-pii" {
  capabilities = ["update"]
}
