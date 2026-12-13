# 8단계 방패병과 돌망치 도깨비

저장소 루트에서 PowerShell로 실행한다. Windows에 설치한 Godot 4.6.3의 경로를 사용한다. 설치 위치가 다르면 `$godot`에 해당 실행 파일 경로를 지정한다.

```powershell
$godot = 'D:/DevTools/Godot/4.6.3/Godot_v4.6.3-stable_win64_console.exe'
& $godot --headless --path prototype --editor --import
& $godot --path prototype res://phase8/battle.tscn
```

8단계 장면은 7단계 산성 전장에 새 방패병과 돌망치 도깨비 스프라이트를 적용한다. 전투는 1.6초 간격으로 자동 진행한다. 4틱의 1칸 역습, 6틱의 2칸 역습, 무개입의 결과를 기존 장면과 비교할 수 있다.

## 회귀 검사

```powershell
& $godot --headless --path prototype --script res://tests/run.gd
& $godot --headless --path prototype --script res://phase4/tests.gd
& $godot --headless --path prototype --script res://phase5/tests.gd
& $godot --headless --path prototype --script res://phase6/tests.gd
& $godot --headless --path prototype --script res://phase7/tests.gd
& $godot --headless --path prototype --script res://phase8/tests.gd
```

## 스프라이트 원본과 내보내기

[로스터 원화](../../evidence/phase8/character-roster-troops.png)의 갑주·호랑이 방패·붉은 탈을 참고해 64×64 격자에 두 병종을 다시 그렸다. 병종별로 7셀, 발 기준선은 y=61이다. [방패병 원본](../../prototype/phase8/art/shield.ase) · [도깨비 원본](../../prototype/phase8/art/dokkaebi.ase)

LibreSprite 1.3에서 `.ase`를 수정한 뒤 PNG와 좌표 JSON을 다시 내보낼 수 있다. JSON에는 셀 좌표와 태그를 기록한다. Godot의 `SpriteFrames`는 PNG를 고정 격자로 나누고 전투 상태에 따라 프레임을 표시한다. [LibreSprite 릴리스](https://github.com/LibreSprite/LibreSprite/releases/tag/v1.3) · [Godot 스프라이트 문서](https://docs.godotengine.org/en/4.6/tutorials/2d/2d_sprite_animation.html)

```powershell
$libresprite = 'D:/DevTools/LibreSprite/1.3/libresprite.exe'
$art = (Resolve-Path -LiteralPath 'prototype/phase8/art').Path
foreach ($unit in 'shield', 'dokkaebi') {
    $options = @('-b', '--list-tags', '--format', 'json-array', '--sheet-type', 'horizontal',
        "$unit.ase", '--sheet', "$unit.png", '--data', "$unit.json")
    $export = Start-Process -FilePath $libresprite -ArgumentList $options -WorkingDirectory $art -WindowStyle Hidden -Wait -PassThru
    if ($export.ExitCode -ne 0) { throw "LibreSprite export failed for $unit" }
}
```

## 검증 결과

- Godot 4.6.3에서 3–8단계 검사 127개가 통과했다. 8단계는 1칸·2칸·무개입 경로를 효과 줄이기 켜짐과 꺼짐에서 각각 실행하고, 7단계와 틱별 체력·충전·예약·이벤트 순서 및 타이머를 비교했다.
- 별도 QA에서 같은 여섯 경로를 자동 타이머로 실행해 212개 검사를 통과했다. 이 실행에서 1.6초 간격의 최대 오차는 14ms였고, 동일 틱이 열린 시점의 7단계와 8단계 간 차이는 최대 4ms였다.
- 두 `.ase` 원본을 LibreSprite 1.3에서 다시 내보냈다. 두 PNG와 두 JSON의 SHA-256이 각각 저장소의 파일과 일치했다.
- Windows의 Godot OpenGL 창에서 두 병종, 강공격 예고, 역습 입력과 축소된 창을 확인했다. [4틱 강공격 예고 화면](../../evidence/phase8/battle-telegraph.png)
