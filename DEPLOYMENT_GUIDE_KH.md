# ការ Deploy Telegram Scheduler Bot ឆ្នាំ 2026

## ១. ការរៀបចំកូដ (Code Preparation)

### ✅ ឯកសារដែលត្រូវប្រើប្រាស់:
```
main.py                 ← ឯកសារមេងនៃ Bot
database.py             ← ឯកសារគ្រប់គ្រងទិន្នន័យ
pyproject.toml          ← ការកំណត់ dependencies
uv.lock                 ← Lockfile សម្រាប់ dependencies
requirements.txt        ← ឯកសារ dependencies (បង្កើតថ្មី)
Dockerfile              ← ឯកសារ Docker (បង្កើតថ្មី)
render.yaml             ← ការកំណត់ Render (បង្កើតថ្មី)
.gitignore              ← បង្កប់ឯកសារមិនចាំបាច់ (កែប្រែថ្មី)
attached_assets/        ← ឯកសារ assets ដែលបានលាក់ទុក
```

### ❌ ឯកសារដែលមិនត្រូវ Push ទៅ GitHub:
```
__pycache__/           ← Python cache (រួចរាល់ក្នុង .gitignore)
schedules.json         ← ទិន្នន័យ Bot (រួចរាល់ក្នុង .gitignore)
.env                   ← Secret token (កុំ push!)
.venv/                 ← Virtual environment
.cache/                ← Cache files
```

---

## ២. ការ Deploy ទៅ GitHub

### 📝 ជំហានទី 1: រៀបចំ Repository
```bash
git init
git add .
git commit -m "Initial commit: Telegram Scheduler Bot"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/telegram-scheduler-bot.git
git push -u origin main
```

### 🔐 ឯកសារដែលត្រូវឱ្យដាច់ដោយឡែក:
- **បង្កើត `.env.example`** សម្រាប់ឧទាហរណ៍:
  ```
  BOT_TOKEN=your_token_here
  OWNER_ID=your_owner_id_here
  WEBHOOK_URL=https://your-domain.com
  PORT=8080
  ```
- **កុំដែល push `.env`** ដែលមាន token ពិតប្រាកដ!

---

## ३. ការ Deploy ជាមួយ Render Background Worker

### 🚀 ជំហានទី 1: ដាក់ឯកសារលើ GitHub
1. រៀបចំ GitHub repository ដូចបានរៀបរាប់ខាងលើ
2. ពិនិត្យថា `requirements.txt` មាននៅក្នុង repository

### 🔧 ជំហានទី 2: 연接 Render
1. ចូលទៅ [https://render.com](https://render.com)
2. ចុចលើ **"New +"** → **"Web Service"**
3. ជ្រើសរើស **"GitHub"** ហើយ link repository របស់អ្នក
4. បំពេញលម្អិត:
   - **Name**: `telegram-scheduler-bot`
   - **Branch**: `main`
   - **Build Command**: `pip install -r requirements.txt`
   - **Start Command**: `python main.py`
   - **Region**: ជ្រើសលេខផ្សេងទៀត (ឧ. Singapore, Tokyo)
   - **Plan**: Free (ឬ Pro បើអ្នកចង់បាន)

### 🔐 ជំហានទី 3: បង្ហាញ Environment Variables
នៅក្នុង Render dashboard:
1. ចូលទៅ **"Environment"** ឬ **"Settings"**
2. បន្ថែម variables ទាំងនេះ:
   ```
   BOT_TOKEN         = your_actual_telegram_token
   OWNER_ID          = your_owner_id_number
   WEBHOOK_URL       = (ទុកឱ្យទទេ បើប្រើ polling)
   PYTHONUNBUFFERED  = 1
   ```

### ✅ ជំហានទី 4: ផ្តើម Deploy
1. Render នឹងស្វ័យប្រវត្ត build និង start service
2. សូមក្រឹត្យថា service Status និយាយថា **"Live"**
3. ពិនិត្យ **"Logs"** សម្រាប់ errors

---

## ४. បង្ហាញលម្អិត Render Background Worker

### အဘယ်အရာ Background Worker?
- **Background Worker** ជា service ដែលដំណើរការតែងថ្ងៃ ដោយមិនចាំបាច់ HTTP requests
- ល្អសម្រាប់ Telegram Bot ដែលប្រើ **polling** ឬ **webhooks**

### ជម្រើស Deployment សម្រាប់ Bot:

#### 🔹 Option 1: Web Service (Webhook)
```yaml
service: web
port: 8080
startCommand: python main.py
# Bot ដោះស្រាយ webhook requests ពី Telegram
```

#### 🔹 Option 2: Background Worker (Polling - សូមស្វាគមន៍!)
```yaml
service: background-worker
startCommand: python main.py
# Bot ផ្នើសួរ Telegram តាមលេខ (polling)
# មិនចាំបាច់ HTTP listen ទេ
```

**ឧបាយប្រឹក្សាយោបល់**: ដោយសារ Render free plan ធ្វើឱ្យ web service រំដោះ បន្ទាប់ពី 15 នាទី ដែលគ្មាននៃ request
- ប្រើ **Background Worker** ដើម្បីលេខផ្នើសួរ polling ទៅប្រតិបត្តិការអស់រយៈ
- ឬប្រើ **Webhook** ប្រឹងលេខតម្រូវឱ្យមាន HTTP keepalive

---

## ५. ជៀសវាងលម្អិត Deploy Errors

### ❌ Error 1: "ModuleNotFoundError: No module named 'telegram'"
**ដំណោះស្រាយ**:
- ពិនិត្យថា `requirements.txt` មាននៅក្នុង repository root
- ពិនិត្យ Build Command: `pip install -r requirements.txt`

### ❌ Error 2: "Environment variable BOT_TOKEN not found"
**ដំណោះស្រាយ**:
- បង្ហាញលម្អិត environment ដូចបានរៀបរាប់ខាងលើ
- ពិនិត្យលក្ខណៈឧបករណ៍ (quotes, whitespace)
- កុំ commit `.env` ទៅ GitHub!

### ❌ Error 3: "Port already in use" ឬ "Cannot bind to port 8080"
**ដំណោះស្រាយ**:
- ប្រើ Background Worker ជ្រើសរើស (ដែលមិនចាំបាច់ port listening)
- ឬដូចក្នុង `render.yaml` កំណត់ PORT environment variable

### ❌ Error 4: "Service stopped after 15 minutes" (Free Plan)
**ដំណោះស្រាយ**:
- ឡើងទៅ **Pro Plan** (ឧ. $7/ខែ)
- ឬប្រើ **Background Worker** ដោយហ៊ាន

### ❌ Error 5: "Webhook URL not accessible"
**ដំណោះស្រាយ**:
- ប្រើ **polling** (ដែលគេពេលថា WEBHOOK_URL=null/empty)
- ឬគ្រប់គ្រងលម្អិត WEBHOOK_URL ក្នុង Render environment

---

## ६. ឯកសារ Docker (ឯកជន)

### Dockerfile រូបរាង:
```dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
CMD ["python", "main.py"]
```

### លេខទាក់ទង Docker:
```bash
# បង្កើត image
docker build -t telegram-bot .

# ដំណើរការ container
docker run -e BOT_TOKEN=your_token \
           -e OWNER_ID=your_id \
           telegram-bot
```

---

## ७. ការពិនិត្យមុន Deploy

### Checklist:
- ✅ `main.py` - រៀបរាល់ ហើយ សាកល្បង locally
- ✅ `database.py` - រៀបរាល់ ហើយ សាកល្បង locally
- ✅ `requirements.txt` - មានឯកសារប្រឹងមានឆ្នាប់ទាំងអស់
- ✅ `render.yaml` ឬ `Dockerfile` - រៀបរាល់
- ✅ `.gitignore` - រួចរាល់ (schedules.json, .env មិនត្រូវ push)
- ✅ BOT_TOKEN និង OWNER_ID រៀបរាល់ក្នុង Render environment
- ✅ Repository រៀបរាល់នៅលើ GitHub

### ចាំបាច់សាកល្បង Locally:
```bash
# Render virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# ដាក់បង្កើប dependencies
pip install -r requirements.txt

# បង្កើត .env ជាមួយ variables
echo "BOT_TOKEN=your_token" > .env
echo "OWNER_ID=your_id" >> .env

# រៀបរាល់ Telegram Bot
python main.py
```

---

## ८. ដំណូច្រ Contact & Support

បើមានបញ្ហា:
1. ពិនិត្យ **Render Logs** (`Logs` tab នៅក្នុង dashboard)
2. ពិនិត្យ **GitHub Actions** (បើ auto-deploy)
3. ពិនិត្យ **Telegram API** documentation
4. សក្សាធិការ Render Support

---

**ធ្វើលេគ័ន**: សូមប្រើ production-grade deployment ដើម្បីឱ្យ Bot ដំណើរការក្នុងរយៈពេលវែង!

🎉 Happy Deploying! (សូមដោះលែង Deploy)
