variable "root_id"           { type = string }
variable "root_display_name" { type = string }

variable "level1" {
  type = map(string) # id => display name, children of the root mg
}

variable "level2" {
  type = map(object({ display_name = string, parent = string }))
}