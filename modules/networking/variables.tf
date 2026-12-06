variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}


variable "environment" {
  type    = string
  default = "Development"
}

variable "client" {
  type = string
}
variable "project" {
  type = string
}

