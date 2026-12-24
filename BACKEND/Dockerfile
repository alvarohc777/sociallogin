FROM python:3.12.1-alpine3.19 AS production-stage
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
WORKDIR /code
COPY requirements.txt /code/
RUN pip install --no-cache-dir -r requirements.txt
COPY ./sociallogin/ /code/
COPY start.sh /start.sh
RUN python manage.py collectstatic --noinput
EXPOSE 8000
CMD ["sh", "/start.sh"]
