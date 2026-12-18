variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "workspace_name" { type = string }

variable "sku" {
  type    = string
  default = "PerGB2018"
}
variable "retention_in_days" {
  type    = number
  default = 31
}
variable "daily_quota_gb" {
  type    = number
  default = 0.5
}
variable "tags" {
  type    = map(string)
  default = {}
}