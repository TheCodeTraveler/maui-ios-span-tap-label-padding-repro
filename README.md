# .NET MAUI iOS: Label.Padding moves a Span's tap area away from its text

Reported as [dotnet/maui#42422](https://github.com/dotnet/maui/issues/42422).

On iOS, when a `Label` has `Padding`, a `TapGestureRecognizer` on a `Span` does not respond where the text is drawn. It responds where the text would be without the `Padding`.

```sh
./run.sh
```

It builds the app, creates an iOS 27.2 simulator, taps with XCUITest, checks the results and deletes the simulator.

| Leg | Label | Expected | Observed |
| --- | --- | --- | --- |
| Bug | `Padding` top 30 or left 150 | Taps on the text count | Taps on the text do nothing. Taps on the blank space count. |
| Control | No `Padding` | Taps on the text count | Same |
| Workaround | `Margin` instead of `Padding` | Taps on the text count | Same |

The workflow is green only when the bug reproduces and the other two legs behave.

Versions: .NET SDK 11.0.100, workload set 11.0.100.1, Microsoft.Maui.Controls 11.0.20, Xcode 27.2, iOS 27.2 simulator (iPhone 17 Pro). Needs an Apple silicon Mac.

CI run: https://github.com/TheCodeTraveler/maui-ios-span-tap-label-padding-repro/actions/runs/51729170455
