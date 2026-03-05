resource "yandex_vpc_network" "main" {
  name = "momo-store-net"
}

resource "yandex_vpc_subnet" "subnet_a" {
  name           = "momo-store-subnet-a"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}
