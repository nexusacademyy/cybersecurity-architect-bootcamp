# key-custodian: the security team manages the key's lifecycle.
# It can rotate and configure the key. It cannot encrypt or decrypt data.
path "transit/keys/shipment-pii" {
  capabilities = ["read"]
}
path "transit/keys/shipment-pii/rotate" {
  capabilities = ["update"]
}
path "transit/keys/shipment-pii/config" {
  capabilities = ["update"]
}
