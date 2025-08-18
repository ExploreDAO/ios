# ExploreDAO iOS Application

## Overview

The ExploreDAO iOS app is a cutting-edge mobile application that bridges the gap between physical exploration and digital asset creation. Users can discover real-world locations, generate unique NFTs, and participate in a decentralized community of explorers.

**Founded:** January 8th, 2022  
**Version:** 1.0.0  
**Platform:** iOS 17.0+  
**Language:** Swift 5.9+  
**Framework:** SwiftUI  

## Features

### 🌍 Location Discovery
- **GPS Integration**: Real-time location tracking with CoreLocation
- **Location Categories**: Landmarks, restaurants, parks, museums, historical sites, natural areas
- **Rarity System**: Common, Uncommon, Rare, Epic, and Legendary locations
- **Discovery Sessions**: Track exploration progress and statistics

### 🎨 NFT Generation
- **Automatic Generation**: Create unique NFTs from discovered locations
- **Dynamic Imagery**: AI-generated images based on location data
- **Metadata Creation**: IPFS-stored metadata following OpenSea standards
- **Blockchain Integration**: Ethereum smart contract minting

### 📱 Social Features
- **Bluetooth Communication**: Share discoveries with nearby users
- **Device Discovery**: Connect with other explorers
- **Community Building**: Build networks of location hunters

### 🔐 Authentication & Security
- **Firebase Integration**: Secure user authentication and data storage
- **Wallet Integration**: Blockchain wallet support
- **Data Privacy**: User-controlled data sharing

## Architecture

### Core Components

#### **Managers**
- `LocationManager`: GPS services and location discovery
- `BluetoothManager`: BLE communication and device management
- `NetworkManager`: API communication and offline support
- `FirebaseManager`: Backend services and authentication
- `NFTManager`: NFT generation and blockchain integration

#### **Models**
- `Location`: Physical location data and metadata
- `NFT`: Digital asset representation
- `User`: User profiles and preferences
- `Device`: Bluetooth device information
- `Transaction`: Blockchain transaction records

#### **Views**
- `ContentView`: Main tab-based navigation
- `ExploreView`: Location discovery interface
- `CollectionView`: NFT gallery and management
- `WalletView`: Blockchain wallet interface
- `DeviceView`: Bluetooth device management

### Technology Stack

- **UI Framework**: SwiftUI with modern declarative syntax
- **State Management**: Combine framework for reactive programming
- **Data Persistence**: Core Data and UserDefaults
- **Networking**: URLSession with offline support
- **Location Services**: CoreLocation framework
- **Bluetooth**: CoreBluetooth for BLE communication
- **Backend**: Firebase (Auth, Firestore, Storage)
- **Blockchain**: Web3 integration for Ethereum

## Project Structure

```
ExploreDAO/
├── ExploreDAOApp.swift          # Main app entry point
├── ContentView.swift            # Root navigation view
├── LogoView.swift               # Custom logo component
├── Models.swift                 # Data models and enums
├── LocationManager.swift        # GPS and location services
├── BluetoothManager.swift       # BLE communication
├── NetworkManager.swift         # API and network services
├── FirebaseManager.swift        # Firebase backend integration
├── NFTManager.swift             # NFT generation and minting
├── Item.swift                   # Generic item model
├── Views/                       # SwiftUI view files
│   ├── ExploreView.swift
│   ├── CollectionView.swift
│   ├── WalletView.swift
│   ├── DeviceView.swift
│   └── Detail Views/
├── Assets.xcassets/             # App icons and images
└── Supporting Files/
    ├── GoogleService-Info.plist.template
    └── Info.plist
```

## Setup & Installation

### Prerequisites

- Xcode 15.0+
- iOS 17.0+ deployment target
- Apple Developer Account
- Firebase project setup

### 1. Clone Repository

```bash
git clone https://github.com/exploredao/ios-app.git
cd ios-app
```

### 2. Install Dependencies

The project uses Swift Package Manager for dependencies:

- Firebase iOS SDK
- Core frameworks (CoreLocation, CoreBluetooth, etc.)

### 3. Firebase Configuration

1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add an iOS app to your project
3. Download `GoogleService-Info.plist`
4. Replace the template file with your configuration

### 4. Build & Run

1. Open `ExploreDAO.xcodeproj` in Xcode
2. Select your development team
3. Choose target device or simulator
4. Build and run the project

## Configuration

### Environment Variables

Create a `.env` file in the project root:

```env
# Firebase Configuration
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key

# API Configuration
API_BASE_URL=https://api.exploredao.xyz
API_VERSION=v1

# Blockchain Configuration
ETHEREUM_NETWORK=mainnet
NFT_CONTRACT_ADDRESS=0x1234...
```

### Build Settings

- **Bundle Identifier**: `com.exploredao.ios`
- **Deployment Target**: iOS 17.0
- **Swift Version**: 5.9
- **Architectures**: arm64, x86_64 (simulator)

## Development

### Code Style

- Follow Swift API Design Guidelines
- Use SwiftLint for code quality
- Document all public APIs with DocC comments
- Implement proper error handling

### Testing

```bash
# Run unit tests
xcodebuild test -scheme ExploreDAO -destination 'platform=iOS Simulator,name=iPhone 15'

# Run UI tests
xcodebuild test -scheme ExploreDAO -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:ExploreDAOUITests
```

### Debugging

- Use Xcode's built-in debugging tools
- Enable Firebase Analytics for production monitoring
- Implement proper logging with OSLog

## Deployment

### App Store Distribution

1. **Archive Build**: Product → Archive in Xcode
2. **Upload to App Store Connect**: Use Xcode Organizer
3. **TestFlight Testing**: Internal and external testing
4. **App Store Review**: Submit for review

### Enterprise Distribution

1. **Enterprise Certificate**: Configure enterprise provisioning
2. **Internal Distribution**: Use MDM or direct installation
3. **OTA Updates**: Implement over-the-air update system

## Security Considerations

### Data Protection

- **Encryption**: Use iOS Data Protection APIs
- **Keychain**: Secure storage of sensitive data
- **Network Security**: HTTPS and certificate pinning
- **Privacy**: Minimal data collection and user consent

### Authentication

- **Firebase Auth**: Secure user authentication
- **Biometric**: Face ID and Touch ID support
- **Session Management**: Secure token handling
- **Multi-factor**: Optional 2FA support

## Performance Optimization

### Memory Management

- **Image Caching**: Efficient image loading and caching
- **Background Processing**: Proper background task handling
- **Memory Warnings**: Respond to system memory pressure

### Battery Optimization

- **Location Services**: Efficient GPS usage
- **Bluetooth**: Smart BLE scanning
- **Network Requests**: Batch and cache API calls

## Troubleshooting

### Common Issues

#### Build Errors
- Clean build folder (Product → Clean Build Folder)
- Reset package caches (File → Packages → Reset Package Caches)
- Check deployment target compatibility

#### Runtime Errors
- Verify Firebase configuration
- Check location permissions
- Validate network connectivity

#### Performance Issues
- Profile with Instruments
- Check memory usage
- Monitor network requests

### Support

- **Documentation**: [docs.exploredao.xyz](https://docs.exploredao.xyz)
- **Issues**: [GitHub Issues](https://github.com/exploredao/ios-app/issues)
- **Discord**: [ExploreDAO Community](https://discord.gg/exploredao)

## Contributing

### Development Workflow

1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit a pull request
5. Code review and approval

### Code Standards

- Follow Swift style guidelines
- Write comprehensive tests
- Update documentation
- Ensure backward compatibility

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- **Core Team**: ExploreDAO development team
- **Contributors**: Open source contributors
- **Community**: ExploreDAO community members
- **Technologies**: Apple, Firebase, and open source projects

---

**ExploreDAO** - Discover the World, Collect NFTs  
*Bridging physical exploration and digital asset creation since January 2022*
