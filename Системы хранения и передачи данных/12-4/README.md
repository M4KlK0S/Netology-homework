# Домашнее задание к занятию «Очереди RabbitMQ»
**Студент:** [Твоя Фамилия Имя]

## Задание 1. Установка RabbitMQ

### Скриншот Overview

<img width="1263" height="532" alt="изображение" src="https://github.com/user-attachments/assets/9a2aef47-f61c-4de9-a76a-587bdc91631b" />

## Задание 2. Отправка и получение сообщений

### Скриншот вывода producer.py

<img width="1261" height="164" alt="изображение" src="https://github.com/user-attachments/assets/22c0160c-724c-4d18-a57a-ac538f9613b2" />

### Скриншот очереди hello типа Quorum

<img width="1253" height="593" alt="изображение" src="https://github.com/user-attachments/assets/5758e443-c05a-4436-a19b-7bb1e2f03b19" />

### Скриншот вывода consumer.py

<img width="1260" height="194" alt="изображение" src="https://github.com/user-attachments/assets/0abb5a5d-e347-46f5-8c3d-17be37568b84" />

## Задание 3. Подготовка HA кластера

### Скриншот cluster_status

<img width="1257" height="523" alt="изображение" src="https://github.com/user-attachments/assets/5bcd4c3e-c842-478f-8e95-40d4137e5126" />

### Скриншот политики ha-all

<img width="1272" height="678" alt="изображение" src="https://github.com/user-attachments/assets/ea8305d4-5793-49b5-a178-eefe39fe2c1b" />

### Вывод rabbitmqadmin get queue='hello' с обеих нод

<img width="1097" height="194" alt="изображение" src="https://github.com/user-attachments/assets/0f2391fa-2b8a-4911-880f-6aaf17cb14d1" />

<img width="1104" height="191" alt="изображение" src="https://github.com/user-attachments/assets/8e4e3401-460a-4098-9639-ef0a175e0e88" />

### Скриншот failover теста

<img width="2557" height="666" alt="изображение" src="https://github.com/user-attachments/assets/90cb0db8-9503-46f2-9497-2c3a7609a921" />

**Примечание:** В RabbitMQ 4.0 Quorum-очереди требуют кворума (большинства нод). В кластере из 2 нод кворум = 2, поэтому при падении одной ноды Quorum-очереди временно недоступны. Для полноценного failover необходимо минимум 3 ноды.

## Задание 4. Ansible playbook

[ansible.cfg](Системы%20хранения%20и%20передачи%20данных/12-4/ansible/ansible.cfg)

[inventory.ini](Системы%20хранения%20и%20передачи%20данных/12-4/ansible/inventory.ini)

[playbook.yml](Системы%20хранения%20и%20передачи%20данных/12-4/ansible/playbook.yml)
