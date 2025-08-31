#!/bin/sh

cat <<HTML
<footer style="margin-top:2rem; font-size:0.9rem; color:#666;">
  <p>&copy; $(date +%Y) Krzysztof Marciniak</p>
  <p>
    Powered by 
    <a href="https://www.alpinelinux.org/">Alpine Linux</a>, 
    <a href="https://wiki.alpinelinux.org/wiki/Shell_management#Ash_shell">BusyBox sh</a>, 
    <a href="https://redmine.lighttpd.net/projects/lighttpd/wiki/Mod_cgi">Lighttpd</a>. 
    Code available on 
    <a href="https://github.com/KrzysztofMarciniak/website">GitHub</a>.
  </p>
</footer>
</body>
</html>
HTML

