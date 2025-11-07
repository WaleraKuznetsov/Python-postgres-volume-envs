FROM python:3.9-alpine

WORKDIR /app

RUN apk update && apk add postgresql-dev gcc python3-dev musl-dev

COPY requirements.txt .
RUN pip install -r requirements.txt

COPY app.py .
COPY .env .

CMD ["python", "app.py"]
