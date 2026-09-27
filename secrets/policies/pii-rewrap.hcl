# pii-rewrap: a batch job moves old ciphertext onto the newest key version.
# Ciphertext in, ciphertext out: it never sees a plaintext.
path "transit/rewrap/shipment-pii" {
  capabilities = ["update"]
}
