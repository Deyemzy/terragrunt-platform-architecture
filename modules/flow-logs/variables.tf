variable "name" {
  description = "Base name for the flow log bucket and flow log."
  type        = string
}

variable "vpc_id" {
  description = "VPC to capture traffic from."
  type        = string
}

variable "traffic_type" {
  description = "Which traffic to log: ACCEPT, REJECT or ALL."
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ACCEPT", "REJECT", "ALL"], var.traffic_type)
    error_message = "traffic_type must be ACCEPT, REJECT or ALL."
  }
}

variable "retention_days" {
  description = "Days to keep log files before S3 deletes them."
  type        = number
  default     = 30

  validation {
    condition     = var.retention_days >= 1
    error_message = "retention_days must be at least 1."
  }
}

variable "force_destroy" {
  description = "Allow destroy to delete the bucket even if it still holds logs. Keep false where logs matter."
  type        = bool
  default     = false
}
