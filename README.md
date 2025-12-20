# FastAPI Микросервисы

Проект содержит два микросервиса:
- TODO Service - для работы с задачами
- ShortURL Service - сервис для сокращения ссылок

## Для запуска потребуется:

- Python 3.8+
- Docker

## Запуск локально

### TODO сервис
```bash
cd todo_app
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000
```
Потом можно открыть http://localhost:8000/docs

### ShortURL сервис
```bash
cd shorturl_app
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8001
```
Потом можно открыть http://localhost:8001/docs

## Тестирование

Можно использовать документацию FastAPI (/docs) или curl команды

## Запуск в Docker

Сначала создаем тома:
```bash
docker volume create todo_data
docker volume create shorturl_data
```

Потом собираем образы:
```bash
docker build -t todo-service:latest ./todo_app/
docker build -t shorturl-service:latest ./shorturl_app/
```

Запуск контейнеров:
```bash
docker run -d -p 8000:80 -v todo_data:/app/data todo-service:latest
docker run -d -p 8001:80 -v shorturl_data:/app/data shorturl-service:latest
```

Проверить что всё работает:
```bash
curl http://localhost:8000/
curl http://localhost:8001/
```

## API

### TODO сервис
- POST /items - создать задачу
- GET /items - получить все задачи
- GET /items/{item_id} - получить задачу по id
- PUT /items/{item_id} - обновить задачу
- DELETE /items/{item_id} - удалить задачу
- GET /items/stats - статистика

### ShortURL сервис
- POST /shorten - создать короткую ссылку
- GET /{short_id} - перейти по короткой ссылке
- GET /stats/{short_id} - статистика по ссылке
- GET /all - все ссылки

## Примеры использования

Создать задачу:
```bash
curl -X POST "http://localhost:8000/items" \
  -H "Content-Type: application/json" \
  -d '{"title": "Задача", "description": "Описание", "completed": false}'
```

Создать короткую ссылку:
```bash
curl -X POST "http://localhost:8001/shorten" \
  -H "Content-Type: application/json" \
  -d '{"url": "https://www.google.com"}'
```

## Загрузка на DockerHub

```bash
docker login
docker build -t olgaponomareva/todo-service:latest ./todo_app/
docker build -t olgaponomareva/shorturl-service:latest ./shorturl_app/
docker push olgaponomareva/todo-service:latest
docker push olgaponomareva/shorturl-service:latest
```

## База данных

Использована SQLite. Базы лежат в томах:
- todo.db в томе todo_data
- shorturl.db в томе shorturl_data

Данные не теряются при перезапуске контейнера. Чтобы проверить нужно:
1. Создать задачу через API
2. Остановить контейнер: `docker stop todo-service`
3. Запустить контейнер снова: `docker start todo-service`
4. Проверить данные: `curl http://localhost:8000/items` - данные должны быть на месте

