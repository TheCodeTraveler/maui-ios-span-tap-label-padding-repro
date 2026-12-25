namespace Repro;

public static class MauiProgram
{
	public static MauiApp CreateMauiApp() => MauiApp.CreateBuilder().UseMauiApp<App>().Build();
}

public class App : Application
{
	public App() => UserAppTheme = AppTheme.Light;

	protected override Window CreateWindow(IActivationState? activationState) => new(CreatePage());

	static ContentPage CreatePage()
	{
		var stack = new VerticalStackLayout { Padding = new Thickness(20, 70, 20, 0), Spacing = 8 };

		// Bug: Padding on the Label
		Add(stack, "bug-top", label => label.Padding = new Thickness(0, 30, 0, 0));
		Add(stack, "bug-left", label => label.Padding = new Thickness(150, 0, 0, 0));

		// Control: the same Label without Padding
		Add(stack, "control-top", _ => { });
		Add(stack, "control-left", _ => { });

		// Workaround: Margin instead of Padding
		Add(stack, "workaround-top", label => label.Margin = new Thickness(0, 30, 0, 0));
		Add(stack, "workaround-left", label => label.Margin = new Thickness(150, 0, 0, 0));

		return new ContentPage { Content = stack };
	}

	static void Add(Layout layout, string id, Action<Label> configure)
	{
		var taps = 0;
		var counter = new Label { AutomationId = $"count-{id}", Text = "taps: 0", FontSize = 12 };

		var span = new Span { Text = "TAP THIS", TextColor = Colors.Blue, FontSize = 16 };
		span.GestureRecognizers.Add(new TapGestureRecognizer { Command = new Command(() => counter.Text = $"taps: {++taps}") });

		var label = new Label
		{
			AutomationId = $"label-{id}",
			BackgroundColor = Color.FromArgb("#E8E8E8"),
			FormattedText = new FormattedString { Spans = { span } }
		};
		configure(label);

		layout.Add(new Label { Text = id, FontSize = 12, Margin = new Thickness(0, 8, 0, 0) });
		layout.Add(label);
		layout.Add(counter);
	}
}
