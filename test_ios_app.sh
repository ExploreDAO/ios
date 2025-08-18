#!/bin/bash

# ExploreDAO iOS App Test Script
# Founded January 8th, 2022

echo "🚀 Testing ExploreDAO iOS App..."
echo "=================================="

# Check if we're in the right directory
if [ ! -d "ExploreDAO" ]; then
    echo "❌ Error: Please run this script from the ios directory"
    echo "Current directory: $(pwd)"
    exit 1
fi

echo "✅ Found ExploreDAO directory"

# Check Swift files
echo ""
echo "📱 Checking Swift files..."
swift_files=$(find ExploreDAO -name "*.swift" | wc -l)
echo "Found $swift_files Swift files"

# Check for critical files (corrected paths)
critical_files=(
    "ExploreDAO/ExploreDAO/ExploreDAOApp.swift"
    "ExploreDAO/ExploreDAO/ContentView.swift"
    "ExploreDAO/ExploreDAO/Models.swift"
    "ExploreDAO/ExploreDAO/FirebaseManager.swift"
)

echo ""
echo "🔍 Checking critical files..."
for file in "${critical_files[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file"
    else
        echo "❌ Missing: $file"
    fi
done

# Check for Xcode project
echo ""
echo "🏗️ Checking Xcode project..."
if [ -d "ExploreDAO/ExploreDAO.xcodeproj" ]; then
    echo "✅ Xcode project found"
else
    echo "❌ Xcode project not found"
    echo "   You may need to create a new Xcode project"
fi

# Check for Firebase configuration
echo ""
echo "🔥 Checking Firebase configuration..."
if [ -f "ExploreDAO/ExploreDAO/GoogleService-Info.plist" ]; then
    echo "✅ Firebase config found"
elif [ -f "ExploreDAO/ExploreDAO/GoogleService-Info.plist.template" ]; then
    echo "⚠️ Firebase config template found"
    echo "   You need to download the real config from Firebase Console"
else
    echo "❌ No Firebase configuration found"
fi

echo ""
echo "🎯 Next Steps:"
echo "1. Open ExploreDAO.xcodeproj in Xcode (if it exists)"
echo "2. Add Firebase iOS SDK via Swift Package Manager"
echo "3. Download GoogleService-Info.plist from Firebase Console"
echo "4. Build and run the project"
echo ""
echo "📚 See IOS_FIREBASE_SETUP.md for detailed instructions"
echo ""
echo "🌐 Your website is live at: https://exploredao.web.app"
