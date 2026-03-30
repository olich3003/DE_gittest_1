# Упражнение 5: Развёртывание веб-приложения с базой данных с помощью Docker Compose

## Что я делала:

Создала Flask приложение с PostgreSQL используя Docker Compose.

### Запуск
```bash
docker-compose up -d
```

### Проверка
```bash
curl http://localhost:8000
curl http://localhost:8000/users
```

### Логи
```bash
docker-compose logs -f
```

### Остановка
```bash
docker-compose down
docker-compose down -v
```

