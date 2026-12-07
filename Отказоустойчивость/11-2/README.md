## Задание 1 (HAProxy: Round-robin L4)

Запущены два Python-сервера на портах 8888 и 9999. HAProxy настроен в режиме `tcp` (4 уровень) на порту 1325 с алгоритмом `roundrobin`.

**Конфигурация (фрагмент `haproxy.cfg`):**
```haproxy
listen web_tcp
    bind :1325
    mode tcp
    balance roundrobin
    server s1 127.0.0.1:8888 check inter 3s
    server s2 127.0.0.1:9999 check inter 3s
```
**Скриншот чередования ответов:**

<img width="840" height="267" alt="image" src="https://github.com/user-attachments/assets/c4d6db42-7714-4b59-9df8-fc146accb19d" />

## Задание 2 (HAProxy: Weighted Round Robin L7)

HAProxy настроен в режиме http (7 уровень). Для домена example.local используется алгоритм Weighted Round Robin с весами: сервер 8888 — вес 2, сервер 9999 — вес 3. Остальные запросы получают 403.

**Конфигурация (фрагмент `haproxy.cfg`):**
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
**Скриншот запросов с доменом example.local (видно веса):**

<img width="901" height="307" alt="image" src="https://github.com/user-attachments/assets/b930db07-3e13-42cf-bfcd-8086b048e131" />

**Скриншот запроса без домена (403 Forbidden):**

<img width="636" height="120" alt="image" src="https://github.com/user-attachments/assets/67d0dadd-042a-43af-9fd2-98f639de5899" />


