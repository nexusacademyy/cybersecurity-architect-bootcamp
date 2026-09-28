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

variable "log_bucket" {
  description = "Log archive bucket that receives this bucket's access logs (D02)."
  type        = string
  default     = "kestrel-log-archive-access-logs"
}

variable "expire_days" {
  description = "Days until a current object expires; null keeps it until a rule says otherwise (D04)."
  type        = number
  default     = null
}

variable "key_admin" {
  description = "Role that administers a confidential bucket's key: security-team (D01)."
  type        = string
  default     = null
}

variable "key_user" {
  description = "The one service role that may use a confidential bucket's key (D01)."
  type        = string
  default     = null
}
