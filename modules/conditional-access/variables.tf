variable "breakglass_object_ids" {
  type = list(string)
}

variable "state" {
  type    = string
  default = "enabledForReportingButNotEnforced"

  validation {
    condition     = contains(["enabled", "disabled", "enabledForReportingButNotEnforced"], var.state)
    error_message = "state must be enabled, disabled, or enabledForReportingButNotEnforced."
  }
}