# VTEX 3-Way Recon • Cloud

Este repositório contém:
- `vtex_3way_recon_ingest.py` — script que lê Google Sheets + DF Trimestral + 6-K e preenche o template
- `VTEX_3way_recon_template.xlsx` — planilha de reconciliação
- `requirements_no_gcloud.txt` — dependências para modo **CSV** (sem Google Cloud)
- `requirements.txt` — dependências com GSheets API (Service Account)
- `config_csv.yaml` e `config.yaml` — exemplos de configuração

## Opção 1 — GitHub Actions (sem Google Cloud) — usando CSV do Google Sheets
1. No Google Sheets, **Arquivo → Publicar na Web → escolher a aba → CSV** e copie a URL.
2. No GitHub: **Settings → Secrets and variables → Actions → New repository secret** e crie:
   - `GSHEETS_CSV_URL` — a URL CSV da aba
   - `FORCE_PERIOD` — ex.: `Jun-2025`
3. Faça commit destes arquivos neste repo.
4. Ajuste o cron no workflow `.github/workflows/recon_csv.yml` (padrão: 12:00 UTC ≈ 09:00 America/Sao_Paulo).
5. Rode manualmente em **Actions → vtex-3way-recon (csv) → Run workflow**, ou aguarde o cron.
6. O resultado `VTEX_3way_recon_template.xlsx` aparece como **artifact** do job.

> Para DF/6K, adicione passos de download (ex.: S3/Drive) no workflow, ou faça commit de versões fictícias para testes.

## Opção 2 — Google Cloud Run Job (com Service Account) — agendado pelo Cloud Scheduler
1. Crie um projeto GCP, habilite **Sheets API**.
2. Suba `service_account.json` como **Secret** do Cloud Run ou **Secret Manager**.
3. Build & deploy:
   ```bash
   gcloud builds submit --tag gcr.io/$PROJECT_ID/vtex-recon:latest
   gcloud run jobs create vtex-recon-job --image gcr.io/$PROJECT_ID/vtex-recon:latest --region=us-central1      --set-secrets=SERVICE_ACCOUNT_JSON=service_account:latest
   gcloud run jobs execute vtex-recon-job --region=us-central1
   ```
4. Agende no **Cloud Scheduler** para executar o Job diariamente.
5. O output é gravado no container filesystem. Para persistir, envie para GCS (adicione ao script um upload para `gs://...`).

## Rodar local no macOS
```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements_no_gcloud.txt   # ou requirements.txt se for Service Account
python vtex_3way_recon_ingest.py --config config_csv.yaml --template VTEX_3way_recon_template.xlsx
```

## Timezone
- Cron no GitHub Actions usa UTC. 12:00 UTC ≈ 09:00 em America/Sao_Paulo (sem DST).
