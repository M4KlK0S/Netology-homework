# "Домашнее задание к занятию «Disaster recovery и Keepalived»" - Костенко Максим

## Задание (Keepalived)

Был настроен веб-сервер Nginx, написан Bash-скрипт проверки порта и файла, а также настроен Keepalived для переезда виртуального IP.

### Bash-скрипт (check_web.sh)
```bash
#!/bin/bash
# Проверяем доступность 80 порта
if curl -s -o /dev/null -w "%{http_code}" http://localhost:80 | grep -q "20>
    # Проверяем наличие файла index.html
    if [ -f /var/www/html/index.html ]; then
        exit 0 # Всё хорошо
    fi
fi
exit 1 # Что-то не так (порт недоступен или нет файла)
```
## Конфигурация Keepalived

### keepalived-master.conf
```conf
vrrp_script check_web {
    script "/etc/keepalived/check_web.sh"
    interval 3
    fall 2
    rise 2
}

vrrp_instance VI_1 {
    state MASTER
    interface enp0s3
    virtual_router_id 51
    priority 100
    advert_int 1
    authentication {
        auth_type PASS
        auth_pass 1111
    }
    virtual_ipaddress {
        10.0.2.100/24
    }
    track_script {
        check_web
    }
}
```
### keepalived-backup.conf
```conf
vrrp_script check_web {
    script "/etc/keepalived/check_web.sh"
    interval 3
    fall 2
    rise 2
}

vrrp_instance VI_1 {
    state BACKUP
    interface enp0s3
    virtual_router_id 51
    priority 90
    advert_int 1
    authentication {
        auth_type PASS
        auth_pass 1111
    }
    virtual_ipaddress {
        10.0.2.100/24
    }
    track_script {
        check_web
    }
}
```
## Демонстрация переезда IP

При удалении файла index.html на первой машине (MASTER), скрипт возвращает ошибку, и Keepalived переносит виртуальный IP на вторую машину (BACKUP).

## Скриншот переезда IP:

### До переезда
<img width="1911" height="503" alt="image" src="https://github.com/user-attachments/assets/e33aae23-f42e-4974-b80f-a8db13c46de3" />

### После переезда
<img width="1911" height="508" alt="image" src="https://github.com/user-attachments/assets/91da722d-3cf8-44a8-b09e-2ea081358a26" />
