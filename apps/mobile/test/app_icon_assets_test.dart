import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thuc_tinh/ui/core/widgets/app_brand_mark.dart';

void main() {
  const assets = [
    _AppIconAsset(
      '../android/app/src/main/res/mipmap-mdpi/ic_launcher.png',
      48,
    ),
    _AppIconAsset(
      '../android/app/src/main/res/mipmap-hdpi/ic_launcher.png',
      72,
    ),
    _AppIconAsset(
      '../android/app/src/main/res/mipmap-xhdpi/ic_launcher.png',
      96,
    ),
    _AppIconAsset(
      '../android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png',
      144,
    ),
    _AppIconAsset(
      '../android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
      192,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@1x.png',
      20,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@2x.png',
      40,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@3x.png',
      60,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@1x.png',
      29,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@2x.png',
      58,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@3x.png',
      87,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@1x.png',
      40,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@2x.png',
      80,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@3x.png',
      120,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@2x.png',
      120,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@3x.png',
      180,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@1x.png',
      76,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@2x.png',
      152,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-83.5x83.5@2x.png',
      167,
    ),
    _AppIconAsset(
      '../ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png',
      1024,
    ),
  ];

  for (final asset in assets) {
    testWidgets('launcher asset matches the Thức Tỉnh mark: ${asset.path}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size.square(asset.pixelSize.toDouble());
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: AppBrandMark(
            size: asset.pixelSize.toDouble(),
            backgroundColor: const Color(0xFF071421),
            markColor: const Color(0xFF8FC7FF),
            cornerRadiusFactor: 0,
          ),
        ),
      );

      await expectLater(
        find.byType(AppBrandMark),
        matchesGoldenFile(asset.path),
      );
    });
  }
}

class _AppIconAsset {
  const _AppIconAsset(this.path, this.pixelSize);

  final String path;
  final int pixelSize;
}
