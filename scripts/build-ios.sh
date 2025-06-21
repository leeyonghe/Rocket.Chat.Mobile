#!/bin/bash

# iOS 전용 빌드 스크립트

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
    echo "iOS 빌드 스크립트"
    echo ""
    echo "사용법:"
    echo "  $0 [옵션]"
    echo ""
    echo "옵션:"
    echo "  -h, --help          도움말 표시"
    echo "  -d, --debug         디버그 빌드 (기본값)"
    echo "  -r, --release       릴리스 빌드"
    echo "  -c, --clean         빌드 전 정리"
    echo "  -i, --install       빌드 후 시뮬레이터에 설치"
    echo "  -t, --test          테스트 실행"
    echo "  -s, --simulator     시뮬레이터 이름 지정 (기본값: iPhone 15)"
    echo ""
    echo "예시:"
    echo "  $0                 # 디버그 빌드"
    echo "  $0 -r              # 릴리스 빌드"
    echo "  $0 -c -i           # 정리 후 빌드 및 시뮬레이터 설치"
    echo "  $0 -s 'iPhone 14'  # iPhone 14 시뮬레이터에 설치"
}

main() {
    BUILD_TYPE="debug"
    CLEAN=false
    INSTALL=false
    TEST=false
    SIMULATOR="iPhone 15"
    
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
            -s|--simulator)
                SIMULATOR="$2"
                shift 2
                ;;
            *)
                log_error "알 수 없는 옵션: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    log_info "iOS 빌드 시작 (타입: $BUILD_TYPE)"
    
    # 정리 작업
    if [ "$CLEAN" = true ]; then
        log_info "iOS 빌드 정리 중..."
        cd ios
        xcodebuild clean -workspace RocketChatRN.xcworkspace -scheme RocketChatRN
        cd ..
    fi
    
    # 의존성 설치
    log_info "의존성 설치 중..."
    yarn install
    
    # iOS 빌드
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
        # exportOptions.plist가 있는지 확인
        if [ ! -f "exportOptions.plist" ]; then
            log_warning "exportOptions.plist 파일이 없습니다. 기본 설정으로 IPA를 생성합니다."
            cat > exportOptions.plist << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>development</string>
    <key>teamID</key>
    <string>YOUR_TEAM_ID</string>
</dict>
</plist>
EOF
        fi
        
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
            log_info "iOS 시뮬레이터($SIMULATOR)에 설치 중..."
            xcodebuild -workspace RocketChatRN.xcworkspace \
                       -scheme RocketChatRN \
                       -configuration Debug \
                       -destination "platform=iOS Simulator,name=$SIMULATOR" \
                       install
            log_success "iOS 시뮬레이터 설치 완료"
        fi
    fi
    
    cd ..
    
    # 테스트 실행
    if [ "$TEST" = true ]; then
        log_info "테스트 실행 중..."
        yarn test
        if [ "$BUILD_TYPE" = "debug" ]; then
            yarn e2e:ios-test-debug
        fi
        log_success "테스트 완료"
    fi
    
    log_success "iOS 빌드 완료!"
    
    if [ "$BUILD_TYPE" = "release" ]; then
        echo "IPA 위치: ios/build/RocketChatRN.ipa"
    else
        echo "App 위치: ios/build/Build/Products/Debug-iphonesimulator/RocketChatRN.app"
    fi
}

main "$@" 