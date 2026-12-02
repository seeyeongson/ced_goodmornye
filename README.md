# 🌅 모닝 브리핑 봇 (Morning Briefing Bot)

창의적공학설계 (AD) 7조 팀 프로젝트 · 손세영 · 파젤리 샤디 · 한예성 · 이주민

오늘의 날씨와 마감 일정(D-Day)을 모아 **Google Cloud Vertex AI(Gemini)**로 아침 브리핑을 만들고, **Discord 웹훅**으로 보내주는 Python 봇입니다. GitHub Actions로 매일 아침 7시에 자동 실행됩니다.

## 목차

1. 프로젝트 소개
2. 프로그램의 실행 방법
3. 팀원별 맡은 부분 중 중요하게 생각하는 부분
4. 팀원별 느낀 점 및 향후 수정할 부분
5. 기타 (동작 흐름, 설정, 문제 해결 등)

---

## 1. 프로젝트 소개

### 만든 이유

매일 아침 날씨 앱, 학교 사이트, 캘린더를 따로 열어 확인하는 번거로움을 **메시지 한 번으로** 줄이는 것이 목표입니다.

- **반복되는 아침 루틴:** 날씨와 시험·과제 마감일을 확인하려고 매일 여러 앱을 열어야 합니다.
- **서버 없이 무료 운영:** GitHub Actions의 스케줄 기능으로 서버 없이 매일 자동 실행됩니다.
- **1학년에게 알맞은 난이도:** Python 기초와 Git만 알면 시작할 수 있습니다.

### 서비스 구조 (4단계)

| 단계 | 내용 |
| --- | --- |
| 1. 실행 | GitHub Actions가 매일 07:00(KST)에 자동 실행 (cron `0 22 * * *`, UTC 기준) |
| 2. 수집 | Open-Meteo API로 날씨를 조회하고, `deadlines.json`의 일정으로 D-day 계산 |
| 3. 요약 | Gemini(`google-genai`)가 날씨와 D-day로 한국어 아침 브리핑 작성 |
| 4. 전송 | Discord 웹훅으로 메시지 발송 |

코드, 설정, 실행 기록이 한 저장소에 남아 팀 협업과 오류 확인이 쉽습니다.

### 팀 구성

| 팀원 | 담당 | 깃허브 주소 | 
| --- | --- | --- |
| 손세영 (팀장) | 저장소·브랜치 관리, GitHub Actions 자동화, 지역 설정 분리, README | https://github.com/seeyeongson | 
| 파젤리 샤디 | 날씨 수집, 기온·날씨 상태 추출, 오류 처리와 재시도 | https://github.com/shadifazeli |
| 한예성 | D-day 계산과 일정 정리, Gemini 연동, 프롬프트 작성 | https://github.com/hanyeseong6-gif | 
| 이주민 | Discord 웹훅 전송, 실행 결과 확인, 문서 정리 | https://github.com/villager168 | 


모든 변경은 **브랜치 → Pull Request → 팀원 리뷰 후 병합**하는 방식으로 진행했습니다.

### 기획에서 최종까지의 변화

| 시점 | 내용 |
| --- | --- |
| 기획서 (11/2~) | AI는 Claude API, 일정은 6주(11/2~12/7) |
| 중간 발표 (11/17) | AI를 Gemini API로 변경(`anthropic` → `google-genai`), 일정을 4주(11/2~11/29)로 조정. 날씨 수집과 오류 처리까지 완료 |
| 최종 발표 | D-day 계산, Gemini 브리핑, Discord 전송, GitHub Actions 자동화를 모두 완료. 날씨 지역을 환경변수로 분리(서울 → 천안 등 변경 가능), 타임아웃 재시도와 Gemini 과부하 재시도 추가 |

최종 코드는 API 키 방식이 아니라 **Vertex AI의 서비스 계정 인증**으로 Gemini를 호출합니다.

### 개발 중 마주친 문제와 해결

| 문제 | 해결 |
| --- | --- |
| 원격 push 충돌 (non-fast-forward) | `git pull --rebase origin main` 후 push |
| GitHub Actions 인증 오류 | 코드가 아닌 실행 환경 문제였고, `GITHUB_ACTIONS` 분기와 Secrets 연동으로 해결 |
| Gemini 모델 버전 변경, 서버 과부하 | 오류 처리와 재시도 로직 구현 |
| 날씨 API 타임아웃 | 예외 처리와 재시도 기능 구현 및 테스트 |

---

## 2. 프로그램의 실행 방법

### 시작하기 전에 준비할 것

1. **Python 3.10 이상** (설치 시 `Add Python to PATH` 체크 권장)
2. **Google Cloud 서비스 계정 JSON 키 파일**
   * Vertex AI API(`aiplatform.googleapis.com`)가 **사용 설정**된 프로젝트의 서비스 계정 키
   * 서비스 계정에 **Vertex AI 사용자(Vertex AI User)** 역할이 있어야 합니다.
   * 프로젝트/리전에서 사용 가능한 Gemini 모델 ID 확인 필요
   * ⚠️ 키 파일은 **프로젝트 폴더 밖**(예: `C:\keys\gcp-key.json`)에 보관하고, `.env`에는 전체 경로를 적는 것을 권장합니다. 현재 `.gitignore`는 `.env`만 제외하고 서비스 계정 키 파일 이름은 제외하지 않으므로, 프로젝트 폴더 안에 두면 `git add .` 때 올라갈 수 있습니다.
3. **Discord 웹훅 URL**
   * 메시지를 받을 Discord 채널 설정에서 생성한 웹훅 주소

### 방법 A. Windows · `setup.bat` (가장 쉬운 방법)

명령어를 직접 치기 어렵다면 프로젝트 폴더에서 **`setup.bat`**을 더블클릭해 실행하세요.

1. **첫 번째 실행**: 가상환경(`.venv`) 생성과 패키지 설치를 자동으로 진행하고, `.env` 파일이 없으면 만든 뒤 **메모장**을 열어 줍니다.
2. **값 입력 및 저장**: 열린 메모장(`.env`)에 아래 항목을 채우고 저장한 뒤 닫습니다.

   ```env
   GOOGLE_APPLICATION_CREDENTIALS=서비스계정-키파일.json
   DISCORD_WEBHOOK_URL=https://discord.com/api/webhooks/채널ID/웹훅토큰
   ```

3. 두 번째 실행부터: `setup.bat`을 다시 실행하면 준비된 환경으로 `main.py`가 바로 실행됩니다. 실행이 끝나면 `[SUCCESS]` 또는 `[FAILED]`가 표시됩니다.

### 방법 B. 직접 명령어로 실행 (macOS / Linux / 수동)

**1. 프로젝트 받기**

```bash
git clone https://github.com/seeyeongson/ced_goodmornye.git
cd ced_goodmornye
```

**2. 가상환경 만들기 및 패키지 설치**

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

**3. `.env` 파일 설정** — `.env.example`을 복사해 `.env`를 만든 뒤 값을 입력합니다.

```powershell
# Windows (PowerShell)
Copy-Item .env.example .env
```

```bash
# macOS / Linux
cp .env.example .env
```

**4. 일정 파일(`deadlines.json`) 확인**

```json
[
  {
    "title": "과제 제출",
    "date": "2026-11-25"
  }
]
```

**5. 실행**

```bash
python main.py
```

### 방법 C. GitHub Actions 자동 실행

`.github/workflows/morning.yml`에 설정되어 있어, 매일 **한국 시간 오전 7시**(UTC 22:00)에 자동으로 브리핑이 전송됩니다. GitHub의 **Actions** 탭에서 `Run workflow` 버튼으로 수동 실행도 할 수 있습니다.

자동 실행을 쓰려면 저장소의 **Settings → Secrets and variables → Actions → Repository secrets**에 아래 값을 등록하세요.

| Secret 이름 | 설명 |
| --- | --- |
| `GCP_SA_KEY` | 서비스 계정 JSON 키 파일의 **전체 내용** (`{`로 시작해 `}`로 끝나는 텍스트 전체) |
| `DISCORD_WEBHOOK_URL` | 브리핑을 받을 Discord 웹훅 URL |

**워크플로가 하는 일**

1. 코드를 내려받고 Python 3.10과 `requirements.txt`의 패키지를 설치합니다.
2. `GCP_SA_KEY` 값을 실행 서버 안의 임시 파일(`gcp-key.json`)로 만들고, 그 경로를 `GOOGLE_APPLICATION_CREDENTIALS`로 등록합니다. 실행이 끝나면 서버와 함께 사라지며 저장소에는 올라가지 않습니다.
3. `main.py`를 실행합니다. Discord 전송에 실패하면 종료 코드 `1`로 끝나서 Actions 실행 기록에 **실패(빨간 ✕)**로 표시됩니다.

**자동 실행에서 날씨 지역 바꾸기:** GitHub Actions에서는 `.env`를 쓰지 않습니다. `morning.yml`의 `Run main script` 단계에 있는 값을 수정하세요.

```yaml
env:
  WEATHER_CITY: Seoul
  WEATHER_LAT: "37.5665"
  WEATHER_LON: "126.9780"
```

---

## 3. 팀원별 맡은 부분 중 중요하게 생각하는 부분

### 손세영 (팀장) · 개발 환경·자동화

같은 코드가 팀원의 PC와 GitHub Actions에서 모두 똑같이 동작하도록 **실행 환경과 자동화**를 맡았습니다.

**① GitHub Actions 자동 실행과 인증 (`morning.yml`)**

```yaml
on:
  schedule:
    - cron: '0 22 * * *'  # UTC 22:00 = 한국 시간(KST) 오전 7시
  workflow_dispatch:      # 수동 실행 버튼 활성화
...
      - name: Set up Google Cloud credentials
        env:
          GCP_SA_KEY: ${{ secrets.GCP_SA_KEY }}
        run: |
          echo "$GCP_SA_KEY" > gcp-key.json
          echo "GOOGLE_APPLICATION_CREDENTIALS=$PWD/gcp-key.json" >> "$GITHUB_ENV"
```

- **시간 변환:** GitHub Actions의 cron은 UTC 기준입니다. 한국이 UTC보다 9시간 빠르므로 07:00 KST는 UTC 22:00이고, 그래서 `0 22 * * *`로 설정했습니다.
- **키 보관:** 서비스 계정 JSON을 코드에 넣지 않고 GitHub Secret에 보관합니다. 실행할 때만 파일로 복원하고, 그 경로를 `GOOGLE_APPLICATION_CREDENTIALS`로 등록하면 이후 단계에서 SDK가 자동으로 인증합니다.
- **수동 실행:** `workflow_dispatch`를 넣어, 아침 7시를 기다리지 않고 바로 테스트할 수 있게 했습니다.

**② 로컬과 GitHub Actions 실행 환경 분리 (`main.py`)**

```python
load_dotenv()
is_github_actions = os.getenv("GITHUB_ACTIONS") == "true"

# 로컬 실행 환경에서는 .env 파일이 없으면 안내 후 종료
if not is_github_actions and not os.path.exists(".env"):
    print("❌ [.env 파일 없음] .env.example 파일을 복사하여 .env 파일을 만들고 API 키를 입력해주세요!")
    raise SystemExit(1)
```

- GitHub Actions는 `GITHUB_ACTIONS=true`를 자동으로 설정합니다. 이 값으로 실행 환경을 구분합니다.
- 로컬에서는 `.env`가 없으면 설정 방법을 안내하고 종료합니다. Actions에는 `.env`가 없는 것이 정상이므로 이 검사를 건너뛰고 Secrets가 주입한 값을 씁니다.
- Actions 인증 오류가 코드가 아닌 **실행 환경의 차이** 때문이었다는 것을 해결 과정에서 확인했습니다.

**③ 날씨 지역 설정 분리 (`weather.py`)**

```python
def get_location_config():
    city = (os.getenv("WEATHER_CITY") or DEFAULT_CITY).strip() or DEFAULT_CITY
    lat_raw = os.getenv("WEATHER_LAT")
    try:
        latitude = float(lat_raw) if lat_raw is not None and lat_raw.strip() != "" else DEFAULT_LAT
    except ValueError:
        print(f"⚠️ 잘못된 WEATHER_LAT 값('{lat_raw}')입니다. 기본값({DEFAULT_LAT})을 사용합니다.")
        latitude = DEFAULT_LAT
    # WEATHER_LON도 같은 방식으로 처리
    return city, latitude, longitude
```

- 지역(도시, 위도, 경도)을 코드에 고정하지 않고 환경변수로 뺐습니다. 코드를 고치지 않고 `.env`나 워크플로 설정만 바꾸면 다른 지역의 날씨를 받을 수 있습니다.
- 값이 비어 있거나 숫자가 아니면 경고를 출력하고 서울 기본값으로 대체해서, 설정을 잘못해도 프로그램이 멈추지 않게 했습니다.

**④ 실패를 놓치지 않는 종료 코드와 `setup.bat`**

```python
if not send_discord(briefing):
    print("❌ Discord 브리핑 전송에 실패했습니다.")
    raise SystemExit(1)
```

```bat
REM Prevent API key env vars from interfering with Vertex AI service account auth
set "GEMINI_API_KEY="
set "GOOGLE_API_KEY="
```

- **종료 코드:** 전송이 실패했는데 정상 종료(0)로 끝나면 자동 실행에서 실패를 놓치기 쉽습니다. 실패 시 종료 코드 1을 반환해서 Actions에서는 해당 단계가 실패로 표시되고, 로컬에서는 `setup.bat`이 `[FAILED]`로 알려 줍니다.
- **인증 간섭 방지:** 서비스 계정 인증을 쓰는데 PC에 API 키 환경변수가 남아 있으면 의도와 다른 인증 경로를 탈 수 있습니다. 배치 창 안에서만 이 변수를 비워서 팀원 PC 설정을 바꾸지 않고 같은 방식으로 동작하게 했습니다.
- **초기 세팅 자동화:** `setup.bat` 하나로 Python 확인, 가상환경 생성, 패키지 설치, `.env` 생성과 안내, 실행까지 이어집니다.

**② 문서화**

- 프로젝트 소개, 실행 방법, 설정 방법, 문제 해결을 README에 정리해서, 처음 보는 팀원도 설명만 보고 실행할 수 있게 했습니다.

### 파젤리 샤디 · 날씨 정보 수집

Open-Meteo API로 현재 날씨를 가져오는 **`weather.py`의 `get_weather()`** 를 맡았습니다. API가 실패해도 프로그램 전체가 멈추지 않게 만드는 것을 가장 중요하게 생각했습니다.

**① 날씨 정보 수집과 변환 (`get_weather()`)**

```python
url = "https://api.open-meteo.com/v1/forecast"
params = {
    "latitude": latitude,
    "longitude": longitude,
    "current": "temperature_2m,weather_code",
    "timezone": "Asia/Seoul",
}

response = requests.get(url, params=params, timeout=10)
response.raise_for_status()

data = response.json()
current = data["current"]
temperature = current["temperature_2m"]
weather_code = current["weather_code"]

# 날씨 코드를 영어 설명으로 변환
weather = weather_descriptions.get(weather_code, "Unknown weather")

return {
    "city": city,
    "temperature": temperature,
    "weather": weather,
    "status": "success",
}
```

- `requests`로 Open-Meteo API(API 키 불필요)를 호출하고, JSON 응답에서 **현재 기온**과 **날씨 코드(WMO code)** 를 꺼냅니다.
- `weather_descriptions` 딕셔너리로 WMO 코드를 날씨 설명(예: `0` → `Clear sky`)으로 바꿉니다. 목록에 없는 코드는 `Unknown weather`로 처리합니다.
- 결과를 **Dictionary(`city`, `temperature`, `weather`, `status`)** 로 반환해서 `main.py`가 그대로 가져다 쓸 수 있게 했습니다.

**② 오류 대응: Timeout 재시도와 대체 결과 반환**

```python
try:
    # 타임아웃이 발생하면 한 번만 다시 요청
    try:
        response = requests.get(url, params=params, timeout=10)
    except requests.exceptions.Timeout:
        response = requests.get(url, params=params, timeout=10)

    response.raise_for_status()
    ...
except (requests.exceptions.RequestException, ValueError, KeyError, TypeError) as error:
    print("Weather API error:", error)
    return {
        "city": city,
        "temperature": None,
        "weather": "Weather information unavailable",
        "status": "error",
    }
```

- 개발 중 `Read timed out` 오류가 발생해서, `Timeout`일 때만 **한 번 재시도**하도록 했습니다. 일시적인 네트워크 지연은 재시도로 넘기고, 계속 실패하면 오류 처리로 넘어갑니다.
- 네트워크 오류, 필수 값 누락(`ValueError`), 응답 구조 이상(`KeyError`, `TypeError`)을 한곳에서 잡아서 **예외를 밖으로 던지지 않고** `status: "error"` 결과를 반환합니다. 그래서 날씨를 못 가져와도 `main.py`는 계속 진행되고 브리핑이 끝까지 만들어집니다.
- 기온이나 날씨 코드가 `None`이면 `ValueError`로 처리해서, 빈 값이 정상 결과처럼 쓰이는 일을 막았습니다.

**③ `unittest.mock`으로 재시도 로직 테스트**

- 실제 네트워크 없이 **첫 번째 요청은 Timeout, 두 번째 요청은 성공**하는 상황을 만들어, 재시도 후 정상 결과가 반환되는지 검증했습니다.
- 가장 중요하게 생각한 점은 API 오류가 나도 프로그램이 안정적으로 대응하는 것입니다. 외부 API는 언제든 실패할 수 있으므로, 실패를 가정하고 예외 처리와 재시도, 테스트까지 갖추는 것이 중요하다고 생각했습니다.
### 한예성 · D-day·AI 브리핑

마감 일정까지 남은 날을 계산하는 **D-day 기능(`get_d_days()`)** 과, 날씨와 일정을 Gemini에 넘겨 아침 브리핑 문장을 만드는 **AI 브리핑 기능(`generate_morning_briefing()`)** 을 맡았습니다.

**① 마감 일정 D-day 계산과 자동 정리 (`get_d_days()`)**

```python
today = datetime.today().date()

for item in deadlines:
    title = item["title"]
    deadline = datetime.strptime(item["date"], "%Y-%m-%d").date()
    diff = (deadline - today).days

    # 마감 후 5일 초과 시 제거
    if diff < -5:
        continue

    updated_deadlines.append(item)

    if diff > 0:
        results.append(f"{title}: D-{diff}")
    elif diff == 0:
        results.append(f"{title}: D-Day")
    else:
        results.append(f"{title}: 마감 지남 ({abs(diff)}일 전)")
```

- `deadlines.json`에 `title`과 `date`만 적어 두면, 오늘 날짜와의 차이(`diff`)로 `D-3`, `D-Day`, `마감 지남`을 구분해 문장으로 만듭니다.
- 마감이 **5일 넘게 지난 일정은 목록에서 빼고** 파일에도 다시 저장해서, 일정 파일이 계속 길어지지 않게 했습니다.
- 파일이 없거나 형식이 틀려도 `try/except`로 `D-Day 계산 오류: ...` 문구를 반환해서 프로그램이 멈추지 않습니다.

**② AI 브리핑 생성과 재시도 (`generate_morning_briefing()`)**

```python
prompt = f"""
당신은 대학생을 위한 AI 모닝 브리핑 도우미입니다.

날씨:
{weather_text}

마감 일정:
{d_day_text}

다음을 포함하여 150~200자 내외의 한국어 브리핑을 작성하세요.
- 오늘의 날씨 요약
- 가장 임박한 일정
- 오늘의 우선순위 제안
- 긍정적인 응원 문구
"""

for _ in range(3):
    try:
        response = client.models.generate_content(
            model="publishers/google/models/gemini-3.8-flash",
            contents=prompt,
        )
        return response.text
    except Exception as e:
        print(f"Gemini 재시도 중: {e}")
        time.sleep(3)

return (
    "AI 서버가 현재 혼잡합니다.\n\n"
    f"날씨: {weather_text}\n\n"
    f"일정:\n{d_day_text}"
)
```

- 프롬프트에 **날씨와 D-day 결과를 그대로 넣고**, 포함할 내용(날씨 요약, 임박한 일정, 우선순위, 응원)과 길이(150~200자)를 지정해서 매일 비슷한 형식의 브리핑이 나오게 했습니다.
- AI 서버가 일시적으로 실패할 수 있어서 **최대 3번, 3초 간격으로 재시도**하고, 모두 실패하면 AI 문장 대신 날씨와 일정을 그대로 보여 주는 **대체 메시지**를 보냅니다. AI가 응답하지 못해도 사용자는 오늘의 정보를 받을 수 있습니다.

### 이주민 · Discord 전송·문서화

완성된 브리핑을 Discord 채널로 보내는 **`send_discord()`** 와, 프로젝트를 다른 사람이 이해하고 실행할 수 있게 하는 **문서화**를 맡았습니다.

**① Discord Webhook 전송과 실패 처리 (`send_discord()`)**

```python
def send_discord(message):
    webhook_url = os.getenv("DISCORD_WEBHOOK_URL")

    if not webhook_url:
        print("❌ Discord Webhook URL이 설정되지 않았습니다.")
        return False

    if not message:
        print("❌ 전송할 메시지가 없습니다.")
        return False

    try:
        response = requests.post(webhook_url, json={"content": message}, timeout=10)
        response.raise_for_status()
        print("✅ Discord 메시지 전송 성공!")
        return True

    except requests.exceptions.RequestException as e:
        print(f"❌ Discord 메시지 전송 실패: {e}")
        return False
```

- 웹훅 주소를 코드에 적지 않고 **환경변수(`DISCORD_WEBHOOK_URL`)** 에서 읽습니다. 주소가 공개 저장소에 노출되지 않게 하기 위해서입니다.
- 전송 전에 **주소가 없는 경우**와 **보낼 메시지가 비어 있는 경우**를 먼저 확인해서, 원인을 구분해 안내합니다.
- 전송 결과를 `True/False`로 반환하고, `main.py`는 실패하면 종료 코드 1로 끝납니다. 그래서 전송 실패가 조용히 지나가지 않고 GitHub Actions에서 실패로 표시됩니다.

---

## 4. 팀원별 느낀 점 및 향후 수정할 부분

### 손세영 (팀장)

**느낀 점**

팀장으로서 저장소와 브랜치를 관리하고 GitHub Actions 자동 실행을 설정하면서, 같은 코드라도 실행 환경에 따라 결과가 달라질 수 있다는 점을 직접 겪었습니다. cron은 UTC 기준이라 07:00 KST를 `0 22 * * *`로 바꿔야 했고, 원격 push 충돌과 Actions 인증 오류를 해결하는 과정에서 코드보다 실행 환경을 먼저 확인해야 한다는 것을 배웠습니다. 지역 설정을 환경변수로 분리하고 README를 정비하면서, 팀원 누구나 같은 방식으로 실행할 수 있게 만드는 것이 팀장의 중요한 역할이라고 느꼈습니다.

**향후 수정할 부분**

- 지역 설정을 도시·위도·경도 **세 값이 모두 있을 때만** 사용하고, 하나라도 없으면 서울 기본값 전체를 쓰도록 묶어서 처리하기
- `.gitignore`에 서비스 계정 키 파일 이름(`service-account-key.json`, `gcp-key.json`)을 추가하기
- Google Cloud 프로젝트 번호가 `main.py`에 직접 적혀 있으므로 환경변수로 분리하기
- `requirements.txt`에 패키지 버전을 고정하고, 자동 실행이 실패했을 때 알려 주는 기능 추가하기

### 파젤리 샤디

<!-- 작성 안내: 본인의 느낀 점과 향후 수정할 부분을 작성하세요. -->

**느낀 점**

이번 프로젝트를 통해 외부 API 요청과 JSON 데이터 처리 방법을 실제로 익혔습니다. 특히 Timeout 오류를 해결하면서 단순히 코드가 실행되는 것뿐만 아니라 예외 상황을 처리하고 테스트로 결과를 검증하는 과정이 중요하다는 것을 배웠습니다. 또한 GitHub의 Branch와 Pull Request를 활용하며 팀원들과 협업하는 경험을 쌓았습니다.

**향후 수정할 부분**

향후에는 오류 발생 원인을 체계적으로 기록하는 Logging 기능을 추가하고, 오류 종류에 따라 재시도 여부와 대기 시간을 조정하고 싶습니다. 또한 잘못된 JSON 응답이나 연속적인 API 요청 실패 등 다양한 상황에 대한 테스트를 확대하여 프로그램의 안정성과 신뢰성을 높이고 싶습니다.

### 한예성

<!-- 작성 안내: 본인의 느낀 점과 향후 수정할 부분을 작성하세요. -->

**느낀 점**

날짜 계산은 단순해 보여도 `D-3`, `D-Day`, 마감 지남처럼 경우를 나눠야 결과가 자연스럽다는 것을 배웠습니다. AI 기능은 프롬프트에 날씨와 일정을 넣고 형식을 지정하는 것만으로도 브리핑이 크게 달라졌고, 서버가 실패할 때를 대비해 재시도와 대체 메시지를 넣어야 실제로 쓸 수 있는 기능이 된다고 느꼈습니다.


**향후 수정할 부분**

- `datetime.today()`는 실행하는 컴퓨터의 시간대를 따르므로, GitHub Actions(UTC 기준) 실행 시 한국 날짜와 하루 어긋날 수 있습니다. `ZoneInfo("Asia/Seoul")`로 한국 시간 기준 날짜를 쓰기
- `deadlines.json`에서 지난 일정을 지우는 작업이 Actions 서버에서만 일어나 저장소에는 반영되지 않으므로, 자동 정리 방식을 다시 설계하기
- Google Cloud 프로젝트 번호와 모델 이름이 코드에 직접 적혀 있으므로 환경변수나 설정 파일로 분리하기


### 이주민

<!-- 작성 안내: 본인의 느낀 점과 향후 수정할 부분을 작성하세요. -->

**느낀 점**

만든 기능을 다른 사람이 쓸 수 있게 하려면 코드만큼 설명이 중요하다는 것을 느꼈습니다. Webhook 주소를 코드에 적지 않고 환경변수로 분리하고, 전송이 실패했을 때 원인을 구분해서 알려 주는 과정에서 보안과 사용자 안내를 함께 고려해야 한다는 점을 배웠습니다.


**향후 수정할 부분**

- Discord 메시지는 2000자 제한이 있으므로, 브리핑이 길어질 때 나눠서 보내거나 잘라서 보내는 처리 추가하기
- 단순 텍스트 대신 Embed 형식을 써서 날씨와 일정을 항목별로 보기 좋게 표시하기
- 전송 실패 시 한 번 더 재시도하거나, 실패했을 때 따로 알려 주는 기능 추가하기

---

## 5. 기타

### 📁 주요 파일 안내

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

### 🧩 동작 흐름

`main.py`는 아래 순서로 실행됩니다.

1. **날씨 조회** (`weather.py`): Open-Meteo API에서 현재 기온과 날씨 코드를 가져옵니다. API 키는 필요 없습니다.
2. **D-Day 계산** (`main.py`의 `get_d_days`): `deadlines.json`을 읽어 남은 일수를 계산합니다.
3. **브리핑 생성**: 날씨와 일정을 Gemini에 전달해 150~200자 내외의 한국어 브리핑을 만듭니다.
   * 날씨 요약, 가장 임박한 일정, 오늘의 우선순위, 응원 문구를 포함합니다.
   * Gemini 호출이 3회 모두 실패하면 AI 없이 날씨와 일정 원문을 그대로 보내는 대체 메시지를 사용합니다.
4. **Discord 전송**: 완성된 메시지를 웹훅으로 보냅니다. 전송에 실패하면 종료 코드 `1`로 끝납니다.

### ⚙️ 설정 옵션

**날씨 지역 변경:** 기본 지역은 서울입니다. `.env`에 아래 값을 추가하면 다른 지역의 날씨를 받을 수 있습니다. (GitHub Actions는 위의 `morning.yml` 설정을 사용합니다.)

```env
WEATHER_CITY=Busan
WEATHER_LAT=35.1796
WEATHER_LON=129.0756
```

* **세 값을 함께 입력하세요.** 값마다 따로 처리되어, 비어 있는 값만 서울 기본값(`Seoul` / `37.5665` / `126.9780`)으로 대체됩니다. 예를 들어 `WEATHER_CITY=Busan`만 적으면 도시 이름은 부산이지만 날씨는 서울 좌표로 조회됩니다.
* 위도/경도가 숫자가 아니면 경고를 출력하고 해당 값만 서울 기본값을 씁니다.
* 날씨 설명은 영어(예: `Clear sky`)로 받아오고, 최종 브리핑은 Gemini가 한국어로 작성합니다.

**Gemini 모델 및 프로젝트 변경:** `main.py`의 `generate_morning_briefing` 함수에서 아래 값을 본인 환경에 맞게 수정해야 합니다.

```python
client = genai.Client(
    vertexai=True,
    project="604391155797",   # ← 본인의 Google Cloud 프로젝트 ID 또는 번호로 변경
    location="global",        # ← 사용 가능한 리전으로 변경
    ...
)
model="publishers/google/models/gemini-3.8-flash"  # ← 사용 가능한 모델 ID로 변경
```

### 📅 마감 일정(`deadlines.json`) 작성 규칙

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

### 🪟 `setup.bat` 동작 상세

1. `python` 명령이 없으면 설치 안내 후 종료합니다.
2. `.venv`가 없으면 생성하고, `requirements.txt`를 설치합니다.
3. `.env`가 없으면 `.env.example`을 복사한 뒤 메모장을 열고 **한 번 종료**합니다. 값을 입력한 후 다시 실행하세요.
4. 실행 전에 `GEMINI_API_KEY`, `GOOGLE_API_KEY` 환경 변수를 비웁니다. 서비스 계정 인증과 API 키가 섞이는 것을 막기 위해서입니다. (이 설정은 해당 배치 창 안에서만 적용됩니다.)
5. `main.py`를 실행하고 결과 코드를 표시한 뒤 창이 닫히기 전에 대기합니다.

### 🛠 개발 환경 참고

* `.vscode/settings.json`에 `"python.terminal.useEnvFile": true`가 설정되어 있어, VS Code 터미널을 열 때 `.env` 값이 자동으로 로드됩니다.
* `.env` 파일이 없으면 `main.py`는 안내 메시지를 출력하고 종료합니다. (GitHub Actions 환경에서는 이 검사를 건너뜁니다.)

### 📦 의존성

| 패키지 | 용도 |
| --- | --- |
| `requests` | 날씨 API 및 Discord 웹훅 요청 |
| `google-genai` | Vertex AI(Gemini) 호출 |
| `python-dotenv` | `.env` 파일 로드 |

### ⚠️ 주의 및 문제 해결

* **인증 키 파일(`.json`)과 `.env`는 Git에 올리지 않기**: 개인/서비스 계정 정보가 들어 있습니다. `.gitignore`는 `.env`만 제외하므로, 서비스 계정 키 파일은 프로젝트 폴더 밖에 보관하세요. 실수로 올렸다면 파일만 지우지 말고 Google Cloud 콘솔에서 해당 키를 삭제하고 새로 발급받아야 합니다.
* **`403` 권한·인증 오류**
  * 메시지에 `SERVICE_DISABLED` 또는 `has not been used in project ... or it is disabled`가 있으면: 해당 프로젝트에서 Vertex AI API(`aiplatform.googleapis.com`)가 꺼져 있는 것입니다. 오류 메시지의 링크로 이동해 **사용 설정**한 뒤 몇 분 후 다시 실행하세요.
  * `PERMISSION_DENIED`가 계속되면 서비스 계정에 **Vertex AI 사용자** 역할이 있는지 확인하세요.
* **`401` 인증 오류**: `GOOGLE_APPLICATION_CREDENTIALS` 경로가 맞는지, 그리고 Vertex AI 서비스 계정 인증 시 `GEMINI_API_KEY` / `GOOGLE_API_KEY` 환경 변수가 섞이지 않았는지 점검하세요.
* **GitHub Actions에서만 인증 실패**: Secret 이름이 `GCP_SA_KEY`와 정확히 같은지, 값에 JSON 파일 **전체**(`{`부터 `}`까지)가 들어갔는지 확인하세요. 일부만 붙여 넣으면 인증에 실패합니다.
* **`404` 모델·리전 오류**: 현재 프로젝트에서 호출 가능한 Gemini 모델 ID와 리전(`location`)이 코드와 맞는지 확인하세요.
* **Discord 전송 실패**: `.env`(Actions는 Secret)의 `DISCORD_WEBHOOK_URL`이 비어 있거나 오타가 없는지 확인하세요.

### 📚 참고 자료

* 날씨 데이터: [Open-Meteo Forecast API](https://open-meteo.com/)
* 브리핑 생성: [Google Gen AI SDK (Python)](https://github.com/googleapis/python-genai)
* 메시지 전송: [Discord 웹훅 문서](https://discord.com/developers/docs/resources/webhook)
