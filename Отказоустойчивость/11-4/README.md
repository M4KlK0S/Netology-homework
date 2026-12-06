# "Домашнее задание к занятию «Отказоустойчивость в облаке»" - Костенко Максим

## Задание 1

**Цель:** Создать отказоустойчивый кластер в Yandex Cloud с использованием Terraform, состоящий из двух виртуальных машин, целевой группы и сетевого балансировщика нагрузки.

**Что сделано:**
1. Созданы 2 идентичные виртуальные машины с помощью аргумента `count`.
2. Создана целевая группа (`yandex_lb_target_group`), в которую автоматически добавлены обе ВМ.
3. Создан сетевой балансировщик нагрузки (`yandex_lb_network_load_balancer`), который слушает порт 80 и передает трафик на порт 80 ВМ.
4. Настроен HTTP healthcheck на порт 80 для проверки доступности Nginx.
5. Установка Nginx автоматизирована через `user-data` (cloud-init).
6. Для соблюдения ограничений квот (3 vCPU в зоне `ru-central1-a`) и повышения отказоустойчивости, виртуальные машины разнесены по разным зонам доступности (`ru-central1-a` и `ru-central1-d`). Для доступа в интернет настроен NAT-шлюз.

### Terraform Playbook

```hcl
terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
  }
}

provider "yandex" {
  service_account_key_file = "authorized_key.json"
  zone                     = "ru-central1-a"
}

# Сеть (без NAT-шлюза — экономим квоты)
resource "yandex_vpc_network" "net" {
  name = "hw-network"
}

# NAT-шлюз для выхода в интернет
resource "yandex_vpc_gateway" "nat_gateway" {
  name = "hw-nat-gateway"
  shared_egress_gateway {}
}

# Таблица маршрутизации
resource "yandex_vpc_route_table" "nat" {
  name       = "hw-nat-route"
  network_id = yandex_vpc_network.net.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat_gateway.id
  }
}

# Подсеть в зоне A
resource "yandex_vpc_subnet" "subnet_a" {
  name           = "hw-subnet-a"
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.net.id
  v4_cidr_blocks = ["192.168.10.0/24"]
  route_table_id = yandex_vpc_route_table.nat.id
}

# Подсеть в зоне D
resource "yandex_vpc_subnet" "subnet_d" {
  name           = "hw-subnet-d"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.net.id
  v4_cidr_blocks = ["192.168.20.0/24"]
  route_table_id = yandex_vpc_route_table.nat.id
}

# Образ Ubuntu 22.04
data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

# Две идентичные ВМ с Nginx через cloud-init
resource "yandex_compute_instance" "web" {
  count = 2
  name  = "web-vm-${count.index + 1}"
  zone        = count.index == 0 ? "ru-central1-a" : "ru-central1-d"
  platform_id = "standard-v3"

  resources {
    cores  = 2
    memory = 2
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = 10
    }
  }

  network_interface {
    # Выбираем подсеть в зависимости от индекса
    subnet_id = count.index == 0 ? yandex_vpc_subnet.subnet_a.id : yandex_vpc_subnet.subnet_d.id
    nat       = false
  }

  metadata = {
    user-data = <<EOF
#cloud-config
runcmd:
  - [ sh, -c, "sleep 20 && apt-get update && apt-get install -y nginx && systemctl start nginx && systemctl enable nginx" ]
EOF
  }
}

# Целевая группа с автоматическим добавлением обеих ВМ
resource "yandex_lb_target_group" "web-tg" {
  name = "web-target-group"

  dynamic "target" {
    for_each = yandex_compute_instance.web
    content {
      # Выбираем подсеть в зависимости от индекса ВМ (0 - это зона A, 1 - зона D)
      subnet_id = target.key == 0 ? yandex_vpc_subnet.subnet_a.id : yandex_vpc_subnet.subnet_d.id
      address   = target.value.network_interface[0].ip_address
    }
  }
}

# Сетевой балансировщик с healthcheck
resource "yandex_lb_network_load_balancer" "web-lb" {
  name = "web-load-balancer"

  listener {
    name = "http-listener"
    port = 80
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.web-tg.id

    healthcheck {
      name = "http-healthcheck"
      http_options {
        port = 80
        path = "/"
      }
    }
  }
}

# Вывод публичного IP балансировщика для проверки
output "lb_public_ip" {
  value = tolist(tolist(yandex_lb_network_load_balancer.web-lb.listener)[0].external_address_spec)[0].address
}
```
Результаты проверки

Скриншот статуса балансировщика и целевой группы:

(Балансировщик в статусе Active, обе ВМ в целевой группе в состоянии Healthy)

<img width="688" height="1198" alt="изображение" src="https://github.com/user-attachments/assets/58031ecc-11f7-41a0-856d-a0ebda94106a" />

Скриншот страницы, которая открылась при запросе IP-адреса балансировщика:

<img width="1256" height="276" alt="изображение" src="https://github.com/user-attachments/assets/f555f569-4513-4518-a20b-6bf7fc4df9d7" />
