# 세팅 검증 · 2026-11-18 UTC

## 준비 및 환경
- zoo-studio-cloud 저장소/규칙/역할 형식 읽기 전용 확인. 기존 저장소 변경 없음.
- 새 reverse-legion-studio-cloud 비공개 생성, GitHub 메타데이터 private/admin/push 확인.
- 문서 4개 및 역할 TOML 5개 정적 검증 통과. 준비 커밋: 0d7af694814d2d5a69cbc85ec337de87d57e49e6.
- Codex 클라우드 저장 환경 reverse-legion-studio-cloud와 새 저장소 main 연결을 커넥터에서 확인. 최초 설정 저장·게시 성공을 화면에서 확인. 비공개 유지.
- 이번 진단 후 수정된 시작 지침의 재게시 상태는 별도 완료 확인 전까지 확정하지 않는다.

## 실패 재현: 중첩 CLI
- 설치 버전: Codex CLI 0.167.0-alpha.4.
- 최소 호출: codex exec --ephemeral --skip-git-repo-check --sandbox read-only --json 'Do not use tools. Reply only STUDIO_DISPATCH_OK.'
- 결과: exit 1, failed to initialize in-process app-server client: Read-only file system (os error 30).
- 역할 없는 최소 요청도 동일 초기화 오류. 이 경로에서는 모델 추론과 역할 호출이 시작되지 않았다.
- 독립 진단에서 Codex 런타임 상태 디렉터리가 읽기 전용 마운트임을 확인했다. 모델 셸의 read-only sandbox 옵션과 런타임 초기화 쓰기는 별개다.
- 시스템 권한 변경, 인증정보 복사, 마운트 변경, 보안 우회는 수행하지 않았다.

## 성공 확인: 내장 하위 에이전트
- 검증 장소: 이미 연결된 Codex 클라우드 설정 작업 세션.
- 호출 방법: 내장 collaboration.spawn_agent에 legion_qa TOML의 역할 지침을 명시적으로 전달.
- 클라우드 화면에서 별도 Legion qa 작업 시작 및 완료를 확인하고, 하위 에이전트 결과를 직접 열어 확인했다.
- 반환 결과는 BOARD의 이전 S04 차단 표기와 DESIGN_BASELINE의 역전로 최적 발동 시점 반복 위험을 문서 근거로 독립 검토했다.
- 증거 출처: 실행 담당의 클라우드 UI 직접 관찰 보고를 총괄이 수신·확인하여 본 문서 갱신을 요청했다. 본 문서 작성자가 별도 실행을 재현한 것은 아니다.
- 성공 범위는 '내장 도구 + 명시적으로 전달한 QA 지침 + 별도 결과 수신'이다. TOML 자동 발견 또는 자동 역할 선택 성공을 의미하지 않는다.

## 남은 한계
- 자동 TOML 역할 선택 미검증.
- 나머지 연구·설계·아트·개발 4역할의 클라우드 호출은 이 검증에서 시험하지 않았다.
- QA 결과는 초기 문서 검토이며 게임 재미·밸런스·기능 테스트 통과가 아니다.
- 게임 구현/빌드/실행/플레이 테스트 없음. 24시간 상주 자동 운영 아님.
