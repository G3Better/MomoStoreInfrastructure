variable "cloud_id" {
  type = string
}

variable "folder_id" {
  type = string
}

variable "zone" {
  type    = string
  default = "ru-central1-a"
}

variable "k8s_version" {
  type    = string
  default = "1.33"
}

variable "subnet_cidr" {
  type    = string
  default = "10.10.0.0/24"
}

variable "node_count" {
  type    = number
  default = 2
}

variable "node_cores" {
  type    = number
  default = 2
}

variable "node_memory_gb" {
  type    = number
  default = 4
}

variable "node_disk_type" {
  type    = string
  default = "network-hdd"
}

variable "node_disk_gb" {
  type    = number
  default = 100
}

variable "sa_key_file" {
  type        = string
  description = "Path to YC service account key file (json). In CI можно генерировать/подкладывать артефактом."
}
