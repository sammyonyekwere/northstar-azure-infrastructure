variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "vm_password" {
  type      = string
  sensitive = true
}

variable "vm_username" {
  type = string
}

variable "client_id" {
  type      = string
  sensitive = true
}