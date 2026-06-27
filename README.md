# ⚙ ModMenu

iOS 스타일 모드 메뉴 — `.deb` 트윅 & `.framework` 유니티 연동 버전

---

## 📁 폴더 구조

```
ModMenu/
├── .github/workflows/build.yml   ← GitHub Actions 자동 빌드
├── ModMenuTweak/                 ← .deb 트윅 소스 (Theos)
│   ├── control
│   ├── Makefile
│   ├── Tweak.x
│   └── ModMenuUI.mm
└── ModMenuFramework/             ← .framework 유니티 연동
    ├── ModMenuFramework.h
    ├── ModMenuFramework.m
    └── ModMenuBridge.cs          ← 유니티에 넣는 C# 스크립트
```

---

## 🚀 빌드 방법 (GitHub Actions — 모바일 가능)

### 1단계 — 이 저장소를 GitHub에 올리기

모바일 브라우저에서:
1. [github.com/new](https://github.com/new) 접속
2. 저장소 이름: `ModMenu`
3. **Private** 선택 → `Create repository`
4. `uploading an existing file` 클릭
5. 이 폴더 안의 파일들을 **전부** 업로드
6. `Commit changes` 클릭

### 2단계 — 자동 빌드 실행

1. GitHub 저장소 → `Actions` 탭
2. `Build ModMenu` 워크플로우 클릭
3. `Run workflow` → `Run workflow` 클릭
4. 약 **3~5분** 기다리기

### 3단계 — 결과물 다운로드

빌드 완료 후 `Actions` → 해당 빌드 클릭 → 하단 **Artifacts** 에서:
- `ModMenu-deb` → `.deb` 파일 (탈옥폰용)
- `ModMenuFramework` → `.framework` 폴더 (유니티용)

---

## 📱 .deb 설치 방법 (탈옥폰)

1. `.deb` 파일을 탈옥폰으로 전송 (AirDrop / Files 앱)
2. Filza에서 파일 탭 → 설치
   또는 Sileo/Cydia → 로컬 deb 설치
3. 재스프링 후 **3손가락 탭** 으로 메뉴 열기

---

## 🎮 .framework 유니티 연동 방법

1. `ModMenuFramework.framework` 를 유니티 프로젝트의
   `Assets/Plugins/iOS/` 폴더에 복사
2. `ModMenuBridge.cs` 를 `Assets/Scripts/` 에 복사
3. 씬의 빈 오브젝트에 `ModMenuBridge` 스크립트 추가
4. iOS 빌드 후 **3손가락 탭** 으로 메뉴 열기

---

## ✏️ 기능 커스터마이징

`ModMenuUI.mm` 의 `setupUI` 메서드에서 항목 추가:

```objc
// 토글 추가
[self.stackView addArrangedSubview:[self makeToggle:@"원하는 기능"]];

// 슬라이더 추가 (최소값, 최대값)
[self.stackView addArrangedSubview:[self makeSlider:@"슬라이더명" min:1 max:100]];
```

---

## 📋 현재 메뉴 항목

| 항목 | 종류 |
|------|------|
| 스피드 핵 | 토글 |
| 무적 모드 | 토글 |
| 투명 모드 | 토글 |
| 원샷 모드 | 토글 |
| 이동속도 | 슬라이더 (1~10) |
| 점프력 | 슬라이더 (1~5) |
