# Momo Store Infrastructure

## GitFlow 
В данном проекте используется Feature Branch Workflow:
Ветка main содержит текущее состояние проекта.
Для разработки нового функционала используются ветки feature/<name>
Затем они мержутся в ветку main.
Ветки release/X.Y.Z используются для выкатки новых версий на стенды.
Ветки hotfix/X.Y.Z-n используются для быстрых фиксов и выкатки их на стенды.

## SemVer и правила изменения версий

Используется SemVer: MAJOR.MINOR.PATCH

• MAJOR — несовместимые изменения API/контрактов или поведения.
• MINOR — новая функциональность без нарушения обратной совместимости.
• PATCH — исправления багов без изменения публичных контрактов.

## Infrastructure/terraform — Terraform-конфигурация для развёртывания и сопровождения базовой инфраструктуры проекта

Директория содержит Terraform-код для поднятия базовых ресурсов в Yandex Cloud, включая IAM, VPC и Kubernetes-кластер.  
State хранится в S3-совместимом Object Storage (Yandex Object Storage).

### Используемые файлы

- version.tf — требования к версии Terraform и провайдера yandex.
- backend.tf — настройка backend’а для Terraform state (S3-compatible).
- main.tf — настройка провайдера yandex (cloud/folder/zone и ключ сервисного аккаунта).
- iam.tf — создание сервисных аккаунтов для Kubernetes control-plane и worker-нод, а также выдача прав на folder.
- vpc.tf — создание сети VPC и подсети.
- k8s.tf — создание Kubernetes-кластера и node group.
- variables.tf — входные переменные (ID облака/каталога, версия K8s, зона, путь к key-файлу SA).
- outputs.tf — выходные значения (ID/имя кластера и внешний endpoint мастера).

### Переменные (variables.tf)

## Обязательные (без default):
- cloud_id (string) — ID облака YC
- folder_id (string) — ID каталога YC
- sa_key_file (string) — путь до json key-файла сервисного аккаунта

## С дефолтами:
- zone (string, default: ru-central1-a) — зона размещения
- k8s_version (string, default: 1.33) — версия Kubernetes
- subnet_cidr (string, default: 10.10.0.0/24) — CIDR подсети под кластер

## Параметры нод (MVP с запасом под Prometheus/Grafana/Loki в том же кластере):
- node_count (number, default: 2) — количество worker-нод
- node_cores (number, default: 2) — vCPU на ноду
- node_memory_gb (number, default: 4) — RAM (ГБ) на ноду
- node_disk_type (string, default: network-hdd) — тип диска ноды
- node_disk_gb (number, default: 100) — размер диска (ГБ) на ноду

### Необходимые команды для работы
```
cd terraform
export AWS_ACCESS_KEY_ID="<key_id>"            
export AWS_SECRET_ACCESS_KEY="<access_key>"

terraform init
terraform validate

terraform plan \
  -var "cloud_id=<cloud_id>" \
  -var "folder_id=<folder_id>" \
  -var "sa_key_file=<путь к json key file>"

terraform apply \
  -var "cloud_id=<cloud_id>" \
  -var "folder_id=<folder_id>" \
  -var "sa_key_file=<путь к json key file>"
    
terraform destroy \
  -var "cloud_id=<cloud_id>" \
  -var "folder_id=<folder_id>" \
  -var "sa_key_file=<путь к json key file>"
```

## Infrastructure/kubernetes

### backend — Kubernetes-манифесты для Backend-сервиса

Директория содержит манифесты для развёртывания backend-приложения в Kubernetes: конфигурация окружения, деплоймент и сервис.

### Используемые файлы

- configmap.yaml — configMap backend-config с переменными окружения.
- deployment.yaml — содержит описание deployment для backend сервиса.
- secrets.yaml — содержит docker секрет для backend и frontend для скачивания docker образов.
- service.yaml — содержит описание сервиса для backend сервиса (по умолчанию доступен по порту 8081).

### frontend — Kubernetes-манифесты для Frontend-сервиса

Директория содержит манифесты для развёртывания frontend-приложения в Kubernetes: конфигурация окружения, деплоймент, сервис и ingress.

- configmap.yaml — configMap frontend содержит nginx настройки.
- deployment.yaml — содержит описание deployment для frontend сервиса.
- service.yaml — содержит описание сервиса для backend сервиса (по умолчанию доступен по порту 8080).
- ingress.yaml — содержит описание ingress для внешнего доступа к сервису (по умолчанию доступен по url std-int-011-07.momo-store.cloud).

### Необходимые команды для работы

• Создать namespace:
```
kubectl create namespace momo-store
```
• Применить docker-секреты (файл содержит секреты для backend и frontend):
```
kubectl apply -f Infrastructure/kubernetes/backend/secrets.yaml -n momo-store
```
• Backend (config, service, затем deployment):
```
kubectl apply -f Infrastructure/kubernetes/backend/configmap.yaml -n momo-store
kubectl apply -f Infrastructure/kubernetes/backend/service.yaml -n momo-store
kubectl apply -f Infrastructure/kubernetes/backend/deployment.yaml -n momo-store
```
• Frontend (config, service, затем deployment, и в конце ingress):
```
kubectl apply -f Infrastructure/kubernetes/frontend/configmap.yaml -n momo-store
kubectl apply -f Infrastructure/kubernetes/frontend/service.yaml -n momo-store
kubectl apply -f Infrastructure/kubernetes/frontend/deployment.yaml -n momo-store
kubectl apply -f Infrastructure/kubernetes/frontend/ingress.yaml -n momo-store
```
### Примечание
Если вы создаёте данные файлы в ненастроенном kubernetes, не забудьте что нужен nginx-ingress-controller.
Если после поднятия nginx в вашем ingress нету externalIP, даже спустя некоторое время, то выполните команду:
```
kubectl get svc -n ingress-nginx ingress-nginx-controller -o wide
```
если она вернёт пустой результат, то необходимо установить nginx-ingress-controller, самый быстрый способ сделать это последством Helm и следующих команд:
```
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
kubectl create namespace ingress-nginx
helm install ingress-nginx ingress-nginx/ingress-nginx --namespace ingress-nginx
```
Затем использовав эту команду или через UI можно будет узнать externalIP:
```
kubectl get svc -n ingress-nginx ingress-nginx-controller -o wide
```
Далее его нужно завести для него соотвестующую dns запись типа А.
На личном пк на Windows достаточно добавить файл по пути (по умолчанию):
C:\Windows\System32\drivers\etc\hosts
в формате:
```
<externalIP> <url ingress по умолчанию в данном проекте std-int-011-07.momo-store.cloud>
```

## Infrastructure/helm

### momo-store-chart — Helm chart для развертывания приложения

Директория содержит Helm chart, который собирает в себя под-чарты или шаблоны для Backend и Frontend. Chart позволяет удобно устанавливать, обновлять и удалять все компоненты приложения одной командой.

Пример структуры (файлы и подпапки в chart):
- Chart.yaml — метаданные чарта.
- values.yaml — значения по умолчанию для чарта (environment и dockerpullsecret).
- charts/backend — подпакет/чарт для Backend (Chart.yaml, values.yaml, templates/*).
- charts/frontend — подпакет/чарт для Frontend (Chart.yaml, values.yaml, templates/*).
- templates/ — общие шаблоны чарта (например секреты, _helpers.tpl и пр.).
- templates/secret.yaml — шаблон для docker registry secretw.

### Пояснение по ключевым файлам внутри charts

- charts/backend/templates/configmap.yaml — configMap для backend (заполняется переменными для работы сервиса).
- charts/backend/templates/deployment.yaml — Deployment для backend (основной деплоймент для бекэнда).
- charts/backend/templates/service.yaml — Service для backend (указывается порт, по которому в namespace будет доступен бекэнд).
- charts/frontend/templates/configmap.yaml — configMap для frontend/nginx.
- charts/frontend/templates/deployment.yaml — Deployment для frontend.
- charts/frontend/templates/service.yaml — Service для frontend.
- charts/frontend/templates/ingress.yaml — Ingress для внешнего доступа (по умолчанию host = std-int-011-07.momo-store.cloud).
- templates/secret.yaml — создание docker-registry секрет.

### Необходимые команды для работы с Helm

- Установка чарта (из директории репозитория):
  ```
  helm install momo-store ./helm/momo-store-chart -n momo-store --create-namespace
  ```

- Переустановка / обновление релиза:
  ```
  helm upgrade momo-store ./helm/momo-store-chart -n momo-store -f ./helm/momo-store-chart/values.yaml
  ```


- Просмотр статуса релиза:
  ```
  helm status momo-store -n momo-store
  ```

- Удаление релиза и связанных Kubernetes-ресурсов:
  ```
  helm uninstall momo-store -n momo-store
  ```

- Прогоны проверок и рендер шаблонов:
  ```
  helm lint ./helm/momo-store-chart
  helm template ./helm/momo-store-chart -n momo-store > rendered.yaml
  ```

### Важные примечания
- Если ваш кластер не настроен на provision externalIP для ingress-controller, установите nginx-ingress-controller (пример через Helm):
  ```
  helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
  helm repo update
  kubectl create namespace ingress-nginx
  helm install ingress-nginx ingress-nginx/ingress-nginx --namespace ingress-nginx
  ```
- Затем узнайте externalIP:
  ```
  kubectl get svc -n ingress-nginx ingress-nginx-controller -o wide
  ```
- Пропишите соответствующую A-запись в DNS или добавьте в локальный hosts:
  ```
  <externalIP> std-int-011-07.momo-store.cloud
  ```

## Infrastructure/monitoring

### Monitoring

Директория содержит dashboard для grafana и скриншот примера дашборда
Сами же helm чарты необходимые для мониторинга находятся в разделе infrasturcture/helm.

### Пояснение по ключевым файлам внутри charts

Для установки мониторинга, при установке основного сервиса, необходимо в корневом values.yaml их активировать:
По указанным url будут доступны необходимые ресурсы, не забудьте добавить необходимые записи в DNS.

```
global:
  monitoring:
    prometheus:
      enable: true
      url: std-int-011-07.prometheus.momo-store.cloud
    grafana:
      enable: true
      url: std-int-011-07.grafana.momo-store.cloud
    alertmanager:
      enable: true
      url: std-int-011-07.alertmanager.momo-store.cloud
    loki:
      enable: true
      url: std-int-011-07.loki.momo-store.cloud        
```

Дополнительно для корректной работы Loki необходимо установить Promtail, посредством следующих команд:
```
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
helm upgrade --install loki grafana/loki -n momo-store
```

Добавление datasource Loki и Prometheus идут стандартными путями, подключение в рамках одного namespace можно выполнить через services: http://loki:3100 и http://prometheus:9090 соотвественно.
Если вы используете alertmanager, то необходимо выполнить следующий код, чтобы передать bot_token и chat_id:
```
kubectl -n "<$NAMESPACE>" create secret generic alertmanager-telegram 
  --from-literal=bot_token="<$TELEGRAM_BOT_TOKEN>" 
  --from-literal=chat_id="<$TELEGRAM_CHAT_ID>" 
  --dry-run=client -o yaml | kubectl apply -f
```