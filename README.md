# claude-model-routing

Claude Code에서 **작업 종류에 따라 모델을 자동으로 바꿔 쓰는** 설정입니다.

| 작업 | 모델 | 방식 |
|---|---|---|
| 계획 수립 (plan mode) | Opus | 메인 모델 `opusplan` |
| 코드 작성·구현 | Sonnet | 메인 모델 `opusplan` |
| 코드 리뷰 | Opus | 서브에이전트 `code-reviewer` |
| 웹 검색·문서 조사 | Haiku | 서브에이전트 `web-researcher` |
| 코드베이스 탐색 | Haiku | 내장 `Explore` 서브에이전트 덮어쓰기 |

## 설치

```bash
git clone https://github.com/<your-id>/claude-model-routing.git
cd claude-model-routing
bash install.sh
```

`~/.claude/`에 설치되므로 **모든 프로젝트에 적용**됩니다. 설치 후 Claude Code를 새로 열고 확인하세요.

- `/agents`: `code-reviewer`, `web-researcher`, `Explore`가 보이는지
- `/model`: `opusplan`이 선택되어 있는지

## 설치되는 것

```
~/.claude/
├── settings.json          # "model": "opusplan" 추가 (다른 설정은 유지)
└── agents/
    ├── code-reviewer.md   # model: opus
    ├── web-researcher.md  # model: haiku
    └── Explore.md         # model: haiku (내장 Explore 덮어쓰기)
```

## 사용법

- **계획 → 구현**: `Shift+Tab`으로 plan mode에 들어가 계획을 세우면(Opus) 승인 후 구현이 Sonnet으로 진행됩니다.
- **리뷰·검색·탐색**: 작업 내용에 맞춰 Claude가 서브에이전트에 자동으로 위임합니다. 확실하게 하려면 이름을 부르세요.
  - `code-reviewer로 방금 변경 사항 리뷰해줘`
  - `web-researcher로 React 19 변경점 찾아줘`

## 안전장치

- **백업**: 기존 파일과 내용이 다를 때만 `*.bak-YYYYMMDD-HHMMSS`로 백업합니다.
- **재실행 안전**: 같은 내용이면 "이미 최신"으로 건너뛰므로 여러 번 실행해도 원본 백업이 덮어써지지 않습니다.
- **settings.json 보호**: 기존 설정은 유지하고 `model`만 바꿉니다. JSON이 깨져 있으면 파일을 건드리지 않고 안내만 합니다.
- **심볼릭 링크 유지**: dotfiles로 관리하는 `settings.json`도 링크가 그대로 유지됩니다.

## 되돌리기

```bash
# 서브에이전트 제거
rm ~/.claude/agents/{code-reviewer,web-researcher,Explore}.md

# settings.json 복원 (백업 파일명은 실제 생성된 것으로)
cp ~/.claude/settings.json.bak-YYYYMMDD-HHMMSS ~/.claude/settings.json
```

`model`만 되돌리고 싶다면 `settings.json`에서 `"model": "opusplan"` 줄을 지우거나 Claude Code에서 `/model`로 다시 고르면 됩니다.

## 커스터마이즈

- **탐색 품질이 아쉬울 때**: `agents/Explore.md`의 `model: haiku`를 `model: sonnet`으로 바꾸세요. 여러 단계를 거치는 흐름 추적이나 원인 분석에 더 강합니다. 내장 동작으로 돌아가려면 `~/.claude/agents/Explore.md`를 지우면 됩니다.
- **리뷰 기준 변경**: `agents/code-reviewer.md` 본문의 체크리스트를 팀 컨벤션에 맞게 수정하세요.
- 수정 후 `bash install.sh`를 다시 실행하면 반영됩니다.

## 참고

- 프로젝트의 `.claude/settings.json`에 `model`이 따로 지정돼 있으면 그 값이 우선합니다.
- `opusplan`에서 Opus는 **plan mode에서만** 사용됩니다. 일반 대화와 구현은 Sonnet입니다.
- Claude가 서브에이전트를 호출하면서 모델을 직접 지정하면 그 값이 파일 설정보다 우선합니다.
- `Explore`의 읽기 전용 동작은 지침으로 유지됩니다(`ls`, `git log` 등을 위해 Bash 허용).

## 지원 환경

- macOS (기본 bash 3.2 포함), Linux
- Windows: Git Bash 또는 WSL에서 실행하세요.
- `settings.json` 병합에 Node.js 또는 Python 3가 필요합니다(둘 중 하나). 파일이 없으면 둘 다 없어도 됩니다.

## 공식 문서

- [Model configuration](https://code.claude.com/docs/en/model-config)
- [Subagents](https://code.claude.com/docs/en/sub-agents)

## License

[MIT](./LICENSE)
