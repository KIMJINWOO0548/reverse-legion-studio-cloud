# 4단계 실행과 확인

저장소 루트에서 Godot 4.6.3으로 실행했다. 기본 프로젝트 진입점은 3단계이며, 다음 명령이 자동전투 장면을 직접 연다.

```sh
godot --path prototype res://phase4/battle.tscn
godot --headless --path prototype --script res://phase4/tests.gd
godot --headless --path prototype --script res://tests/run.gd
```

기본 사용자 데이터 경로가 읽기 전용인 환경이면 실행 전에 `XDG_DATA_HOME`, `XDG_CACHE_HOME`, `XDG_CONFIG_HOME`을 각각 쓰기 가능한 임시 디렉터리로 지정한다. UI는 한국어 시스템 글꼴을 사용한다.

| 재현 경로 | 입력 | 예상 |
| --- | --- | --- |
| 조기 역습 | 재시작 후 4틱 ‘강공격’ 예고에서 1칸 발동 클릭 | 강공격 취소, 7틱 승리, 아군 HP 20 |
| 만충 역습 | 재시작 후 6틱에 2칸 발동 클릭 | 피해 25, 6틱 승리, 아군 HP 8 |
| 무개입 | 재시작 후 조작 없이 대기 | 8틱 패배, 적 HP 10 |
| 재시작 | 결과 화면에서 재시작 클릭 | 1틱, HP 24/22, 빈 충전과 예약, 자동 진행 재개 |

## 작업 분담

기존 다섯 역할을 내장 위임으로 재개하여 역할 TOML 지침을 명시 전달했다. 연구는 한국어 명칭과 창작 표기, 설계는 자동 경로의 수치와 실패 경계, 아트는 도형 캐릭터와 움직임·효과, 개발은 모델·장면과 테스트, QA는 독립 체크리스트를 맡았다. 자동 TOML 역할 로딩은 미검증이다. 기존 QA의 작업 사본은 `0d7af69`로 오래되어 현재 작업물을 읽는 별도 QA가 독립 실행을 맡았다.

산문 방패병은 착호갑사에서, 돌망치 도깨비는 도깨비 전승에서 영감을 얻은 창작이다. 게임의 실루엣, 동작과 역습 효과는 임시 그래픽이다. [규칙과 입력 계약](PLAN.md) · [역사·설화 출처](../phase1/SOURCES.md)

## 테스트와 실제 화면

- TDD에서는 `res://phase4/tests.gd`가 스텁 단계에서 종료 코드 1과 `FAIL: 5 of 18 phase 4 checks passed`를 반환했다. 새 장면 연결 뒤 조건부 UI 검사도 실행됐고, 같은 명령이 종료 코드 0과 `PASS: 27 of 27 phase 4 checks passed`를 반환했다. 3단계 회귀 검사도 27개가 통과했다.
- 현재 작업물을 볼 수 있는 별도 내장 QA `/root/phase3_qa_runtime`이 두 저장소 검사와 임시 헤드리스 장면 검사 101개, 늦은 입력과 진행 중 재시작 검사 8개를 독립 실행했다. 모두 종료 코드 0이었다. 타이머 무가속 무입력 패배는 12.831초에 발생했다. 두 발동과 만충 시 1칸 선택, 마지막 틱 처치, 중복 입력 거부, 남은 시간 약 0.2초에서의 예약 및 이전 마감 취소를 확인했다. 임시 테스트 스크립트는 커밋하지 않았다.
- 총괄은 실제 Godot 창을 Xvfb/X11과 소프트웨어 OpenGL에서 열고 마우스로 재시작, 4틱 1칸 예약, 6틱 2칸 예약, 무개입 패배를 조작했다. 자동 진행과 예고, 방어·충전·강공격 취소, 타격·역습과 승패 표현을 확인했다. 실제 입력에 따른 6틱 만충 승리를 15초 H.264 MP4(900×700, 무음)로 녹화했다. 영상 전체를 디코딩하고 발동 전후 주요 프레임을 확인했다. 물리 GPU, 모바일에서의 직접 실행, 다른 해상도·OS, 재미와 밸런스는 미검증이다.

[15초 영상](../../evidence/phase4/auto-battle.mp4) · [예고](../../evidence/phase4/telegraph.png) · [방어와 충전](../../evidence/phase4/guard-charge.png) · [1칸 예약](../../evidence/phase4/early-reserved.png) · [강공격 취소](../../evidence/phase4/early-cancel.png) · [조기 승리](../../evidence/phase4/early-victory.png) · [만충 선택](../../evidence/phase4/full-ready.png) · [만충 승리](../../evidence/phase4/full-victory.png) · [패배와 재시작](../../evidence/phase4/defeat.png)
