> **Note:** This fork is no longer actively maintained. The code and releases stay available.


### PanModal is an elegant and highly customizable presentation API for constructing bottom sheet modals on iOS.

<p align="center">
    <img src="Screenshots/panModal.gif" width="30%" height="30%" alt="Screenshot Preview" />
</p>

<p align="center">
    <img src="https://img.shields.io/badge/Platform-iOS_12+-green.svg" alt="Platform: iOS 12.0+" />
    <a href="https://developer.apple.com/swift" target="_blank"><img src="https://img.shields.io/badge/Language-Swift_5-blueviolet.svg" alt="Language: Swift 5" /></a>
    <a href="https://github.com/Carthage/Carthage" target="_blank"><img src="https://img.shields.io/badge/Carthage-compatible-blue.svg" alt="Carthage compatible" /></a>
    <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License: MIT" />
</p>

<p align="center">
    <a href="#features">Features</a>
  • <a href="#compatibility">Compatibility</a>
  • <a href="#installation">Installation</a>
  • <a href="#usage">Usage</a>
  • <a href="#documentation">Documentation</a>
  • <a href="#contributing">Contributing</a>
  • <a href="#authors">Authors</a>
  • <a href="#license">License</a>
</p>

Slack archived PanModal, and since iOS 17.1 many modals stay empty: the screen gets dark and nothing comes up. This fork fixes that and works on iOS 12 to iOS 26. The API is the same, so you only change where the package comes from.

## What is fixed

| | Reported in |
|---|---|
| The modal is empty on iOS 17.1 and later, if its view was used before it is presented, or in a navigation controller | [#202](https://github.com/slackhq/PanModal/issues/202), [#215](https://github.com/slackhq/PanModal/issues/215), [#216](https://github.com/slackhq/PanModal/issues/216), [#219](https://github.com/slackhq/PanModal/issues/219) |
| `.intrinsicHeight` is too high until the first touch | [#105](https://github.com/slackhq/PanModal/issues/105) |
| Without an animation the modal is at the top of the screen | [#130](https://github.com/slackhq/PanModal/issues/130) |
| VoiceOver could not close it with the escape gesture | [#174](https://github.com/slackhq/PanModal/pull/174) |

The [tests](Tests/BehaviourTests.swift) present real modals in the simulator and look at the pixels.

## Features

* Supports any type of `UIViewController`
* Seamless transition between modal and content
* Maintains 60 fps performance

## Compatibility

PanModal requires **iOS 12+** and Swift 5. iOS 12 is the oldest that current Xcode versions build for.

## Installation

* <a href="https://guides.cocoapods.org/using/using-cocoapods.html" target="_blank">CocoaPods</a>:

```ruby
pod 'PanModal', :git => 'https://github.com/z00mggwp/PanModal.git', :tag => '1.3.0'
```

* <a href="https://github.com/Carthage/Carthage" target="_blank">Carthage</a>:

```ruby
github "z00mggwp/PanModal"
```

* <a href="https://swift.org/package-manager/" target="_blank">Swift Package Manager</a>:

```swift
dependencies: [
  .package(url: "https://github.com/z00mggwp/PanModal.git", from: "1.3.0"),
],
```

## Usage

PanModal was designed to be used effortlessly. Simply call `presentPanModal` in the same way you would expect to present a `UIViewController`

```swift
.presentPanModal(yourViewController)
```

The presented view controller must conform to `PanModalPresentable` to take advantage of the customizable options

```swift
extension YourViewController: PanModalPresentable {

    var panScrollable: UIScrollView? {
        return nil
    }
}
```

### PanScrollable

If the presented view controller has an embedded `UIScrollView` e.g. as is the case with `UITableViewController`, panModal will seamlessly transition pan gestures between the modal and the scroll view

```swift
class TableViewController: UITableViewController, PanModalPresentable {

    var panScrollable: UIScrollView? {
        return tableView
    }
}
```

### Adjusting Heights

Height values of the panModal can be adjusted by overriding `shortFormHeight` or `longFormHeight`

```swift
var shortFormHeight: PanModalHeight {
    return .contentHeight(300)
}

var longFormHeight: PanModalHeight {
    return .maxHeightWithTopInset(40)
}
```

### Updates at Runtime

Values are stored during presentation, so when adjusting at runtime you should call `panModalSetNeedsLayoutUpdate()`

```swift
func viewDidLoad() {
    hasLoaded = true

    panModalSetNeedsLayoutUpdate()
    panModalTransition(to: .shortForm)
}

var shortFormHeight: PanModalHeight {
    if hasLoaded {
        return .contentHeight(200)
    }
    return .maxHeight
}
```

### Sample App

Check out the [Sample App](Sample) for more complex configurations of `PanModalPresentable`, including navigation controllers and stacked modals.

## Documentation
Option + click on any of PanModal's methods or notes for detailed documentation.

<p align="left">
    <img src="Screenshots/documentation.png" width="50%" height="50%" alt="Screenshot Preview" />
</p>

## Contributing

Bug reports with a small view controller that shows the problem help most. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Authors

[Stephen Sowole](https://github.com/ste57) • [Tosin Afolabi](https://github.com/tosinaf) wrote PanModal at Slack. This fork is not connected with Slack.

## License

<b>PanModal</b> is released under a MIT License. See LICENSE file for details.
