# secrets/bao.hcl - added to the dev server's configuration. OpenBao 2 enables audit
# devices from configuration only; its API refuses.
audit "file" "file" {
  options {
    file_path = "/openbao/logs/audit.log"
  }
}
