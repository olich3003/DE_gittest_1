# Упражнение 3: Сохранение данных между перезапусками контейнера

Здесь я попрактиковалась с Docker volumes для сохранения данных.

## Что я делала:

### 1. Создала volume
```bash
docker volume create mysql-data
```

### 2. Запустила MySQL контейнер с volume
```bash
docker run -d \
  --name mysql-container \
  -e MYSQL_ROOT_PASSWORD=secret \
  -v mysql-data:/var/lib/mysql \
  mysql:5.7
```

### 3. Подключилась к базе данных и создала testdb
```bash
docker exec -it mysql-container mysql -uroot -p
```

Внутри MySQL:
```sql
CREATE DATABASE testdb;
EXIT;
```

### 4. Удалила контейнер
```bash
docker rm -f mysql-container
```

### 5. Запустила новый контейнер с тем же volume
```bash
docker run -d \
  --name mysql-container \
  -e MYSQL_ROOT_PASSWORD=secret \
  -v mysql-data:/var/lib/mysql \
  mysql:5.7
```

### 6. Проверила сохранение данных
```bash
docker exec -it mysql-container mysql -uroot -p
```

Внутри MySQL:
```sql
SHOW DATABASES;
```

Результат: база `testdb` должна присутствовать!

## Что я узнала:

- `docker volume create` - создание именованного volume
- `-v volume_name:/path` - подключение volume к контейнеру
- Данные в volume сохраняются даже после удаления контейнера
- Можно использовать один volume для разных контейнеров

