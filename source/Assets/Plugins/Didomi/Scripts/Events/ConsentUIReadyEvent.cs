namespace IO.Didomi.SDK.Events
{
    /// <summary>
    /// The consent UI is ready to be displayed by the app.
    /// Only triggered when <c>handleConsentUIAutomatically</c> is <c>false</c> in <see cref="DidomiInitializeParameters"/>:
    /// call <c>Didomi.GetInstance().ShowConsentUI()</c> to display it.
    /// <list type="bullet">
    /// <item><description>Android: only triggered when the Web SDK UI is used (<c>notice.enableWebView</c> in the configuration),
    /// otherwise the SDK displays its native UI automatically (an Error event is triggered at initialization).
    /// It is triggered once per UI session, even if the notice and the preferences are shown one after the other.</description></item>
    /// <item><description>iOS: triggered for each screen the SDK would present (for instance the preferences presented over the notice).
    /// While a consent UI displayed with <c>ShowConsentUI()</c> is visible, the plugin presents the new screen right away.</description></item>
    /// </list>
    /// </summary>
    public class ConsentUIReadyEvent : Event
    {
    }
}
