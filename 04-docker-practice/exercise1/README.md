# Упражнение 1: Запуск и управление контейнерами

## Что я делала:

### Запуск hello-world
```bash
docker run hello-world
```

### Интерактивный контейнер с Ubuntu
```bash
docker run -it ubuntu bash
```

Внутри контейнера:
```bash
ls
exit
```

### Список контейнеров
```bash
docker ps
docker ps -a
```

### Остановка контейнера
```bash
docker stop <container_id>
```

