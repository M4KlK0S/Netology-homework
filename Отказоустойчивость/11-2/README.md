# Практическое задание с самопроверкой к занятию «Кластеризация и балансировка нагрузки» - Костенко Максим

1. Создай директории и файлы:
   ```bash
   mkdir -p ~/server1 ~/server2 ~/server3 ~/server4
   echo "Server 1 Port 8888" > ~/server1/index.html
   echo "Server 2 Port 9999" > ~/server2/index.html
   echo "Server 3 Port 7777" > ~/server3/index.html
   echo "Server 4 Port 6666" > ~/server4/index.html
   ```
2. Запусти 4 сервера в фоне (каждый в своей папке):
   ```bash
   cd ~/server1 && python3 -m http.server 8888 &
   cd ~/server2 && python3 -m http.server 9999 &
   cd ~/server3 && python3 -m http.server 7777 &
   cd ~/server4 && python3 -m http.server 6666 &
   ```
### Задание 1. Балансировка Round-robin на 4 уровне (TCP)

**Цель:** HAProxy распределяет TCP-трафик по кругу между двумя серверами.

1. Открой конфиг HAProxy:
   ```bash
   sudo nano /etc/haproxy/haproxy.cfg
   ```
2. В самый **конец** файла добавь секцию:
   ```haproxy
   listen web_tcp
       bind :1325
       mode tcp
       balance roundrobin
       server s1 127.0.0.1:8888 check inter 3s
       server s2 127.0.0.1:9999 check inter 3s
   ```
3. Перезапусти и проверь:
   ```bash
   sudo systemctl restart haproxy
   curl http://localhost:1325
   curl http://localhost:1325
   curl http://localhost:1325
   ```
   *Ответы должны чередоваться: Server 1, Server 2, Server 1...*

---

### Задание 2. Weighted Round Robin на 7 уровне (HTTP)

**Цель:** Балансировка только для домена `example.local` с весами (2 и 3).

1. В том же файле `haproxy.cfg` добавь (или измени) секции:
   ```haproxy
   frontend example
       mode http
       bind :8088
       acl is_example_local hdr(host) -i example.local
       use_backend web_servers if is_example_local
       default_backend no_match

   backend web_servers
       mode http
       balance roundrobin
       server s1 127.0.0.1:8888 weight 2 check
       server s2 127.0.0.1:9999 weight 3 check

   backend no_match
       mode http
       http-request return status 403 content-type text/plain string "Forbidden: Use example.local"
   ```
2. Перезапусти и проверь:
   ```bash
   sudo systemctl restart haproxy
   # С доменом (чередуются с учетом весов)
   curl -H "Host: example.local" http://localhost:8088
   # Без домена (должен быть 403)
   curl http://localhost:8088
   ```

---

### Задание 3*. Связка Nginx + HAProxy

**Цель:** Nginx отдает картинки `.jpg`, а остальное проксирует на HAProxy.

1. Создай тестовую картинку (без интернета, локально):
   ```bash
   sudo mkdir -p /var/www/images
   echo "Тестовая картинка" | sudo tee /var/www/images/test.jpg
   ```
2. Настрой Nginx (замени содержимое `/etc/nginx/sites-available/default`):
   ```nginx
   server {
       listen 80;
       server_name _;

       location ~* \.jpg$ {
           root /var/www/;
           try_files $uri =404;
       }

       location / {
           proxy_pass http://127.0.0.1:8088;
       }
   }
   ```
3. Перезапусти Nginx:
   ```bash
   sudo nginx -t && sudo systemctl restart nginx
   ```
4. **Проверка:**
   ```bash
   curl -I http://localhost/test.jpg    # Должен отдать Nginx (200 OK)
   curl http://localhost/               # Должен отдать Python-сервер через HAProxy
   ```

---

### Задание 4*. Маршрутизация по доменам (example1.local и example2.local)

**Цель:** 4 сервера, 2 бэкенда. В зависимости от домена запросы идут на разные серверы.

1. Создай страницы для сайтов (в папках серверов):
   ```bash
   echo "Example 1 - Server 8888" > ~/server1/index.html
   echo "Example 2 - Server 9999" > ~/server2/index.html
   echo "Example 1 - Server 7777" > ~/server3/index.html
   echo "Example 2 - Server 6666" > ~/server4/index.html
   ```
2. В `haproxy.cfg` настрой два фронтенда и два бэкенда:
   ```haproxy
   frontend example1_front
       bind :8081
       acl is_ex1 hdr(host) -i example1.local
       use_backend example1_back if is_ex1

   frontend example2_front
       bind :8082
       acl is_ex2 hdr(host) -i example2.local
       use_backend example2_back if is_ex2

   backend example1_back
       balance roundrobin
       server s1 127.0.0.1:8888 check
       server s2 127.0.0.1:7777 check

   backend example2_back
       balance roundrobin
       server s1 127.0.0.1:9999 check
       server s2 127.0.0.1:6666 check
   ```
3. Перезапусти и проверь:
   ```bash
   sudo systemctl restart haproxy
   curl -H "Host: example1.local" http://localhost:8081
   curl -H "Host: example2.local" http://localhost:8082
   ```
