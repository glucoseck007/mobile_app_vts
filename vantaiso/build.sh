#!/bin/bash

# Build script for VanTaiSo app
# Usage: 
#   ./build.sh dev    - Build development APK
#   ./build.sh prod   - Build production APK (release)

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if config file exists
check_config() {
    local config_file=$1
    if [ ! -f "$config_file" ]; then
        print_error "Config file not found: $config_file"
        
        if [[ "$config_file" == *"prod.json" ]]; then
            print_info "Creating prod.json from template..."
            if [ -f "config/prod.json.example" ]; then
                cp config/prod.json.example config/prod.json
                print_warning "Please edit config/prod.json with your actual API URL before building!"
                exit 1
            else
                print_error "Template file config/prod.json.example not found!"
                exit 1
            fi
        fi
        exit 1
    fi
}

# Main build logic
case "$1" in
    dev)
        print_info "Building DEVELOPMENT APK..."
        check_config "config/dev.json"
        flutter build apk --dart-define-from-file=config/dev.json
        print_info "✅ Development APK built successfully!"
        print_info "Location: build/app/outputs/flutter-apk/app-release.apk"
        ;;
    
    prod)
        print_info "Building PRODUCTION APK (Release)..."
        check_config "config/prod.json"
        
        # Verify prod.json doesn't contain example/placeholder URLs
        if grep -q "your-production-api" config/prod.json; then
            print_error "prod.json still contains placeholder URL!"
            print_warning "Please edit config/prod.json with your actual production API URL"
            exit 1
        fi
        
        flutter build apk --release --dart-define-from-file=config/prod.json
        print_info "✅ Production APK built successfully!"
        print_info "Location: build/app/outputs/flutter-apk/app-release.apk"
        
        # Show file size
        APK_SIZE=$(du -h build/app/outputs/flutter-apk/app-release.apk | cut -f1)
        print_info "APK Size: $APK_SIZE"
        ;;
    
    *)
        print_error "Usage: $0 {dev|prod}"
        echo ""
        echo "Examples:"
        echo "  $0 dev     - Build development APK with local API"
        echo "  $0 prod    - Build production APK with production API"
        exit 1
        ;;
esac
