# 🌅 모닝 브리핑 봇 (Morning Briefing Bot)

오늘의 날씨와 마감 일정(D-Day)을 모아 **Google Cloud Vertex AI(Gemini)**로 아침 브리핑을 만들고, **Discord 웹훅**으로 보내주는 Python 봇입니다.

---

## ⚡ 가장 쉬운 실행 방법 (Windows · `setup.bat`)

명령어를 직접 치기 어렵다면 프로젝트 폴더에서 **`setup.bat`**을 더블클릭해 실행하세요.

1. **첫 번째 실행**: 가상환경(`.venv`) 생성과 패키지 설치를 자동으로 진행하고, `.env` 파일이 없으면 만든 뒤 **메모장**을 열어 줍니다.
2. **값 입력 및 저장**: 열린 메모장(`.env`)에 아래 항목을 채우고 저장한 뒤 닫습니다.

   ```env
   GOOGLE_APPLICATION_CREDENTIALS=서비스계정-키파일.json
   DISCORD_WEBHOOK_URL=https://discord.com/api/webhooks/채널ID/웹훅토큰
   ```

3. 두 번째 실행부터: `setup.bat`을 다시 실행하면 준비된 환경으로 `main.py`가 바로 실행됩니다. 실행이 끝나면 `[SUCCESS]` 또는 `[FAILED]`가 표시됩니다.

---

## 📁 주요 파일 안내

```text
ced_goodmornye/
├── .github/
│   └── workflows/
│       └── morning.yml  # GitHub Actions 자동 실행 설정 (매일 오전 7시)
├── .vscode/
│   └── settings.json    # VS Code에서 .env 자동 로드 설정
├── setup.bat            # Windows용 자동 세팅 및 실행 스크립트
├── main.py              # 날씨·일정 수집, Gemini 브리핑 생성, Discord 전송
├── weather.py           # 날씨 조회 모듈 (Open-Meteo API)
├── deadlines.json       # 마감 일정 목록 (YYYY-MM-DD 형식)
├── requirements.txt     # 필요한 Python 패키지 목록
├── .env.example         # 환경 변수 입력 양식
├── .gitignore           # Git 제외 목록 (.env 포함, 서비스 계정 키 파일은 아래 주의 참고)
└── README.md            # 사용 설명서
```

---

## 🔑 시작하기 전에 준비할 것

1. **Python 3.10 이상** (설치 시 `Add Python to PATH` 체크 권장)
2. **Google Cloud 서비스 계정 JSON 키 파일**
   * Vertex AI API(`aiplatform.googleapis.com`)가 **사용 설정**된 프로젝트의 서비스 계정 키
   * 서비스 계정에 **Vertex AI 사용자(Vertex AI User)** 역할이 있어야 합니다.
   * 프로젝트/리전에서 사용 가능한 Gemini 모델 ID 확인 필요
   * ⚠️ 키 파일은 **프로젝트 폴더 밖**(예: `C:\keys\gcp-key.json`)에 보관하고, `.env`에는 전체 경로를 적는 것을 권장합니다. 현재 `.gitignore`는 `.env`만 제외하고 서비스 계정 키 파일 이름은 제외하지 않으므로, 프로젝트 폴더 안에 두면 `git add .` 때 올라갈 수 있습니다.
3. **Discord 웹훅 URL**
   * 메시지를 받을 Discord 채널 설정에서 생성한 웹훅 주소

---

## 💻 직접 명령어로 설치·실행하고 싶다면 (macOS / Linux / 수동 실행)

### 1. 프로젝트 받기

```bash
git clone https://github.com/seeyeongson/ced_goodmornye.git
cd ced_goodmornye
```

### 2. 가상환경 만들기 및 패키지 설치

```powershell
# Windows (PowerShell)
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

```bash
# macOS / Linux
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### 3. `.env` 파일 설정

`.env.example`을 복사해 `.env` 파일을 만든 뒤 값을 입력합니다.

```powershell
# Windows (PowerShell)
Copy-Item .env.example .env
```

```bash
# macOS / Linux
cp .env.example .env
```

### 4. 일정 파일(`deadlines.json`) 확인

```json
[
  {
    "title": "과제 제출",
    "date": "2026-11-25"
  }
]
```

### 5. 실행

```bash
python main.py
```

---

## 🔄 자동 실행 (GitHub Actions)

`.github/workflows/morning.yml`에 설정되어 있어, 매일 **한국 시간 오전 7시**(UTC 22:00)에 자동으로 브리핑이 전송됩니다. GitHub의 **Actions** 탭에서 `Run workflow` 버튼으로 수동 실행도 할 수 있습니다.

자동 실행을 쓰려면 저장소의 **Settings → Secrets and variables → Actions → Repository secrets**에 아래 값을 등록하세요.

| Secret 이름 | 설명 |
| --- | --- |
| `GCP_SA_KEY` | 서비스 계정 JSON 키 파일의 **전체 내용** (`{`로 시작해 `}`로 끝나는 텍스트 전체) |
| `DISCORD_WEBHOOK_URL` | 브리핑을 받을 Discord 웹훅 URL |

### 워크플로가 하는 일

1. 코드를 내려받고 Python 3.10과 `requirements.txt`의 패키지를 설치합니다.
2. `GCP_SA_KEY` 값을 실행 서버 안의 임시 파일(`gcp-key.json`)로 만들고, 그 경로를 `GOOGLE_APPLICATION_CREDENTIALS`로 등록합니다. 실행이 끝나면 서버와 함께 사라지며 저장소에는 올라가지 않습니다.
3. `main.py`를 실행합니다. Discord 전송에 실패하면 종료 코드 `1`로 끝나서 Actions 실행 기록에 **실패(빨간 ✕)**로 표시됩니다.

### 자동 실행에서 날씨 지역 바꾸기

GitHub Actions에서는 `.env`를 쓰지 않습니다. `morning.yml`의 `Run main script` 단계에 있는 값을 수정하세요.

```yaml
env:
  WEATHER_CITY: Seoul
  WEATHER_LAT: "37.5665"
  WEATHER_LON: "126.9780"
```

---

## 🧩 동작 흐름

`main.py`는 아래 순서로 실행됩니다.

1. **날씨 조회** (`weather.py`): Open-Meteo API에서 현재 기온과 날씨 코드를 가져옵니다. API 키는 필요 없습니다.
2. **D-Day 계산** (`main.py`의 `get_d_days`): `deadlines.json`을 읽어 남은 일수를 계산합니다.
3. **브리핑 생성**: 날씨와 일정을 Gemini에 전달해 150~200자 내외의 한국어 브리핑을 만듭니다.
   * 날씨 요약, 가장 임박한 일정, 오늘의 우선순위, 응원 문구를 포함합니다.
   * Gemini 호출이 3회 모두 실패하면 AI 없이 날씨와 일정 원문을 그대로 보내는 대체 메시지를 사용합니다.
4. **Discord 전송**: 완성된 메시지를 웹훅으로 보냅니다. 전송에 실패하면 종료 코드 `1`로 끝납니다.

---

## ⚙️ 설정 옵션

### 날씨 지역 변경

기본 지역은 서울입니다. `.env`에 아래 값을 추가하면 다른 지역의 날씨를 받을 수 있습니다. (GitHub Actions는 위의 `morning.yml` 설정을 사용합니다.)

```env
WEATHER_CITY=Busan
WEATHER_LAT=35.1796
WEATHER_LON=129.0756
```

* **세 값을 함께 입력하세요.** 값마다 따로 처리되어, 비어 있는 값만 서울 기본값(`Seoul` / `37.5665` / `126.9780`)으로 대체됩니다. 예를 들어 `WEATHER_CITY=Busan`만 적으면 도시 이름은 부산이지만 날씨는 서울 좌표로 조회됩니다.
* 위도/경도가 숫자가 아니면 경고를 출력하고 해당 값만 서울 기본값을 씁니다.
* 날씨 설명은 영어(예: `Clear sky`)로 받아오고, 최종 브리핑은 Gemini가 한국어로 작성합니다.

### Gemini 모델 및 프로젝트 변경

`main.py`의 `generate_morning_briefing` 함수에서 아래 값을 본인 환경에 맞게 수정해야 합니다.

```python
client = genai.Client(
    vertexai=True,
    project="604391155797",   # ← 본인의 Google Cloud 프로젝트 ID 또는 번호로 변경
    location="global",        # ← 사용 가능한 리전으로 변경
    ...
)
model="publishers/google/models/gemini-3.8-flash"  # ← 사용 가능한 모델 ID로 변경
```

---

## 📅 마감 일정(`deadlines.json`) 작성 규칙

```json
[
  {
    "title": "자료구조 중간고사",
    "date": "2026-11-25"
  }
]
```

* `title`: 브리핑에 표시될 일정 이름
* `date`: `YYYY-MM-DD` 형식. 다른 형식이면 D-Day 계산 오류가 납니다.
* 출력 예시: `D-3`, `D-Day`, `마감 지남 (2일 전)`
* **자동 정리**: 봇을 실행할 때마다 마감일이 **5일 넘게 지난 일정은 `deadlines.json`에서 삭제**됩니다. 마감 후 5일까지는 "마감 지남"으로 표시됩니다.
  * 내 컴퓨터에서 실행하면 파일이 실제로 바뀌므로, 커밋하기 전에 변경 내용을 확인하세요.
  * GitHub Actions에서는 실행 서버 안의 파일만 바뀌고 저장소에는 반영되지 않습니다.
* 등록된 일정이 없으면 "현재 등록된 일정이 없습니다."라고 표시됩니다.
* **알려진 한계**: GitHub Actions 서버는 UTC 시간을 기준으로 오늘 날짜를 계산합니다. 한국 시간 오전 7시에는 서버의 날짜가 하루 전이라, 자동 실행의 D-Day가 실제보다 하루 더 남은 것으로 표시될 수 있습니다.

---

## 🪟 `setup.bat` 동작 상세

1. `python` 명령이 없으면 설치 안내 후 종료합니다.
2. `.venv`가 없으면 생성하고, `requirements.txt`를 설치합니다.
3. `.env`가 없으면 `.env.example`을 복사한 뒤 메모장을 열고 **한 번 종료**합니다. 값을 입력한 후 다시 실행하세요.
4. 실행 전에 `GEMINI_API_KEY`, `GOOGLE_API_KEY` 환경 변수를 비웁니다. 서비스 계정 인증과 API 키가 섞이는 것을 막기 위해서입니다. (이 설정은 해당 배치 창 안에서만 적용됩니다.)
5. `main.py`를 실행하고 결과 코드를 표시한 뒤 창이 닫히기 전에 대기합니다.

---

## 🛠 개발 환경 참고

* `.vscode/settings.json`에 `"python.terminal.useEnvFile": true`가 설정되어 있어, VS Code 터미널을 열 때 `.env` 값이 자동으로 로드됩니다.
* `.env` 파일이 없으면 `main.py`는 안내 메시지를 출력하고 종료합니다. (GitHub Actions 환경에서는 이 검사를 건너뜁니다.)

---

## 📦 의존성

| 패키지 | 용도 |
| --- | --- |
| `requests` | 날씨 API 및 Discord 웹훅 요청 |
| `google-genai` | Vertex AI(Gemini) 호출 |
| `python-dotenv` | `.env` 파일 로드 |

---

## 📚 참고 자료

* 날씨 데이터: [Open-Meteo Forecast API](https://open-meteo.com/)
* 브리핑 생성: [Google Gen AI SDK (Python)](https://github.com/googleapis/python-genai)
* 메시지 전송: [Discord 웹훅 문서](https://discord.com/developers/docs/resources/webhook)

---

## ⚠️ 주의 및 문제 해결

* **인증 키 파일(`.json`)과 `.env`는 Git에 올리지 않기**: 개인/서비스 계정 정보가 들어 있습니다. `.gitignore`는 `.env`만 제외하므로, 서비스 계정 키 파일은 프로젝트 폴더 밖에 보관하세요. 실수로 올렸다면 파일만 지우지 말고 Google Cloud 콘솔에서 해당 키를 삭제하고 새로 발급받아야 합니다.
* **`403` 권한·인증 오류**
  * 메시지에 `SERVICE_DISABLED` 또는 `has not been used in project ... or it is disabled`가 있으면: 해당 프로젝트에서 Vertex AI API(`aiplatform.googleapis.com`)가 꺼져 있는 것입니다. 오류 메시지의 링크로 이동해 **사용 설정**한 뒤 몇 분 후 다시 실행하세요.
  * `PERMISSION_DENIED`가 계속되면 서비스 계정에 **Vertex AI 사용자** 역할이 있는지 확인하세요.
* **`401` 인증 오류**: `GOOGLE_APPLICATION_CREDENTIALS` 경로가 맞는지, 그리고 Vertex AI 서비스 계정 인증 시 `GEMINI_API_KEY` / `GOOGLE_API_KEY` 환경 변수가 섞이지 않았는지 점검하세요.
* **GitHub Actions에서만 인증 실패**: Secret 이름이 `GCP_SA_KEY`와 정확히 같은지, 값에 JSON 파일 **전체**(`{`부터 `}`까지)가 들어갔는지 확인하세요. 일부만 붙여 넣으면 인증에 실패합니다.
* **`404` 모델·리전 오류**: 현재 프로젝트에서 호출 가능한 Gemini 모델 ID와 리전(`location`)이 코드와 맞는지 확인하세요.
* **Discord 전송 실패**: `.env`(Actions는 Secret)의 `DISCORD_WEBHOOK_URL`이 비어 있거나 오타가 없는지 확인하세요.
