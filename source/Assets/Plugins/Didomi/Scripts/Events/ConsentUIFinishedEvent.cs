namespace IO.Didomi.SDK.Events
{
    /// <summary>
    /// The consent UI must be dismissed.
    /// Only triggered when <c>handleConsentUIAutomatically</c> is <c>false</c> in <see cref="DidomiInitializeParameters"/>.
    /// The plugin removes the consent UI displayed with <c>ShowConsentUI()</c> before triggering this event.
    /// To dismiss the consent UI from the app, call <c>HideNotice()</c> / <c>HidePreferences()</c>: the SDK then triggers this event.
    /// </summary>
    public class ConsentUIFinishedEvent : Event
    {
    }
}
