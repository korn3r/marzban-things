## Расчитано на установленный на хосте certbot
после установки certbot (и socat ) создать папки 
```
mkdir -p /etc/letsencrypt/renewal-hooks/deploy
mkdir -p /etc/letsencrypt/renewal-hooks/post
mkdir -p /etc/letsencrypt/renewal-hooks/pre

```
open_port.sh (скрипт открытия порта на фаерволе) -> /etc/letsencrypt/renewal-hooks/pre  

close_port.sh (скрипт закрытия порта на фаерволе) -> /etc/letsencrypt/renewal-hooks/post  

concat.sh (скрипт объединения сертификата в один файл для хапрокси) -> /etc/letsencrypt/renewal-hooks/deploy  


nftables чисто для примера. если используется другой фаервол, то в open_port.sh и close_port.sh вписать команды для открытия и соответственно закрытия порта 80.

## Выпуск сертификата для каждого из доменов:
```
certbot certonly --standalone --http-01-port 80 -d server1.com --deploy-hook "/etc/letsencrypt/renewal-hooks/deploy/concat.sh"
```
certbot автоматически подхватит pre и post хуки (т.е. сам откроет и сам закроет порты на фаерволе), но deploy-hook надо указать вручную, иначе при первоначальном выпуске сертификата он не выполняется.

когда сертификат выпущен положить еще refresh.sh (скрипт обновления сертификатов в хапрокси через Dataplane API без перезагрузки) в /etc/letsencrypt/renewal-hooks/post

## Обратите внимание на пути в скриптах
Скрипты расчитаны на расположение контейнера в /opt/haproxy, при необходимости исправьте пути.  

Так же нужно не забыть исправить имена доменов на свои. Конфиг хапрокси в целом больше для примера, в нем 2 домена. Если нужен один, просто удалите лишнее. Обратите внимание что в refresh.sh указаны имена crl-store и алиасы из конфига хапрокси. Не забудьте поменять, если они у вас другие.  

В конфиге haproxy для бэкендов прописано "verify required ca-file /etc/ssl/certs/ISRG_Root_X2.pem" - это CA letsencrypt. Если у бэкенда другой CA, то нужно соответственно вписать другой сертификат (или verify none)  

В docker-compose.yml haproxy прописан nofile лимит в 250000. если в системе лимит ниже (ulimit -a | grep open), то создать файл /etc/security/limits.d/limit.conf:
```
*         soft    nofile      500000
*         hard    nofile      500000
```
## nginx 
Опционален, просто служит как дефолт бэкенд, который выдает страницу об ошибке. При желании из его логов можно настроить бан всяких краулеров через fail2ban
