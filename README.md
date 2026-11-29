# 모닝 브리핑 봇 프로젝트 보고서

창의적공학설계 (AD) 7조 · 작성: 손세영 (팀장) · 저장소: https://github.com/seeyeongson/ced_goodmornye

---

## 1. 프로젝트 소개

**한 줄 소개:** 매일 아침 7시에 날씨와 시험·과제 마감일(D-day)을 AI가 짧은 한국어 브리핑으로 정리해 Discord로 보내 주는 GitHub Actions 자동화 봇입니다.

### 만든 이유
- **반복되는 아침 루틴:** 날씨와 마감일을 확인하려고 매일 여러 앱을 열어야 합니다. 메시지 한 번으로 확인하는 것이 목표입니다.
- **서버 없이 무료 운영:** GitHub Actions의 스케줄 기능으로 별도 서버 없이 매일 자동 실행됩니다.
- **1학년에게 알맞은 난이도:** Python 기초와 Git만 알면 시작할 수 있습니다.

### 서비스 구조 (4단계)
| 단계 | 내용 |
| --- | --- |
| 1. 실행 | GitHub Actions가 매일 07:00(KST)에 자동 실행 (cron `0 22 * * *`, UTC 기준) |
| 2. 수집 | Open-Meteo API로 날씨 조회, `deadlines.json`의 일정으로 D-day 계산 |
| 3. 요약 | Gemini(`google-genai`)가 날씨와 D-day로 한국어 아침 브리핑 작성 |
| 4. 전송 | Discord 웹훅으로 메시지 발송 |

### 팀 구성
| 팀원 | 담당 | 깃허브 주소 | 
| --- | --- | --- |
| 손세영 (팀장) | 저장소·브랜치 관리, GitHub Actions 자동화, 지역 설정 분리, README | https://github.com/seeyeongson | 
| 파젤리 샤디 | 날씨 수집, 기온·날씨 상태 추출, 오류 처리와 재시도 | https://github.com/shadifazeli |
| 한예성 | D-day 계산과 일정 정리, Gemini 연동, 프롬프트 작성 | https://github.com/hanyeseong6-gif | 
| 이주민 | Discord 웹훅 전송, 실행 결과 확인, 문서 정리 | https://github.com/villager168 | 

모든 변경은 브랜치 → Pull Request → 팀원 리뷰 후 병합하는 방식으로 진행했습니다.

### 기획에서 최종까지의 변화
- **기획서(11/2):** AI는 Claude API, 일정은 6주(11/2~12/7)
- **중간 발표(11/17):** AI를 Gemini API로 변경(`anthropic` → `google-genai`), 일정을 4주(11/2~11/29)로 조정. 날씨 수집과 오류 처리까지 완료
- **최종 발표:** D-day 계산, Gemini 브리핑, Discord 전송, GitHub Actions 자동화를 모두 완료. 날씨 지역을 환경변수로 분리해 서울 고정에서 천안 등으로 바꿀 수 있게 하고, 타임아웃 재시도와 Gemini 과부하 재시도를 추가
- 최종 코드는 API 키 방식이 아닌 **Vertex AI의 서비스 계정 인증**으로 Gemini를 호출합니다.

---

## 2. 프로그램의 실행 방법

### 준비물
1. Python 3.10 이상 (설치 시 `Add Python to PATH` 체크)
2. Google Cloud 서비스 계정 JSON 키 파일 (Vertex AI API가 켜진 프로젝트의 서비스 계정)(프로젝트 특성상 이 파일은 교수님 메일에 전송했습니다)
3. Discord 웹훅 URL (메시지를 받을 채널 설정에서 생성)

### 방법 A. Windows: `setup.bat` (가장 쉬운 방법)
1. 저장소를 내려받고 프로젝트 폴더에서 `setup.bat`을 더블클릭합니다.
2. 첫 실행 시 가상환경(`.venv`) 생성과 패키지 설치가 자동으로 진행되고, `.env`가 없으면 만든 뒤 메모장을 열어 줍니다.
3. 메모장에 아래 값을 채우고 저장한 뒤 닫습니다.
   ```env
   GOOGLE_APPLICATION_CREDENTIALS=서비스계정-키파일.json
   DISCORD_WEBHOOK_URL=https://discord.com/api/webhooks/채널ID/웹훅토큰
   ```
4. `setup.bat`을 다시 실행하면 `main.py`가 실행되고, 결과가 `[SUCCESS]` 또는 `[FAILED]`로 표시됩니다.

5. 자세한 내용은 추가 내용 파일에 있는 가이드를 참고하십시오 

### 방법 B. 직접 명령어로 실행 (macOS / Linux / 수동)
```bash
git clone https://github.com/seeyeongson/ced_goodmornye.git
cd ced_goodmornye
python -m venv .venv            # macOS/Linux는 python3
.venv\Scripts\activate          # macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
copy .env.example .env          # macOS/Linux: cp .env.example .env
# .env에 위 두 값을 입력한 뒤
python main.py
```

### 방법 C. GitHub Actions 자동 실행
1. 저장소의 **Settings → Secrets and variables → Actions**에 아래 Secret을 등록합니다.

   | Secret 이름 | 값 |
   | --- | --- |
   | `GCP_SA_KEY` | 서비스 계정 JSON 파일의 전체 내용 |
   | `DISCORD_WEBHOOK_URL` | Discord 웹훅 URL |

2. 매일 한국 시간 오전 7시에 `morning.yml`이 자동 실행합니다.
3. **Actions 탭 → Morning Briefing Bot → Run workflow** 버튼으로 바로 수동 실행해 볼 수도 있습니다.

### 설정 옵션
- **날씨 지역:** `.env`(로컬) 또는 `morning.yml`의 `env`(Actions)에서 `WEATHER_CITY`, `WEATHER_LAT`, `WEATHER_LON`을 바꿉니다. 기본값은 서울입니다.
- **마감 일정:** `deadlines.json`에 `{"title": "...", "date": "YYYY-MM-DD"}` 형식으로 추가합니다. 출력 예시는 `D-3`, `D-Day`, `마감 지남 (2일 전)`입니다.

---

## 3. 제가 맡은 부분 중 중요하게 생각하는 부분

저는 팀장으로서 같은 코드가 팀원의 PC와 GitHub Actions에서 모두 똑같이 동작하도록 **실행 환경과 자동화**를 맡았습니다.

### 3-1. GitHub Actions 자동 실행과 인증 (`morning.yml`)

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

### 3-2. 로컬과 GitHub Actions 실행 환경 분리 (`main.py`)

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

### 3-3. 날씨 지역 설정 분리 (`weather.py`)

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

### 3-4. 실패를 놓치지 않는 종료 코드와 `setup.bat`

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

---

## 4. 느낀 점 및 향후 수정할 부분

### 느낀 점
- 같은 코드라도 실행 환경에 따라 결과가 달라질 수 있다는 것을 직접 겪었습니다. cron이 UTC 기준이라 07:00 KST를 `0 22 * * *`로 바꿔야 했고, 원격 push 충돌과 Actions 인증 오류를 해결하면서 **코드보다 실행 환경을 먼저 확인해야 한다**는 것을 배웠습니다.
- 지역 설정을 환경변수로 분리하고 README와 `setup.bat`을 정비하면서, 팀원 누구나 같은 방식으로 실행할 수 있게 만드는 것이 팀장의 중요한 역할이라고 느꼈습니다.
- 외부 API를 쓰는 프로그램은 타임아웃, 과부하 같은 실패 상황까지 설계해야 안정적으로 동작한다는 것도 팀 작업 전반에서 배웠습니다.

### 향후 수정할 부분
1. **D-day 날짜가 하루 어긋날 수 있음.** `datetime.today()`는 실행 서버의 시간대를 쓰는데 GitHub 서버는 UTC입니다. 07:00 KST(= UTC 22:00 전날) 실행에서는 오늘이 하루 전으로 계산됩니다. `datetime.now(ZoneInfo("Asia/Seoul")).date()`로 바꾸고 `requirements.txt`에 `tzdata`를 추가해야 합니다.
2. **지역 설정이 값별로 따로 대체됨.** 현재는 도시, 위도, 경도를 각각 기본값으로 대체합니다. 예를 들어 `WEATHER_CITY=Busan`만 적고 좌표를 비우면 "부산"이라는 이름에 서울 좌표로 날씨를 가져옵니다. 세 값이 모두 있을 때만 사용하고, 하나라도 없으면 서울 기본값 전체를 쓰도록 묶어서 처리해야 합니다.
3. **마감 일정 자동 삭제가 Actions에서는 저장되지 않음.** `get_d_days()`는 5일 넘게 지난 일정을 파일에서 지우지만, Actions 서버의 파일 변경은 저장소에 커밋되지 않습니다. 파일을 수정하지 않고 화면 출력에서만 걸러 내는 방식이 더 안전합니다.
4. **Google Cloud 프로젝트 번호가 코드에 직접 적혀 있음.** `main.py`의 `project=` 값을 환경변수로 분리하면 다른 환경에서 재사용하기 쉽습니다.
5. **오류 메시지가 원인을 가림.** Gemini 호출이 3번 실패하면 어떤 오류든 "AI 서버가 현재 혼잡합니다"로 보여 줍니다. 인증 오류 같은 재시도해도 소용없는 오류는 구분해서 원인을 그대로 보여 주는 편이 좋습니다.
6. **패키지 버전 고정과 실패 알림.** `requirements.txt`에 버전을 고정하고, 자동 실행이 실패했을 때 알려 주는 기능을 추가하면 더 안정적으로 운영할 수 있습니다.
7. **날씨 정보 확장.** 지금은 현재 기온과 영어 날씨 설명만 쓰고 있어서, 한국어 설명과 오늘 최고·최저기온, 강수확률을 추가하면 브리핑 내용이 더 유용해집니다.
