FROM python:3.6-slim
RUN apt-get update && apt-get install -y curl git
WORKDIR /app
COPY . .
RUN pip install flask jinja2 requests pyyaml
ENV FLASK_ENV=production
EXPOSE 5000
CMD python app/main.py
