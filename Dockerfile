FROM python:3.12-slim
WORKDIR /srv
COPY app.py .
USER 10001
CMD ["python", "-u", "app.py"]
