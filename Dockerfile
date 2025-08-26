# syntax=docker/dockerfile:1
FROM python:3.11-slim

WORKDIR /app
COPY requirements.txt requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

COPY vtex_3way_recon_ingest.py VTEX_3way_recon_template.xlsx ./
COPY config.yaml config.yaml

ENV CONFIG_PATH=config.yaml
ENV TEMPLATE_PATH=VTEX_3way_recon_template.xlsx

CMD [ "bash", "-lc", "python vtex_3way_recon_ingest.py --config $CONFIG_PATH --template $TEMPLATE_PATH && ls -l" ]
