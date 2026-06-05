# Deployment Request Builder

배포 요청 문서를 클릭/드래그로 만들고 **Markdown / Confluence**로 내보내는 단일 HTML 빌더.
일정(작업)이 곧 문서 섹션이 되고, 작업 유형별로 표 템플릿이 정해지며, 상태는 3버튼(NOT STARTED / IN PROGRESS / DONE)으로 관리됩니다.

**Live:** https://hanq-moreh.github.io/deployment-doc-builder/

---

## 구성 파일

| 파일 | 설명 |
|---|---|
| `index.html` | 빌더 본체(단일 파일). GitHub Pages 진입점. |
| `models.json` | Target Models 데이터(모델/하드웨어/이미지). 페이지가 열릴 때 자동 로드. |
| `refresh_models.sh` | cluster-status를 받아 `models.json`을 갱신(사내망 필요). |
| `push.sh` | 변경사항을 GitHub에 커밋·푸시(사이트 반영). |
| `.github/workflows/refresh-models.yml` | `models.json`을 주기적으로 자동 갱신(self-hosted runner 필요). |

---

## 다른 노트북에서 시작하기 (복붙)

### 0) 사전 준비 (최초 1회)
~~~bash
# macOS 기준
brew install gh        # GitHub CLI (git/python3는 보통 이미 있음)
gh auth login          # 브라우저로 GitHub 로그인 (안내 따라가면 끝)
~~~

### 1) 클론
~~~bash
git clone https://github.com/hanq-moreh/deployment-doc-builder.git
cd deployment-doc-builder
~~~

### 2) 빌더 열기
- 그냥 쓰려면 → **Live URL** 접속: https://hanq-moreh.github.io/deployment-doc-builder/
- 로컬에서 보려면 → `open index.html` (단, 로컬 파일은 `models.json` 자동 로드가 막힐 수 있어 기본 모델만 보임. 자동 로드는 Live URL에서 동작)

---

## 수정 → 사이트 반영
`index.html` 등을 수정한 뒤:
~~~bash
bash push.sh
~~~
1~2분 뒤 Live URL에 반영됩니다.

---

## 모델 목록 갱신 (cluster-status → models.json)
**사내망(VPN)** 에서 cluster-status에 접근 가능한 상태로:
~~~bash
bash refresh_models.sh && bash push.sh
~~~
- `refresh_models.sh`가 cluster-status를 `curl`로 받아 활성 모델을 파싱해 `models.json`을 갱신합니다.
- 슬러그(`kimi-k26`)는 정식명(`Kimi K2.6`)으로 매핑되고, cordon된 노드는 제외됩니다.
- 매핑/멀티모달 여부는 `refresh_models.sh` 안의 `DISPLAY` / `MM` 표를 수정하세요.

---

## 자동 갱신(무인)
`models.json`을 사람이 안 돌려도 최신으로 유지하려면, **cluster-status에 닿는 사내망 안**에서 갱신이 돌아야 합니다(클라우드 GitHub 러너는 사내망 172.16.x에 못 닿음).

**옵션 A — GitHub Actions self-hosted runner**
1. Repo → Settings → Actions → Runners → **New self-hosted runner** → 안내 명령을 사내망 머신에서 실행(그 머신에 `git`, `curl`, `python3` 필요).
2. `.github/workflows/refresh-models.yml`이 30분마다 `models.json`을 자동 커밋·푸시.
3. 보안: GitHub는 self-hosted runner를 **private repo**에서 쓰길 권장합니다.

**옵션 B — 사내망 머신의 cron** (러너 등록 불필요)
~~~bash
*/30 * * * * cd ~/deployment-doc-builder && bash refresh_models.sh && bash push.sh
~~~

**옵션 C — 가장 깔끔**
cluster-status에 **CORS 허용 JSON 엔드포인트**(예: `/api/models.json`)가 생기면, 빌더가 페이지 열릴 때 실시간으로 직접 가져옵니다(러너/크론 불필요).

---

## 참고 (왜 빌더의 Fetch 버튼이 바로 안 되나)
- 브라우저의 `fetch`는 **CORS** 때문에 다른 도메인(cluster-status) 응답을 못 읽습니다.
- cluster-status는 **사내망** 주소라 외부에서 접근 불가.
- 그래서 빌더는 같은 출처의 `models.json`만 읽고, 그 파일을 사내망에서 갱신하는 구조입니다.
