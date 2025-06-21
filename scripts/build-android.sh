#!/bin/bash

# Android 전용 빌드 스크립트

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

show_help() {
    echo "Android 빌드 스크립트"
    echo ""
    echo "사용법:"
    echo "  $0 [옵션]"
    echo ""
    echo "옵션:"
    echo "  -h, --help          도움말 표시"
    echo "  -d, --debug         디버그 빌드 (기본값)"
    echo "  -r, --release       릴리스 빌드"
    echo "  -c, --clean         빌드 전 정리"
    echo "  -i, --install       빌드 후 설치"
    echo "  -t, --test          테스트 실행"
    echo ""
    echo "예시:"
    echo "  $0                 # 디버그 빌드"
    echo "  $0 -r              # 릴리스 빌드"
    echo "  $0 -c -i           # 정리 후 빌드 및 설치"
}

main() {
    BUILD_TYPE="debug"
    CLEAN=false
    INSTALL=false
    TEST=false
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -d|--debug)
                BUILD_TYPE="debug"
                shift
                ;;
            -r|--release)
                BUILD_TYPE="release"
                shift
                ;;
            -c|--clean)
                CLEAN=true
                shift
                ;;
            -i|--install)
                INSTALL=true
                shift
                ;;
            -t|--test)
                TEST=true
                shift
                ;;
            *)
                log_error "알 수 없는 옵션: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    log_info "Android 빌드 시작 (타입: $BUILD_TYPE)"
    
    # 정리 작업
    if [ "$CLEAN" = true ]; then
        log_info "Android 빌드 정리 중..."
        cd android
        ./gradlew clean
        cd ..
    fi
    
    # 의존성 설치
    log_info "의존성 설치 중..."
    yarn install
    
    # Android 빌드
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
    
    # 테스트 실행
    if [ "$TEST" = true ]; then
        log_info "테스트 실행 중..."
        yarn test
        if [ "$BUILD_TYPE" = "debug" ]; then
            yarn e2e:android-test-debug
        fi
        log_success "테스트 완료"
    fi
    
    log_success "Android 빌드 완료!"
    
    if [ "$BUILD_TYPE" = "release" ]; then
        echo "APK 위치: android/app/build/outputs/apk/release/app-release.apk"
    else
        echo "APK 위치: android/app/build/outputs/apk/debug/app-debug.apk"
    fi
}

main "$@" 