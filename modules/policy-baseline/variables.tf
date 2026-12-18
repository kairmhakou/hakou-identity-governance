variable "management_group_id" {
  type = string
}

variable "allowed_locations" {
  type = list(string)
}

variable "required_tags" {
  type    = set(string)
  default = ["environment", "owner", "project"]
}

variable "enforce" {
  type    = bool
  default = false
}