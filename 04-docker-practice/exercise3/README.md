# Упражнение 3: Сохранение данных между перезапусками контейнера

## Что я делала:

### Создание volume
```bash
docker volume create mysql-data
```

### Запуск MySQL контейнера
```bash
docker run -d \
  --name mysql-container \
  -e MYSQL_ROOT_PASSWORD=secret \
  -v mysql-data:/var/lib/mysql \
  mysql:5.7
```

### Создание базы данных
```bash
docker exec -it mysql-container mysql -uroot -p
```

Внутри MySQL:
```sql
CREATE DATABASE testdb;
EXIT;
```

### Удаление и перезапуск контейнера
```bash
docker rm -f mysql-container

docker run -d \
  --name mysql-container \
  -e MYSQL_ROOT_PASSWORD=secret \
  -v mysql-data:/var/lib/mysql \
  mysql:5.7
```

### Проверка сохранения данных
```bash
docker exec -it mysql-container mysql -uroot -p
SHOW DATABASES;
```

База `testdb` должна остаться!

