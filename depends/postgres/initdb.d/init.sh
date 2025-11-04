#!/bin/bash
set -e

echo "等待 PostgreSQL 启动..."
until pg_isready -U postgres; do
  sleep 2
done

echo "创建用户和数据库..."

# 执行 SQL 命令
psql -v ON_ERROR_STOP=1 -U postgres <<-EOSQL
 

    -- 监控用户
    CREATE USER monitor WITH PASSWORD 'okstar';
    GRANT pg_monitor TO monitor;

    -- 设置密码永不过期
    ALTER USER monitor VALID UNTIL 'infinity';

    -- 创建具有完整属性的角色
    CREATE USER okstar WITH
      CREATEDB
      SUPERUSER
      CREATEROLE
      INHERIT
      CONNECTION LIMIT 102400
      PASSWORD 'okstar'
      VALID UNTIL 'infinity';

    -- 创建业务数据库 ok_stack
    CREATE DATABASE ok_stack;

    -- 进入到数据库 ok_stack
    \c ok_stack
    GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public  TO okstar;


    -- 显示用户信息
    \du
EOSQL

echo "PostgreSQL 用户初始化完成!"