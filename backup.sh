#!/bin/bash
DATE=$(date +%F)
docker exec semaphore_postgres pg_dump -U semaphore semaphore > backups/backup_$DATE.sql
