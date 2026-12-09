# Mizze Menu UI — bản remake

Giao diện menu HUD viết lại bằng UIKit thuần (Objective-C), tách khỏi phần logic.
Nhìn giống bản gốc trong `FFVN-MON` (nút nổi + panel + 3 tab AIM/ESP/MISC + 2 ô trạng thái),
nhưng code sạch, dễ sửa màu, dễ thêm mục.

## Có gì trong này

```
FFVNMenuRemake/
├── Makefile                    # build bằng Theos
├── control
├── MizzeMenu.plist             # lọc bundle com.garena.ffvn
├── Tweak.xm                    # tạo overlay window, gắn nút nổi + panel
├── UI/
│   ├── MZTheme.*               # màu, font, gradient (sửa màu ở đây)
│   ├── MZConfig.*              # lưu trạng thái bằng NSUserDefaults
│   ├── MZSwitchRow.*           # dòng bật/tắt
│   ├── MZSliderRow.*           # dòng kéo (FOV, tốc độ, tầm ESP...)
│   ├── MZColorRow.*            # dòng chọn màu (8 màu sẵn)
│   ├── MZStatusPill.*          # ô GAME PROCESS / HUD OVERLAY
│   ├── MZFloatButton.*         # nút gear nổi, kéo được, nhớ vị trí
│   ├── MZOverlayHUD.*          # HUD nhỏ: fps / số địch / khoảng cách
│   └── MZMenuController.*      # panel chính + tab + nút START/STOP
├── Bridge/
│   └── MZBridge.*              # chỗ nối vào logic thật của bạn
└── Demo/                       # app mẫu để xem menu trên Xcode, không cần jailbreak
```

## Build (Theos)

```bash
export THEOS=~/theos
make clean && make package
```

Ra file `.deb`, cài bằng Sileo/Zebra. Hoặc `make package install` nếu máy đã pair.

Nếu bạn muốn nhét thẳng vào IPA (không dùng .deb):

```bash
make                            # ra .theos/obj/debug/MizzeMenu.dylib
# copy MizzeMenu.dylib vào Payload/FreeFireVN.app/
# thêm vào Frameworks hoặc dùng inject dylib (Azule / Sideloadly + dylib)
```

Bundle id lọc trong `MizzeMenu.plist` là `com.garena.ffvn` — đúng bản FF VN.

## Xem trước giao diện (không cần máy jailbreak)

1. Mở Xcode → New Project → App (Objective-C, UIKit, không storyboard).
2. Kéo thư mục `UI/` và `Bridge/` vào project (copy items if needed).
3. Thay `AppDelegate.m` bằng file trong `Demo/AppDelegate.m`.
4. Build lên simulator → sẽ thấy nút gear nổi, bấm vào là mở panel.

## Nối vào logic aim/ESP của bạn

Mọi thao tác trong menu đều đi qua một chỗ duy nhất:

```objc
[MZBridge setHook:^(NSString *key, id value) {
    if ([key isEqualToString:@"AimEnabled"])      { /* bật/tắt aim */ }
    else if ([key isEqualToString:@"ESPMaxDistance"]) { /* đổi tầm ESP */ }
    else if ([key isEqualToString:@"BoxColor"])   { /* đổi màu khung */ }
}];
```

Hoặc nghe notification:

```objc
[[NSNotificationCenter defaultCenter] addObserverForName:MZFeatureChangedNotification
                                                  object:nil queue:nil
                                              usingBlock:^(NSNotification *n) {
    NSLog(@"%@ = %@", n.userInfo[@"key"], n.userInfo[@"value"]);
}];
```

Key giữ đúng tên như bản gốc (`AimEnabled`, `AimSpeed`, `ESPEnabled`, `Box`, `Line`,
`Skeleton`, `Fly`, `FlyHeight`, `RunSpeed`, `AutoFire`, `FakeLag`, `GhostMode`,
`BoxColor`, `LineColor`, `SkeletonColor`, `FovColor`, `FloatingMenuBtnX/Y`...),
nên prefs cũ của bạn vẫn đọc được, không phải đổi tên gì.

## Sửa nhanh

- **Đổi màu chủ đạo:** `MZTheme.m` → `accent` (mặc định mint `#4AE3A1`).
- **Thêm mục vào menu:** `MZMenuController.m` → hàm `buildContentForTab:`,

```objc
[self addSwitch:@"Tên mục" sub:@"mô tả" key:@"KeyCuaBan"];
[self addSlider:@"Tên mục" key:@"Key2" min:0 max:100 format:@"%.0f%%" fallback:50];
[self addColor:@"Màu gì đó" key:@"Key3" fallback:[UIColor redColor]];
```

- **Đổi kích thước panel:** `kPanelMaxWidth` / `kPanelMaxHeight` đầu file `.m`.
- **Nút START/STOP:** `actionTapped` — hiện chỉ đổi trạng thái ô HUD, bạn nối thêm cho nó start/stop tiến trình thật.

## Lưu ý

Đây là phần **giao diện** thôi: menu vẽ ra, bật tắt ghi vào NSUserDefaults và bắn ra
`MZBridge`, nhưng chưa có phần đọc/ghi bộ nhớ game, chưa có kernel rw, chưa có hook aim.
Phần đó bạn cắm vào `MZBridge` hoặc gọi trực tiếp trong `buildContentForTab` là xong.
