variable "scope" {
  type = string
}

variable "role_name" {
  type = string
}

variable "principal_id" {
  type = string
}

variable "justification" {
  type    = string
  default = "Managed by Terraform PIM module"
}

variable "duration_days" {
  type    = number
  default = 30
}