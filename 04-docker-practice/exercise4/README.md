# Упражнение 4: Настройка сети для взаимодействия контейнеров

Здесь я настроила сеть Docker и заставила контейнеры общаться друг с другом.

## Что я делала:

### 1. Создала сеть
```bash
docker network create my-network
```

### 2. Запустила Redis контейнер в сети
```bash
docker run -d --name redis-server --network my-network redis
```

### 3. Запустила Python контейнер для записи в Redis
```bash
docker run --rm --name python-setter --network my-network \
  -v $(pwd)/set_message.py:/set_message.py \
  python:3.8-slim bash -c "pip install redis && python /set_message.py"
```

### 4. Запустила Python контейнер для чтения из Redis
```bash
docker run --rm --name python-getter --network my-network \
  -v $(pwd)/get_message.py:/get_message.py \
  python:3.8-slim bash -c "pip install redis && python /get_message.py"
```

Должно вывести: `Message from Redis: Hello from Python`

## Файлы:

- `set_message.py` - скрипт для записи сообщения в Redis
- `get_message.py` - скрипт для чтения сообщения из Redis

## Что я узнала:

- `docker network create` - создание пользовательской сети
- `--network` - подключение контейнера к сети
- Контейнеры в одной сети могут общаться по имени
- `-v $(pwd)/file:/path` - монтирование файла в контейнер
- `--rm` - автоматическое удаление контейнера после остановки

