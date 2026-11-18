# 6단계 산성 전투 실행

저장소 루트에서 Godot 4.6.3으로 실행한다. 기본 프로젝트 실행은 여전히 3단계이며, 6단계는 별도 장면이다.

```sh
godot --path prototype res://phase6/battle.tscn
godot --headless --path prototype --script res://phase6/tests.gd
godot --headless --path prototype --script res://phase5/tests.gd
godot --headless --path prototype --script res://phase4/tests.gd
godot --headless --path prototype --script res://tests/run.gd
```

홈이 읽기 전용이면 `XDG_DATA_HOME`, `XDG_CACHE_HOME`, `XDG_CONFIG_HOME`에 쓰기 가능한 임시 경로를 각각 지정한다. 실행은 한국어 시스템 글꼴을 사용한다.

## 구현과 출처

배경과 두 캐릭터는 이 작업에서 직접 만든 원본 픽셀 아트다. 외부 그래픽·폰트 파일·참고작 에셋을 포함하지 않았다. 산문 방패병과 돌망치 도깨비는 착호갑사와 도깨비 전승에서 영감을 얻은 창작이다. Slotbound 공식 화면의 접근 제한과 비교 축별 미확인 사항은 참고 기록에 남겼다. [참고 확인](REFERENCE.md) · [아트 재생성 소스](../../prototype/phase6/art/draw_assets.py)

배경 432×142, 각 캐릭터는 96×96 셀 8개로 이루어진 768×96 투명 PNG다. 공통 발 기준은 셀 y=93, 전장 접지는 y=123이다. 대기 A/B, 공격 준비·접촉·회수, 방어/예고, 피격, 쓰러짐 순이다. Python 3와 Pillow로 재생성할 수 있으며 게임 실행에는 필요하지 않다. 화면은 nearest와 정수 화면 배율로 픽셀 격자를 맞춘다. 작은 창에서는 가능한 배율로 줄이고 여백을 남긴다. 효과는 전장 안에 제한하며, UI는 별도 계층에서 예고·게이지·예약·버튼을 표시한다.

자동 진행과 전투 수치는 4단계를 재사용한다. 4틱 예고에서 1칸 클릭 시 7틱 승리·HP 20, 6틱 2칸 클릭 시 6틱 승리·HP 8, 무개입 시 8틱 패배다. 효과 줄이기는 이동·입자 효과를 줄이며 포즈·HUD·입력 계약을 보존한다. [전투 규칙](../phase4/PLAN.md)

## 역할과 검증

다섯 역할을 내장 위임으로 재개하고 TOML 지침을 명시 전달했다. 연구는 공식 경로 접근과 창작 표기, 설계는 시각 타이밍과 가독성, 아트는 자체 배경·프레임 시트와 재생성 소스, 개발은 새 장면·픽셀 변환·테스트, QA는 독립 검사 기준을 맡았다. 별도 런타임 QA가 구현팀과 분리해 최종 소스에서 실행했다. 자동 TOML 로딩은 미검증이다.

- TDD는 장면 스텁에서 종료 코드 1과 `FAIL: 0 of 1 phase 6 checks passed`를 기록했다. 같은 명령은 구현 후 종료 코드 0과 `PASS: 20 of 20 phase 6 checks passed`를 반환했다. 기존 3·4·5단계 검사 27·27·17개도 모두 통과했다.
- 독립 런타임 QA는 네 전투 경로 111개, 배율·프레임 19개, 4단계와의 상태·같은 순서의 이벤트 비교 9개를 통과했다. 배율은 다섯 창 크기에서 1×, 2×, 3×를 확인했다. 임시 독립 QA 스크립트는 커밋하지 않았다.
- 실제 Xvfb/X11 소프트웨어 OpenGL 창을 마우스로 조작해 예고·방어·충전, 1칸 강공격 취소와 7틱 승리, 2칸 6틱 승리, 재시작, 효과 줄이기와 무개입 패배를 확인했다. 900×700과 1200×940에서 원본 배경 상단 864×24 RGB 표본은 정확히 2×2, 760×590의 432×12 표본은 1×1과 일치했다. 캐릭터 프레임도 같은 정수 변환에서 nearest로 그렸다. 운영체제 배율과 GPU가 다른 기기에서의 출력 및 모바일 직접 실행은 미검증이다.
- 영상은 실제 창을 녹화한 18초 900×700 H.264 MP4이며 무음이다. 전체 디코딩 및 주요 프레임을 확인했다. 5단계와 6단계의 방어·충전 스크린샷은 같은 창 크기와 전투 상태다. 5단계 파일은 `ffc1ecb`에 기록된 원본과 바이트 단위로 동일하다.

[실제 실행 영상](../../evidence/phase6/refined-auto-battle.mp4) · [5단계 비교 화면](../../evidence/phase6/phase5-guard-charge.png) · [6단계 방어·충전](../../evidence/phase6/guard-charge.png) · [강공격 취소](../../evidence/phase6/early-cancel.png) · [2칸 승리](../../evidence/phase6/full-victory.png) · [760×590](../../evidence/phase6/resized-760x590.png) · [1200×940](../../evidence/phase6/resized-1200x940.png)

[효과 줄이기 화면](../../evidence/phase6/reduced-effects.png) · [무개입 패배](../../evidence/phase6/defeat.png)
