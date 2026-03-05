resource "yandex_iam_service_account" "k8s_control_plane" {
  name = "sa-k8s-control-plane"
}

resource "yandex_iam_service_account" "k8s_nodes" {
  name = "sa-k8s-nodes"
}

resource "yandex_resourcemanager_folder_iam_member" "k8s_control_plane_agent" {
  folder_id = var.folder_id
  role      = "k8s.clusters.agent"
  member    = "serviceAccount:${yandex_iam_service_account.k8s_control_plane.id}"
}

resource "yandex_resourcemanager_folder_iam_member" "k8s_nodes_compute" {
  folder_id = var.folder_id
  role      = "compute.images.user"
  member    = "serviceAccount:${yandex_iam_service_account.k8s_nodes.id}"
}
