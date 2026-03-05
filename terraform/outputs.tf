output "cluster_id" {
  value = yandex_kubernetes_cluster.main.id
}

output "cluster_name" {
  value = yandex_kubernetes_cluster.main.name
}

output "cluster_external_endpoint" {
  value = yandex_kubernetes_cluster.main.master[0].external_v4_endpoint
}
