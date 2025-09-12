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

if validate_session; then
  LOGIN_LINK='<a role="menuitem" href="/logout"'"$(is /logout)"'>logout</a>'
else
  LOGIN_LINK='<a role="menuitem" href="/login"'"$(is /login)"'>login</a>'
fi

cat <<HTML
  <form action="/cgi-bin/theme.sh" method="post" id="theme-button-position">
    <button type="submit" aria-label="Toggle theme" id="theme-button">
      $THEME_LETTER
    </button>
  </form>
<nav role="navigation" aria-label="Main site navigation">
  <ul class="nav" role="menubar">
    <li role="none"><a role="menuitem" href="/"$(is /)>Home</a></li>
    <li role="none"><a role="menuitem" href="/projects"$(is /projects)>Projects</a></li>
    <li role="none"><a role="menuitem" href="/blog"$(is /blog)>Blog</a></li>
    <li role="none"><a role="menuitem" href="/contact"$(is /contact)>Contact</a></li>
    <li role="none"><a role="menuitem" href="/about"$(is /about)>about</a></li>
    <li role="none"><a role="menuitem" href="/git"$(is /git)>git</a></li>
    <li role="none">$LOGIN_LINK</li>
  </ul>
</nav>
HTML
