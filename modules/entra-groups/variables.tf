variable "groups" {
  description = "Map of Entra ID security groups to create."
  type = map(object({
    description        = string
    assignable_to_role = optional(bool, false)
  }))
}