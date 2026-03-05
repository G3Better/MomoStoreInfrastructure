resource "yandex_kubernetes_cluster" "main" {
  name        = "momo-store-k8s"
  description = "K8s cluster for diplom project"
  network_id  = yandex_vpc_network.main.id

  master {
    version = var.k8s_version

    zonal {
      zone      = var.zone
      subnet_id = yandex_vpc_subnet.subnet_a.id
    }

    public_ip = true
  }

  service_account_id      = yandex_iam_service_account.k8s_control_plane.id
  node_service_account_id = yandex_iam_service_account.k8s_nodes.id

  depends_on = [
    yandex_resourcemanager_folder_iam_member.k8s_control_plane_editor,
    yandex_resourcemanager_folder_iam_member.k8s_nodes_editor
  ]
}

resource "yandex_kubernetes_node_group" "main" {
  cluster_id = yandex_kubernetes_cluster.main.id
  name       = "main-node-group"
  version    = var.k8s_version

  instance_template {
    platform_id = "standard-v3"

    resources {
      cores  = var.node_cores
      memory = var.node_memory_gb
    }

    boot_disk {
      type = var.node_disk_type
      size = var.node_disk_gb
    }

    network_interface {
      subnet_ids = [yandex_vpc_subnet.subnet_a.id]
      nat        = true
    }

  }

  scale_policy {
    fixed_scale {
      size = var.node_count
    }
  }

  allocation_policy {
    location {
      zone = var.zone
    }
  }
}
