# Домашнее задание по лекции "Очереди RabbitMQ" - Костенко Максим Павлович

## Задание 1. Установка RabbitMQ

### Скриншот Overview

<img width="1582" height="668" alt="изображение" src="https://github.com/user-attachments/assets/8191f9a7-986d-4f25-afe0-1d0b1ca46ddd" />

## Задание 2. Отправка и получение сообщений

### Скриншот вывода producer.py

<img width="1261" height="164" alt="изображение" src="https://github.com/user-attachments/assets/e036f0a6-4595-471b-9ab4-f901b6634a00" />

### Скриншот очереди hello типа Quorum

<img width="1253" height="593" alt="изображение" src="https://github.com/user-attachments/assets/2d12c67f-a5cc-496b-86c1-8f835950f08e" />

### Скриншот вывода consumer.py

<img width="1260" height="194" alt="изображение" src="https://github.com/user-attachments/assets/0b35d1cc-d08a-44c8-b4b7-3790deeae16c" />

## Задание 3. Подготовка HA кластера

### Скриншот cluster_status

<img width="1257" height="523" alt="изображение" src="https://github.com/user-attachments/assets/ea5c8e45-c5dd-4f99-839e-43afde881669" />

### Скриншот политики ha-all

<img width="1272" height="678" alt="изображение" src="https://github.com/user-attachments/assets/d98993d8-fab8-4c8a-943e-9e13870ed6fd" />

### Вывод rabbitmqadmin get queue='hello' с обеих нод

<img width="1097" height="194" alt="изображение" src="https://github.com/user-attachments/assets/d70b99d0-cfa5-4e13-afc7-bdc74603acd3" />

<img width="1104" height="191" alt="изображение" src="https://github.com/user-attachments/assets/f9036800-0bf2-4fa4-9733-c58a7fb6f7f0" />

### Скриншот failover теста

<img width="2557" height="666" alt="изображение" src="https://github.com/user-attachments/assets/c852d48c-0ad0-47df-96ef-69a8f5df33d4" />

**Примечание:** В RabbitMQ 4.0 Quorum-очереди требуют кворума (большинства нод). В кластере из 2 нод кворум = 2, поэтому при падении одной ноды Quorum-очереди временно недоступны. Для полноценного failover необходимо минимум 3 ноды.

## Задание 4. Ansible playbook

[ansible.cfg](ansible/ansible.cfg)

[inventory.ini](ansible/inventory.ini)

[playbook.yml](ansible/playbook.yml)
