#!/bin/sh
ACTIVE="/git" . /var/www/localhost/htdocs/cgi-bin/partials/template.sh <<'EOF'
<main>
  <h1>git links</h1>
  <p><a href="https://github.com/krzysztofmarciniak">github</a></p>
  <p><a href="http://cgit.onion">cgit tor</a></p>
  <p><a href="http://cgit.i2p">cgit i2p</a></p>
</main>
EOF

