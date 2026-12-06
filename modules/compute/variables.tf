variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "network_interface_id" {
  type = string
}

variable "vm_username" {
  type = string
}

variable "vm_password" {
  type      = string
  sensitive = true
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
