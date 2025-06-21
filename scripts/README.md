# Rocket.Chat React Native 빌드 스크립트

이 디렉토리에는 Rocket.Chat React Native 앱을 빌드하기 위한 다양한 스크립트들이 포함되어 있습니다.

## 스크립트 목록

### 1. `build.sh` - 종합 빌드 스크립트
Android와 iOS 모두를 지원하는 종합적인 빌드 스크립트입니다.

**사용법:**
```bash
# 기본 사용법
./scripts/build.sh [옵션] [플랫폼]

# 예시
./scripts/build.sh android          # Android 디버그 빌드
./scripts/build.sh -r ios           # iOS 릴리스 빌드
./scripts/build.sh -c -t both       # 정리 후 테스트와 함께 양쪽 플랫폼 빌드
./scripts/build.sh -d -i android    # Android 디버그 빌드 후 설치
```

**옵션:**
- `-h, --help`: 도움말 표시
- `-c, --clean`: 빌드 전 정리 작업 수행
- `-d, --debug`: 디버그 빌드 (기본값)
- `-r, --release`: 릴리스 빌드
- `-t, --test`: 빌드 후 테스트 실행
- `-i, --install`: 빌드 후 설치 수행
- `--no-cache`: 캐시를 사용하지 않음

**플랫폼:**
- `android`: Android 빌드
- `ios`: iOS 빌드
- `both`: Android와 iOS 모두 빌드 (기본값)

### 2. `build-android.sh` - Android 전용 빌드 스크립트
Android 앱만을 위한 전용 빌드 스크립트입니다.

**사용법:**
```bash
# 기본 사용법
./scripts/build-android.sh [옵션]

# 예시
./scripts/build-android.sh          # 디버그 빌드
./scripts/build-android.sh -r       # 릴리스 빌드
./scripts/build-android.sh -c -i    # 정리 후 빌드 및 설치
```

**옵션:**
- `-h, --help`: 도움말 표시
- `-d, --debug`: 디버그 빌드 (기본값)
- `-r, --release`: 릴리스 빌드
- `-c, --clean`: 빌드 전 정리
- `-i, --install`: 빌드 후 설치
- `-t, --test`: 테스트 실행

### 3. `build-ios.sh` - iOS 전용 빌드 스크립트
iOS 앱만을 위한 전용 빌드 스크립트입니다.

**사용법:**
```bash
# 기본 사용법
./scripts/build-ios.sh [옵션]

# 예시
./scripts/build-ios.sh              # 디버그 빌드
./scripts/build-ios.sh -r           # 릴리스 빌드
./scripts/build-ios.sh -c -i        # 정리 후 빌드 및 시뮬레이터 설치
./scripts/build-ios.sh -s 'iPhone 14' # iPhone 14 시뮬레이터에 설치
```

**옵션:**
- `-h, --help`: 도움말 표시
- `-d, --debug`: 디버그 빌드 (기본값)
- `-r, --release`: 릴리스 빌드
- `-c, --clean`: 빌드 전 정리
- `-i, --install`: 빌드 후 시뮬레이터에 설치
- `-t, --test`: 테스트 실행
- `-s, --simulator`: 시뮬레이터 이름 지정 (기본값: iPhone 15)

## Yarn 스크립트 사용법

package.json에 추가된 스크립트들을 통해 더 간편하게 사용할 수 있습니다:

```bash
# 종합 빌드
yarn build                    # 기본 빌드 (양쪽 플랫폼, 디버그)
yarn build:android           # Android만 빌드
yarn build:ios               # iOS만 빌드
yarn build:debug             # 디버그 빌드
yarn build:release           # 릴리스 빌드
yarn build:clean             # 정리 후 빌드
yarn build:test              # 테스트 포함 빌드
yarn build:install           # 설치 포함 빌드

# 옵션 조합 예시
yarn build:clean both        # 정리 후 양쪽 플랫폼 빌드
yarn build:release android   # Android 릴리스 빌드
yarn build:test ios          # iOS 테스트 포함 빌드
```

## 빌드 결과물 위치

### Android
- **디버그 APK**: `android/app/build/outputs/apk/debug/app-debug.apk`
- **릴리스 APK**: `android/app/build/outputs/apk/release/app-release.apk`

### iOS
- **디버그 앱**: `ios/build/Build/Products/Debug-iphonesimulator/RocketChatRN.app`
- **릴리스 IPA**: `ios/build/RocketChatRN.ipa`

## 사전 요구사항

### 공통 요구사항
- Node.js (>= 18)
- Yarn
- React Native CLI

### Android 요구사항
- Android Studio
- Android SDK
- Java Development Kit (JDK)
- Gradle

### iOS 요구사항
- Xcode
- CocoaPods
- iOS Simulator (설치 시)

## 문제 해결

### 일반적인 문제들

1. **권한 오류**
   ```bash
   chmod +x scripts/*.sh
   ```

2. **의존성 문제**
   ```bash
   yarn install --force
   ```

3. **캐시 문제**
   ```bash
   yarn cache clean
   rm -rf node_modules
   yarn install
   ```

4. **iOS 빌드 실패**
   ```bash
   cd ios
   bundle exec pod install
   cd ..
   ```

5. **Android 빌드 실패**
   ```bash
   cd android
   ./gradlew clean
   cd ..
   ```

### 로그 확인

빌드 과정에서 문제가 발생하면 다음 명령어로 로그를 확인할 수 있습니다:

```bash
# Android 로그
yarn log-android

# Metro 로그
yarn start --reset-cache
```

## 추가 정보

- 모든 스크립트는 에러 발생 시 자동으로 중단됩니다 (`set -e`)
- 색상이 있는 로그 출력으로 진행 상황을 쉽게 파악할 수 있습니다
- 릴리스 빌드 시 서명 설정이 필요할 수 있습니다
- iOS 릴리스 빌드 시 `exportOptions.plist` 파일이 필요합니다 