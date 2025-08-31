FROM alpine:latest

RUN apk add --no-cache lighttpd 

RUN mkdir -p /var/www/localhost/htdocs/cgi-bin

COPY lighttpd.conf /etc/lighttpd/lighttpd.conf
COPY files/cgi-bin /var/www/localhost/htdocs/cgi-bin/
COPY files/css /var/www/localhost/htdocs/css/

RUN mkdir /tmp/cache

RUN chmod +x /var/www/localhost/htdocs/cgi-bin/*.sh

RUN mkdir -p /var/lib/lighttpd \
    && chown -R lighttpd:lighttpd /var/lib/lighttpd

EXPOSE 80
CMD ["lighttpd", "-D", "-f", "/etc/lighttpd/lighttpd.conf"]

