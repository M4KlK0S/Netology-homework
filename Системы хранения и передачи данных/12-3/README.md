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

<img width="1109" height="476" alt="изображение" src="https://github.com/user-attachments/assets/b9c936d3-0c2b-4222-aa84-fc78094a756a" />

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

<img width="1276" height="369" alt="изображение" src="https://github.com/user-attachments/assets/4a11bf67-655a-403d-9139-7ce6616b1c3f" />

---

## Задание 3. Logstash

**Цель:** Установить Logstash и Nginx, настроить отправку access-лога Nginx в Elasticsearch через Logstash.

### Решение

1. Создан файл `logstash.conf` с input `file` (чтение `/var/log/nginx/access.log`), filter `grok` (шаблон `COMBINEDAPACHELOG`) и output в Elasticsearch в индекс `nginx-logstash-%{+YYYY.MM.dd}`.
2. В `docker-compose.yml` добавлены сервисы `nginx` и `logstash` с общим томом `./nginx_logs`.
3. Сгенерирован тестовый трафик: `curl http://localhost`.
4. В Kibana создан Index Pattern `nginx-logstash-*`.

### Скриншот

<img width="2553" height="470" alt="изображение" src="https://github.com/user-attachments/assets/71a91285-c1f6-4fab-ae49-93bea4c8608a" />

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

<img width="1276" height="439" alt="изображение" src="https://github.com/user-attachments/assets/5650254a-fd4f-4c1f-9803-02b34e8b6f72" />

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

<img width="1269" height="720" alt="изображение" src="https://github.com/user-attachments/assets/3ba80c30-3072-4b32-aa85-8e1c17a4be8f" />

