# Домашнее задание к занятию "Домашнее задание по лекции "ELK"" - Костенко Максим Павлович

## Задание 1. Elasticsearch

**Цель:** Установить и запустить Elasticsearch, изменить параметр `cluster_name` на случайное значение.

### Решение

Elasticsearch запущен в Docker-контейнере через `docker-compose.yml`. Параметр `cluster.name` установлен в `netology-hw-cluster-random-777`, безопасность отключена (`xpack.security.enabled=false`) для упрощения учебной настройки.

Перед запуском на хосте был увеличен лимит виртуальной памяти:
```bash
sudo sysctl -w vm.max_map_count=262144
```

Проверка работы кластера:
```bash
curl -X GET 'localhost:9200/_cluster/health?pretty'
```

### Скриншот

<img width="1109" height="476" alt="изображение" src="https://github.com/user-attachments/assets/627662b8-5f6c-4a08-ab2e-251679efc97e" />

---

## Задание 2. Kibana

**Цель:** Установить и запустить Kibana, выполнить запрос `GET /_cluster/health?pretty` через Dev Tools.

### Решение

Kibana добавлен в `docker-compose.yml` и подключён к Elasticsearch по адресу `http://elasticsearch:9200`.

Адрес интерфейса: `http://localhost/app/dev_tools#/console`

В консоли Dev Tools выполнен запрос:
```
GET /_cluster/health?pretty
```

### Скриншот

<img width="1276" height="369" alt="изображение" src="https://github.com/user-attachments/assets/8c07a080-1258-472e-b418-ef8f97d1f74d" />

---

## Задание 3. Logstash

**Цель:** Установить Logstash и Nginx, настроить отправку access-лога Nginx в Elasticsearch через Logstash.

### Решение

1. Создан файл `logstash.conf` с input `file` (чтение `/var/log/nginx/access.log`), filter `grok` (шаблон `COMBINEDAPACHELOG`) и output в Elasticsearch в индекс `nginx-logstash-%{+YYYY.MM.dd}`.
2. В `docker-compose.yml` добавлены сервисы `nginx` и `logstash` с общим томом `./nginx_logs`.
3. Сгенерирован тестовый трафик: `curl http://localhost`.
4. В Kibana создан Index Pattern `nginx-logstash-*`.

### Скриншот

<img width="2553" height="470" alt="изображение" src="https://github.com/user-attachments/assets/3b5474df-fae5-44f8-96dc-c645eb92a387" />

---

## Задание 4. Filebeat

**Цель:** Переключить доставку логов Nginx с Logstash на Filebeat.

### Решение

1. Создан файл `filebeat.yml` с input `filestream` (путь `/var/log/nginx/access.log`) и output напрямую в Elasticsearch в индекс `nginx-filebeat-%{+yyyy.MM.dd}`.
2. Сервис `logstash` остановлен (`docker-compose stop logstash`) во избежание дублирования.
3. Запущен сервис `filebeat` с правами `root` для чтения файлов логов.
4. Сгенерирован тестовый трафик: `curl http://localhost/filebeat-test`.
5. В Kibana создан Index Pattern `nginx-filebeat-*`.

### Скриншот

<img width="1276" height="439" alt="изображение" src="https://github.com/user-attachments/assets/18074507-16c8-48dc-b52c-709e0c5ef71f" />

---

## Задание 5*. Доставка данных

**Цель:** Настроить поставку лога в Elasticsearch через Logstash и Filebeat любого другого сервиса (не Nginx).

### Описание приложения

В качестве источника используется **тестовое приложение `myapp`** — контейнер на базе `alpine:latest`, который каждые 10 секунд записывает строку вида:

```
[INFO] 2026-12-26T12:25:38+00:00 - User login successful from 192.168.1.100
```

в файл `/var/log/myapp/app.log`. Лог эмулирует события авторизации пользователей.

### Цепочка доставки

```
myapp (Alpine) → /var/log/myapp/app.log → Filebeat → Logstash (порт 5044) → Elasticsearch → Kibana
```

- **Filebeat** читает файл и добавляет поле `log_type: myapp_log`, отправляет данные в Logstash.
- **Logstash** принимает данные через input `beats`, применяет фильтр `grok` с шаблоном `\[%{LOGLEVEL:level}\] %{TIMESTAMP_ISO8601:timestamp} - %{GREEDYDATA:log_message}` и пишет в индекс `myapp-logs-%{+YYYY.MM.dd}`.
- В Kibana создан Data View `myapp-logs-*`.

### Скриншот

<img width="1269" height="720" alt="изображение" src="https://github.com/user-attachments/assets/428d4ead-a8b9-4f41-b0c6-69e4669bfb36" />

