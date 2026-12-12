variable "subscription_id" {
  description = "Subscription id of the Azure subscription"
  type        = string
}

variable "backend_storage_account_name" {
  description = "Globally unique storage account name for the remote backend (3-24 lowercase letters or numbers)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.backend_storage_account_name))
    error_message = "backend_storage_account_name must contain 3-24 lowercase letters or numbers."
  }
}

variable "backend_storage_container_name" {
  description = "Storage container for remote backend"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name for bootstrap resources"
  type        = string
}

variable "location" {
  description = "Location for bootstrap resources"
  type        = string
}
