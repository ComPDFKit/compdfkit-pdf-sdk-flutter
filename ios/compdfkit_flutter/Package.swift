// swift-tools-version: 5.9
// Copyright © 2014-2026 PDF Technologies, Inc. All Rights Reserved.
//
// THIS SOURCE CODE AND ANY ACCOMPANYING DOCUMENTATION ARE PROTECTED BY INTERNATIONAL COPYRIGHT LAW
// AND MAY NOT BE RESOLD OR REDISTRIBUTED. USAGE IS BOUND TO THE ComPDFKit LICENSE AGREEMENT.
// UNAUTHORIZED REPRODUCTION OR DISTRIBUTION IS SUBJECT TO CIVIL AND CRIMINAL PENALTIES.
// This notice may not be removed from this file.

import PackageDescription

let package = Package(
    name: "compdfkit_flutter",
    platforms: [
        .iOS("15.0"),
    ],
    products: [
        // Flutter requires hyphenated SwiftPM library product names when the plugin name contains underscores.
        .library(
            name: "compdfkit-flutter",
            targets: ["compdfkit_flutter"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/ComPDFKit/compdfkit-pdf-sdk-apple-package.git",
            exact: "3.3.0"
        ),
    ],
    targets: [
        .target(
            name: "compdfkit_flutter",
            dependencies: [
                // The single ComPDFKit product bundles both ComPDFKit (Core) and ComPDFKit_Tools (Tools) binary frameworks.
                .product(name: "ComPDFKit", package: "compdfkit-pdf-sdk-apple-package"),
            ]
        ),
    ]
)
