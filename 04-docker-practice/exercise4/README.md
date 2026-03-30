# Упражнение 4: Настройка сети для взаимодействия контейнеров

## Что я делала:

### Создание сети
```bash
docker network create my-network
```

### Запуск Redis
```bash
docker run -d --name redis-server --network my-network redis
```

### Запись в Redis
```bash
docker run --rm --name python-setter --network my-network \
  -v $(pwd)/set_message.py:/set_message.py \
  python:3.8-slim bash -c "pip install redis && python /set_message.py"
```

### Чтение из Redis
```bash
docker run --rm --name python-getter --network my-network \
  -v $(pwd)/get_message.py:/get_message.py \
  python:3.8-slim bash -c "pip install redis && python /get_message.py"
```

