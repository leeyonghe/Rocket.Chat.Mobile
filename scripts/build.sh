#!/bin/bash

# Rocket.Chat React Native 빌드 스크립트
# Android와 iOS 모두를 지원하는 종합적인 빌드 스크립트

set -e  # 에러 발생 시 스크립트 중단

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 로그 함수들
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 도움말 함수
show_help() {
    echo "Rocket.Chat React Native 빌드 스크립트"
    echo ""
    echo "사용법:"
    echo "  $0 [옵션] [플랫폼]"
    echo ""
    echo "옵션:"
    echo "  -h, --help          이 도움말을 표시합니다"
    echo "  -c, --clean         빌드 전 정리 작업을 수행합니다"
    echo "  -d, --debug         디버그 빌드를 생성합니다"
    echo "  -r, --release       릴리스 빌드를 생성합니다"
    echo "  -t, --test          빌드 후 테스트를 실행합니다"
    echo "  -i, --install       빌드 후 설치를 수행합니다"
    echo "  --no-cache          캐시를 사용하지 않습니다"
    echo ""
    echo "플랫폼:"
    echo "  android             Android 빌드"
    echo "  ios                 iOS 빌드"
    echo "  both                Android와 iOS 모두 빌드"
    echo ""
    echo "예시:"
    echo "  $0 android          # Android 디버그 빌드"
    echo "  $0 -r ios           # iOS 릴리스 빌드"
    echo "  $0 -c -t both       # 정리 후 테스트와 함께 양쪽 플랫폼 빌드"
    echo "  $0 -d -i android    # Android 디버그 빌드 후 설치"
}

# 환경 체크 함수
check_environment() {
    log_info "환경 체크 중..."
    
    # Node.js 체크
    if ! command -v node &> /dev/null; then
        log_error "Node.js가 설치되어 있지 않습니다."
        exit 1
    fi
    
    # Yarn 체크
    if ! command -v yarn &> /dev/null; then
        log_error "Yarn이 설치되어 있지 않습니다."
        exit 1
    fi
    
    # React Native CLI 체크
    if ! command -v npx &> /dev/null; then
        log_error "npx가 설치되어 있지 않습니다."
        exit 1
    fi
    
    log_success "기본 환경 체크 완료"
}

# 의존성 설치 함수
install_dependencies() {
    log_info "의존성 설치 중..."
    
    if [ "$NO_CACHE" = true ]; then
        log_info "캐시 없이 의존성 설치..."
        yarn install --force
    else
        yarn install
    fi
    
    log_success "의존성 설치 완료"
}

# 정리 작업 함수
clean_build() {
    log_info "빌드 정리 중..."
    
    # Node modules 캐시 정리
    if [ -d "node_modules" ]; then
        log_info "node_modules 정리 중..."
        rm -rf node_modules
    fi
    
    # Yarn 캐시 정리
    if [ "$NO_CACHE" = true ]; then
        log_info "Yarn 캐시 정리 중..."
        yarn cache clean
    fi
    
    # Android 빌드 정리
    if [ -d "android/app/build" ]; then
        log_info "Android 빌드 정리 중..."
        cd android
        ./gradlew clean
        cd ..
    fi
    
    # iOS 빌드 정리
    if [ -d "ios/build" ]; then
        log_info "iOS 빌드 정리 중..."
        cd ios
        xcodebuild clean -workspace RocketChatRN.xcworkspace -scheme RocketChatRN
        cd ..
    fi
    
    # Metro 캐시 정리
    if [ -d "$TMPDIR/metro-*" ]; then
        log_info "Metro 캐시 정리 중..."
        rm -rf $TMPDIR/metro-*
    fi
    
    log_success "빌드 정리 완료"
}

# Android 빌드 함수
build_android() {
    log_info "Android 빌드 시작..."
    
    cd android
    
    if [ "$BUILD_TYPE" = "release" ]; then
        log_info "Android 릴리스 빌드 생성 중..."
        ./gradlew assembleRelease
        log_success "Android 릴리스 빌드 완료"
        
        if [ "$INSTALL" = true ]; then
            log_info "Android 릴리스 APK 설치 중..."
            ./gradlew installRelease
            log_success "Android 릴리스 APK 설치 완료"
        fi
    else
        log_info "Android 디버그 빌드 생성 중..."
        ./gradlew assembleDebug
        log_success "Android 디버그 빌드 완료"
        
        if [ "$INSTALL" = true ]; then
            log_info "Android 디버그 APK 설치 중..."
            ./gradlew installDebug
            log_success "Android 디버그 APK 설치 완료"
        fi
    fi
    
    cd ..
}

# iOS 빌드 함수
build_ios() {
    log_info "iOS 빌드 시작..."
    
    cd ios
    
    # Pod 설치
    log_info "CocoaPods 의존성 설치 중..."
    RCT_NEW_ARCH_ENABLED=0 bundle exec pod install --project-directory=ios
    
    if [ "$BUILD_TYPE" = "release" ]; then
        log_info "iOS 릴리스 빌드 생성 중..."
        xcodebuild -workspace RocketChatRN.xcworkspace \
                   -scheme RocketChatRN \
                   -configuration Release \
                   -destination generic/platform=iOS \
                   -archivePath build/RocketChatRN.xcarchive \
                   archive
        
        log_info "iOS 릴리스 IPA 생성 중..."
        xcodebuild -exportArchive \
                   -archivePath build/RocketChatRN.xcarchive \
                   -exportPath build/ \
                   -exportOptionsPlist exportOptions.plist
        log_success "iOS 릴리스 빌드 완료"
    else
        log_info "iOS 디버그 빌드 생성 중..."
        xcodebuild -workspace RocketChatRN.xcworkspace \
                   -scheme RocketChatRN \
                   -configuration Debug \
                   -destination generic/platform=iOS \
                   build
        log_success "iOS 디버그 빌드 완료"
        
        if [ "$INSTALL" = true ]; then
            log_info "iOS 시뮬레이터에 설치 중..."
            xcodebuild -workspace RocketChatRN.xcworkspace \
                       -scheme RocketChatRN \
                       -configuration Debug \
                       -destination 'platform=iOS Simulator,name=iPhone 15' \
                       install
            log_success "iOS 시뮬레이터 설치 완료"
        fi
    fi
    
    cd ..
}

# 테스트 실행 함수
run_tests() {
    log_info "테스트 실행 중..."
    
    # JavaScript 테스트
    log_info "JavaScript 테스트 실행 중..."
    yarn test
    
    # E2E 테스트 (선택적)
    if [ "$BUILD_TYPE" = "debug" ]; then
        log_info "E2E 테스트 실행 중..."
        if [ "$PLATFORM" = "android" ] || [ "$PLATFORM" = "both" ]; then
            yarn e2e:android-test-debug
        fi
        if [ "$PLATFORM" = "ios" ] || [ "$PLATFORM" = "both" ]; then
            yarn e2e:ios-test-debug
        fi
    fi
    
    log_success "테스트 완료"
}

# 린트 검사 함수
run_lint() {
    log_info "코드 품질 검사 중..."
    
    # ESLint 검사
    log_info "ESLint 검사 중..."
    yarn lint
    
    # TypeScript 검사
    log_info "TypeScript 타입 검사 중..."
    npx tsc --noEmit
    
    log_success "코드 품질 검사 완료"
}

# 메인 함수
main() {
    # 기본값 설정
    BUILD_TYPE="debug"
    CLEAN=false
    TEST=false
    INSTALL=false
    NO_CACHE=false
    PLATFORM="both"
    
    # 인자 파싱
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -c|--clean)
                CLEAN=true
                shift
                ;;
            -d|--debug)
                BUILD_TYPE="debug"
                shift
                ;;
            -r|--release)
                BUILD_TYPE="release"
                shift
                ;;
            -t|--test)
                TEST=true
                shift
                ;;
            -i|--install)
                INSTALL=true
                shift
                ;;
            --no-cache)
                NO_CACHE=true
                shift
                ;;
            android|ios|both)
                PLATFORM="$1"
                shift
                ;;
            *)
                log_error "알 수 없는 옵션: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # 시작 메시지
    log_info "Rocket.Chat React Native 빌드 시작"
    log_info "플랫폼: $PLATFORM"
    log_info "빌드 타입: $BUILD_TYPE"
    
    # 환경 체크
    check_environment
    
    # 정리 작업
    if [ "$CLEAN" = true ]; then
        clean_build
    fi
    
    # 의존성 설치
    install_dependencies
    
    # 린트 검사
    run_lint
    
    # 플랫폼별 빌드
    case $PLATFORM in
        android)
            build_android
            ;;
        ios)
            build_ios
            ;;
        both)
            build_android
            build_ios
            ;;
    esac
    
    # 테스트 실행
    if [ "$TEST" = true ]; then
        run_tests
    fi
    
    # 완료 메시지
    log_success "빌드 완료!"
    log_info "빌드 결과:"
    
    if [ "$PLATFORM" = "android" ] || [ "$PLATFORM" = "both" ]; then
        if [ "$BUILD_TYPE" = "release" ]; then
            echo "  Android APK: android/app/build/outputs/apk/release/app-release.apk"
        else
            echo "  Android APK: android/app/build/outputs/apk/debug/app-debug.apk"
        fi
    fi
    
    if [ "$PLATFORM" = "ios" ] || [ "$PLATFORM" = "both" ]; then
        if [ "$BUILD_TYPE" = "release" ]; then
            echo "  iOS IPA: ios/build/RocketChatRN.ipa"
        else
            echo "  iOS App: ios/build/Build/Products/Debug-iphonesimulator/RocketChatRN.app"
        fi
    fi
}

# 스크립트 실행
main "$@" 