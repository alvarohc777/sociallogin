#!/bin/sh
# Start of the backend container: tables first, then the admin user, then the web server.
set -e

python manage.py migrate --noinput

# First start only: creates the admin user from DJANGO_SUPERUSER_USERNAME, _EMAIL and
# _PASSWORD. Remove the password setting after the first login.
if [ -n "$DJANGO_SUPERUSER_PASSWORD" ]; then
    python manage.py createsuperuser --noinput || echo "Admin user not created (it can already exist)."
fi

exec gunicorn -b 0.0.0.0:8000 sociallogin.wsgi
