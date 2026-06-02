variable "host_project_id" {
  type        = string
  description = "Project ID of the Shared VPC host project (network-prod-project)"
}

variable "service_project_id" {
  type        = string
  description = "Project ID of the application spoke project being attached"
}

variable "subnet_name" {
  type        = string
  description = "Name of the subnet in the host project to attach to this service project"
}
