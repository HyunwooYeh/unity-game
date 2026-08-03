# tools

## Unity 프로젝트 생성 (현우가 1회 실행)

봇이 대신 못 한다 — Unity 라이선스 활성화가 필요하다. **Unity Hub에서 생성하는 쪽을 권장**한다:

- Hub → New project → **6000.2.10f1** → 템플릿 **Universal 2D** → Location: `C:\Users\hyunw\Projects`, Name: `unity-game`
- Hub가 기존 폴더에 쓰기를 거부하면 다른 이름으로 만든 뒤 `Assets/`·`Packages/`·`ProjectSettings/`만 이 리포로 옮긴다.

CLI로 하려면:

```bash
"/c/Program Files/Unity/Hub/Editor/6000.2.10f1/Editor/Unity.exe" -batchmode -quit -createProject "C:/Users/hyunw/Projects/unity-game" -logFile -
```

생성 후 **Spine 런타임**(`spine-unity`)을 Package Manager에서 git URL로 추가한다.

## 게이트

```bash
powershell -ExecutionPolicy Bypass -File tools/gate.ps1
```

현재 상태: 게이트 1·2는 **미검증**(Unity 프로젝트 부재). 3(spine validate)만 즉시 동작 가능.
빌드 게이트는 `Assets/Editor/BuildScript.cs`에 `BuildScript.PerformBuild`가 있어야 켜진다.
