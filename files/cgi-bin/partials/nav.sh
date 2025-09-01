#!/bin/sh

ACTIVE="${ACTIVE:-/}"

is() {
  [ "$ACTIVE" = "$1" ] && printf ' class="active"'
}

THEME="dark"
[ -n "$HTTP_COOKIE" ] && echo "$HTTP_COOKIE" | grep -q 'theme=light' && THEME="light"

if [ "$THEME" = "dark" ]; then
  THEME_LETTER="d"
else
  THEME_LETTER="l"
fi

cat <<HTML
  <form action="/cgi-bin/theme.sh" method="post" style="position:absolute; top:0; right:0;">
    <button class="theme-toggle" type="submit" aria-label="Toggle theme">
      $THEME_LETTER
    </button>
  </form>
<nav role="navigation" aria-label="Main site navigation" style="position:relative;">
  <ul class="nav" role="menubar">
    <li role="none"><a role="menuitem" href="/"$(is /)>Home</a></li>
    <li role="none"><a role="menuitem" href="/projects"$(is /projects)>Projects</a></li>
    <li role="none"><a role="menuitem" href="/blog"$(is /blog)>Blog</a></li>
    <li role="none"><a role="menuitem" href="/contact"$(is /contact)>Contact</a></li>
    <li role="none"><a role="menuitem" href="/about"$(is /about)>about</a></li>
    <li role="none"><a role="menuitem" href="/git"$(is /git)>git</a></li>
  </ul>
</nav>
HTML

