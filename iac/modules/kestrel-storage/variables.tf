variable "name" {
  description = "Bucket name. Kestrel names start with kestrel-."
  type        = string
  validation {
    condition     = startswith(var.name, "kestrel-")
    error_message = "Kestrel bucket names start with kestrel-."
  }
}

variable "classification" {
  description = "Data classification from the attribute profile."
  type        = string
  validation {
    condition     = contains(["internal", "confidential"], var.classification)
    error_message = "classification must be internal or confidential."
  }
}

variable "owner" {
  description = "Team accountable for this bucket."
  type        = string
}
