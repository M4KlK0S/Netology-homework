# Практическое задание с самопроверкой«Резервное копирование» - Костенко Максим

### Подготовка к работе

Перед началом убедись, что `rsync` установлен:
```bash
sudo apt update && sudo apt install rsync -y
```

Создай директорию для бэкапа:
```bash
mkdir -p /tmp/backup
```

---

### Задание 1. Команда rsync для зеркальной копии

**Цель:** Создать зеркальную копию домашней директории, исключить скрытые папки и заставить rsync всегда считать хэш-суммы.

Вот команда, которая удовлетворяет всем условиям:
```bash
rsync -a --checksum --exclude=".*" /home/kostenkomp/ /tmp/backup/
```

**Разбор параметров:**
*   `-a` (archive) — режим архивации (сохраняет права, владельцев, время и т.д.).
*   `--checksum` — **важный параметр**, который заставляет rsync сравнивать файлы по хэш-сумме, а не по дате/размеру .
*   `--exclude=".*"` — исключает все файлы и папки, начинающиеся с точки (скрытые) .
*   `/home/kostenkomp/` — источник (обрати внимание на слеш в конце, он означает «содержимое папки», а не саму папку).
*   `/tmp/backup/` — приёмник.

**Сделай скриншот терминала**, где ты выполняешь эту команду и видишь, как файлы копируются. Это ответ на Задание 1.

---

### Задание 2. Скрипт и cron для ежедневного бэкапа

**Цель:** Написать скрипт с логированием и настроить его запуск раз в день.

#### 1. Создание скрипта
Создай файл, например, `~/backup_home.sh`:
```bash
nano ~/backup_home.sh
```

Вставь в него этот код:
```bash
#!/bin/bash

SOURCE="/home/kostenkomp/"
TARGET="/tmp/backup/"
LOG_FILE="/var/log/backup_home.log"

# Выполняем зеркальную синхронизацию с проверкой хэш-сумм и исключением скрытых папок
rsync -a --checksum --delete --exclude=".*" "$SOURCE" "$TARGET" > /dev/null 2>&1

# Проверяем код завершения rsync
if [ $? -eq 0 ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Бэкап выполнен успешно." >> "$LOG_FILE"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ОШИБКА: Бэкап не выполнен." >> "$LOG_FILE"
fi
```

*Обрати внимание на `--delete`: это делает копию полностью зеркальной (если ты удалил файл у себя, он удалится и в бэкапе).*

Сделай скрипт исполняемым:
```bash
chmod +x ~/backup_home.sh
```

#### 2. Настройка cron
Открой редактор cron:
```bash
crontab -e
```

Добавь в конец файла строку (запуск каждый день в 03:00 ночи):
```cron
0 3 * * * /home/kostenkomp/backup_home.sh
```

**Что сдать:**
1.  **Файл crontab** (скопируй вывод команды `crontab -l`).
2.  **Скриншот** результата работы утилиты. Ты можешь запустить скрипт вручную (`~/backup_home.sh`) и показать содержимое лога: `cat /var/log/backup_home.log`. Там должна быть запись об успехе.

---

### Задание 3*. Ограничение пропускной способности (1 Мбит/с)

**Цель:** Ограничить скорость rsync до 1 Мбит/с (что равно 128 КБ/с).

Для этого используется параметр `--bwlimit`. Важно: `rsync` измеряет скорость в **Килобайтах в секунду (KB/s)**. 1 Мбит/с = 1024 Кбит/с / 8 = **128 КБ/с** .

**Команда для локальной синхронизации (с ограничением):**
```bash
rsync -av --bwlimit=128 /home/kostenkomp/ /tmp/backup/
```

*(Для теста лучше создать большой файл, например `dd if=/dev/zero of=~/testfile bs=1M count=100`, и синхронизировать его, чтобы увидеть, как работает ограничение).*

**Сделай скриншот** выполнения этой команды. В выводе `rsync -av` ты увидишь скорость передачи, которая не должна превышать ~128 КБ/с.

---

### Задание 4*. Инкрементный бэкап на другой сервер с управлением

Это сложное задание. Суть в том, чтобы использовать rsync с параметром `--link-dest`, который создаёт «жёсткие ссылки» на неизменённые файлы, экономя место (это и есть инкрементный бэкап) .

#### 1. Скрипт для бэкапа (создаёт 5 копий)
Создай файл `~/remote_backup.sh`:
```bash
#!/bin/bash

# Настройки (замени на свои данные удаленного сервера)
REMOTE_USER="kostenkomp"
REMOTE_HOST="192.168.1.100" # IP второй машины
REMOTE_DIR="/home/kostenkomp/backups"
SOURCE_DIR="/home/kostenkomp/"
LATEST_LINK="$REMOTE_DIR/latest"

# Создаём папку для бэкапов на удалённой машине (если нет)
ssh "$REMOTE_USER@$REMOTE_HOST" "mkdir -p $REMOTE_DIR"

# Создаём имя для новой копии
NEW_BACKUP="$REMOTE_DIR/backup_$(date +%Y-%m-%d_%H-%M-%S)"

# Формируем ссылку на предыдущий бэкап для инкрементальности
LINK_OPT=""
if ssh "$REMOTE_USER@$REMOTE_HOST" "[ -d $LATEST_LINK ]"; then
    LINK_OPT="--link-dest=$LATEST_LINK"
fi

# Выполняем rsync
rsync -a --checksum --delete --exclude=".*" $LINK_OPT "$SOURCE_DIR" "$REMOTE_USER@$REMOTE_HOST:$NEW_BACKUP"

# Обновляем ссылку "latest" на новый бэкап
ssh "$REMOTE_USER@$REMOTE_HOST" "rm -f $LATEST_LINK && ln -s $NEW_BACKUP $LATEST_LINK"

# Удаляем старые бэкапы (оставляем только 5 последних)
ssh "$REMOTE_USER@$REMOTE_HOST" "ls -dt $REMOTE_DIR/backup_* | tail -n +6 | xargs -r rm -rf"
```

#### 2. Скрипт для восстановления
Создай файл `~/restore_backup.sh`:
```bash
#!/bin/bash

REMOTE_USER="kostenkomp"
REMOTE_HOST="192.168.1.100"
REMOTE_DIR="/home/kostenkomp/backups"

echo "Доступные бэкапы:"
ssh "$REMOTE_USER@$REMOTE_HOST" "ls -1 $REMOTE_DIR/backup_*" | nl

read -p "Введите номер бэкапа для восстановления: " CHOICE
BACKUP_TO_RESTORE=$(ssh "$REMOTE_USER@$REMOTE_HOST" "ls -1 $REMOTE_DIR/backup_*" | sed -n "${CHOICE}p")

if [ -z "$BACKUP_TO_RESTORE" ]; then
    echo "Неверный выбор."
    exit 1
fi

echo "Восстанавливаем из $BACKUP_TO_RESTORE..."
rsync -a --checksum "$REMOTE_USER@$REMOTE_HOST:$BACKUP_TO_RESTORE/" /home/kostenkomp/
echo "Восстановление завершено."
```
