#!/bin/sh
# newbeez 운영 DB(participant_logs 가 든 newbeez)를 SQL 파일 하나로 뽑는다. newbeez-backup.timer 가 매일 부른다.
# 레포 사본: deploy/backup/newbeez-backup.sh  ·  서버: /home/ec2-user/newbeez/backup.sh (chmod +x)
set -eu

DIR=/home/ec2-user/newbeez/backup
FILE="$DIR/newbeez-$(date -u +%F).sql"

mkdir -p "$DIR"

# 비밀번호는 컨테이너 안 환경변수로만 읽는다 — 작은따옴표라 컨테이너의 sh 가 푼다(⑦-1 과 같은 한 줄)
# 다 쓴 뒤 이름을 바꾸므로, 중간에 끊겨도 반쪽 파일이 .sql 이름으로 남지 않는다
docker exec newbeez-mysql sh -c 'mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" --single-transaction newbeez' > "$FILE.tmp"
mv "$FILE.tmp" "$FILE"

# 14일 지난 덤프는 지운다(이 폴더의 newbeez-*.sql 만)
find "$DIR" -name 'newbeez-*.sql' -mtime +14 -delete
