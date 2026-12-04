// swift-tools-version: 5.9
import PackageDescription
let package = Package(
    name: "IdentixiaFaceSdkCapacitor",
    platforms: [.iOS(.v15)],
    products: [.library(name: "IdentixiaFaceSdkCapacitor", targets: ["IdentixiaFaceSdkCapacitor"])],
    dependencies: [
        .package(url: "https://github.com/identixia-IDV/facesdk-ios.git", exact: "1.3.0"),
    ],
    targets: [
        .target(
            name: "IdentixiaFaceSdkCapacitor",
            dependencies: [
                .product(name: "IdentixiaFaceEngine", package: "facesdk-ios"),
                // Ready-made SwiftUI flows, presented by FaceFlowPresenter.
                .product(name: "IdentixiaFaceUI", package: "facesdk-ios"),
            ],
            path: "ios/Sources"
        ),
    ]
)
