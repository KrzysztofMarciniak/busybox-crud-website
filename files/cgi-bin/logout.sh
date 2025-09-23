#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/session.sh
. /var/www/localhost/htdocs/cgi-bin/redirect.sh

logout_session

redirect "/login"
