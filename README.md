# SwiftUIMasonryLayouts

`SwiftUIMasonryLayouts` 是一个面向 `iOS 26` 的 SwiftUI 瀑布流布局库，提供保持 SwiftUI 原生感的 `MasonryStack` 与 `MasonryLayout` 两层入口。

## 项目定位

- 面向 `iOS 26` 的纯布局核心
- 优先保持 SwiftUI 原生 API 体验
- 已针对测量语义、缓存语义与桥接契约进行稳定性优化

## 环境要求

- iOS 26.0+
- Swift 6.0+

## 安装

在 Xcode 中添加 Swift Package 地址：

```text
https://github.com/8ey0u9/SwiftUIMasonryLayouts.git
```

## 快速开始

```swift
import SwiftUIMasonryLayouts

MasonryStack(columns: 2, spacing: 12) {
    ForEach(items) { item in
        ItemCard(item)
    }
}
```

`MasonryStack` 是首选的视图层入口；`columns` 与 `adaptiveColumns` 映射到纵向瀑布流，`rows` 与 `adaptiveRows` 映射到横向瀑布流。

### 直接使用 `MasonryLayout`

当你需要原始 `Layout` 类型时，可以直接使用 `MasonryLayout`：

```swift
MasonryLayout(
    axis: .vertical,
    tracks: .adaptive(min: 160),
    spacing: 12,
    placement: .shortestFirst
) {
    // subviews
}
```

## 核心能力

- `MasonryStack`：面向大多数页面场景的原生风格视图入口
- `MasonryLayout`：面向高级组合场景的底层 `Layout` 入口
- `MasonryTracks`：统一 `.fixed` 与 `.adaptive` 的轨道配置语义
- `MasonrySpacing`：分别配置轨道间距和同一轨道内元素间距
- `MasonryPlacement`：支持 `.shortestFirst` 与 `.sequential`

## 示例 App

仓库中的 Example App 是一个独立的 SwiftUI 宿主，用于展示公开 API 在真实应用环境中的使用方式。下面用三张图概括最重要的布局方向和轨道策略：

<table>
  <tr>
    <td align="center">
      <strong>纵向布局</strong><br />
      <sub>固定列 + shortestFirst</sub><br /><br />
      <img src="ExamplesApp/Screenshots/vertical.png" alt="纵向瀑布流布局" width="260" />
    </td>
    <td align="center">
      <strong>横向布局</strong><br />
      <sub>固定行 + shortestFirst</sub><br /><br />
      <img src="ExamplesApp/Screenshots/horizontal.png" alt="横向瀑布流布局" width="260" />
    </td>
    <td align="center">
      <strong>自适应布局</strong><br />
      <sub>Adaptive Columns</sub><br /><br />
      <img src="ExamplesApp/Screenshots/adaptive.png" alt="自适应列布局" width="260" />
    </td>
  </tr>
</table>

其他示例页面还包括 `.sequential` 放置策略、直接使用 `MasonryLayout`，以及空数据、单元素和极端高度等边界场景。

### 如何运行

- 打开 `ExamplesApp/SwiftUIMasonryLayoutsExamplesApp.xcodeproj`
- 选择 `SwiftUIMasonryLayoutsExamplesApp` 运行方案
- 选择 iOS 26.0 或更高版本的模拟器或真机
- 运行到 iOS 模拟器，或直接预览 `ExamplesHomeView.swift`

Example App 位于仓库顶层的 `ExamplesApp/`，作为库的独立消费者存在。它用于演示公开 API 和进行 SwiftUI 真实环境验证，不属于 Package 发布产物，也不替代 `Tests/` 中的自动化测试。

## 性能边界

`MasonryStack` 和 `MasonryLayout` 是 SwiftUI 布局原语，不提供列表虚拟化。当前实现会测量并布局传入的全部子视图，适合中小规模内容集合；对于大量数据，建议结合分页、分段数据源或单独的虚拟化容器使用。

## API

### `MasonryStack`

```swift
public struct MasonryStack<Content: View>: View {
    public init(
        axis: Axis = .vertical,
        tracks: MasonryTracks = .fixed(2),
        spacing: CGFloat = 8,
        placement: MasonryPlacement = .shortestFirst,
        @ViewBuilder content: @escaping () -> Content
    )
}
```

- `MasonryStack` 是首选视图入口
- 显式初始化器会直接将 `axis`、`tracks`、`spacing`、`placement` 转发给 `MasonryLayout`

便捷初始化器：

```swift
public init(columns: Int, spacing: CGFloat = 8, placement: MasonryPlacement = .shortestFirst, @ViewBuilder content: @escaping () -> Content)
public init(rows: Int, spacing: CGFloat = 8, placement: MasonryPlacement = .shortestFirst, @ViewBuilder content: @escaping () -> Content)
public init(adaptiveColumns minimum: CGFloat, spacing: CGFloat = 8, placement: MasonryPlacement = .shortestFirst, @ViewBuilder content: @escaping () -> Content)
public init(adaptiveRows minimum: CGFloat, spacing: CGFloat = 8, placement: MasonryPlacement = .shortestFirst, @ViewBuilder content: @escaping () -> Content)
```

### `MasonryLayout`

```swift
public struct MasonryLayout: Layout {
    public init(
        axis: Axis = .vertical,
        tracks: MasonryTracks = .fixed(2),
        spacing: CGFloat = 8,
        placement: MasonryPlacement = .shortestFirst
    )
}
```

- 适用于需要原始 `Layout` 值的高级组合场景
- `spacing:` 会同时设置轨道间距和元素间距
- 需要分别控制两种间距时，可以使用：

```swift
MasonryLayout(
    axis: .vertical,
    tracks: .fixed(2),
    trackSpacing: 16,
    itemSpacing: 8
)
```

### `MasonryTracks`

```swift
public enum MasonryTracks: Hashable, Sendable {
    case fixed(Int)
    case adaptive(min: CGFloat)
}
```

### `MasonryPlacement`

```swift
public enum MasonryPlacement: Hashable, Sendable {
    case shortestFirst
    case sequential
}
```

- `.shortestFirst`：优先将元素放到当前最短的列或行
- `.sequential`：按输入顺序轮转分配列或行

### `MasonrySpacing`

```swift
public struct MasonrySpacing: Hashable, Sendable {
    public var crossAxis: CGFloat
    public var mainAxis: CGFloat
}
```

- `crossAxis`：列与列之间，或行与行之间的间距
- `mainAxis`：同一列或同一行中连续元素之间的间距

## 配置说明

- `axis`：`.vertical` 表示列布局，`.horizontal` 表示行布局
- `tracks`：`.fixed(Int)` 表示固定数量，`.adaptive(min:)` 表示在满足最小轨道尺寸前提下尽可能解析更多轨道
- `spacing`：控制轨道之间与元素之间的间距
- `placement`：`.shortestFirst` 用于更均衡的分布，`.sequential` 用于按输入顺序分配

便捷初始化器映射：

- `MasonryStack(columns:)`：对应纵向 + 固定轨道
- `MasonryStack(rows:)`：对应横向 + 固定轨道
- `MasonryStack(adaptiveColumns:)`：对应纵向 + 自适应轨道
- `MasonryStack(adaptiveRows:)`：对应横向 + 自适应轨道
